#pragma once

#include "AetherUIExport.h"

#include <QtCore/QObject>
#include <QtCore/QPointer>
#include <QtQml/qqmlregistration.h>
#include <QtQuick/QQuickWindow>

namespace aether {

class AETHER_UI_EXPORT WindowChrome : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QQuickWindow* targetWindow READ targetWindow WRITE setTargetWindow NOTIFY targetWindowChanged FINAL)
    Q_PROPERTY(bool frameless READ frameless WRITE setFrameless NOTIFY framelessChanged FINAL)
    Q_PROPERTY(bool syncColorScheme READ syncColorScheme WRITE setSyncColorScheme NOTIFY syncColorSchemeChanged FINAL)
    Q_PROPERTY(int backdrop READ backdrop WRITE setBackdrop NOTIFY backdropChanged FINAL)
    Q_PROPERTY(bool qwindowkitActive READ qwindowkitActive CONSTANT FINAL)
    Q_PROPERTY(int titleBarHeight READ titleBarHeight WRITE setTitleBarHeight NOTIFY titleBarHeightChanged FINAL)

public:
    explicit WindowChrome(QObject* parent = nullptr);
    ~WindowChrome() override;

    QQuickWindow* targetWindow() const noexcept { return m_targetWindow.data(); }
    void setTargetWindow(QQuickWindow* window);

    bool frameless() const noexcept { return m_frameless; }
    void setFrameless(bool frameless);

    bool syncColorScheme() const noexcept { return m_syncColorScheme; }
    void setSyncColorScheme(bool sync);

    int backdrop() const noexcept { return m_backdrop; }
    void setBackdrop(int backdrop);

    bool qwindowkitActive() const noexcept { return false; }

    int titleBarHeight() const noexcept { return m_titleBarHeight; }
    void setTitleBarHeight(int height);

    Q_INVOKABLE void startMove();
    Q_INVOKABLE void startResize(int edges);
    Q_INVOKABLE void toggleMaximize();
    Q_INVOKABLE void minimize();
    Q_INVOKABLE void closeWindow();
    Q_INVOKABLE void applyThemeColorScheme(bool dark);

protected:
    bool eventFilter(QObject* watched, QEvent* event) override;

Q_SIGNALS:
    void targetWindowChanged();
    void framelessChanged();
    void syncColorSchemeChanged();
    void backdropChanged();
    void titleBarHeightChanged();

private:
    void applyWindowFrameless();
    void applyNativeBackdrop();
    void syncNativeChrome();
    void unregisterNativeChrome();

    QPointer<QQuickWindow> m_targetWindow;
    QMetaObject::Connection m_visibleConn;
    quintptr m_registeredHwnd = 0;
    bool m_frameless = true;
    bool m_syncColorScheme = true;
    bool m_lastDark = false;
    int m_backdrop = 0;
    int m_titleBarHeight = 38;
};

} // namespace aether
