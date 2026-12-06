#include "Theme.h"

#include "LayoutMetrics.h"
#include "PaletteEngine.h"

#include <QtCore/QElapsedTimer>
#include <QtCore/QEvent>
#include <QtCore/QRectF>
#include <QtGui/QGuiApplication>
#include <QtGui/QInputEvent>
#include <QtGui/QInputMethod>
#include <QtGui/QMouseEvent>
#include <QtGui/QPixmapCache>
#include <QtGui/QScreen>
#include <QtGui/QStyleHints>
#include <QtQml/QJSEngine>
#include <QtQml/QQmlEngine>
#include <QtQuick/QQuickWindow>
#include <QtQuick/QSGRendererInterface>

#include <algorithm>
#include <cmath>

namespace aether {

Theme* Theme::instance()
{
    static Theme* s_instance = new Theme(nullptr);
    return s_instance;
}

Theme* Theme::create(QQmlEngine* qmlEngine, QJSEngine* jsEngine)
{
    Q_UNUSED(qmlEngine);
    Q_UNUSED(jsEngine);
    Theme* inst = instance();
    QJSEngine::setObjectOwnership(inst, QJSEngine::CppOwnership);
    inst->ensureFontsInitialized();
    inst->ensureStyleHintsConnected();
    inst->ensureInputMethodConnected();
    return inst;
}

Theme::Theme(QObject* parent)
    : QObject(parent)
    , m_colors(new ColorPalette(this))
    , m_metrics(new ThemeMetrics(this))
{
    m_metrics->applyDensity(m_density);
    ensureFontsInitialized();
    ensureStyleHintsConnected();
    ensureInputMethodConnected();
    syncStyleHints();
    rebuildPalette();
}

void Theme::setColorMode(ThemeMode::Mode mode)
{
    if (mode == m_colorMode) {
        return;
    }
    m_colorMode = mode;
    emit colorModeChanged();

    ensureStyleHintsConnected();
    syncStyleHints();
    updateEffectiveDarkFromMode();
}

bool Theme::systemIsDark() const
{
    if (QGuiApplication::instance() != nullptr) {
        if (const QStyleHints* hints = QGuiApplication::styleHints()) {
            if (m_colorMode == ThemeMode::System) {
                return hints->colorScheme() != Qt::ColorScheme::Light;
            }
        }
    }
    return m_lastKnownSystemDark;
}

void Theme::setSeedColor(const QColor& color)
{
    if (!color.isValid() || color == m_seedColor) {
        return;
    }
    m_seedColor = color;
    emit seedColorChanged();
    rebuildPalette();
}

void Theme::setSchemeVariant(SchemeVariant::Variant variant)
{
    if (variant == m_schemeVariant) {
        return;
    }
    m_schemeVariant = variant;
    emit schemeVariantChanged();
    rebuildPalette();
}

void Theme::setContrastLevel(double level)
{
    const double clamped = std::clamp(level, 0.0, 1.0);
    if (std::abs(clamped - m_contrastLevel) < 1e-9) {
        return;
    }
    m_contrastLevel = clamped;
    emit contrastLevelChanged();
    rebuildPalette();
}

void Theme::setDensity(Density::Level level)
{
    if (!m_inAutoDensitySwitch) {
        m_densityAutoSwitched = false;
    }
    if (level == m_density) {
        return;
    }
    m_density = level;
    m_metrics->applyDensity(level);
    emit densityChanged();
}

void Theme::setInputModality(InputModality::Modality mode)
{
    if (mode != m_inputModality) {
        m_inputModality = mode;
        emit inputModalityChanged();
    }

    if (m_autoDensityOnTouch) {
        if (m_inputModality == InputModality::Touch && !m_densityAutoSwitched) {
            if (m_density != Density::Touch) {
                m_preTouchDensity = m_density;
                m_densityAutoSwitched = true;
                m_inAutoDensitySwitch = true;
                setDensity(Density::Touch);
                m_inAutoDensitySwitch = false;
            }
        } else if (m_inputModality != InputModality::Touch && m_densityAutoSwitched) {
            m_densityAutoSwitched = false;
            m_inAutoDensitySwitch = true;
            setDensity(m_preTouchDensity);
            m_inAutoDensitySwitch = false;
        }
    }
}

void Theme::setAutoDensityOnTouch(bool enabled)
{
    if (enabled == m_autoDensityOnTouch) {
        return;
    }
    m_autoDensityOnTouch = enabled;
    emit autoDensityOnTouchChanged();

    if (m_autoDensityOnTouch) {
        if (m_inputModality == InputModality::Touch && m_density != Density::Touch) {
            m_preTouchDensity = m_density;
            m_densityAutoSwitched = true;
            m_inAutoDensitySwitch = true;
            setDensity(Density::Touch);
            m_inAutoDensitySwitch = false;
        }
    } else if (m_densityAutoSwitched) {
        m_densityAutoSwitched = false;
        m_inAutoDensitySwitch = true;
        setDensity(m_preTouchDensity);
        m_inAutoDensitySwitch = false;
    }
}

double Theme::windowWidth() const noexcept
{
    return (m_simulatedViewportWidth > 0.0) ? m_simulatedViewportWidth : m_realWindowWidth;
}

double Theme::windowHeight() const noexcept
{
    return (m_simulatedViewportHeight > 0.0) ? m_simulatedViewportHeight : m_realWindowHeight;
}

WindowSizeClass::SizeClass Theme::windowSizeClass() const noexcept
{
    return LayoutMetrics::classifyWidth(windowWidth());
}

void Theme::setSimulatedViewportWidth(double width)
{
    const double clamped = std::max(0.0, width);
    if (std::abs(clamped - m_simulatedViewportWidth) < 1e-6) {
        return;
    }
    const double prevEff = windowWidth();
    m_simulatedViewportWidth = clamped;
    emit simulatedViewportChanged();
    if (std::abs(windowWidth() - prevEff) >= 1e-6) {
        emit windowSizeChanged();
    }
}

void Theme::setSimulatedViewportHeight(double height)
{
    const double clamped = std::max(0.0, height);
    if (std::abs(clamped - m_simulatedViewportHeight) < 1e-6) {
        return;
    }
    const double prevEff = windowHeight();
    m_simulatedViewportHeight = clamped;
    emit simulatedViewportChanged();
    if (std::abs(windowHeight() - prevEff) >= 1e-6) {
        emit windowSizeChanged();
    }
}

void Theme::setSafeAreaTop(double top)
{
    const double clamped = std::max(0.0, top);
    if (std::abs(clamped - m_safeAreaTop) < 1e-6) {
        return;
    }
    m_safeAreaTop = clamped;
    emit safeAreaChanged();
}

void Theme::setSafeAreaBottom(double bottom)
{
    const double clamped = std::max(0.0, bottom);
    if (std::abs(clamped - m_safeAreaBottom) < 1e-6) {
        return;
    }
    m_safeAreaBottom = clamped;
    emit safeAreaChanged();
}

void Theme::setSafeAreaLeft(double left)
{
    const double clamped = std::max(0.0, left);
    if (std::abs(clamped - m_safeAreaLeft) < 1e-6) {
        return;
    }
    m_safeAreaLeft = clamped;
    emit safeAreaChanged();
}

void Theme::setSafeAreaRight(double right)
{
    const double clamped = std::max(0.0, right);
    if (std::abs(clamped - m_safeAreaRight) < 1e-6) {
        return;
    }
    m_safeAreaRight = clamped;
    emit safeAreaChanged();
}

double Theme::keyboardHeight() const noexcept
{
    return std::max(m_platformKeyboardHeight, m_simulatedKeyboardHeight);
}

void Theme::setSimulatedKeyboardHeight(double height)
{
    const double clamped = std::max(0.0, height);
    if (std::abs(clamped - m_simulatedKeyboardHeight) < 1e-6) {
        return;
    }
    const double prevEff = keyboardHeight();
    const bool prevVis = keyboardVisible();
    m_simulatedKeyboardHeight = clamped;
    if (std::abs(keyboardHeight() - prevEff) >= 1e-6 || keyboardVisible() != prevVis) {
        emit keyboardChanged();
    }
}

void Theme::resetResponsiveSimulation()
{
    setSimulatedViewportWidth(0.0);
    setSimulatedViewportHeight(0.0);
    setSimulatedKeyboardHeight(0.0);
    setSafeAreaTop(0.0);
    setSafeAreaBottom(0.0);
    setSafeAreaLeft(0.0);
    setSafeAreaRight(0.0);
    setAutoDensityOnTouch(false);
    setInputModality(InputModality::Mouse);
}

bool Theme::eventFilter(QObject* watched, QEvent* event)
{
    Q_UNUSED(watched);
    if (!event) {
        return false;
    }

    switch (event->type()) {
    case QEvent::TouchBegin:
    case QEvent::TouchUpdate:
        setInputModality(InputModality::Touch);
        break;
    case QEvent::TabletPress:
    case QEvent::TabletEnterProximity:
        setInputModality(InputModality::Pen);
        break;
    case QEvent::MouseButtonPress:
    case QEvent::MouseMove: {
        const auto* me = static_cast<const QMouseEvent*>(event);
        if (me->source() == Qt::MouseEventNotSynthesized
            && me->deviceType() != QInputDevice::DeviceType::TouchScreen) {
            setInputModality(InputModality::Mouse);
        }
        break;
    }
    default:
        break;
    }
    return false;
}

void Theme::setReduceMotion(bool reduce)
{
    if (reduce == m_reduceMotion) {
        return;
    }
    m_reduceMotion = reduce;
    emit reduceMotionChanged();
}

void Theme::setReduceTransparency(bool reduce)
{
    if (reduce == m_reduceTransparency) {
        return;
    }
    m_reduceTransparency = reduce;
    emit reduceTransparencyChanged();
}

void Theme::setPauseAnimationsWhenHidden(bool pause)
{
    if (pause == m_pauseAnimationsWhenHidden) {
        return;
    }
    m_pauseAnimationsWhenHidden = pause;
    emit pauseAnimationsWhenHiddenChanged();
}

void Theme::setSimulateSoftwareFallback(bool simulate)
{
    if (simulate == m_simulateSoftwareFallback) {
        return;
    }
    const bool prevRhi = rhiAccelerated();
    m_simulateSoftwareFallback = simulate;
    emit simulateSoftwareFallbackChanged();
    if (prevRhi != rhiAccelerated()) {
        emit rhiAcceleratedChanged();
    }
}

double Theme::hairline() const noexcept
{
    const double dpr = (m_devicePixelRatio > 0.0) ? m_devicePixelRatio : 1.0;
    return std::max(1.0, std::round(dpr)) / dpr;
}

QString Theme::uiFontFamily() const
{
    const_cast<Theme*>(this)->ensureFontsInitialized();
    return m_fontRegistry.uiFontFamily();
}

QString Theme::monoFontFamily() const
{
    const_cast<Theme*>(this)->ensureFontsInitialized();
    return m_fontRegistry.monoFontFamily();
}

QString Theme::iconOutlineFamily() const
{
    const_cast<Theme*>(this)->ensureFontsInitialized();
    return m_fontRegistry.iconOutlineFamily();
}

QString Theme::iconFilledFamily() const
{
    const_cast<Theme*>(this)->ensureFontsInitialized();
    return m_fontRegistry.iconFilledFamily();
}

QString Theme::iconGlyph(int iconName) const
{
    return iconGlyphFromCode(iconName);
}

QString Theme::iconGlyphByName(const QString& name) const
{
    return iconGlyphFromName(name);
}

double Theme::contrastRatio(const QColor& fg, const QColor& bg) const
{
    return PaletteEngine::contrastRatio(fg, bg);
}

QColor Theme::withAlpha(const QColor& color, double alpha) const
{
    QColor out = color;
    out.setAlphaF(static_cast<float>(std::clamp(alpha, 0.0, 1.0)));
    return out;
}

QColor Theme::fromRgba(double r, double g, double b, double a) const
{
    return QColor::fromRgbF(
        static_cast<float>(std::clamp(r, 0.0, 1.0)),
        static_cast<float>(std::clamp(g, 0.0, 1.0)),
        static_cast<float>(std::clamp(b, 0.0, 1.0)),
        static_cast<float>(std::clamp(a, 0.0, 1.0)));
}

void Theme::syncWithWindow(QQuickWindow* win)
{
    if (!win) {
        return;
    }

    ensureFontsInitialized();
    ensureStyleHintsConnected();
    ensureInputMethodConnected();

    if (m_trackedWindow != win) {
        if (m_trackedWindow) {
            m_trackedWindow->removeEventFilter(this);
            disconnect(m_trackedWindow, nullptr, this, nullptr);
        }
        m_trackedWindow = win;
        win->installEventFilter(this);

        connect(win, &QQuickWindow::sceneGraphInitialized, this, [this]() {
            if (m_trackedWindow) {
                updateWindowRhi(m_trackedWindow);
                updateWindowMetrics(m_trackedWindow);
            }
        });

        connect(win, &QWindow::screenChanged, this, [this](QScreen* screen) {
            trackWindowScreen(screen);
            if (m_trackedWindow) {
                updateWindowMetrics(m_trackedWindow);
            }
        });

        connect(win, &QWindow::widthChanged, this, [this](int) {
            if (m_trackedWindow) {
                updateWindowSize(m_trackedWindow);
            }
        });

        connect(win, &QWindow::heightChanged, this, [this](int) {
            if (m_trackedWindow) {
                updateWindowSize(m_trackedWindow);
            }
        });
    }

    trackWindowScreen(win->screen());
    updateWindowMetrics(win);
    updateWindowSize(win);
    updateWindowRhi(win);
}

void Theme::ensureFontsInitialized()
{
    if (m_fontRegistry.isInitialized() || QGuiApplication::instance() == nullptr) {
        return;
    }
    m_fontRegistry.ensureInitialized();
    if (m_fontRegistry.isInitialized()) {
        emit fontsChanged();
    }
}

void Theme::ensureStyleHintsConnected()
{
    if (m_styleHintsConnected || QGuiApplication::instance() == nullptr) {
        return;
    }
    QStyleHints* hints = QGuiApplication::styleHints();
    if (!hints) {
        return;
    }

    m_styleHintsConnected = true;
    m_lastKnownSystemDark = (hints->colorScheme() != Qt::ColorScheme::Light);

    connect(hints, &QStyleHints::colorSchemeChanged, this, [this](Qt::ColorScheme scheme) {
        if (m_syncingStyleHints) {
            return;
        }
        m_lastKnownSystemDark = (scheme != Qt::ColorScheme::Light);
        if (m_colorMode == ThemeMode::System) {
            updateEffectiveDarkFromMode();
        }
    });
}

void Theme::syncStyleHints()
{
    if (QGuiApplication::instance() == nullptr) {
        return;
    }
    QStyleHints* hints = QGuiApplication::styleHints();
    if (!hints) {
        return;
    }

    m_syncingStyleHints = true;
    switch (m_colorMode) {
    case ThemeMode::System:
        hints->unsetColorScheme();
        m_lastKnownSystemDark = (hints->colorScheme() != Qt::ColorScheme::Light);
        break;
    case ThemeMode::Light:
        hints->setColorScheme(Qt::ColorScheme::Light);
        break;
    case ThemeMode::Dark:
        hints->setColorScheme(Qt::ColorScheme::Dark);
        break;
    }
    m_syncingStyleHints = false;
}

void Theme::updateEffectiveDarkFromMode()
{
    bool nextDark = true;
    switch (m_colorMode) {
    case ThemeMode::System:
        nextDark = systemIsDark();
        break;
    case ThemeMode::Light:
        nextDark = false;
        break;
    case ThemeMode::Dark:
        nextDark = true;
        break;
    }

    if (nextDark != m_effectiveDark) {
        m_effectiveDark = nextDark;
        rebuildPalette();
        emit effectiveDarkChanged();
    }
}

void Theme::rebuildPalette()
{
    QElapsedTimer timer;
    timer.start();
    PaletteEngine::populate(*m_colors, m_seedColor, m_effectiveDark, m_schemeVariant, m_contrastLevel);
    m_lastPaletteRebuildMs = static_cast<double>(timer.nsecsElapsed()) / 1'000'000.0;
    emit lastPaletteRebuildMsChanged();
}

void Theme::updateWindowMetrics(QQuickWindow* win)
{
    if (!win) {
        return;
    }
    const double rawDpr = win->effectiveDevicePixelRatio();
    const double nextDpr = (rawDpr > 0.0) ? rawDpr : 1.0;
    if (std::abs(nextDpr - m_devicePixelRatio) > 1e-6) {
        m_devicePixelRatio = nextDpr;
        emit devicePixelRatioChanged();
        emit hairlineChanged();
        updateKeyboardMetrics();
    }
}

void Theme::updateWindowSize(QQuickWindow* win)
{
    if (!win) {
        return;
    }
    const double nextW = std::max(0.0, static_cast<double>(win->width()));
    const double nextH = std::max(0.0, static_cast<double>(win->height()));
    const double prevEffW = windowWidth();
    const double prevEffH = windowHeight();

    m_realWindowWidth = nextW;
    m_realWindowHeight = nextH;

    if (std::abs(windowWidth() - prevEffW) >= 1e-6
        || std::abs(windowHeight() - prevEffH) >= 1e-6) {
        emit windowSizeChanged();
    }
}

void Theme::ensureInputMethodConnected()
{
    if (m_inputMethodConnected || QGuiApplication::instance() == nullptr) {
        return;
    }
    QInputMethod* im = QGuiApplication::inputMethod();
    if (!im) {
        return;
    }
    m_inputMethodConnected = true;
    connect(im, &QInputMethod::visibleChanged, this, [this]() {
        updateKeyboardMetrics();
    });
    connect(im, &QInputMethod::keyboardRectangleChanged, this, [this]() {
        updateKeyboardMetrics();
    });
    updateKeyboardMetrics();
}

void Theme::updateKeyboardMetrics()
{
    if (QGuiApplication::instance() == nullptr) {
        return;
    }
    const QInputMethod* im = QGuiApplication::inputMethod();
    if (!im) {
        return;
    }
    const double dpr = (m_devicePixelRatio > 1.0) ? m_devicePixelRatio : 1.0;
    const double nextPlatform = im->isVisible()
        ? std::max(0.0, im->keyboardRectangle().height() / dpr)
        : 0.0;
    if (std::abs(nextPlatform - m_platformKeyboardHeight) < 1e-6) {
        return;
    }
    const double prevEff = keyboardHeight();
    const bool prevVis = keyboardVisible();
    m_platformKeyboardHeight = nextPlatform;
    if (std::abs(keyboardHeight() - prevEff) >= 1e-6 || keyboardVisible() != prevVis) {
        emit keyboardChanged();
    }
}

void Theme::updateWindowRhi(QQuickWindow* win)
{
    if (!win) {
        return;
    }

    bool nextHardwareRhi = m_hardwareRhiAccelerated;
    if (win->isSceneGraphInitialized()) {
        if (const QSGRendererInterface* ri = win->rendererInterface()) {
            nextHardwareRhi = QSGRendererInterface::isApiRhiBased(ri->graphicsApi());
        }
    } else {
        const QSGRendererInterface::GraphicsApi api = QQuickWindow::graphicsApi();
        if (api != QSGRendererInterface::Unknown) {
            nextHardwareRhi = QSGRendererInterface::isApiRhiBased(api);
        }
    }

    if (nextHardwareRhi != m_hardwareRhiAccelerated) {
        const bool prevEffective = rhiAccelerated();
        m_hardwareRhiAccelerated = nextHardwareRhi;
        emit hardwareRhiAcceleratedChanged();
        if (prevEffective != rhiAccelerated()) {
            emit rhiAcceleratedChanged();
        }
    }
}

void Theme::trackWindowScreen(QScreen* screen)
{
    if (m_trackedScreen == screen) {
        return;
    }
    if (m_trackedScreen) {
        disconnect(m_trackedScreen, nullptr, this, nullptr);
    }
    m_trackedScreen = screen;
    if (m_trackedScreen) {
        connect(m_trackedScreen, &QScreen::logicalDotsPerInchChanged, this, [this](qreal) {
            if (m_trackedWindow) {
                updateWindowMetrics(m_trackedWindow);
            }
        });
    }
}

void Theme::trimMemory(QObject* contextObject)
{
    QQmlEngine* eng = contextObject ? qmlEngine(contextObject) : nullptr;
    if (!eng && m_trackedWindow) {
        eng = qmlEngine(m_trackedWindow);
    }
    if (!eng) {
        eng = qmlEngine(this);
    }
    if (eng) {
        eng->collectGarbage();
        eng->trimComponentCache();
    }
    QPixmapCache::clear();
}

} // namespace aether
