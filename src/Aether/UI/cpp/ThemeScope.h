#pragma once

#include "AetherUIExport.h"
#include "ColorPalette.h"
#include "Enums.h"
#include "ThemeMetrics.h"

#include <QtCore/QObject>
#include <QtCore/QPointer>
#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>
#include <QtQuickControls2/QQuickAttachedPropertyPropagator>

namespace aether {

class AETHER_UI_EXPORT ThemeScope : public QQuickAttachedPropertyPropagator
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ThemeScope is an attached property")
    QML_ATTACHED(ThemeScope)

    Q_PROPERTY(aether::ThemeMode::Mode colorMode READ colorMode WRITE setColorMode RESET resetColorMode NOTIFY colorModeChanged FINAL)
    Q_PROPERTY(QColor accentSeed READ accentSeed WRITE setAccentSeed RESET resetAccentSeed NOTIFY accentSeedChanged FINAL)
    Q_PROPERTY(aether::Density::Level density READ density WRITE setDensity RESET resetDensity NOTIFY densityChanged FINAL)
    Q_PROPERTY(double contrastLevel READ contrastLevel WRITE setContrastLevel RESET resetContrastLevel NOTIFY contrastLevelChanged FINAL)
    Q_PROPERTY(bool effectiveDark READ effectiveDark NOTIFY effectiveDarkChanged FINAL)
    Q_PROPERTY(aether::ColorPalette* colors READ colors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(aether::ThemeMetrics* metrics READ metrics NOTIFY metricsChanged FINAL)

public:
    explicit ThemeScope(QObject* parent = nullptr);
    ~ThemeScope() override = default;

    static ThemeScope* qmlAttachedProperties(QObject* object);

    ThemeMode::Mode colorMode() const;
    void setColorMode(ThemeMode::Mode mode);
    void resetColorMode();

    QColor accentSeed() const;
    void setAccentSeed(const QColor& seed);
    void resetAccentSeed();

    Density::Level density() const;
    void setDensity(Density::Level level);
    void resetDensity();

    double contrastLevel() const;
    void setContrastLevel(double level);
    void resetContrastLevel();

    bool effectiveDark() const;
    ColorPalette* colors() const;
    ThemeMetrics* metrics() const;

    Q_INVOKABLE void syncFrom(QObject* source);

Q_SIGNALS:
    void colorModeChanged();
    void accentSeedChanged();
    void densityChanged();
    void contrastLevelChanged();
    void effectiveDarkChanged();
    void colorsChanged();
    void metricsChanged();

protected:
    void attachedParentChange(QQuickAttachedPropertyPropagator* newParent,
                              QQuickAttachedPropertyPropagator* oldParent) override;

private:
    struct EffectiveSnapshot
    {
        ThemeMode::Mode colorMode = ThemeMode::Dark;
        bool effectiveDark = true;
        QColor accentSeed;
        Density::Level density = Density::Standard;
        double contrastLevel = 0.0;
        ColorPalette* colors = nullptr;
        ThemeMetrics* metrics = nullptr;
    };

    ThemeScope* parentScope() const noexcept;
    bool hasOwnColorOverride() const noexcept;
    EffectiveSnapshot captureEffective() const;
    void syncOwnedObjects();
    void refreshSubtree();

    bool m_initializing = true;
    bool m_hasColorMode = false;
    bool m_hasAccentSeed = false;
    bool m_hasDensity = false;
    bool m_hasContrastLevel = false;

    ThemeMode::Mode m_colorMode = ThemeMode::Dark;
    QColor m_accentSeed;
    Density::Level m_density = Density::Standard;
    double m_contrastLevel = 0.0;

    QPointer<ColorPalette> m_ownedColors;
    QPointer<ThemeMetrics> m_ownedMetrics;
    EffectiveSnapshot m_lastEmitted;
};

using ThemeScopeAttached = ThemeScope;

} // namespace aether
