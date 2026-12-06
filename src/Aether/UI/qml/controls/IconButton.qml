pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Button {
    id: control

    property int iconName: AU.IconName.None
    property int checkedIconName: AU.IconName.None
    property bool iconFilled: false
    property bool filledWhenChecked: true
    property int variant: AU.ButtonVariant.Text
    property int tone: AU.Tone.Neutral
    property int controlSize: AU.ControlSize.Standard
    property bool circular: true
    property real cornerRadius: -1
    property int iconSize: -1
    property bool magneticHover: true
    property alias badgeData: badgeSlot.data

    readonly property real visualOffsetX: magXSpring.value
    readonly property real visualOffsetY: control._offsetY + magYSpring.value
    readonly property real visualScale: scaleSpring.value

    readonly property bool _isPressed: control.down && control.enabled
    readonly property bool _isHovered: control.hovered && !AU.Theme.hoverSuppressed && control.enabled

    readonly property int _targetSize: control.controlSize === AU.ControlSize.Small
        ? AU.ThemeScope.metrics.smallControlHeight
        : (control.controlSize === AU.ControlSize.Large
            ? AU.ThemeScope.metrics.controlHeight + 6
            : AU.ThemeScope.metrics.controlHeight)

    readonly property real _actualMinDim: Math.min(
        control.width > 0 ? control.width : control._targetSize,
        control.height > 0 ? control.height : control._targetSize
    )

    readonly property int _iconSize: control.iconSize > 0
        ? control.iconSize
        : (control._actualMinDim > control._targetSize + 4
            ? Math.max(AU.ThemeScope.metrics.iconSizeButton, Math.round(control._actualMinDim * 0.44))
            : (control.controlSize === AU.ControlSize.Small
                ? Math.max(14, AU.ThemeScope.metrics.iconSizeButton - 2)
                : (control.controlSize === AU.ControlSize.Large
                    ? AU.ThemeScope.metrics.iconSizeButton + 2
                    : AU.ThemeScope.metrics.iconSizeButton)))

    readonly property color _toneBase: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.info
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.success
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.warning
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.danger
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.inverseSurface
        : AU.ThemeScope.colors.primary))))

    readonly property color _toneOnBase: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.onInfo
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.onSuccess
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.onWarning
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.onDanger
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.inverseOnSurface
        : AU.ThemeScope.colors.onPrimary))))

    readonly property color _toneContainer: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.infoContainer
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.successContainer
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.warningContainer
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.dangerContainer
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.surfaceContainerHigh
        : AU.ThemeScope.colors.secondaryContainer))))

    readonly property color _toneOnContainer: control.tone === AU.Tone.Info
        ? AU.ThemeScope.colors.onInfoContainer
        : (control.tone === AU.Tone.Success ? AU.ThemeScope.colors.onSuccessContainer
        : (control.tone === AU.Tone.Warning ? AU.ThemeScope.colors.onWarningContainer
        : (control.tone === AU.Tone.Danger ? AU.ThemeScope.colors.onDangerContainer
        : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.onSurface
        : AU.ThemeScope.colors.onSecondaryContainer))))

    readonly property color _toneTextFg: control.tone === AU.Tone.Neutral
        ? AU.ThemeScope.colors.onSurface
        : control._toneBase

    readonly property color _bgColor: !control.enabled
        ? ((control.variant === AU.ButtonVariant.Outlined || control.variant === AU.ButtonVariant.Text)
            ? "transparent"
            : AU.ThemeScope.colors.surfaceContainerHighest)
        : (control.variant === AU.ButtonVariant.Filled ? control._toneBase
        : (control.variant === AU.ButtonVariant.Tonal ? control._toneContainer
        : (control.variant === AU.ButtonVariant.Elevated ? AU.ThemeScope.colors.surfaceContainerLow
        : "transparent")))

    readonly property color _fgColor: !control.enabled
        ? AU.ThemeScope.colors.onSurfaceVariant
        : (control.variant === AU.ButtonVariant.Filled ? control._toneOnBase
        : (control.variant === AU.ButtonVariant.Tonal ? control._toneOnContainer
        : control._toneTextFg))

    readonly property color _borderColor: control.variant !== AU.ButtonVariant.Outlined
        ? "transparent"
        : (!control.enabled
            ? AU.ThemeScope.colors.outlineVariant
            : (control._isHovered || control._isPressed
                ? (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.onSurfaceVariant : control._toneBase)
                : (control.tone === AU.Tone.Neutral ? AU.ThemeScope.colors.outline : control._toneBase)))

    // Asymmetric physical spring scale (~35ms instant press, snappy elastic release)
    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : (control._isHovered ? 1100.0 : 950.0)
        dampingRatio: control._isPressed ? 1.0 : (control._isHovered ? 0.72 : 0.60)
        targetValue: control._isPressed
            ? 0.86
            : (control._isHovered
                ? ((control.variant === AU.ButtonVariant.Filled || control.variant === AU.ButtonVariant.Elevated) ? 1.07 : 1.05)
                : 1.0)
    }

    property real _offsetY: control._isPressed
        ? (control.variant === AU.ButtonVariant.Text ? 1.0 : 2.0)
        : (control._isHovered
            ? ((control.variant === AU.ButtonVariant.Filled || control.variant === AU.ButtonVariant.Elevated) ? -1.25 : -0.75)
            : 0.0)

    Behavior on _offsetY {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: control._isPressed ? 30 : 140
            easing.type: Easing.OutCubic
        }
    }

    // Expressive corner morph (circular -> squircle on press; rounded-square -> tighter corner on press)
    readonly property bool _useCircularShape: control.cornerRadius < 0 && control.circular
    readonly property real _rawBaseRadius: control.cornerRadius >= 0
        ? control.cornerRadius
        : (control.circular ? (control._actualMinDim * 0.5) : AU.ThemeScope.metrics.radiusSm)
    readonly property real _baseRadius: Math.min(control._rawBaseRadius, control._actualMinDim * 0.5)
    readonly property real _pressedRadius: control._useCircularShape
        ? Math.max(5.0, control._actualMinDim * 0.24)
        : Math.max(2.5, Math.min(control._baseRadius - 3.5, control._baseRadius * 0.62))

    AU.SpringBehavior {
        id: radiusSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : 950.0
        dampingRatio: control._isPressed ? 1.0 : 0.64
        targetValue: control._isPressed ? control._pressedRadius : control._baseRadius
    }

    // Apple iPadOS/visionOS magnetic cursor tracking & 3-depth parallax
    readonly property bool _magActive: control.magneticHover && !AU.Theme.reduceMotion && !AU.Theme.hoverSuppressed && pointerTracker.hovered && control.enabled
    readonly property real _normPtrX: control.width > 0
        ? Math.max(-1.0, Math.min(1.0, (pointerTracker.point.position.x - control.width * 0.5) / (control.width * 0.5)))
        : 0.0
    readonly property real _normPtrY: control.height > 0
        ? Math.max(-1.0, Math.min(1.0, (pointerTracker.point.position.y - control.height * 0.5) / (control.height * 0.5)))
        : 0.0
    readonly property real _magRangeX: control.variant === AU.ButtonVariant.Text ? 2.4 : 3.2
    readonly property real _magRangeY: control.variant === AU.ButtonVariant.Text ? 2.4 : 3.2
    readonly property real _magPressDamp: control._isPressed ? 0.45 : 1.0

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: control._magActive ? 440.0 : 540.0
        dampingRatio: control._magActive ? 0.76 : 0.62
        targetValue: control._magActive ? (control._normPtrX * control._magRangeX * control._magPressDamp) : 0.0
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: control._magActive ? 440.0 : 540.0
        dampingRatio: control._magActive ? 0.76 : 0.62
        targetValue: control._magActive ? (control._normPtrY * control._magRangeY * control._magPressDamp) : 0.0
    }

    implicitWidth: control._targetSize
    implicitHeight: control._targetSize
    padding: 0
    hoverEnabled: true

    HoverHandler {
        id: pointerTracker
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    background: Item {
        id: bgRoot

        AU.ElevationShadow {
            anchors.fill: bgRect
            elevation: !control.enabled ? 0
                : (control.variant === AU.ButtonVariant.Elevated
                    ? (control._isPressed ? 0 : (control._isHovered ? 2 : 1))
                    : (control.variant === AU.ButtonVariant.Filled
                        ? (control._isHovered && !control._isPressed ? 1 : 0)
                        : 0))
            radius: bgRect.radius
            scale: bgRect.scale
            transform: Translate {
                x: magXSpring.value * 0.70
                y: control._offsetY + magYSpring.value * 0.70
            }
        }

        Rectangle {
            id: bgRect
            anchors.fill: bgRoot
            radius: Math.max(0.0, radiusSpring.value)
            color: control._bgColor
            border.width: control.variant === AU.ButtonVariant.Outlined ? AU.Theme.hairline : 0
            border.color: control._borderColor
            scale: scaleSpring.value
            transform: Translate {
                x: magXSpring.value
                y: control._offsetY + magYSpring.value
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120 }
            }

            Rectangle {
                id: textHoverPill
                anchors.fill: bgRect
                radius: bgRect.radius
                visible: control.variant === AU.ButtonVariant.Text && control.enabled
                color: control._fgColor
                opacity: control._isPressed ? 0.14 : (control._isHovered ? 0.09 : (control.checked ? 0.08 : 0.0))
                scale: (control._isHovered || control._isPressed || control.checked) ? 1.0 : 0.84

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._isPressed ? 45 : 140
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on scale {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._isPressed ? 55 : 150
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Rectangle {
                id: hoverLiftLayer
                anchors.fill: bgRect
                radius: bgRect.radius
                visible: control.variant !== AU.ButtonVariant.Text && control.enabled
                color: control._fgColor
                opacity: (control._isHovered && !control._isPressed)
                    ? (control.variant === AU.ButtonVariant.Filled ? 0.10 : 0.08)
                    : (control.checked && !control._isPressed ? 0.08 : 0.0)

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Item {
                id: sheenClip
                anchors.fill: bgRect
                clip: true

                Image {
                    id: specularGlow
                    readonly property real _diam: Math.min(bgRect.width, bgRect.height)
                    readonly property real glowSize: _diam * 0.84
                    readonly property real _maxDelta: _diam * 0.06
                    readonly property real _dx: Math.max(-_maxDelta, Math.min(_maxDelta, (pointerTracker.point.position.x - bgRect.width * 0.5) * 0.20))
                    readonly property real _dy: Math.max(-_maxDelta, Math.min(_maxDelta, (pointerTracker.point.position.y - bgRect.height * 0.5) * 0.20))
                    source: "qrc:/qt/qml/Aether/UI/assets/specular_glow.png"
                    width: glowSize
                    height: glowSize
                    x: (bgRect.width * 0.5 + _dx) - glowSize * 0.5
                    y: (bgRect.height * 0.5 + _dy) - glowSize * 0.5
                    opacity: (control._isHovered && !control._isPressed)
                        ? (control.variant === AU.ButtonVariant.Filled ? 0.22 : 0.14)
                        : 0.0
                    visible: opacity > 0.005
                    smooth: true

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation {
                            duration: 140
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            Rectangle {
                id: pressScrim
                anchors.fill: bgRect
                radius: bgRect.radius
                color: AU.ThemeScope.colors.scrim
                opacity: control._isPressed
                    ? ((control.variant === AU.ButtonVariant.Outlined || control.variant === AU.ButtonVariant.Text)
                        ? 0.12
                        : (AU.ThemeScope.effectiveDark ? 0.24 : 0.18))
                    : 0.0

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._isPressed ? 30 : 130
                        easing.type: Easing.OutCubic
                    }
                }
            }

            AU.FocusRing {
                active: control.visualFocus
                tone: control.tone === AU.Tone.Danger ? AU.Tone.Danger : AU.Tone.Primary
                targetRadius: bgRect.radius
            }
        }
    }

    contentItem: Item {
        id: contentContainer
        implicitWidth: control._iconSize
        implicitHeight: control._iconSize
        scale: scaleSpring.value
        transform: Translate {
            x: magXSpring.value * 1.35
            y: control._offsetY + magYSpring.value * 1.35
        }

        AU.Icon {
            anchors.centerIn: contentContainer
            name: (control.checked && control.checkedIconName !== AU.IconName.None)
                ? control.checkedIconName
                : control.iconName
            filled: control.checked ? control.filledWhenChecked : control.iconFilled
            size: control._iconSize
            color: control._fgColor
            opacity: control._isPressed ? 0.80 : 1.0

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: control._isPressed ? 30 : 130
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Item {
        id: badgeSlot
        anchors.fill: parent
        z: 100
        scale: scaleSpring.value
        transform: Translate {
            x: magXSpring.value * 1.48
            y: control._offsetY + magYSpring.value * 1.48
        }
    }
}
