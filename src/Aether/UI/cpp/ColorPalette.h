#pragma once

#include "AetherUIExport.h"

#include <QtCore/QObject>
#include <QtGui/QColor>
#include <QtQml/qqmlregistration.h>

namespace aether {

struct AETHER_UI_EXPORT ColorRoles
{
    QColor surface;
    QColor surfaceDim;
    QColor surfaceBright;
    QColor surfaceContainerLowest;
    QColor surfaceContainerLow;
    QColor surfaceContainer;
    QColor surfaceContainerHigh;
    QColor surfaceContainerHighest;

    QColor onSurface;
    QColor onSurfaceVariant;
    QColor outline;
    QColor outlineVariant;
    QColor scrim;
    QColor shadow;
    QColor inverseSurface;
    QColor inverseOnSurface;
    QColor inversePrimary;

    QColor primary;
    QColor onPrimary;
    QColor primaryContainer;
    QColor onPrimaryContainer;
    QColor secondary;
    QColor onSecondary;
    QColor secondaryContainer;
    QColor onSecondaryContainer;
    QColor tertiary;
    QColor onTertiary;
    QColor tertiaryContainer;
    QColor onTertiaryContainer;

    QColor info;
    QColor onInfo;
    QColor infoContainer;
    QColor onInfoContainer;
    QColor success;
    QColor onSuccess;
    QColor successContainer;
    QColor onSuccessContainer;
    QColor warning;
    QColor onWarning;
    QColor warningContainer;
    QColor onWarningContainer;
    QColor danger;
    QColor onDanger;
    QColor dangerContainer;
    QColor onDangerContainer;

    QColor error;
    QColor onError;
    QColor errorContainer;
    QColor onErrorContainer;

    bool equals(const ColorRoles& other) const noexcept;
};

class AETHER_UI_EXPORT ColorPalette : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("ColorPalette is managed by Theme")

    Q_PROPERTY(QColor surface READ surface NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceDim READ surfaceDim NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceBright READ surfaceBright NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceContainerLowest READ surfaceContainerLowest NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceContainerLow READ surfaceContainerLow NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceContainer READ surfaceContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceContainerHigh READ surfaceContainerHigh NOTIFY changed FINAL)
    Q_PROPERTY(QColor surfaceContainerHighest READ surfaceContainerHighest NOTIFY changed FINAL)

    Q_PROPERTY(QColor onSurface READ onSurface NOTIFY changed FINAL)
    Q_PROPERTY(QColor onSurfaceVariant READ onSurfaceVariant NOTIFY changed FINAL)
    Q_PROPERTY(QColor outline READ outline NOTIFY changed FINAL)
    Q_PROPERTY(QColor outlineVariant READ outlineVariant NOTIFY changed FINAL)
    Q_PROPERTY(QColor scrim READ scrim NOTIFY changed FINAL)
    Q_PROPERTY(QColor shadow READ shadow NOTIFY changed FINAL)
    Q_PROPERTY(QColor inverseSurface READ inverseSurface NOTIFY changed FINAL)
    Q_PROPERTY(QColor inverseOnSurface READ inverseOnSurface NOTIFY changed FINAL)
    Q_PROPERTY(QColor inversePrimary READ inversePrimary NOTIFY changed FINAL)

    Q_PROPERTY(QColor primary READ primary NOTIFY changed FINAL)
    Q_PROPERTY(QColor onPrimary READ onPrimary NOTIFY changed FINAL)
    Q_PROPERTY(QColor primaryContainer READ primaryContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onPrimaryContainer READ onPrimaryContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor secondary READ secondary NOTIFY changed FINAL)
    Q_PROPERTY(QColor onSecondary READ onSecondary NOTIFY changed FINAL)
    Q_PROPERTY(QColor secondaryContainer READ secondaryContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onSecondaryContainer READ onSecondaryContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor tertiary READ tertiary NOTIFY changed FINAL)
    Q_PROPERTY(QColor onTertiary READ onTertiary NOTIFY changed FINAL)
    Q_PROPERTY(QColor tertiaryContainer READ tertiaryContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onTertiaryContainer READ onTertiaryContainer NOTIFY changed FINAL)

    Q_PROPERTY(QColor info READ info NOTIFY changed FINAL)
    Q_PROPERTY(QColor onInfo READ onInfo NOTIFY changed FINAL)
    Q_PROPERTY(QColor infoContainer READ infoContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onInfoContainer READ onInfoContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor success READ success NOTIFY changed FINAL)
    Q_PROPERTY(QColor onSuccess READ onSuccess NOTIFY changed FINAL)
    Q_PROPERTY(QColor successContainer READ successContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onSuccessContainer READ onSuccessContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor warning READ warning NOTIFY changed FINAL)
    Q_PROPERTY(QColor onWarning READ onWarning NOTIFY changed FINAL)
    Q_PROPERTY(QColor warningContainer READ warningContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onWarningContainer READ onWarningContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor danger READ danger NOTIFY changed FINAL)
    Q_PROPERTY(QColor onDanger READ onDanger NOTIFY changed FINAL)
    Q_PROPERTY(QColor dangerContainer READ dangerContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onDangerContainer READ onDangerContainer NOTIFY changed FINAL)

    Q_PROPERTY(QColor error READ error NOTIFY changed FINAL)
    Q_PROPERTY(QColor onError READ onError NOTIFY changed FINAL)
    Q_PROPERTY(QColor errorContainer READ errorContainer NOTIFY changed FINAL)
    Q_PROPERTY(QColor onErrorContainer READ onErrorContainer NOTIFY changed FINAL)

public:
    explicit ColorPalette(QObject* parent = nullptr);

    QColor surface() const noexcept { return m_roles.surface; }
    QColor surfaceDim() const noexcept { return m_roles.surfaceDim; }
    QColor surfaceBright() const noexcept { return m_roles.surfaceBright; }
    QColor surfaceContainerLowest() const noexcept { return m_roles.surfaceContainerLowest; }
    QColor surfaceContainerLow() const noexcept { return m_roles.surfaceContainerLow; }
    QColor surfaceContainer() const noexcept { return m_roles.surfaceContainer; }
    QColor surfaceContainerHigh() const noexcept { return m_roles.surfaceContainerHigh; }
    QColor surfaceContainerHighest() const noexcept { return m_roles.surfaceContainerHighest; }

    QColor onSurface() const noexcept { return m_roles.onSurface; }
    QColor onSurfaceVariant() const noexcept { return m_roles.onSurfaceVariant; }
    QColor outline() const noexcept { return m_roles.outline; }
    QColor outlineVariant() const noexcept { return m_roles.outlineVariant; }
    QColor scrim() const noexcept { return m_roles.scrim; }
    QColor shadow() const noexcept { return m_roles.shadow; }
    QColor inverseSurface() const noexcept { return m_roles.inverseSurface; }
    QColor inverseOnSurface() const noexcept { return m_roles.inverseOnSurface; }
    QColor inversePrimary() const noexcept { return m_roles.inversePrimary; }

    QColor primary() const noexcept { return m_roles.primary; }
    QColor onPrimary() const noexcept { return m_roles.onPrimary; }
    QColor primaryContainer() const noexcept { return m_roles.primaryContainer; }
    QColor onPrimaryContainer() const noexcept { return m_roles.onPrimaryContainer; }
    QColor secondary() const noexcept { return m_roles.secondary; }
    QColor onSecondary() const noexcept { return m_roles.onSecondary; }
    QColor secondaryContainer() const noexcept { return m_roles.secondaryContainer; }
    QColor onSecondaryContainer() const noexcept { return m_roles.onSecondaryContainer; }
    QColor tertiary() const noexcept { return m_roles.tertiary; }
    QColor onTertiary() const noexcept { return m_roles.onTertiary; }
    QColor tertiaryContainer() const noexcept { return m_roles.tertiaryContainer; }
    QColor onTertiaryContainer() const noexcept { return m_roles.onTertiaryContainer; }

    QColor info() const noexcept { return m_roles.info; }
    QColor onInfo() const noexcept { return m_roles.onInfo; }
    QColor infoContainer() const noexcept { return m_roles.infoContainer; }
    QColor onInfoContainer() const noexcept { return m_roles.onInfoContainer; }
    QColor success() const noexcept { return m_roles.success; }
    QColor onSuccess() const noexcept { return m_roles.onSuccess; }
    QColor successContainer() const noexcept { return m_roles.successContainer; }
    QColor onSuccessContainer() const noexcept { return m_roles.onSuccessContainer; }
    QColor warning() const noexcept { return m_roles.warning; }
    QColor onWarning() const noexcept { return m_roles.onWarning; }
    QColor warningContainer() const noexcept { return m_roles.warningContainer; }
    QColor onWarningContainer() const noexcept { return m_roles.onWarningContainer; }
    QColor danger() const noexcept { return m_roles.danger; }
    QColor onDanger() const noexcept { return m_roles.onDanger; }
    QColor dangerContainer() const noexcept { return m_roles.dangerContainer; }
    QColor onDangerContainer() const noexcept { return m_roles.onDangerContainer; }

    QColor error() const noexcept { return m_roles.error; }
    QColor onError() const noexcept { return m_roles.onError; }
    QColor errorContainer() const noexcept { return m_roles.errorContainer; }
    QColor onErrorContainer() const noexcept { return m_roles.onErrorContainer; }

    void applyRoles(const ColorRoles& roles);

Q_SIGNALS:
    void changed();

private:
    ColorRoles m_roles;
};

} // namespace aether
