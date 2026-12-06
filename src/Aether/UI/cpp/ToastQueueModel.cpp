#include "ToastQueueModel.h"

#include <algorithm>

namespace aether {

ToastQueueModel::ToastQueueModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

void ToastQueueModel::setMaxVisible(int maxVisible)
{
    const int clamped = std::max(1, maxVisible);
    if (clamped == m_maxVisible) {
        return;
    }
    m_maxVisible = clamped;
    emit maxVisibleChanged();
    trimOverflow();
}

int ToastQueueModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return static_cast<int>(m_items.size());
}

QVariant ToastQueueModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= static_cast<int>(m_items.size())) {
        return {};
    }

    const ToastEntry& entry = m_items[static_cast<size_t>(index.row())];
    switch (role) {
    case ToastIdRole:
        return entry.toastId;
    case TitleRole:
    case Qt::DisplayRole:
        return entry.title;
    case MessageRole:
        return entry.message;
    case ToneRole:
        return entry.tone;
    case DurationRole:
        return entry.durationMs;
    case ActionTextRole:
        return entry.actionText;
    case DedupeKeyRole:
        return entry.dedupeKey;
    case RepeatCountRole:
        return entry.repeatCount;
    default:
        return {};
    }
}

QHash<int, QByteArray> ToastQueueModel::roleNames() const
{
    return {
        {ToastIdRole, QByteArrayLiteral("toastId")},
        {TitleRole, QByteArrayLiteral("title")},
        {MessageRole, QByteArrayLiteral("message")},
        {ToneRole, QByteArrayLiteral("tone")},
        {DurationRole, QByteArrayLiteral("duration")},
        {ActionTextRole, QByteArrayLiteral("actionText")},
        {DedupeKeyRole, QByteArrayLiteral("dedupeKey")},
        {RepeatCountRole, QByteArrayLiteral("repeatCount")}
    };
}

int ToastQueueModel::enqueue(const QString& title,
                             const QString& message,
                             int tone,
                             int durationMs,
                             const QString& actionText,
                             const QString& dedupeKey)
{
    if (!dedupeKey.isEmpty()) {
        for (size_t i = 0; i < m_items.size(); ++i) {
            if (m_items[i].dedupeKey == dedupeKey) {
                ToastEntry& existing = m_items[i];
                existing.title = title;
                existing.message = message;
                existing.tone = tone;
                existing.durationMs = durationMs;
                existing.actionText = actionText;
                existing.repeatCount += 1;
                const QModelIndex idx = index(static_cast<int>(i), 0);
                emit dataChanged(idx, idx);
                return existing.toastId;
            }
        }
    }

    const int prevCount = static_cast<int>(m_items.size());

    if (static_cast<int>(m_items.size()) >= m_maxVisible) {
        const int removeCount = static_cast<int>(m_items.size()) - m_maxVisible + 1;
        beginRemoveRows(QModelIndex(), 0, removeCount - 1);
        m_items.erase(m_items.begin(), m_items.begin() + removeCount);
        endRemoveRows();
    }

    ToastEntry entry;
    entry.toastId = m_nextId++;
    entry.title = title;
    entry.message = message;
    entry.tone = tone;
    entry.durationMs = durationMs;
    entry.actionText = actionText;
    entry.dedupeKey = dedupeKey;
    entry.repeatCount = 1;

    const int insertRow = static_cast<int>(m_items.size());
    beginInsertRows(QModelIndex(), insertRow, insertRow);
    m_items.push_back(std::move(entry));
    endInsertRows();

    if (static_cast<int>(m_items.size()) != prevCount) {
        emit countChanged();
    }
    return m_items.back().toastId;
}

bool ToastQueueModel::dismiss(int toastId)
{
    for (size_t i = 0; i < m_items.size(); ++i) {
        if (m_items[i].toastId == toastId) {
            const int row = static_cast<int>(i);
            beginRemoveRows(QModelIndex(), row, row);
            m_items.erase(m_items.begin() + static_cast<ptrdiff_t>(i));
            endRemoveRows();
            emit countChanged();
            return true;
        }
    }
    return false;
}

void ToastQueueModel::clearAll()
{
    if (m_items.empty()) {
        return;
    }
    beginResetModel();
    m_items.clear();
    endResetModel();
    emit countChanged();
}

void ToastQueueModel::trimOverflow()
{
    if (static_cast<int>(m_items.size()) <= m_maxVisible) {
        return;
    }
    const int removeCount = static_cast<int>(m_items.size()) - m_maxVisible;
    beginRemoveRows(QModelIndex(), 0, removeCount - 1);
    m_items.erase(m_items.begin(), m_items.begin() + removeCount);
    endRemoveRows();
    emit countChanged();
}

} // namespace aether
