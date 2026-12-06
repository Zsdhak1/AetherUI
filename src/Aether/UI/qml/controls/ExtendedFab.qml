pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Button {
    id: control

    property int iconName: AU.IconName.Edit
    property bool iconFilled: false
    property bool expanded: true
    property bool pill: false
    property int tone: AU.Tone.Primary
    property int variant: AU.ButtonVariant.Tonal
    property bool hapticEnabled: true

    readonly property bool springRunning: expandSpring.running || scaleSpring.running
    readonly property bool _isPressed: control.down && control.enabled
    readonly property bool _isHovered: control.hovered && !AU.Theme.hoverSuppressed && control.enabled
    readonly property real _expandP: Math.max(0.0, Math.min(1.0, expandSpring.value))

    readonly property real _collapsedW: 56.0
    readonly property real _expandedW: Math.max(
        96.0,
        56.0 + (control.text.length > 0 ? Math.ceil(labelProbe.implicitWidth) + 12.0 : 0.0)
    )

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

    AU.Text {
        id: labelProbe
        visible: false
        text: control.text
        typescale: "labelLarge"
    }

    AU.SpringBehavior {
        id: expandSpring
        preset: "custom"
        stiffness: 620.0
        dampingRatio: 0.78
        targetValue: control.expanded && control.text.length > 0 ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : (control._isHovered ? 1100.0 : 950.0)
        dampingRatio: control._isPressed ? 1.0 : (control._isHovered ? 0.72 : 0.62)
        targetValue: control._isPressed ? 0.94 : (control._isHovered ? 1.025 : 1.0)
    }

    implicitWidth: Math.round(control._collapsedW + (control._expandedW - control._collapsedW) * control._expandP)
    implicitHeight: 56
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
            anchors.fill: extFabRect
            elevation: control._isPressed ? 2 : (control._isHovered ? 4 : 3)
            radius: extFabRect.radius
        }

        Rectangle {
            id: extFabRect
            anchors.fill: bgHost
            scale: scaleSpring.value
            radius: control.pill ? 28 : control.AU.ThemeScope.metrics.radiusLg
            color: control._bgColor
            clip: true
            border.width: (control.variant === AU.ButtonVariant.Elevated && AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120 }
            }

            AU.StateLayer {
                hovered: control._isHovered
                pressed: control._isPressed
                radius: extFabRect.radius
                stateColor: control._fgColor
            }
        }

        AU.FocusRing {
            anchors.fill: extFabRect
            active: control.visualFocus
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            targetRadius: extFabRect.radius
        }
    }

    contentItem: Item {
        id: contentHost
        scale: scaleSpring.value
        clip: true

        AU.Icon {
            id: extIcon
            x: 16
            anchors.verticalCenter: contentHost.verticalCenter
            name: control.iconName
            filled: control.iconFilled
            size: 24
            color: control._fgColor
        }

        AU.Text {
            visible: control.text.length > 0 && control._expandP > 0.05
            opacity: Math.max(0.0, Math.min(1.0, (control._expandP - 0.25) / 0.55))
            anchors.left: extIcon.right
            anchors.leftMargin: 10
            anchors.right: contentHost.right
            anchors.rightMargin: 18
            anchors.verticalCenter: contentHost.verticalCenter
            text: control.text
            typescale: "labelLarge"
            font.weight: Font.Medium
            color: control._fgColor
            elide: Text.ElideRight
        }
    }
}
