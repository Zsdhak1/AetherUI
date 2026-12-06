#pragma once

#include "AetherUIExport.h"

#include <QtCore/QAbstractItemModel>
#include <QtCore/QHash>
#include <QtCore/QString>
#include <QtCore/QVariantList>
#include <QtQml/qqmlregistration.h>

#include <memory>
#include <vector>

namespace aether {

class AETHER_UI_EXPORT StandardTreeModel : public QAbstractItemModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum Roles {
        TitleRole = Qt::UserRole + 1,
        SubtitleRole,
        IconNameRole,
        BadgeTextRole,
        NodeIdRole
    };
    Q_ENUM(Roles)

    explicit StandardTreeModel(QObject* parent = nullptr);
    ~StandardTreeModel() override;

    QModelIndex index(int row, int column, const QModelIndex& parent = QModelIndex()) const override;
    QModelIndex parent(const QModelIndex& child) const override;
    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    int columnCount(const QModelIndex& parent = QModelIndex()) const override;
    bool hasChildren(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE void clear();
    Q_INVOKABLE QModelIndex addRoot(const QString& id,
                                    const QString& title,
                                    const QString& subtitle = QString(),
                                    const QString& iconName = QString(),
                                    const QString& badgeText = QString());
    Q_INVOKABLE QModelIndex addChild(const QModelIndex& parentIndex,
                                     const QString& id,
                                     const QString& title,
                                     const QString& subtitle = QString(),
                                     const QString& iconName = QString(),
                                     const QString& badgeText = QString());
    Q_INVOKABLE void loadFromVariantList(const QVariantList& nestedNodes);

private:
    struct Node
    {
        QString id;
        QString title;
        QString subtitle;
        QString iconName;
        QString badgeText;
        Node* parent = nullptr;
        std::vector<std::unique_ptr<Node>> children;

        int rowInParent() const noexcept;
    };

    Node* nodeFromIndex(const QModelIndex& index) const noexcept;
    void appendChildrenRecursive(Node* parentNode, const QVariantList& list);

    std::unique_ptr<Node> m_root;
};

} // namespace aether
