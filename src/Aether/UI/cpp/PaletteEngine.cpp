#include "PaletteEngine.h"

#include "ColorPalette.h"

#include "cpp/blend/blend.h"
#include "cpp/cam/hct.h"
#include "cpp/dynamiccolor/dynamic_scheme.h"
#include "cpp/palettes/tones.h"
#include "cpp/scheme/scheme_content.h"
#include "cpp/scheme/scheme_expressive.h"
#include "cpp/scheme/scheme_fidelity.h"
#include "cpp/scheme/scheme_fruit_salad.h"
#include "cpp/scheme/scheme_monochrome.h"
#include "cpp/scheme/scheme_neutral.h"
#include "cpp/scheme/scheme_rainbow.h"
#include "cpp/scheme/scheme_tonal_spot.h"
#include "cpp/scheme/scheme_vibrant.h"
#include "cpp/utils/utils.h"

#include <algorithm>
#include <cmath>
#include <memory>

namespace aether {

namespace {

namespace mcu = ::material_color_utilities;

double linearizeChannel(double c) noexcept
{
    return (c <= 0.04045) ? (c / 12.92) : std::pow((c + 0.055) / 1.055, 2.4);
}

double relativeLuminance(double r, double g, double b) noexcept
{
    return 0.2126 * linearizeChannel(r)
         + 0.7152 * linearizeChannel(g)
         + 0.0722 * linearizeChannel(b);
}

mcu::Argb qColorToArgb(const QColor& c) noexcept
{
    const QColor rgb = c.toRgb();
    return (static_cast<mcu::Argb>(rgb.alpha()) << 24)
         | (static_cast<mcu::Argb>(rgb.red()) << 16)
         | (static_cast<mcu::Argb>(rgb.green()) << 8)
         | static_cast<mcu::Argb>(rgb.blue());
}

QColor argbToQColor(mcu::Argb argb) noexcept
{
    return QColor::fromRgba(static_cast<QRgb>(argb));
}

std::unique_ptr<mcu::DynamicScheme> makeScheme(const mcu::Hct& sourceHct,
                                               bool isDark,
                                               SchemeVariant::Variant variant,
                                               double contrastLevel)
{
    switch (variant) {
    case SchemeVariant::TonalSpot:
        return std::make_unique<mcu::SchemeTonalSpot>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Neutral:
        return std::make_unique<mcu::SchemeNeutral>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Content:
        return std::make_unique<mcu::SchemeContent>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Expressive:
        return std::make_unique<mcu::SchemeExpressive>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Fidelity:
        return std::make_unique<mcu::SchemeFidelity>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Vibrant:
        return std::make_unique<mcu::SchemeVibrant>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Monochrome:
        return std::make_unique<mcu::SchemeMonochrome>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::Rainbow:
        return std::make_unique<mcu::SchemeRainbow>(sourceHct, isDark, contrastLevel);
    case SchemeVariant::FruitSalad:
        return std::make_unique<mcu::SchemeFruitSalad>(sourceHct, isDark, contrastLevel);
    }
    return std::make_unique<mcu::SchemeTonalSpot>(sourceHct, isDark, contrastLevel);
}

QColor nudgeToMinContrast(const QColor& fg, const QColor& bg, double minRatio)
{
    if (PaletteEngine::contrastRatio(fg, bg) >= minRatio) {
        return fg;
    }

    const mcu::Hct origHct(qColorToArgb(fg));
    const double hue = origHct.get_hue();
    const double chroma = origHct.get_chroma();
    const double startTone = origHct.get_tone();

    const double whiteContrast = PaletteEngine::contrastRatio(QColor(Qt::white), bg);
    const double blackContrast = PaletteEngine::contrastRatio(QColor(Qt::black), bg);
    const bool goLighter = (whiteContrast >= blackContrast);

    const double targetRatio = minRatio + 0.02;
    QColor best = goLighter ? QColor(Qt::white) : QColor(Qt::black);

    double lo = goLighter ? startTone : 0.0;
    double hi = goLighter ? 100.0 : startTone;

    for (int i = 0; i < 14; ++i) {
        const double mid = 0.5 * (lo + hi);
        const mcu::Hct candidateHct(hue, chroma, mid);
        const QColor candidate = argbToQColor(candidateHct.ToInt());
        if (PaletteEngine::contrastRatio(candidate, bg) >= targetRatio) {
            best = candidate;
            if (goLighter) {
                hi = mid;
            } else {
                lo = mid;
            }
        } else {
            if (goLighter) {
                lo = mid;
            } else {
                hi = mid;
            }
        }
    }

    return best;
}

struct SemanticGroup
{
    QColor base;
    QColor onBase;
    QColor container;
    QColor onContainer;
};

SemanticGroup buildSemanticGroup(mcu::Argb semanticBaseArgb,
                                 mcu::Argb seedArgb,
                                 const QColor& surface,
                                 bool isDark,
                                 SchemeVariant::Variant variant,
                                 double clampedContrast,
                                 double minContrast)
{
    mcu::Argb sourceArgb = semanticBaseArgb;
    if (variant == SchemeVariant::Monochrome) {
        mcu::Hct monoHct(semanticBaseArgb);
        monoHct.set_chroma(monoHct.get_chroma() * 0.6);
        sourceArgb = monoHct.ToInt();
    } else {
        sourceArgb = mcu::BlendHarmonize(semanticBaseArgb, seedArgb);
    }

    const mcu::TonalPalette palette(sourceArgb);

    const double baseTone = isDark ? 80.0 : 40.0;
    const double onBaseTone = isDark ? 20.0 : 100.0;
    const double containerTone = isDark
        ? std::max(18.0, 30.0 - 8.0 * clampedContrast)
        : std::min(95.0, 90.0 + 4.0 * clampedContrast);
    const double onContainerTone = isDark
        ? std::min(98.0, 90.0 + 6.0 * clampedContrast)
        : std::max(4.0, 10.0 - 6.0 * clampedContrast);

    SemanticGroup group;
    group.base = argbToQColor(palette.get(baseTone));
    group.onBase = argbToQColor(palette.get(onBaseTone));
    group.container = argbToQColor(palette.get(containerTone));
    group.onContainer = argbToQColor(palette.get(onContainerTone));

    group.base = nudgeToMinContrast(group.base, surface, minContrast);
    group.onBase = nudgeToMinContrast(group.onBase, group.base, minContrast);
    group.onContainer = nudgeToMinContrast(group.onContainer, group.container, minContrast);

    return group;
}

} // namespace

double PaletteEngine::contrastRatio(const QColor& fg, const QColor& bg)
{
    const QColor fgRgb = fg.toRgb();
    const QColor bgRgb = bg.toRgb();

    const double bgR = bgRgb.redF();
    const double bgG = bgRgb.greenF();
    const double bgB = bgRgb.blueF();

    const double alpha = fgRgb.alphaF();
    const double fgR = fgRgb.redF() * alpha + bgR * (1.0 - alpha);
    const double fgG = fgRgb.greenF() * alpha + bgG * (1.0 - alpha);
    const double fgB = fgRgb.blueF() * alpha + bgB * (1.0 - alpha);

    const double l1 = relativeLuminance(fgR, fgG, fgB);
    const double l2 = relativeLuminance(bgR, bgG, bgB);
    const double lighter = std::max(l1, l2);
    const double darker = std::min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
}

void PaletteEngine::populate(ColorPalette& out,
                             const QColor& seedColor,
                             bool isDark,
                             SchemeVariant::Variant variant,
                             double contrastLevel)
{
    const QColor effectiveSeed = seedColor.isValid() ? seedColor : QColor(0x25, 0x63, 0xEB);
    const double clampedContrast = std::clamp(contrastLevel, 0.0, 1.0);
    const mcu::Argb seedArgb = qColorToArgb(effectiveSeed);
    const mcu::Hct sourceHct(seedArgb);

    const std::unique_ptr<mcu::DynamicScheme> scheme =
        makeScheme(sourceHct, isDark, variant, clampedContrast);

    ColorRoles roles;
    roles.surface = argbToQColor(scheme->GetSurface());
    roles.surfaceDim = argbToQColor(scheme->GetSurfaceDim());
    roles.surfaceBright = argbToQColor(scheme->GetSurfaceBright());

    // Widen MD3 surface container tonal steps for borderless desktop/mobile clarity
    // while keeping surface (Dark T6 / Light T98) and all WCAG text bounds untouched.
    const mcu::TonalPalette& neutral = scheme->neutral_palette;
    if (isDark) {
        roles.surfaceContainerLowest  = argbToQColor(neutral.get(4.0));
        roles.surfaceContainerLow     = argbToQColor(neutral.get(11.0));
        roles.surfaceContainer        = argbToQColor(neutral.get(15.0));
        roles.surfaceContainerHigh    = argbToQColor(neutral.get(20.0));
        roles.surfaceContainerHighest = argbToQColor(neutral.get(26.0));
    } else {
        roles.surfaceContainerLowest  = argbToQColor(neutral.get(100.0));
        roles.surfaceContainerLow     = argbToQColor(neutral.get(96.0));
        roles.surfaceContainer        = argbToQColor(neutral.get(94.0));
        roles.surfaceContainerHigh    = argbToQColor(neutral.get(92.0));
        roles.surfaceContainerHighest = argbToQColor(neutral.get(90.0));
    }

    roles.onSurface = argbToQColor(scheme->GetOnSurface());
    roles.onSurfaceVariant = argbToQColor(scheme->GetOnSurfaceVariant());
    roles.outline = argbToQColor(scheme->GetOutline());
    roles.outlineVariant = argbToQColor(scheme->GetOutlineVariant());
    roles.scrim = argbToQColor(scheme->GetScrim());
    roles.shadow = argbToQColor(scheme->GetShadow());
    roles.inverseSurface = argbToQColor(scheme->GetInverseSurface());
    roles.inverseOnSurface = argbToQColor(scheme->GetInverseOnSurface());
    roles.inversePrimary = argbToQColor(scheme->GetInversePrimary());

    roles.primary = argbToQColor(scheme->GetPrimary());
    roles.onPrimary = argbToQColor(scheme->GetOnPrimary());
    roles.primaryContainer = argbToQColor(scheme->GetPrimaryContainer());
    roles.onPrimaryContainer = argbToQColor(scheme->GetOnPrimaryContainer());

    roles.secondary = argbToQColor(scheme->GetSecondary());
    roles.onSecondary = argbToQColor(scheme->GetOnSecondary());
    roles.secondaryContainer = argbToQColor(scheme->GetSecondaryContainer());
    roles.onSecondaryContainer = argbToQColor(scheme->GetOnSecondaryContainer());

    roles.tertiary = argbToQColor(scheme->GetTertiary());
    roles.onTertiary = argbToQColor(scheme->GetOnTertiary());
    roles.tertiaryContainer = argbToQColor(scheme->GetTertiaryContainer());
    roles.onTertiaryContainer = argbToQColor(scheme->GetOnTertiaryContainer());

    // Enforce strict WCAG bounds across all seeds and contrast levels:
    // onSurface vs surface: >= 7.0 (normal) .. >= 10.0 (high contrast)
    // onSurfaceVariant vs surface, primary vs surface, onPrimary vs primary,
    // and semantic pairs: >= 4.5 (normal) .. >= 7.0 (high contrast)
    const double minOnSurfaceRatio = 7.0 + 3.0 * clampedContrast;
    const double minInteractiveRatio = 4.5 + 2.5 * clampedContrast;

    roles.onSurface = nudgeToMinContrast(roles.onSurface, roles.surface, minOnSurfaceRatio);
    roles.onSurfaceVariant = nudgeToMinContrast(roles.onSurfaceVariant, roles.surface, minInteractiveRatio);

    roles.primary = nudgeToMinContrast(roles.primary, roles.surface, minInteractiveRatio);
    roles.onPrimary = nudgeToMinContrast(roles.onPrimary, roles.primary, minInteractiveRatio);
    roles.onPrimaryContainer = nudgeToMinContrast(roles.onPrimaryContainer, roles.primaryContainer, minInteractiveRatio);

    roles.onSecondary = nudgeToMinContrast(roles.onSecondary, roles.secondary, minInteractiveRatio);
    roles.onSecondaryContainer = nudgeToMinContrast(roles.onSecondaryContainer, roles.secondaryContainer, minInteractiveRatio);

    roles.onTertiary = nudgeToMinContrast(roles.onTertiary, roles.tertiary, minInteractiveRatio);
    roles.onTertiaryContainer = nudgeToMinContrast(roles.onTertiaryContainer, roles.tertiaryContainer, minInteractiveRatio);

    roles.inverseOnSurface = nudgeToMinContrast(roles.inverseOnSurface, roles.inverseSurface, minInteractiveRatio);

    // Semantic groups: info (#0284C7), success (#2E7D32), warning (#D97706); error uses static MD3 roles
    const SemanticGroup infoGroup = buildSemanticGroup(
        0xFF0284C7u, seedArgb, roles.surface, isDark, variant, clampedContrast, minInteractiveRatio);
    roles.info = infoGroup.base;
    roles.onInfo = infoGroup.onBase;
    roles.infoContainer = infoGroup.container;
    roles.onInfoContainer = infoGroup.onContainer;

    const SemanticGroup successGroup = buildSemanticGroup(
        0xFF2E7D32u, seedArgb, roles.surface, isDark, variant, clampedContrast, minInteractiveRatio);
    roles.success = successGroup.base;
    roles.onSuccess = successGroup.onBase;
    roles.successContainer = successGroup.container;
    roles.onSuccessContainer = successGroup.onContainer;

    const SemanticGroup warningGroup = buildSemanticGroup(
        0xFFD97706u, seedArgb, roles.surface, isDark, variant, clampedContrast, minInteractiveRatio);
    roles.warning = warningGroup.base;
    roles.onWarning = warningGroup.onBase;
    roles.warningContainer = warningGroup.container;
    roles.onWarningContainer = warningGroup.onContainer;

    roles.danger = nudgeToMinContrast(argbToQColor(scheme->GetError()), roles.surface, minInteractiveRatio);
    roles.onDanger = nudgeToMinContrast(argbToQColor(scheme->GetOnError()), roles.danger, minInteractiveRatio);
    roles.dangerContainer = argbToQColor(scheme->GetErrorContainer());
    roles.onDangerContainer = nudgeToMinContrast(argbToQColor(scheme->GetOnErrorContainer()), roles.dangerContainer, minInteractiveRatio);

    roles.error = roles.danger;
    roles.onError = roles.onDanger;
    roles.errorContainer = roles.dangerContainer;
    roles.onErrorContainer = roles.onDangerContainer;

    out.applyRoles(roles);
}

} // namespace aether
