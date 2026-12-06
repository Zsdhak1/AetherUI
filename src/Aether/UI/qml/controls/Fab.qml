pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Button {
    id: control

    property int fabSize: AU.FabSize.Standard
    property int iconName: AU.IconName.Add
    property bool iconFilled: false
    property int tone: AU.Tone.Primary
    property int variant: AU.ButtonVariant.Tonal
    property bool hapticEnabled: true

    readonly property bool springRunning: scaleSpring.running
    readonly property bool _isPressed: control.down && control.enabled
    readonly property bool _isHovered: control.hovered && !AU.Theme.hoverSuppressed && control.enabled

    readonly property int _dim: control.fabSize === AU.FabSize.Small
        ? 40
        : (control.fabSize === AU.FabSize.Large ? 96 : 56)
    readonly property real _cornerR: control.fabSize === AU.FabSize.Small
        ? control.AU.ThemeScope.metrics.radiusMd
        : (control.fabSize === AU.FabSize.Large
            ? control.AU.ThemeScope.metrics.radiusXl
            : control.AU.ThemeScope.metrics.radiusLg)
    readonly property int _iconPx: control.fabSize === AU.FabSize.Small
        ? 20
        : (control.fabSize === AU.FabSize.Large ? 36 : 24)

    readonly property color _toneBase: control.tone === AU.Tone.Info
        ? control.AU.ThemeScope.colors.info
        : (control.tone === AU.Tone.Success ? control.AU.ThemeScope.colors.success
        : (control.tone === AU.Tone.Warning ? control.AU.ThemeScope.colors.warning
        : (control.tone === AU.Tone.Danger ? control.AU.ThemeScope.colors.danger
        : (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.inverseSurface
        : control.AU.ThemeScope.colors.primary))))

    readonly property color _toneOnBase: control.tone === AU.Tone.Info
        ? control.AU.ThemeScope.colors.onInfo
        : (control.tone === AU.Tone.Success ? control.AU.ThemeScope.colors.onSuccess
        : (control.tone === AU.Tone.Warning ? control.AU.ThemeScope.colors.onWarning
        : (control.tone === AU.Tone.Danger ? control.AU.ThemeScope.colors.onDanger
        : (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.inverseOnSurface
        : control.AU.ThemeScope.colors.onPrimary))))

    readonly property color _toneContainer: control.tone === AU.Tone.Info
        ? control.AU.ThemeScope.colors.infoContainer
        : (control.tone === AU.Tone.Success ? control.AU.ThemeScope.colors.successContainer
        : (control.tone === AU.Tone.Warning ? control.AU.ThemeScope.colors.warningContainer
        : (control.tone === AU.Tone.Danger ? control.AU.ThemeScope.colors.dangerContainer
        : (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.surfaceContainerHigh
        : control.AU.ThemeScope.colors.primaryContainer))))

    readonly property color _toneOnContainer: control.tone === AU.Tone.Info
        ? control.AU.ThemeScope.colors.onInfoContainer
        : (control.tone === AU.Tone.Success ? control.AU.ThemeScope.colors.onSuccessContainer
        : (control.tone === AU.Tone.Warning ? control.AU.ThemeScope.colors.onWarningContainer
        : (control.tone === AU.Tone.Danger ? control.AU.ThemeScope.colors.onDangerContainer
        : (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.onSurface
        : control.AU.ThemeScope.colors.onPrimaryContainer))))

    readonly property color _bgColor: !control.enabled
        ? control.AU.ThemeScope.colors.surfaceContainerHighest
        : (control.variant === AU.ButtonVariant.Tonal
            ? control._toneContainer
            : (control.variant === AU.ButtonVariant.Elevated
                ? control.AU.ThemeScope.colors.surfaceContainerHigh
                : control._toneBase))

    readonly property color _fgColor: !control.enabled
        ? control.AU.ThemeScope.colors.onSurfaceVariant
        : (control.variant === AU.ButtonVariant.Tonal
            ? control._toneOnContainer
            : (control.variant === AU.ButtonVariant.Elevated
                ? (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.onSurface : control._toneBase)
                : control._toneOnBase))

    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : (control._isHovered ? 1100.0 : 950.0)
        dampingRatio: control._isPressed ? 1.0 : (control._isHovered ? 0.72 : 0.62)
        targetValue: control._isPressed ? 0.91 : (control._isHovered ? 1.04 : 1.0)
    }

    implicitWidth: control._dim
    implicitHeight: control._dim
    padding: 0
    hoverEnabled: true

    onClicked: {
        if (control.hapticEnabled)
            AU.Haptics.trigger(AU.HapticStyle.Light)
    }

    HoverHandler {
        enabled: control.enabled
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    background: Item {
        id: bgHost

        AU.ElevationShadow {
            visible: control.enabled
            anchors.fill: fabRect
            elevation: control._isPressed ? 2 : (control._isHovered ? 4 : 3)
            radius: fabRect.radius
        }

        Rectangle {
            id: fabRect
            anchors.fill: bgHost
            scale: scaleSpring.value
            radius: control._isPressed
                ? Math.max(8.0, control._cornerR * 0.74)
                : control._cornerR
            color: control._bgColor
            clip: true
            border.width: (control.variant === AU.ButtonVariant.Elevated && AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120 }
            }

            Behavior on radius {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
            }

            AU.StateLayer {
                hovered: control._isHovered
                pressed: control._isPressed
                radius: fabRect.radius
                stateColor: control._fgColor
            }
        }

        AU.FocusRing {
            anchors.fill: fabRect
            active: control.visualFocus
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            targetRadius: fabRect.radius
        }
    }

    contentItem: Item {
        scale: scaleSpring.value

        AU.Icon {
            anchors.centerIn: parent
            name: control.iconName
            filled: control.iconFilled
            size: control._iconPx
            color: control._fgColor
        }
    }
}
