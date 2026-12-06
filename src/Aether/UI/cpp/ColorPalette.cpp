#include "ColorPalette.h"

namespace aether {

bool ColorRoles::equals(const ColorRoles& other) const noexcept
{
    return surface == other.surface
        && surfaceDim == other.surfaceDim
        && surfaceBright == other.surfaceBright
        && surfaceContainerLowest == other.surfaceContainerLowest
        && surfaceContainerLow == other.surfaceContainerLow
        && surfaceContainer == other.surfaceContainer
        && surfaceContainerHigh == other.surfaceContainerHigh
        && surfaceContainerHighest == other.surfaceContainerHighest
        && onSurface == other.onSurface
        && onSurfaceVariant == other.onSurfaceVariant
        && outline == other.outline
        && outlineVariant == other.outlineVariant
        && scrim == other.scrim
        && shadow == other.shadow
        && inverseSurface == other.inverseSurface
        && inverseOnSurface == other.inverseOnSurface
        && inversePrimary == other.inversePrimary
        && primary == other.primary
        && onPrimary == other.onPrimary
        && primaryContainer == other.primaryContainer
        && onPrimaryContainer == other.onPrimaryContainer
        && secondary == other.secondary
        && onSecondary == other.onSecondary
        && secondaryContainer == other.secondaryContainer
        && onSecondaryContainer == other.onSecondaryContainer
        && tertiary == other.tertiary
        && onTertiary == other.onTertiary
        && tertiaryContainer == other.tertiaryContainer
        && onTertiaryContainer == other.onTertiaryContainer
        && info == other.info
        && onInfo == other.onInfo
        && infoContainer == other.infoContainer
        && onInfoContainer == other.onInfoContainer
        && success == other.success
        && onSuccess == other.onSuccess
        && successContainer == other.successContainer
        && onSuccessContainer == other.onSuccessContainer
        && warning == other.warning
        && onWarning == other.onWarning
        && warningContainer == other.warningContainer
        && onWarningContainer == other.onWarningContainer
        && danger == other.danger
        && onDanger == other.onDanger
        && dangerContainer == other.dangerContainer
        && onDangerContainer == other.onDangerContainer
        && error == other.error
        && onError == other.onError
        && errorContainer == other.errorContainer
        && onErrorContainer == other.onErrorContainer;
}

ColorPalette::ColorPalette(QObject* parent)
    : QObject(parent)
{
}

void ColorPalette::applyRoles(const ColorRoles& roles)
{
    if (m_roles.equals(roles)) {
        return;
    }
    m_roles = roles;
    emit changed();
}

} // namespace aether
