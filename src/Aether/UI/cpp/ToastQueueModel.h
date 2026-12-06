#pragma once

#include "AetherUIExport.h"

#include <QtCore/QAbstractListModel>
#include <QtCore/QHash>
#include <QtCore/QString>
#include <QtQml/qqmlregistration.h>

#include <vector>

namespace aether {

class AETHER_UI_EXPORT ToastQueueModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int maxVisible READ maxVisible WRITE setMaxVisible NOTIFY maxVisibleChanged FINAL)
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged FINAL)

public:
    enum Roles {
        ToastIdRole = Qt::UserRole + 1,
        TitleRole,
        MessageRole,
        ToneRole,
        DurationRole,
        ActionTextRole,
        DedupeKeyRole,
        RepeatCountRole
    };
    Q_ENUM(Roles)

    explicit ToastQueueModel(QObject* parent = nullptr);

    int maxVisible() const noexcept { return m_maxVisible; }
    void setMaxVisible(int maxVisible);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE int enqueue(const QString& title,
                            const QString& message,
                            int tone = 0,
                            int durationMs = 4000,
                            const QString& actionText = QString(),
                            const QString& dedupeKey = QString());
    Q_INVOKABLE bool dismiss(int toastId);
    Q_INVOKABLE void clearAll();

Q_SIGNALS:
    void maxVisibleChanged();
    void countChanged();

private:
    struct ToastEntry
    {
        int toastId = 0;
        QString title;
        QString message;
        int tone = 0;
        int durationMs = 4000;
        QString actionText;
        QString dedupeKey;
        int repeatCount = 1;
    };

    void trimOverflow();

    int m_maxVisible = 4;
    int m_nextId = 1;
    std::vector<ToastEntry> m_items;
};

} // namespace aether
