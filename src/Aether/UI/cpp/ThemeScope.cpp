#include "ThemeScope.h"

#include "PaletteEngine.h"
#include "Theme.h"

#include <QtQml/qqml.h>
#include <QtQuick/QQuickItem>
#include <QtQuick/QQuickWindow>

#include <algorithm>
#include <cmath>

namespace aether {

ThemeScope::ThemeScope(QObject* parent)
    : QQuickAttachedPropertyPropagator(parent)
{
    initialize();
    syncOwnedObjects();
    m_lastEmitted = captureEffective();
    m_initializing = false;

    Theme* globalTheme = Theme::instance();
    auto refreshIfRoot = [this]() {
        if (attachedParent() == nullptr) {
            refreshSubtree();
        }
    };

    connect(globalTheme, &Theme::colorModeChanged, this, refreshIfRoot);
    connect(globalTheme, &Theme::effectiveDarkChanged, this, refreshIfRoot);
    connect(globalTheme, &Theme::seedColorChanged, this, refreshIfRoot);
    connect(globalTheme, &Theme::schemeVariantChanged, this, refreshIfRoot);
    connect(globalTheme, &Theme::contrastLevelChanged, this, refreshIfRoot);
    connect(globalTheme, &Theme::densityChanged, this, refreshIfRoot);
}

ThemeScope* ThemeScope::qmlAttachedProperties(QObject* object)
{
    return new ThemeScope(object);
}

ThemeMode::Mode ThemeScope::colorMode() const
{
    if (m_hasColorMode) {
        return m_colorMode;
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->colorMode();
    }
    return Theme::instance()->colorMode();
}

void ThemeScope::setColorMode(ThemeMode::Mode mode)
{
    if (m_hasColorMode && m_colorMode == mode) {
        return;
    }
    m_hasColorMode = true;
    m_colorMode = mode;
    refreshSubtree();
}

void ThemeScope::resetColorMode()
{
    if (!m_hasColorMode) {
        return;
    }
    m_hasColorMode = false;
    refreshSubtree();
}

QColor ThemeScope::accentSeed() const
{
    if (m_hasAccentSeed) {
        return m_accentSeed;
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->accentSeed();
    }
    return Theme::instance()->seedColor();
}

void ThemeScope::setAccentSeed(const QColor& seed)
{
    if (!seed.isValid()) {
        return;
    }
    if (m_hasAccentSeed && m_accentSeed == seed) {
        return;
    }
    m_hasAccentSeed = true;
    m_accentSeed = seed;
    refreshSubtree();
}

void ThemeScope::resetAccentSeed()
{
    if (!m_hasAccentSeed) {
        return;
    }
    m_hasAccentSeed = false;
    refreshSubtree();
}

Density::Level ThemeScope::density() const
{
    if (m_hasDensity) {
        return m_density;
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->density();
    }
    return Theme::instance()->density();
}

void ThemeScope::setDensity(Density::Level level)
{
    if (m_hasDensity && m_density == level) {
        return;
    }
    m_hasDensity = true;
    m_density = level;
    refreshSubtree();
}

void ThemeScope::resetDensity()
{
    if (!m_hasDensity) {
        return;
    }
    m_hasDensity = false;
    refreshSubtree();
}

double ThemeScope::contrastLevel() const
{
    if (m_hasContrastLevel) {
        return m_contrastLevel;
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->contrastLevel();
    }
    return Theme::instance()->contrastLevel();
}

void ThemeScope::setContrastLevel(double level)
{
    const double clamped = std::clamp(level, 0.0, 1.0);
    if (m_hasContrastLevel && std::abs(m_contrastLevel - clamped) < 1e-9) {
        return;
    }
    m_hasContrastLevel = true;
    m_contrastLevel = clamped;
    refreshSubtree();
}

void ThemeScope::resetContrastLevel()
{
    if (!m_hasContrastLevel) {
        return;
    }
    m_hasContrastLevel = false;
    refreshSubtree();
}

bool ThemeScope::effectiveDark() const
{
    if (m_hasColorMode) {
        switch (m_colorMode) {
        case ThemeMode::System:
            return Theme::instance()->systemIsDark();
        case ThemeMode::Light:
            return false;
        case ThemeMode::Dark:
            return true;
        }
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->effectiveDark();
    }
    return Theme::instance()->effectiveDark();
}

ColorPalette* ThemeScope::colors() const
{
    if (m_ownedColors) {
        return m_ownedColors.data();
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->colors();
    }
    return Theme::instance()->colors();
}

ThemeMetrics* ThemeScope::metrics() const
{
    if (m_ownedMetrics) {
        return m_ownedMetrics.data();
    }
    if (const ThemeScope* parent = parentScope()) {
        return parent->metrics();
    }
    return Theme::instance()->metrics();
}

void ThemeScope::syncFrom(QObject* source)
{
    if (!source) {
        return;
    }

    ThemeScope* resolved = qobject_cast<ThemeScope*>(source);
    if (!resolved) {
        QObject* cursor = source;
        while (cursor) {
            if (auto* attached = qobject_cast<ThemeScope*>(
                    qmlAttachedPropertiesObject<ThemeScope>(cursor, false))) {
                resolved = attached;
                break;
            }
            if (auto* item = qobject_cast<QQuickItem*>(cursor)) {
                if (QQuickItem* parentItem = item->parentItem()) {
                    cursor = parentItem;
                    continue;
                }
                if (QObject* parentObj = cursor->parent()) {
                    cursor = parentObj;
                    continue;
                }
                if (QQuickWindow* win = item->window()) {
                    cursor = win;
                    continue;
                }
                break;
            }
            cursor = cursor->parent();
        }
    }

    if (resolved == this) {
        return;
    }

    const ThemeMode::Mode targetColorMode =
        resolved ? resolved->colorMode() : Theme::instance()->colorMode();
    const QColor targetAccentSeed =
        resolved ? resolved->accentSeed() : Theme::instance()->seedColor();
    const Density::Level targetDensity =
        resolved ? resolved->density() : Theme::instance()->density();
    const double targetContrastLevel =
        resolved ? resolved->contrastLevel() : Theme::instance()->contrastLevel();

    m_hasColorMode = true;
    m_colorMode = targetColorMode;
    if (targetAccentSeed.isValid()) {
        m_hasAccentSeed = true;
        m_accentSeed = targetAccentSeed;
    }
    m_hasDensity = true;
    m_density = targetDensity;
    m_hasContrastLevel = true;
    m_contrastLevel = std::clamp(targetContrastLevel, 0.0, 1.0);

    refreshSubtree();
}

void ThemeScope::attachedParentChange(QQuickAttachedPropertyPropagator* newParent,
                                      QQuickAttachedPropertyPropagator* oldParent)
{
    Q_UNUSED(newParent);
    Q_UNUSED(oldParent);
    if (m_initializing) {
        return;
    }
    refreshSubtree();
}

ThemeScope* ThemeScope::parentScope() const noexcept
{
    return qobject_cast<ThemeScope*>(attachedParent());
}

bool ThemeScope::hasOwnColorOverride() const noexcept
{
    return m_hasColorMode || m_hasAccentSeed || m_hasContrastLevel;
}

ThemeScope::EffectiveSnapshot ThemeScope::captureEffective() const
{
    EffectiveSnapshot snap;
    snap.colorMode = colorMode();
    snap.effectiveDark = effectiveDark();
    snap.accentSeed = accentSeed();
    snap.density = density();
    snap.contrastLevel = contrastLevel();
    snap.colors = colors();
    snap.metrics = metrics();
    return snap;
}

void ThemeScope::syncOwnedObjects()
{
    if (hasOwnColorOverride()) {
        if (!m_ownedColors) {
            m_ownedColors = new ColorPalette(this);
        }
        PaletteEngine::populate(
            *m_ownedColors,
            accentSeed(),
            effectiveDark(),
            Theme::instance()->schemeVariant(),
            contrastLevel());
    } else if (m_ownedColors) {
        ColorPalette* oldPalette = m_ownedColors.data();
        m_ownedColors.clear();
        oldPalette->deleteLater();
    }

    if (m_hasDensity) {
        if (!m_ownedMetrics) {
            m_ownedMetrics = new ThemeMetrics(this);
        }
        m_ownedMetrics->applyDensity(m_density);
    } else if (m_ownedMetrics) {
        ThemeMetrics* oldMetrics = m_ownedMetrics.data();
        m_ownedMetrics.clear();
        oldMetrics->deleteLater();
    }
}

void ThemeScope::refreshSubtree()
{
    syncOwnedObjects();

    const EffectiveSnapshot prev = m_lastEmitted;
    const EffectiveSnapshot next = captureEffective();
    m_lastEmitted = next;

    if (next.colorMode != prev.colorMode) {
        emit colorModeChanged();
    }
    if (next.effectiveDark != prev.effectiveDark) {
        emit effectiveDarkChanged();
    }
    if (next.accentSeed != prev.accentSeed) {
        emit accentSeedChanged();
    }
    if (next.density != prev.density) {
        emit densityChanged();
    }
    if (std::abs(next.contrastLevel - prev.contrastLevel) >= 1e-9) {
        emit contrastLevelChanged();
    }
    if (next.colors != prev.colors) {
        emit colorsChanged();
    }
    if (next.metrics != prev.metrics) {
        emit metricsChanged();
    }

    const QList<QQuickAttachedPropertyPropagator*> children = attachedChildren();
    for (QQuickAttachedPropertyPropagator* child : children) {
        if (auto* childScope = qobject_cast<ThemeScope*>(child)) {
            childScope->refreshSubtree();
        }
    }
}

} // namespace aether
