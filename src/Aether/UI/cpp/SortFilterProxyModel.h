#pragma once

#include "AetherUIExport.h"

#include <QtCore/QSortFilterProxyModel>
#include <QtCore/QString>
#include <QtCore/QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace aether {

class AETHER_UI_EXPORT SortFilterProxyModel : public QSortFilterProxyModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString filterText READ filterText WRITE setFilterText NOTIFY filterTextChanged FINAL)
    Q_PROPERTY(int sortColumn READ sortColumn WRITE setSortColumn NOTIFY sortColumnChanged FINAL)
    Q_PROPERTY(bool sortAscending READ sortAscending WRITE setSortAscending NOTIFY sortAscendingChanged FINAL)
    Q_PROPERTY(int count READ count NOTIFY countChanged FINAL)

public:
    explicit SortFilterProxyModel(QObject* parent = nullptr);

    void setSourceModel(QAbstractItemModel* model) override;

    QString filterText() const noexcept { return m_filterText; }
    void setFilterText(const QString& text);

    int sortColumn() const noexcept { return m_sortColumn; }
    void setSortColumn(int column);

    bool sortAscending() const noexcept { return m_sortAscending; }
    void setSortAscending(bool ascending);

    int count() const { return rowCount(); }

    Q_INVOKABLE void sortByColumn(int column, bool ascending = true);
    Q_INVOKABLE int mapRowToSource(int proxyRow) const;
    Q_INVOKABLE QVariantMap rowObject(int proxyRow) const;

Q_SIGNALS:
    void filterTextChanged();
    void sortColumnChanged();
    void sortAscendingChanged();
    void countChanged();

protected:
    bool filterAcceptsRow(int sourceRow, const QModelIndex& sourceParent) const override;

private:
    void applySort();

    QString m_filterText;
    int m_sortColumn = -1;
    bool m_sortAscending = true;
};

} // namespace aether
