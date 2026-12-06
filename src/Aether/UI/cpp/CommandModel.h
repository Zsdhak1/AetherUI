#pragma once

#include "AetherUIExport.h"

#include <QtCore/QAbstractListModel>
#include <QtCore/QHash>
#include <QtCore/QString>
#include <QtCore/QStringList>
#include <QtCore/QVariantList>
#include <QtQml/qqmlregistration.h>

#include <cstdint>
#include <vector>

namespace aether {

class AETHER_UI_EXPORT CommandModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString query READ query WRITE setQuery NOTIFY queryChanged FINAL)
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged FINAL)

public:
    enum Roles {
        CommandIdRole = Qt::UserRole + 1,
        TitleRole,
        SubtitleRole,
        GroupRole,
        IconNameRole,
        ShortcutRole,
        IsGroupHeaderRole,
        MatchScoreRole
    };
    Q_ENUM(Roles)

    explicit CommandModel(QObject* parent = nullptr);

    QString query() const noexcept { return m_query; }
    void setQuery(const QString& query);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;
    Qt::ItemFlags flags(const QModelIndex& index) const override;

    Q_INVOKABLE void registerCommand(const QString& id,
                                     const QString& title,
                                     const QString& subtitle = QString(),
                                     const QString& group = QString(),
                                     const QString& iconName = QString(),
                                     const QString& shortcut = QString(),
                                     const QString& keywords = QString());
    Q_INVOKABLE void loadCommands(const QVariantList& items);
    Q_INVOKABLE void clearCommands();
    Q_INVOKABLE void recordExecution(const QString& id);
    Q_INVOKABLE int firstSelectableRow() const;
    Q_INVOKABLE int nextSelectableRow(int currentRow, int delta) const;

Q_SIGNALS:
    void queryChanged();
    void countChanged();

private:
    struct CommandEntry
    {
        QString id;
        QString title;
        QString subtitle;
        QString group;
        QString iconName;
        QString shortcut;
        QString keywords;
        int useCount = 0;
        std::uint64_t lastUsedSeq = 0;
    };

    struct VisibleRow
    {
        bool isGroupHeader = false;
        double matchScore = 0.0;
        QString id;
        QString title;
        QString subtitle;
        QString group;
        QString iconName;
        QString shortcut;
    };

    void upsertCommand(const QString& id,
                       const QString& title,
                       const QString& subtitle,
                       const QString& group,
                       const QString& iconName,
                       const QString& shortcut,
                       const QString& keywords);
    void rebuildVisibleRows();

    QString m_query;
    std::uint64_t m_executionSeq = 0;
    QStringList m_groupOrder;
    std::vector<CommandEntry> m_commands;
    std::vector<VisibleRow> m_visibleRows;
};

} // namespace aether
