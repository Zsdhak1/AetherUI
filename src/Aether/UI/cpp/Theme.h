#pragma once

#include "AetherUIExport.h"
#include "ColorPalette.h"
#include "Enums.h"
#include "FontRegistry.h"
#include "LayoutMetrics.h"
#include "ThemeMetrics.h"

#include <QtCore/QObject>
#include <QtCore/QPointer>
#include <QtCore/QString>
#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>
#include <QtQuick/QQuickWindow>

class QEvent;
class QJSEngine;
class QQmlEngine;
class QScreen;

namespace aether {

class AETHER_UI_EXPORT Theme : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(aether::ThemeMode::Mode colorMode READ colorMode WRITE setColorMode NOTIFY colorModeChanged FINAL)
    Q_PROPERTY(bool effectiveDark READ effectiveDark NOTIFY effectiveDarkChanged FINAL)
    Q_PROPERTY(QColor seedColor READ seedColor WRITE setSeedColor NOTIFY seedColorChanged FINAL)
    Q_PROPERTY(aether::SchemeVariant::Variant schemeVariant READ schemeVariant WRITE setSchemeVariant NOTIFY schemeVariantChanged FINAL)
    Q_PROPERTY(double contrastLevel READ contrastLevel WRITE setContrastLevel NOTIFY contrastLevelChanged FINAL)
    Q_PROPERTY(aether::Density::Level density READ density WRITE setDensity NOTIFY densityChanged FINAL)
    Q_PROPERTY(bool reduceMotion READ reduceMotion WRITE setReduceMotion NOTIFY reduceMotionChanged FINAL)
    Q_PROPERTY(bool reduceTransparency READ reduceTransparency WRITE setReduceTransparency NOTIFY reduceTransparencyChanged FINAL)
    Q_PROPERTY(bool pauseAnimationsWhenHidden READ pauseAnimationsWhenHidden WRITE setPauseAnimationsWhenHidden NOTIFY pauseAnimationsWhenHiddenChanged FINAL)
    Q_PROPERTY(bool hardwareRhiAccelerated READ hardwareRhiAccelerated NOTIFY hardwareRhiAcceleratedChanged FINAL)
    Q_PROPERTY(bool simulateSoftwareFallback READ simulateSoftwareFallback WRITE setSimulateSoftwareFallback NOTIFY simulateSoftwareFallbackChanged FINAL)
    Q_PROPERTY(bool rhiAccelerated READ rhiAccelerated NOTIFY rhiAcceleratedChanged FINAL)
    Q_PROPERTY(double devicePixelRatio READ devicePixelRatio NOTIFY devicePixelRatioChanged FINAL)
    Q_PROPERTY(double hairline READ hairline NOTIFY hairlineChanged FINAL)
    Q_PROPERTY(double lastPaletteRebuildMs READ lastPaletteRebuildMs NOTIFY lastPaletteRebuildMsChanged FINAL)

    Q_PROPERTY(aether::ColorPalette* colors READ colors CONSTANT FINAL)
    Q_PROPERTY(aether::ThemeMetrics* metrics READ metrics CONSTANT FINAL)

    Q_PROPERTY(QString uiFontFamily READ uiFontFamily NOTIFY fontsChanged FINAL)
    Q_PROPERTY(QString monoFontFamily READ monoFontFamily NOTIFY fontsChanged FINAL)
    Q_PROPERTY(QString iconOutlineFamily READ iconOutlineFamily NOTIFY fontsChanged FINAL)
    Q_PROPERTY(QString iconFilledFamily READ iconFilledFamily NOTIFY fontsChanged FINAL)

    Q_PROPERTY(aether::InputModality::Modality inputModality READ inputModality WRITE setInputModality NOTIFY inputModalityChanged FINAL)
    Q_PROPERTY(bool touchActive READ touchActive NOTIFY inputModalityChanged FINAL)
    Q_PROPERTY(bool hoverSuppressed READ hoverSuppressed NOTIFY inputModalityChanged FINAL)
    Q_PROPERTY(int dragThreshold READ dragThreshold NOTIFY inputModalityChanged FINAL)
    Q_PROPERTY(bool autoDensityOnTouch READ autoDensityOnTouch WRITE setAutoDensityOnTouch NOTIFY autoDensityOnTouchChanged FINAL)

    Q_PROPERTY(double windowWidth READ windowWidth NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(double windowHeight READ windowHeight NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(aether::WindowSizeClass::SizeClass windowSizeClass READ windowSizeClass NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(bool isCompact READ isCompact NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(bool isMedium READ isMedium NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(bool isExpanded READ isExpanded NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(bool isLarge READ isLarge NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(bool isExtraLarge READ isExtraLarge NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(int maxContentWidth READ maxContentWidth NOTIFY windowSizeChanged FINAL)
    Q_PROPERTY(bool isPortrait READ isPortrait NOTIFY windowSizeChanged FINAL)

    Q_PROPERTY(double simulatedViewportWidth READ simulatedViewportWidth WRITE setSimulatedViewportWidth NOTIFY simulatedViewportChanged FINAL)
    Q_PROPERTY(double simulatedViewportHeight READ simulatedViewportHeight WRITE setSimulatedViewportHeight NOTIFY simulatedViewportChanged FINAL)

    Q_PROPERTY(double safeAreaTop READ safeAreaTop WRITE setSafeAreaTop NOTIFY safeAreaChanged FINAL)
    Q_PROPERTY(double safeAreaBottom READ safeAreaBottom WRITE setSafeAreaBottom NOTIFY safeAreaChanged FINAL)
    Q_PROPERTY(double safeAreaLeft READ safeAreaLeft WRITE setSafeAreaLeft NOTIFY safeAreaChanged FINAL)
    Q_PROPERTY(double safeAreaRight READ safeAreaRight WRITE setSafeAreaRight NOTIFY safeAreaChanged FINAL)

    Q_PROPERTY(double keyboardHeight READ keyboardHeight NOTIFY keyboardChanged FINAL)
    Q_PROPERTY(bool keyboardVisible READ keyboardVisible NOTIFY keyboardChanged FINAL)
    Q_PROPERTY(double simulatedKeyboardHeight READ simulatedKeyboardHeight WRITE setSimulatedKeyboardHeight NOTIFY keyboardChanged FINAL)

public:
    static Theme* instance();
    static Theme* create(QQmlEngine* qmlEngine, QJSEngine* jsEngine);

    ThemeMode::Mode colorMode() const noexcept { return m_colorMode; }
    void setColorMode(ThemeMode::Mode mode);

    bool effectiveDark() const noexcept { return m_effectiveDark; }
    bool systemIsDark() const;

    QColor seedColor() const noexcept { return m_seedColor; }
    void setSeedColor(const QColor& color);

    SchemeVariant::Variant schemeVariant() const noexcept { return m_schemeVariant; }
    void setSchemeVariant(SchemeVariant::Variant variant);

    double contrastLevel() const noexcept { return m_contrastLevel; }
    void setContrastLevel(double level);

    Density::Level density() const noexcept { return m_density; }
    void setDensity(Density::Level level);

    bool reduceMotion() const noexcept { return m_reduceMotion; }
    void setReduceMotion(bool reduce);

    bool reduceTransparency() const noexcept { return m_reduceTransparency; }
    void setReduceTransparency(bool reduce);

    bool pauseAnimationsWhenHidden() const noexcept { return m_pauseAnimationsWhenHidden; }
    void setPauseAnimationsWhenHidden(bool pause);

    bool hardwareRhiAccelerated() const noexcept { return m_hardwareRhiAccelerated; }

    bool simulateSoftwareFallback() const noexcept { return m_simulateSoftwareFallback; }
    void setSimulateSoftwareFallback(bool simulate);

    bool rhiAccelerated() const noexcept { return m_hardwareRhiAccelerated && !m_simulateSoftwareFallback; }

    double devicePixelRatio() const noexcept { return m_devicePixelRatio; }
    double hairline() const noexcept;

    double lastPaletteRebuildMs() const noexcept { return m_lastPaletteRebuildMs; }

    ColorPalette* colors() const noexcept { return m_colors; }
    ThemeMetrics* metrics() const noexcept { return m_metrics; }

    QString uiFontFamily() const;
    QString monoFontFamily() const;
    QString iconOutlineFamily() const;
    QString iconFilledFamily() const;

    Q_INVOKABLE QString iconGlyph(int iconName) const;
    Q_INVOKABLE QString iconGlyphByName(const QString& name) const;
    Q_INVOKABLE double contrastRatio(const QColor& fg, const QColor& bg) const;
    Q_INVOKABLE QColor withAlpha(const QColor& color, double alpha) const;
    Q_INVOKABLE QColor fromRgba(double r, double g, double b, double a = 1.0) const;
    Q_INVOKABLE void syncWithWindow(QQuickWindow* win);
    Q_INVOKABLE void resetResponsiveSimulation();
    Q_INVOKABLE void trimMemory(QObject* contextObject = nullptr);

    InputModality::Modality inputModality() const noexcept { return m_inputModality; }
    void setInputModality(InputModality::Modality mode);

    bool touchActive() const noexcept { return m_inputModality == InputModality::Touch; }
    bool hoverSuppressed() const noexcept { return touchActive(); }
    int dragThreshold() const noexcept { return touchActive() ? 12 : 6; }

    bool autoDensityOnTouch() const noexcept { return m_autoDensityOnTouch; }
    void setAutoDensityOnTouch(bool enabled);

    double windowWidth() const noexcept;
    double windowHeight() const noexcept;
    WindowSizeClass::SizeClass windowSizeClass() const noexcept;
    bool isCompact() const noexcept { return windowSizeClass() == WindowSizeClass::Compact; }
    bool isMedium() const noexcept { return windowSizeClass() == WindowSizeClass::Medium; }
    bool isExpanded() const noexcept { return windowSizeClass() == WindowSizeClass::Expanded; }
    bool isLarge() const noexcept { return windowSizeClass() == WindowSizeClass::Large; }
    bool isExtraLarge() const noexcept { return windowSizeClass() == WindowSizeClass::ExtraLarge; }
    int maxContentWidth() const noexcept { return LayoutMetrics::recommendedMaxContentWidth(windowSizeClass()); }
    bool isPortrait() const noexcept { return windowHeight() > windowWidth(); }

    double simulatedViewportWidth() const noexcept { return m_simulatedViewportWidth; }
    void setSimulatedViewportWidth(double width);

    double simulatedViewportHeight() const noexcept { return m_simulatedViewportHeight; }
    void setSimulatedViewportHeight(double height);

    double safeAreaTop() const noexcept { return m_safeAreaTop; }
    void setSafeAreaTop(double top);

    double safeAreaBottom() const noexcept { return m_safeAreaBottom; }
    void setSafeAreaBottom(double bottom);

    double safeAreaLeft() const noexcept { return m_safeAreaLeft; }
    void setSafeAreaLeft(double left);

    double safeAreaRight() const noexcept { return m_safeAreaRight; }
    void setSafeAreaRight(double right);

    double keyboardHeight() const noexcept;
    bool keyboardVisible() const noexcept { return keyboardHeight() > 0.5; }

    double simulatedKeyboardHeight() const noexcept { return m_simulatedKeyboardHeight; }
    void setSimulatedKeyboardHeight(double height);

    bool eventFilter(QObject* watched, QEvent* event) override;

Q_SIGNALS:
    void colorModeChanged();
    void effectiveDarkChanged();
    void seedColorChanged();
    void schemeVariantChanged();
    void contrastLevelChanged();
    void densityChanged();
    void reduceMotionChanged();
    void reduceTransparencyChanged();
    void pauseAnimationsWhenHiddenChanged();
    void hardwareRhiAcceleratedChanged();
    void simulateSoftwareFallbackChanged();
    void rhiAcceleratedChanged();
    void devicePixelRatioChanged();
    void hairlineChanged();
    void lastPaletteRebuildMsChanged();
    void fontsChanged();
    void inputModalityChanged();
    void autoDensityOnTouchChanged();
    void windowSizeChanged();
    void simulatedViewportChanged();
    void safeAreaChanged();
    void keyboardChanged();

private:
    explicit Theme(QObject* parent = nullptr);
    ~Theme() override = default;

    void ensureFontsInitialized();
    void ensureStyleHintsConnected();
    void ensureInputMethodConnected();
    void syncStyleHints();
    void updateEffectiveDarkFromMode();
    void rebuildPalette();
    void updateWindowMetrics(QQuickWindow* win);
    void updateWindowSize(QQuickWindow* win);
    void updateKeyboardMetrics();
    void updateWindowRhi(QQuickWindow* win);
    void trackWindowScreen(QScreen* screen);

    ThemeMode::Mode m_colorMode = ThemeMode::Dark;
    bool m_effectiveDark = true;
    bool m_lastKnownSystemDark = true;
    QColor m_seedColor = QColor(0x25, 0x63, 0xEB);
    SchemeVariant::Variant m_schemeVariant = SchemeVariant::TonalSpot;
    double m_contrastLevel = 0.0;
    Density::Level m_density = Density::Standard;
    bool m_reduceMotion = false;
    bool m_reduceTransparency = false;
    bool m_pauseAnimationsWhenHidden = true;
    bool m_hardwareRhiAccelerated = true;
    bool m_simulateSoftwareFallback = false;
    double m_devicePixelRatio = 1.0;
    double m_lastPaletteRebuildMs = 0.0;

    bool m_styleHintsConnected = false;
    bool m_syncingStyleHints = false;

    ColorPalette* m_colors = nullptr;
    ThemeMetrics* m_metrics = nullptr;
    mutable FontRegistry m_fontRegistry;

    QPointer<QQuickWindow> m_trackedWindow;
    QPointer<QScreen> m_trackedScreen;

    bool m_inputMethodConnected = false;
    InputModality::Modality m_inputModality = InputModality::Mouse;
    bool m_autoDensityOnTouch = false;
    Density::Level m_preTouchDensity = Density::Standard;
    bool m_densityAutoSwitched = false;
    bool m_inAutoDensitySwitch = false;

    double m_realWindowWidth = 1280.0;
    double m_realWindowHeight = 800.0;
    double m_simulatedViewportWidth = 0.0;
    double m_simulatedViewportHeight = 0.0;

    double m_safeAreaTop = 0.0;
    double m_safeAreaBottom = 0.0;
    double m_safeAreaLeft = 0.0;
    double m_safeAreaRight = 0.0;

    double m_platformKeyboardHeight = 0.0;
    double m_simulatedKeyboardHeight = 0.0;
};

} // namespace aether
