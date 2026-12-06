#include "CommandModel.h"

#include <QtCore/QHash>
#include <QtCore/QVariantMap>

#include <algorithm>
#include <cmath>
#include <utility>

namespace aether {

namespace {

bool isWordBoundary(const QString& text, qsizetype index) noexcept
{
    if (index <= 0) {
        return true;
    }
    const QChar prev = text.at(index - 1);
    const QChar curr = text.at(index);
    if (prev.isSpace() || prev == QLatin1Char('/') || prev == QLatin1Char('\\')
        || prev == QLatin1Char('-') || prev == QLatin1Char('_')
        || prev == QLatin1Char('.') || prev == QLatin1Char(':')) {
        return true;
    }
    return prev.isLower() && curr.isUpper();
}

double fuzzySubsequenceScore(const QString& query, const QString& text)
{
    if (query.isEmpty()) {
        return 0.0;
    }
    if (text.isEmpty() || query.size() > text.size()) {
        return -1.0;
    }

    const QString qLower = query.toLower();
    const QString tLower = text.toLower();

    qsizetype qi = 0;
    qsizetype firstMatch = -1;
    qsizetype lastMatch = -1;
    qsizetype prevMatch = -2;
    double score = 0.0;

    for (qsizetype ti = 0; ti < tLower.size() && qi < qLower.size(); ++ti) {
        if (tLower.at(ti) == qLower.at(qi)) {
            if (firstMatch < 0) {
                firstMatch = ti;
            }
            if (ti == prevMatch + 1) {
                score += 15.0;
            }
            if (isWordBoundary(text, ti)) {
                score += 20.0;
            }
            score += 5.0;
            prevMatch = ti;
            lastMatch = ti;
            ++qi;
        }
    }

    if (qi < qLower.size()) {
        return -1.0;
    }

    if (tLower == qLower) {
        score += 200.0;
    } else if (tLower.startsWith(qLower)) {
        score += 120.0;
    } else if (tLower.contains(qLower)) {
        score += 60.0;
    }

    score += std::max(0.0, 20.0 - static_cast<double>(firstMatch));
    const qsizetype spread = (lastMatch - firstMatch + 1) - qLower.size();
    score -= 0.5 * static_cast<double>(std::max<qsizetype>(0, spread));
    return std::max(1.0, score);
}

double computeCommandScore(const QString& trimmedQuery, const QString& title, const QString& keywords, const QString& subtitle, const QString& group, int useCount, std::uint64_t lastUsedSeq)
{
    const double frecency = static_cast<double>(useCount) * 25.0
        + (lastUsedSeq > 0 ? std::min(50.0, static_cast<double>(lastUsedSeq) * 2.0) : 0.0);

    if (trimmedQuery.isEmpty()) {
        return frecency;
    }

    double bestField = -1.0;
    const double titleScore = fuzzySubsequenceScore(trimmedQuery, title);
    if (titleScore > 0.0) {
        bestField = std::max(bestField, titleScore);
    }
    const double keywordScore = fuzzySubsequenceScore(trimmedQuery, keywords);
    if (keywordScore > 0.0) {
        bestField = std::max(bestField, keywordScore * 0.75);
    }
    const double subtitleScore = fuzzySubsequenceScore(trimmedQuery, subtitle);
    if (subtitleScore > 0.0) {
        bestField = std::max(bestField, subtitleScore * 0.5);
    }
    const double groupScore = fuzzySubsequenceScore(trimmedQuery, group);
    if (groupScore > 0.0) {
        bestField = std::max(bestField, groupScore * 0.35);
    }

    if (bestField < 0.0) {
        return -1.0;
    }
    return bestField + frecency;
}

} // namespace

CommandModel::CommandModel(QObject* parent)
    : QAbstractListModel(parent)
{
}

void CommandModel::setQuery(const QString& query)
{
    if (m_query == query) {
        return;
    }
    m_query = query;
    emit queryChanged();
    rebuildVisibleRows();
}

int CommandModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return static_cast<int>(m_visibleRows.size());
}

QVariant CommandModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= static_cast<int>(m_visibleRows.size())) {
        return {};
    }

    const VisibleRow& row = m_visibleRows[static_cast<size_t>(index.row())];
    switch (role) {
    case CommandIdRole:
        return row.id;
    case TitleRole:
    case Qt::DisplayRole:
        return row.title;
    case SubtitleRole:
        return row.subtitle;
    case GroupRole:
        return row.group;
    case IconNameRole:
        return row.iconName;
    case ShortcutRole:
        return row.shortcut;
    case IsGroupHeaderRole:
        return row.isGroupHeader;
    case MatchScoreRole:
        return row.matchScore;
    default:
        return {};
    }
}

QHash<int, QByteArray> CommandModel::roleNames() const
{
    return {
        {CommandIdRole, QByteArrayLiteral("commandId")},
        {TitleRole, QByteArrayLiteral("title")},
        {SubtitleRole, QByteArrayLiteral("subtitle")},
        {GroupRole, QByteArrayLiteral("group")},
        {IconNameRole, QByteArrayLiteral("iconName")},
        {ShortcutRole, QByteArrayLiteral("shortcut")},
        {IsGroupHeaderRole, QByteArrayLiteral("isGroupHeader")},
        {MatchScoreRole, QByteArrayLiteral("matchScore")}
    };
}

Qt::ItemFlags CommandModel::flags(const QModelIndex& index) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= static_cast<int>(m_visibleRows.size())) {
        return Qt::NoItemFlags;
    }
    if (m_visibleRows[static_cast<size_t>(index.row())].isGroupHeader) {
        return Qt::NoItemFlags;
    }
    return Qt::ItemIsEnabled | Qt::ItemIsSelectable;
}

void CommandModel::registerCommand(const QString& id,
                                   const QString& title,
                                   const QString& subtitle,
                                   const QString& group,
                                   const QString& iconName,
                                   const QString& shortcut,
                                   const QString& keywords)
{
    upsertCommand(id, title, subtitle, group, iconName, shortcut, keywords);
    rebuildVisibleRows();
}

void CommandModel::loadCommands(const QVariantList& items)
{
    m_commands.clear();
    m_groupOrder.clear();
    m_commands.reserve(static_cast<size_t>(items.size()));

    for (const QVariant& itemVar : items) {
        const QVariantMap map = itemVar.toMap();
        const QString id = map.value(QStringLiteral("id")).toString();
        const QString title = map.value(QStringLiteral("title")).toString();
        if (id.isEmpty() && title.isEmpty()) {
            continue;
        }
        upsertCommand(
            id.isEmpty() ? title : id,
            title,
            map.value(QStringLiteral("subtitle")).toString(),
            map.value(QStringLiteral("group")).toString(),
            map.value(QStringLiteral("iconName")).toString(),
            map.value(QStringLiteral("shortcut")).toString(),
            map.value(QStringLiteral("keywords")).toString());
    }
    rebuildVisibleRows();
}

void CommandModel::clearCommands()
{
    if (m_commands.empty() && m_visibleRows.empty()) {
        return;
    }
    beginResetModel();
    m_commands.clear();
    m_groupOrder.clear();
    m_visibleRows.clear();
    endResetModel();
    emit countChanged();
}

void CommandModel::recordExecution(const QString& id)
{
    for (CommandEntry& cmd : m_commands) {
        if (cmd.id == id) {
            cmd.useCount += 1;
            cmd.lastUsedSeq = ++m_executionSeq;
            rebuildVisibleRows();
            return;
        }
    }
}

int CommandModel::firstSelectableRow() const
{
    for (size_t i = 0; i < m_visibleRows.size(); ++i) {
        if (!m_visibleRows[i].isGroupHeader) {
            return static_cast<int>(i);
        }
    }
    return -1;
}

int CommandModel::nextSelectableRow(int currentRow, int delta) const
{
    const int n = static_cast<int>(m_visibleRows.size());
    if (n <= 0) {
        return -1;
    }

    const int first = firstSelectableRow();
    if (first < 0) {
        return -1;
    }

    if (delta == 0) {
        if (currentRow >= 0 && currentRow < n
            && !m_visibleRows[static_cast<size_t>(currentRow)].isGroupHeader) {
            return currentRow;
        }
        return first;
    }

    int idx = currentRow;
    if (idx < 0 || idx >= n) {
        if (delta > 0) {
            return first;
        }
        for (int i = n - 1; i >= 0; --i) {
            if (!m_visibleRows[static_cast<size_t>(i)].isGroupHeader) {
                return i;
            }
        }
        return -1;
    }

    const int step = (delta > 0) ? 1 : -1;
    const int steps = std::abs(delta);
    for (int s = 0; s < steps; ++s) {
        for (int guard = 0; guard < n; ++guard) {
            idx = (idx + step + n) % n;
            if (!m_visibleRows[static_cast<size_t>(idx)].isGroupHeader) {
                break;
            }
        }
    }
    return idx;
}

void CommandModel::upsertCommand(const QString& id,
                                 const QString& title,
                                 const QString& subtitle,
                                 const QString& group,
                                 const QString& iconName,
                                 const QString& shortcut,
                                 const QString& keywords)
{
    if (!m_groupOrder.contains(group)) {
        m_groupOrder.append(group);
    }

    for (CommandEntry& cmd : m_commands) {
        if (cmd.id == id) {
            cmd.title = title;
            cmd.subtitle = subtitle;
            cmd.group = group;
            cmd.iconName = iconName;
            cmd.shortcut = shortcut;
            cmd.keywords = keywords;
            return;
        }
    }

    CommandEntry entry;
    entry.id = id;
    entry.title = title;
    entry.subtitle = subtitle;
    entry.group = group;
    entry.iconName = iconName;
    entry.shortcut = shortcut;
    entry.keywords = keywords;
    m_commands.push_back(std::move(entry));
}

void CommandModel::rebuildVisibleRows()
{
    const QString trimmedQuery = m_query.trimmed();

    struct ScoredCmd
    {
        const CommandEntry* cmd = nullptr;
        double score = 0.0;
    };

    QHash<QString, std::vector<ScoredCmd>> grouped;
    for (const CommandEntry& cmd : m_commands) {
        const double score = computeCommandScore(
            trimmedQuery,
            cmd.title,
            cmd.keywords,
            cmd.subtitle,
            cmd.group,
            cmd.useCount,
            cmd.lastUsedSeq);
        if (score >= 0.0) {
            grouped[cmd.group].push_back({&cmd, score});
        }
    }

    std::vector<VisibleRow> nextRows;
    for (const QString& groupName : m_groupOrder) {
        auto it = grouped.find(groupName);
        if (it == grouped.end() || it->empty()) {
            continue;
        }
        auto& vec = *it;
        std::stable_sort(vec.begin(), vec.end(), [](const ScoredCmd& a, const ScoredCmd& b) {
            return a.score > b.score;
        });

        if (!groupName.isEmpty()) {
            VisibleRow header;
            header.isGroupHeader = true;
            header.group = groupName;
            header.title = groupName;
            nextRows.push_back(std::move(header));
        }

        for (const ScoredCmd& sc : vec) {
            VisibleRow row;
            row.isGroupHeader = false;
            row.matchScore = sc.score;
            row.id = sc.cmd->id;
            row.title = sc.cmd->title;
            row.subtitle = sc.cmd->subtitle;
            row.group = sc.cmd->group;
            row.iconName = sc.cmd->iconName;
            row.shortcut = sc.cmd->shortcut;
            nextRows.push_back(std::move(row));
        }
    }

    const int prevCount = static_cast<int>(m_visibleRows.size());
    beginResetModel();
    m_visibleRows = std::move(nextRows);
    endResetModel();
    if (static_cast<int>(m_visibleRows.size()) != prevCount) {
        emit countChanged();
    }
}

} // namespace aether
