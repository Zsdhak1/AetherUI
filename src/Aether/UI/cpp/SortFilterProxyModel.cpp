#include "SortFilterProxyModel.h"

#include <QtCore/QMetaType>

#include <algorithm>

namespace aether {

namespace {

bool variantMatchesFilter(const QVariant& value,
                          const QString& filterText,
                          Qt::CaseSensitivity cs,
                          bool allowNumeric)
{
    if (!value.isValid() || value.isNull()) {
        return false;
    }
    const int typeId = value.metaType().id();
    if (typeId == QMetaType::QString) {
        return value.toString().contains(filterText, cs);
    }
    if (typeId == QMetaType::QStringList) {
        const QStringList list = value.toStringList();
        for (const QString& entry : list) {
            if (entry.contains(filterText, cs)) {
                return true;
            }
        }
        return false;
    }
    if (allowNumeric) {
        switch (typeId) {
        case QMetaType::Int:
        case QMetaType::UInt:
        case QMetaType::LongLong:
        case QMetaType::ULongLong:
        case QMetaType::Double:
        case QMetaType::Float:
            return value.toString().contains(filterText, cs);
        default:
            break;
        }
    }
    return false;
}

} // namespace

SortFilterProxyModel::SortFilterProxyModel(QObject* parent)
    : QSortFilterProxyModel(parent)
{
    setFilterCaseSensitivity(Qt::CaseInsensitive);
    setSortCaseSensitivity(Qt::CaseInsensitive);
    setDynamicSortFilter(true);

    connect(this, &QAbstractItemModel::rowsInserted, this, &SortFilterProxyModel::countChanged);
    connect(this, &QAbstractItemModel::rowsRemoved, this, &SortFilterProxyModel::countChanged);
    connect(this, &QAbstractItemModel::modelReset, this, &SortFilterProxyModel::countChanged);
    connect(this, &QAbstractItemModel::layoutChanged, this, &SortFilterProxyModel::countChanged);
}

void SortFilterProxyModel::setSourceModel(QAbstractItemModel* model)
{
    if (sourceModel() == model) {
        return;
    }
    QSortFilterProxyModel::setSourceModel(model);
    applySort();
    emit countChanged();
}

void SortFilterProxyModel::setFilterText(const QString& text)
{
    if (m_filterText == text) {
        return;
    }
    m_filterText = text;
    invalidateFilter();
    emit filterTextChanged();
    emit countChanged();
}

void SortFilterProxyModel::setSortColumn(int column)
{
    if (m_sortColumn == column) {
        return;
    }
    m_sortColumn = column;
    emit sortColumnChanged();
    applySort();
}

void SortFilterProxyModel::setSortAscending(bool ascending)
{
    if (m_sortAscending == ascending) {
        return;
    }
    m_sortAscending = ascending;
    emit sortAscendingChanged();
    applySort();
}

void SortFilterProxyModel::sortByColumn(int column, bool ascending)
{
    const bool colChanged = (m_sortColumn != column);
    const bool dirChanged = (m_sortAscending != ascending);
    m_sortColumn = column;
    m_sortAscending = ascending;
    if (colChanged) {
        emit sortColumnChanged();
    }
    if (dirChanged) {
        emit sortAscendingChanged();
    }
    applySort();
}

int SortFilterProxyModel::mapRowToSource(int proxyRow) const
{
    if (proxyRow < 0 || proxyRow >= rowCount()) {
        return -1;
    }
    const QModelIndex srcIdx = mapToSource(index(proxyRow, 0));
    return srcIdx.isValid() ? srcIdx.row() : -1;
}

QVariantMap SortFilterProxyModel::rowObject(int proxyRow) const
{
    QVariantMap result;
    const QAbstractItemModel* src = sourceModel();
    if (!src || proxyRow < 0 || proxyRow >= rowCount()) {
        return result;
    }

    const QModelIndex idx = index(proxyRow, 0);
    const QHash<int, QByteArray> roles = src->roleNames();
    for (auto it = roles.cbegin(); it != roles.cend(); ++it) {
        result.insert(QString::fromUtf8(it.value()), data(idx, it.key()));
    }
    if (!result.contains(QStringLiteral("display"))) {
        const QVariant disp = data(idx, Qt::DisplayRole);
        if (disp.isValid()) {
            result.insert(QStringLiteral("display"), disp);
        }
    }
    return result;
}

bool SortFilterProxyModel::filterAcceptsRow(int sourceRow, const QModelIndex& sourceParent) const
{
    if (m_filterText.isEmpty()) {
        return true;
    }
    const QAbstractItemModel* src = sourceModel();
    if (!src) {
        return false;
    }

    const int cols = std::max(1, src->columnCount(sourceParent));
    const QHash<int, QByteArray> roles = src->roleNames();
    const Qt::CaseSensitivity cs = filterCaseSensitivity();

    for (int col = 0; col < cols; ++col) {
        const QModelIndex idx = src->index(sourceRow, col, sourceParent);
        if (!idx.isValid()) {
            continue;
        }
        if (variantMatchesFilter(idx.data(Qt::DisplayRole), m_filterText, cs, true)) {
            return true;
        }
        for (auto it = roles.cbegin(); it != roles.cend(); ++it) {
            if (it.key() == Qt::DisplayRole) {
                continue;
            }
            if (variantMatchesFilter(idx.data(it.key()), m_filterText, cs, false)) {
                return true;
            }
        }
    }
    return false;
}

void SortFilterProxyModel::applySort()
{
    if (m_sortColumn < 0) {
        sort(-1);
    } else {
        sort(m_sortColumn, m_sortAscending ? Qt::AscendingOrder : Qt::DescendingOrder);
    }
}

} // namespace aether
