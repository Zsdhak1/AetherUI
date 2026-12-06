#pragma once

#include "AetherUIExport.h"

#include <QtCore/QMetaObject>
#include <QtCore/QObject>
#include <QtCore/QPointer>
#include <QtCore/QVector>
#include <QtQml/qqmlregistration.h>

class QQuickItem;
class QQuickWindow;

namespace aether {

/**
 * @brief Event-driven attached property tracking whether an item is visible inside its
 * window and any clipping/Flickable ancestors. Zero timers or per-frame polling.
 */
class AETHER_UI_EXPORT ViewportActivity : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ViewportActivity is an attached property")
    QML_ATTACHED(aether::ViewportActivity)

    Q_PROPERTY(bool active READ active NOTIFY activeChanged FINAL)
    Q_PROPERTY(bool inViewport READ inViewport NOTIFY inViewportChanged FINAL)
    Q_PROPERTY(double margin READ margin WRITE setMargin NOTIFY marginChanged FINAL)

public:
    explicit ViewportActivity(QObject* parent = nullptr);
    ~ViewportActivity() override;

    static ViewportActivity* qmlAttachedProperties(QObject* object);

    bool active() const noexcept { return m_active; }
    bool inViewport() const noexcept { return m_inViewport; }
    double margin() const noexcept { return m_margin; }
    void setMargin(double margin);

Q_SIGNALS:
    void activeChanged();
    void inViewportChanged();
    void marginChanged();

private Q_SLOTS:
    void recompute();
    void rebuildAncestorConnections();
    void rebuildWindowConnections();

private:
    void clearConnections(QVector<QMetaObject::Connection>& conns);

    QPointer<QQuickItem> m_item;
    QPointer<QQuickWindow> m_window;
    QVector<QMetaObject::Connection> m_itemConnections;
    QVector<QMetaObject::Connection> m_ancestorConnections;
    QVector<QMetaObject::Connection> m_windowConnections;
    double m_margin = 64.0;
    bool m_inViewport = true;
    bool m_active = true;
};

} // namespace aether
