#include "WindowChrome.h"

#include "Enums.h"

#include <QtCore/QAbstractNativeEventFilter>
#include <QtCore/QCoreApplication>
#include <QtCore/QEvent>
#include <QtCore/QHash>
#include <QtCore/QLibrary>
#include <QtCore/QOperatingSystemVersion>
#include <QtGui/QGuiApplication>
#include <QtGui/QStyleHints>

#ifdef Q_OS_WIN
#include <qt_windows.h>
#endif

#include <algorithm>
#include <cmath>

namespace aether {

namespace {

bool isOffscreenPlatform()
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

#ifdef Q_OS_WIN
struct AetherMargins {
    int cxLeftWidth;
    int cxRightWidth;
    int cyTopHeight;
    int cyBottomHeight;
};

using DwmSetWindowAttributeFn = HRESULT(WINAPI*)(HWND, DWORD, LPCVOID, DWORD);
using DwmExtendFrameIntoClientAreaFn = HRESULT(WINAPI*)(HWND, const AetherMargins*);
using GetDpiForWindowFn = UINT(WINAPI*)(HWND);
using GetSystemMetricsForDpiFn = int(WINAPI*)(int, UINT);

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

DwmExtendFrameIntoClientAreaFn resolveDwmExtendFrameIntoClientArea()
{
    static DwmExtendFrameIntoClientAreaFn s_fn = []() -> DwmExtendFrameIntoClientAreaFn {
        QLibrary dwm(QStringLiteral("dwmapi"));
        if (!dwm.load()) {
            return nullptr;
        }
        return reinterpret_cast<DwmExtendFrameIntoClientAreaFn>(dwm.resolve("DwmExtendFrameIntoClientArea"));
    }();
    return s_fn;
}

UINT windowDpi(HWND hwnd)
{
    static GetDpiForWindowFn s_fn = []() -> GetDpiForWindowFn {
        QLibrary user32(QStringLiteral("user32"));
        if (!user32.load()) {
            return nullptr;
        }
        return reinterpret_cast<GetDpiForWindowFn>(user32.resolve("GetDpiForWindow"));
    }();
    if (s_fn && hwnd) {
        const UINT dpi = s_fn(hwnd);
        if (dpi > 0) {
            return dpi;
        }
    }
    return 96;
}

int systemMetricForDpi(int index, UINT dpi)
{
    static GetSystemMetricsForDpiFn s_fn = []() -> GetSystemMetricsForDpiFn {
        QLibrary user32(QStringLiteral("user32"));
        if (!user32.load()) {
            return nullptr;
        }
        return reinterpret_cast<GetSystemMetricsForDpiFn>(user32.resolve("GetSystemMetricsForDpi"));
    }();
    if (s_fn) {
        return s_fn(index, dpi);
    }
    return GetSystemMetrics(index);
}

HWND nativeHwnd(QQuickWindow* win)
{
    if (!win || isOffscreenPlatform() || win->handle() == nullptr) {
        return nullptr;
    }
    return reinterpret_cast<HWND>(win->winId());
}

class WindowChromeWinFilter final : public QAbstractNativeEventFilter
{
public:
    static WindowChromeWinFilter& instance()
    {
        static WindowChromeWinFilter s_filter;
        return s_filter;
    }

    void registerChrome(HWND hwnd, WindowChrome* chrome)
    {
        if (!hwnd || !chrome) {
            return;
        }
        ensureInstalled();
        m_windows.insert(hwnd, chrome);
    }

    void unregisterChrome(HWND hwnd, const WindowChrome* chrome)
    {
        if (!hwnd) {
            return;
        }
        auto it = m_windows.find(hwnd);
        if (it != m_windows.end() && (it->isNull() || it->data() == chrome)) {
            m_windows.erase(it);
        }
    }

    bool nativeEventFilter(const QByteArray& eventType, void* message, qintptr* result) override
    {
        if (eventType != "windows_generic_MSG" || !message || !result) {
            return false;
        }
        const MSG* msg = static_cast<const MSG*>(message);
        auto it = m_windows.find(msg->hwnd);
        if (it == m_windows.end()) {
            return false;
        }
        WindowChrome* chrome = it->data();
        if (!chrome || !chrome->frameless()) {
            m_windows.erase(it);
            return false;
        }

        if (msg->message == WM_NCCALCSIZE) {
            if (msg->wParam == TRUE) {
                auto* params = reinterpret_cast<NCCALCSIZE_PARAMS*>(msg->lParam);
                if (params && IsZoomed(msg->hwnd)) {
                    const UINT dpi = windowDpi(msg->hwnd);
                    const int bx = systemMetricForDpi(SM_CXSIZEFRAME, dpi) + systemMetricForDpi(SM_CXPADDEDBORDER, dpi);
                    const int by = systemMetricForDpi(SM_CYSIZEFRAME, dpi) + systemMetricForDpi(SM_CXPADDEDBORDER, dpi);
                    params->rgrc[0].left += bx;
                    params->rgrc[0].right -= bx;
                    params->rgrc[0].top += by;
                    params->rgrc[0].bottom -= by;
                }
            }
            *result = 0;
            return true;
        }

        if (msg->message == WM_NCHITTEST) {
            QQuickWindow* win = chrome->targetWindow();
            if (!win || IsZoomed(msg->hwnd) || win->visibility() != QWindow::Windowed) {
                return false;
            }
            RECT rc{};
            if (!GetWindowRect(msg->hwnd, &rc)) {
                return false;
            }
            const int x = static_cast<int>(static_cast<short>(LOWORD(msg->lParam)));
            const int y = static_cast<int>(static_cast<short>(HIWORD(msg->lParam)));
            const double scale = static_cast<double>(windowDpi(msg->hwnd)) / 96.0;
            const int edge = std::max(5, static_cast<int>(std::lround(6.0 * scale)));
            const int corner = std::max(10, static_cast<int>(std::lround(10.0 * scale)));
            const int trCorner = std::max(5, static_cast<int>(std::lround(5.0 * scale)));

            const bool onLeft = x >= rc.left && x < rc.left + edge;
            const bool onRight = x <= rc.right && x > rc.right - edge;
            const bool onTop = y >= rc.top && y < rc.top + edge;
            const bool onBottom = y <= rc.bottom && y > rc.bottom - edge;

            if (x >= rc.left && x < rc.left + corner && y >= rc.top && y < rc.top + corner) {
                *result = HTTOPLEFT;
                return true;
            }
            if (x <= rc.right && x > rc.right - trCorner && y >= rc.top && y < rc.top + trCorner) {
                *result = HTTOPRIGHT;
                return true;
            }
            if (x >= rc.left && x < rc.left + corner && y <= rc.bottom && y > rc.bottom - corner) {
                *result = HTBOTTOMLEFT;
                return true;
            }
            if (x <= rc.right && x > rc.right - corner && y <= rc.bottom && y > rc.bottom - corner) {
                *result = HTBOTTOMRIGHT;
                return true;
            }
            if (onLeft) {
                *result = HTLEFT;
                return true;
            }
            if (onRight) {
                *result = HTRIGHT;
                return true;
            }
            if (onTop) {
                *result = HTTOP;
                return true;
            }
            if (onBottom) {
                *result = HTBOTTOM;
                return true;
            }
        }

        return false;
    }

private:
    WindowChromeWinFilter() = default;

    void ensureInstalled()
    {
        if (m_installed) {
            return;
        }
        if (QCoreApplication* app = QCoreApplication::instance()) {
            app->installNativeEventFilter(this);
            m_installed = true;
        }
    }

    QHash<HWND, QPointer<WindowChrome>> m_windows;
    bool m_installed = false;
};
#endif

} // namespace

WindowChrome::WindowChrome(QObject* parent)
    : QObject(parent)
{
}

WindowChrome::~WindowChrome()
{
    unregisterNativeChrome();
}

void WindowChrome::setTargetWindow(QQuickWindow* window)
{
    if (m_targetWindow == window) {
        return;
    }
    if (m_targetWindow) {
        m_targetWindow->removeEventFilter(this);
    }
    disconnect(m_visibleConn);
    unregisterNativeChrome();

    m_targetWindow = window;
    if (m_targetWindow) {
        m_targetWindow->installEventFilter(this);
        m_visibleConn = connect(m_targetWindow, &QWindow::visibleChanged, this, [this](bool visible) {
            if (visible) {
                syncNativeChrome();
            }
        });
    }

    emit targetWindowChanged();
    applyWindowFrameless();
    syncNativeChrome();
}

void WindowChrome::setFrameless(bool frameless)
{
    if (m_frameless == frameless) {
        return;
    }
    m_frameless = frameless;
    emit framelessChanged();
    applyWindowFrameless();
    syncNativeChrome();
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
    m_lastDark = dark;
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

bool WindowChrome::eventFilter(QObject* watched, QEvent* event)
{
    if (watched == m_targetWindow && event) {
        switch (event->type()) {
        case QEvent::PlatformSurface:
        case QEvent::Show:
        case QEvent::WinIdChange:
            syncNativeChrome();
            break;
        default:
            break;
        }
    }
    return QObject::eventFilter(watched, event);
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

void WindowChrome::unregisterNativeChrome()
{
#ifdef Q_OS_WIN
    if (m_registeredHwnd != 0) {
        WindowChromeWinFilter::instance().unregisterChrome(
            reinterpret_cast<HWND>(m_registeredHwnd), this);
        m_registeredHwnd = 0;
    }
#endif
}

void WindowChrome::syncNativeChrome()
{
#ifdef Q_OS_WIN
    if (!m_targetWindow || isOffscreenPlatform()) {
        unregisterNativeChrome();
        return;
    }
    HWND hwnd = nativeHwnd(m_targetWindow.data());
    if (!hwnd) {
        return;
    }

    if (m_frameless) {
        if (m_registeredHwnd != 0 && m_registeredHwnd != reinterpret_cast<quintptr>(hwnd)) {
            unregisterNativeChrome();
        }
        WindowChromeWinFilter::instance().registerChrome(hwnd, this);
        m_registeredHwnd = reinterpret_cast<quintptr>(hwnd);

        const LONG_PTR style = GetWindowLongPtrW(hwnd, GWL_STYLE);
        const LONG_PTR desired = style | WS_CAPTION | WS_THICKFRAME | WS_MINIMIZEBOX | WS_MAXIMIZEBOX | WS_SYSMENU;
        if (desired != style) {
            SetWindowLongPtrW(hwnd, GWL_STYLE, desired);
        }

        if (DwmExtendFrameIntoClientAreaFn extendFrame = resolveDwmExtendFrameIntoClientArea()) {
            const AetherMargins margins{0, 0, 0, 1};
            extendFrame(hwnd, &margins);
        }

        applyThemeColorScheme(m_lastDark);
        applyNativeBackdrop();

        SetWindowPos(
            hwnd,
            nullptr,
            0,
            0,
            0,
            0,
            SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED);
    } else {
        unregisterNativeChrome();
        applyThemeColorScheme(m_lastDark);
        applyNativeBackdrop();
        SetWindowPos(
            hwnd,
            nullptr,
            0,
            0,
            0,
            0,
            SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED);
    }
#else
    applyNativeBackdrop();
#endif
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
