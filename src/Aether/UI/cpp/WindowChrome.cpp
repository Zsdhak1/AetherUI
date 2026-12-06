#include "WindowChrome.h"

#include "Enums.h"

#include <QtCore/QLibrary>
#include <QtCore/QOperatingSystemVersion>
#include <QtGui/QGuiApplication>
#include <QtGui/QStyleHints>

#ifdef Q_OS_WIN
#include <qt_windows.h>
#endif

#include <algorithm>

namespace aether {

namespace {

bool isOffscreenPlatform()
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

#ifdef Q_OS_WIN
using DwmSetWindowAttributeFn = HRESULT(WINAPI*)(HWND, DWORD, LPCVOID, DWORD);

DwmSetWindowAttributeFn resolveDwmSetWindowAttribute()
{
    static DwmSetWindowAttributeFn s_fn = []() -> DwmSetWindowAttributeFn {
        QLibrary dwm(QStringLiteral("dwmapi"));
        if (!dwm.load()) {
            return nullptr;
        }
        return reinterpret_cast<DwmSetWindowAttributeFn>(dwm.resolve("DwmSetWindowAttribute"));
    }();
    return s_fn;
}

HWND nativeHwnd(QQuickWindow* win)
{
    if (!win || isOffscreenPlatform() || win->handle() == nullptr) {
        return nullptr;
    }
    return reinterpret_cast<HWND>(win->winId());
}
#endif

} // namespace

WindowChrome::WindowChrome(QObject* parent)
    : QObject(parent)
{
}

void WindowChrome::setTargetWindow(QQuickWindow* window)
{
    if (m_targetWindow == window) {
        return;
    }
    m_targetWindow = window;
    emit targetWindowChanged();
    applyWindowFrameless();
    applyNativeBackdrop();
}

void WindowChrome::setFrameless(bool frameless)
{
    if (m_frameless == frameless) {
        return;
    }
    m_frameless = frameless;
    emit framelessChanged();
    applyWindowFrameless();
}

void WindowChrome::setSyncColorScheme(bool sync)
{
    if (m_syncColorScheme == sync) {
        return;
    }
    m_syncColorScheme = sync;
    emit syncColorSchemeChanged();
}

void WindowChrome::setBackdrop(int backdrop)
{
    if (m_backdrop == backdrop) {
        return;
    }
    m_backdrop = backdrop;
    emit backdropChanged();
    applyNativeBackdrop();
}

void WindowChrome::setTitleBarHeight(int height)
{
    const int clamped = std::max(0, height);
    if (m_titleBarHeight == clamped) {
        return;
    }
    m_titleBarHeight = clamped;
    emit titleBarHeightChanged();
}

void WindowChrome::startMove()
{
    if (!m_targetWindow || isOffscreenPlatform() || !m_targetWindow->isExposed()) {
        return;
    }
    m_targetWindow->startSystemMove();
}

void WindowChrome::startResize(int edges)
{
    const Qt::Edges qtEdges(edges);
    if (!m_targetWindow || qtEdges == Qt::Edges() || isOffscreenPlatform() || !m_targetWindow->isExposed()) {
        return;
    }
    m_targetWindow->startSystemResize(qtEdges);
}

void WindowChrome::toggleMaximize()
{
    if (!m_targetWindow) {
        return;
    }
    if (m_targetWindow->visibility() == QWindow::Maximized) {
        m_targetWindow->showNormal();
    } else {
        m_targetWindow->showMaximized();
    }
}

void WindowChrome::minimize()
{
    if (!m_targetWindow) {
        return;
    }
    m_targetWindow->showMinimized();
}

void WindowChrome::closeWindow()
{
    if (!m_targetWindow) {
        return;
    }
    m_targetWindow->close();
}

void WindowChrome::applyThemeColorScheme(bool dark)
{
    if (!m_syncColorScheme) {
        return;
    }
    if (QGuiApplication::instance() != nullptr) {
        if (QStyleHints* hints = QGuiApplication::styleHints()) {
            hints->setColorScheme(dark ? Qt::ColorScheme::Dark : Qt::ColorScheme::Light);
        }
    }

#ifdef Q_OS_WIN
    if (HWND hwnd = nativeHwnd(m_targetWindow.data())) {
        if (DwmSetWindowAttributeFn dwmSetAttr = resolveDwmSetWindowAttribute()) {
            const auto osVer = QOperatingSystemVersion::current();
            if (osVer >= QOperatingSystemVersion(QOperatingSystemVersion::Windows, 10, 0, 19041)) {
                constexpr DWORD kDwmwaUseImmersiveDarkMode = 20;
                const BOOL useDark = dark ? TRUE : FALSE;
                dwmSetAttr(hwnd, kDwmwaUseImmersiveDarkMode, &useDark, sizeof(useDark));
            }
            if (osVer >= QOperatingSystemVersion::Windows11) {
                constexpr DWORD kDwmwaWindowCornerPreference = 33;
                constexpr DWORD kDwmwcpRound = 2;
                const DWORD cornerPref = kDwmwcpRound;
                dwmSetAttr(hwnd, kDwmwaWindowCornerPreference, &cornerPref, sizeof(cornerPref));
            }
        }
    }
#endif
}

void WindowChrome::applyWindowFrameless()
{
    if (!m_targetWindow) {
        return;
    }
    if (m_targetWindow->flags().testFlag(Qt::FramelessWindowHint) != m_frameless) {
        m_targetWindow->setFlag(Qt::FramelessWindowHint, m_frameless);
    }
}

void WindowChrome::applyNativeBackdrop()
{
#ifdef Q_OS_WIN
    if (HWND hwnd = nativeHwnd(m_targetWindow.data())) {
        if (DwmSetWindowAttributeFn dwmSetAttr = resolveDwmSetWindowAttribute()) {
            if (QOperatingSystemVersion::current() >= QOperatingSystemVersion::Windows11) {
                constexpr DWORD kDwmwaSystemBackdropType = 38;
                DWORD backdropValue = 1; // DWMSBT_NONE
                switch (m_backdrop) {
                case WindowBackdrop::Mica:
                    backdropValue = 2; // DWMSBT_MAINWINDOW
                    break;
                case WindowBackdrop::Acrylic:
                    backdropValue = 3; // DWMSBT_TRANSIENTWINDOW
                    break;
                case WindowBackdrop::Vibrancy:
                    backdropValue = 4; // DWMSBT_TABBEDWINDOW
                    break;
                case WindowBackdrop::None:
                default:
                    backdropValue = 1; // DWMSBT_NONE
                    break;
                }
                dwmSetAttr(hwnd, kDwmwaSystemBackdropType, &backdropValue, sizeof(backdropValue));
            }
        }
    }
#endif
}

} // namespace aether
