#include "ViewportActivity.h"
#include "Theme.h"

#include <QtCore/QMetaMethod>
#include <QtCore/QRectF>
#include <QtGui/QWindow>
#include <QtQuick/QQuickItem>
#include <QtQuick/QQuickWindow>

#include <algorithm>
#include <cmath>

namespace aether {

ViewportActivity::ViewportActivity(QObject* parent)
    : QObject(parent)
    , m_item(qobject_cast<QQuickItem*>(parent))
{
    if (auto* theme = Theme::instance()) {
        m_itemConnections.push_back(
            QObject::connect(theme, &Theme::pauseAnimationsWhenHiddenChanged, this, &ViewportActivity::recompute));
    }

    if (m_item) {
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::visibleChanged, this, &ViewportActivity::recompute));
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::xChanged, this, &ViewportActivity::recompute));
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::yChanged, this, &ViewportActivity::recompute));
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::widthChanged, this, &ViewportActivity::recompute));
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::heightChanged, this, &ViewportActivity::recompute));
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::parentChanged, this, &ViewportActivity::rebuildAncestorConnections));
        m_itemConnections.push_back(
            QObject::connect(m_item, &QQuickItem::windowChanged, this, &ViewportActivity::rebuildWindowConnections));

        rebuildAncestorConnections();
        rebuildWindowConnections();
    } else {
        recompute();
    }
}

ViewportActivity::~ViewportActivity()
{
    clearConnections(m_windowConnections);
    clearConnections(m_ancestorConnections);
    clearConnections(m_itemConnections);
}

ViewportActivity* ViewportActivity::qmlAttachedProperties(QObject* object)
{
    return new ViewportActivity(object);
}

void ViewportActivity::setMargin(double margin)
{
    const double clamped = std::max(0.0, margin);
    if (std::abs(clamped - m_margin) < 1e-6) {
        return;
    }
    m_margin = clamped;
    emit marginChanged();
    recompute();
}

void ViewportActivity::clearConnections(QVector<QMetaObject::Connection>& conns)
{
    for (const auto& conn : conns) {
        QObject::disconnect(conn);
    }
    conns.clear();
}

void ViewportActivity::rebuildWindowConnections()
{
    clearConnections(m_windowConnections);
    m_window = m_item ? m_item->window() : nullptr;
    if (m_window) {
        m_windowConnections.push_back(
            QObject::connect(m_window, &QWindow::visibleChanged, this, &ViewportActivity::recompute));
        m_windowConnections.push_back(
            QObject::connect(m_window, &QWindow::visibilityChanged, this, &ViewportActivity::recompute));
        m_windowConnections.push_back(
            QObject::connect(m_window, &QWindow::widthChanged, this, &ViewportActivity::recompute));
        m_windowConnections.push_back(
            QObject::connect(m_window, &QWindow::heightChanged, this, &ViewportActivity::recompute));
    }
    recompute();
}

void ViewportActivity::rebuildAncestorConnections()
{
    clearConnections(m_ancestorConnections);
    if (!m_item) {
        recompute();
        return;
    }

    const int recomputeIdx = metaObject()->indexOfMethod("recompute()");
    const QMetaMethod recomputeMethod = (recomputeIdx >= 0) ? metaObject()->method(recomputeIdx) : QMetaMethod();

    for (QQuickItem* anc = m_item->parentItem(); anc != nullptr; anc = anc->parentItem()) {
        m_ancestorConnections.push_back(
            QObject::connect(anc, &QQuickItem::xChanged, this, &ViewportActivity::recompute));
        m_ancestorConnections.push_back(
            QObject::connect(anc, &QQuickItem::yChanged, this, &ViewportActivity::recompute));
        m_ancestorConnections.push_back(
            QObject::connect(anc, &QQuickItem::widthChanged, this, &ViewportActivity::recompute));
        m_ancestorConnections.push_back(
            QObject::connect(anc, &QQuickItem::heightChanged, this, &ViewportActivity::recompute));
        m_ancestorConnections.push_back(
            QObject::connect(anc, &QQuickItem::clipChanged, this, &ViewportActivity::recompute));
        m_ancestorConnections.push_back(
            QObject::connect(anc, &QQuickItem::parentChanged, this, &ViewportActivity::rebuildAncestorConnections));

        if (recomputeMethod.isValid()) {
            const QMetaObject* ancMo = anc->metaObject();
            const int cxSig = ancMo->indexOfSignal("contentXChanged()");
            if (cxSig >= 0) {
                m_ancestorConnections.push_back(
                    QObject::connect(anc, ancMo->method(cxSig), this, recomputeMethod));
            }
            const int cySig = ancMo->indexOfSignal("contentYChanged()");
            if (cySig >= 0) {
                m_ancestorConnections.push_back(
                    QObject::connect(anc, ancMo->method(cySig), this, recomputeMethod));
            }
        }
    }

    recompute();
}

void ViewportActivity::recompute()
{
    bool newInViewport = true;

    if (m_item) {
        if (!m_item->isVisible()) {
            newInViewport = false;
        } else if (QQuickWindow* win = m_item->window()) {
            if (!win->isVisible() || win->visibility() == QWindow::Minimized) {
                newInViewport = false;
            } else if (m_item->width() > 0.0 || m_item->height() > 0.0) {
                const QRectF itemScene = m_item->mapRectToScene(
                    QRectF(0.0, 0.0, std::max(1.0, m_item->width()), std::max(1.0, m_item->height())));

                if (win->width() > 0 && win->height() > 0) {
                    const QRectF winRect(-m_margin,
                                         -m_margin,
                                         static_cast<double>(win->width()) + 2.0 * m_margin,
                                         static_cast<double>(win->height()) + 2.0 * m_margin);
                    if (!itemScene.intersects(winRect)) {
                        newInViewport = false;
                    }
                }

                if (newInViewport) {
                    for (QQuickItem* anc = m_item->parentItem(); anc != nullptr; anc = anc->parentItem()) {
                        const bool isClippedOrFlickable =
                            anc->clip() || anc->metaObject()->indexOfProperty("contentY") >= 0;
                        if (!isClippedOrFlickable) {
                            continue;
                        }
                        if (anc->width() <= 0.0 || anc->height() <= 0.0) {
                            continue;
                        }
                        const QRectF ancScene = anc->mapRectToScene(QRectF(0.0, 0.0, anc->width(), anc->height()))
                                                    .adjusted(-m_margin, -m_margin, m_margin, m_margin);
                        if (!itemScene.intersects(ancScene)) {
                            newInViewport = false;
                            break;
                        }
                    }
                }
            }
        } else {
            newInViewport = false;
        }
    }

    const bool pauseEnabled = Theme::instance() ? Theme::instance()->pauseAnimationsWhenHidden() : true;
    const bool newActive = !pauseEnabled || newInViewport;

    const bool inViewportChangedNow = (newInViewport != m_inViewport);
    const bool activeChangedNow = (newActive != m_active);
    m_inViewport = newInViewport;
    m_active = newActive;

    if (inViewportChangedNow) {
        emit inViewportChanged();
    }
    if (activeChangedNow) {
        emit activeChanged();
    }
}

} // namespace aether
