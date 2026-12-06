#include "StandardTreeModel.h"

#include <QtCore/QVariantMap>

#include <utility>

namespace aether {

int StandardTreeModel::Node::rowInParent() const noexcept
{
    if (!parent) {
        return 0;
    }
    for (size_t i = 0; i < parent->children.size(); ++i) {
        if (parent->children[i].get() == this) {
            return static_cast<int>(i);
        }
    }
    return 0;
}

StandardTreeModel::StandardTreeModel(QObject* parent)
    : QAbstractItemModel(parent)
    , m_root(std::make_unique<Node>())
{
}

StandardTreeModel::~StandardTreeModel() = default;

StandardTreeModel::Node* StandardTreeModel::nodeFromIndex(const QModelIndex& index) const noexcept
{
    if (!index.isValid()) {
        return m_root.get();
    }
    return static_cast<Node*>(index.internalPointer());
}

QModelIndex StandardTreeModel::index(int row, int column, const QModelIndex& parent) const
{
    if (column != 0 || row < 0) {
        return {};
    }
    if (parent.isValid() && parent.column() != 0) {
        return {};
    }

    Node* parentNode = nodeFromIndex(parent);
    if (!parentNode || row >= static_cast<int>(parentNode->children.size())) {
        return {};
    }

    return createIndex(row, column, parentNode->children[static_cast<size_t>(row)].get());
}

QModelIndex StandardTreeModel::parent(const QModelIndex& child) const
{
    if (!child.isValid()) {
        return {};
    }
    Node* childNode = static_cast<Node*>(child.internalPointer());
    if (!childNode || !childNode->parent || childNode->parent == m_root.get()) {
        return {};
    }
    Node* parentNode = childNode->parent;
    return createIndex(parentNode->rowInParent(), 0, parentNode);
}

int StandardTreeModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid() && parent.column() != 0) {
        return 0;
    }
    const Node* parentNode = nodeFromIndex(parent);
    return parentNode ? static_cast<int>(parentNode->children.size()) : 0;
}

int StandardTreeModel::columnCount(const QModelIndex& parent) const
{
    if (parent.isValid() && parent.column() != 0) {
        return 0;
    }
    return 1;
}

bool StandardTreeModel::hasChildren(const QModelIndex& parent) const
{
    if (parent.isValid() && parent.column() != 0) {
        return false;
    }
    const Node* parentNode = nodeFromIndex(parent);
    return parentNode && !parentNode->children.empty();
}

QVariant StandardTreeModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.column() != 0) {
        return {};
    }
    const Node* node = static_cast<const Node*>(index.internalPointer());
    if (!node) {
        return {};
    }

    switch (role) {
    case Qt::DisplayRole:
    case TitleRole:
        return node->title;
    case SubtitleRole:
        return node->subtitle;
    case IconNameRole:
        return node->iconName;
    case BadgeTextRole:
        return node->badgeText;
    case NodeIdRole:
        return node->id;
    default:
        return {};
    }
}

QHash<int, QByteArray> StandardTreeModel::roleNames() const
{
    return {
        {Qt::DisplayRole, QByteArrayLiteral("display")},
        {TitleRole, QByteArrayLiteral("title")},
        {SubtitleRole, QByteArrayLiteral("subtitle")},
        {IconNameRole, QByteArrayLiteral("iconName")},
        {BadgeTextRole, QByteArrayLiteral("badgeText")},
        {NodeIdRole, QByteArrayLiteral("nodeId")}
    };
}

void StandardTreeModel::clear()
{
    if (m_root->children.empty()) {
        return;
    }
    beginResetModel();
    m_root->children.clear();
    endResetModel();
}

QModelIndex StandardTreeModel::addRoot(const QString& id,
                                       const QString& title,
                                       const QString& subtitle,
                                       const QString& iconName,
                                       const QString& badgeText)
{
    return addChild(QModelIndex(), id, title, subtitle, iconName, badgeText);
}

QModelIndex StandardTreeModel::addChild(const QModelIndex& parentIndex,
                                        const QString& id,
                                        const QString& title,
                                        const QString& subtitle,
                                        const QString& iconName,
                                        const QString& badgeText)
{
    if (parentIndex.isValid() && parentIndex.model() != this) {
        return {};
    }
    Node* parentNode = nodeFromIndex(parentIndex);
    if (!parentNode) {
        return {};
    }

    const int insertRow = static_cast<int>(parentNode->children.size());
    beginInsertRows(parentIndex, insertRow, insertRow);
    auto node = std::make_unique<Node>();
    node->id = id;
    node->title = title;
    node->subtitle = subtitle;
    node->iconName = iconName;
    node->badgeText = badgeText;
    node->parent = parentNode;
    Node* raw = node.get();
    parentNode->children.push_back(std::move(node));
    endInsertRows();

    return createIndex(insertRow, 0, raw);
}

void StandardTreeModel::loadFromVariantList(const QVariantList& nestedNodes)
{
    beginResetModel();
    m_root->children.clear();
    appendChildrenRecursive(m_root.get(), nestedNodes);
    endResetModel();
}

void StandardTreeModel::appendChildrenRecursive(Node* parentNode, const QVariantList& list)
{
    if (!parentNode) {
        return;
    }
    parentNode->children.reserve(parentNode->children.size() + static_cast<size_t>(list.size()));
    for (const QVariant& itemVar : list) {
        const QVariantMap map = itemVar.toMap();
        auto node = std::make_unique<Node>();
        node->id = map.value(QStringLiteral("id")).toString();
        node->title = map.value(QStringLiteral("title")).toString();
        node->subtitle = map.value(QStringLiteral("subtitle")).toString();
        node->iconName = map.value(QStringLiteral("iconName")).toString();
        node->badgeText = map.value(QStringLiteral("badgeText")).toString();
        node->parent = parentNode;

        const QVariant childrenVar = map.value(QStringLiteral("children"));
        if (childrenVar.canConvert<QVariantList>()) {
            appendChildrenRecursive(node.get(), childrenVar.toList());
        }
        parentNode->children.push_back(std::move(node));
    }
}

} // namespace aether
