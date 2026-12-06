pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Button {
    id: control

    property int variant: AU.ButtonVariant.Filled
    property int tone: AU.Tone.Primary
    property int controlSize: AU.ControlSize.Standard
    property int iconName: AU.IconName.None
    property int trailingIconName: AU.IconName.None
    property bool iconFilled: false
    property bool loading: false
    property real cornerRadius: -1
    property bool pill: true
    property int iconSize: -1
    property bool magneticHover: true
    property alias badgeData: badgeSlot.data

    readonly property real visualOffsetX: magXSpring.value
    readonly property real visualOffsetY: control._offsetY + magYSpring.value
    readonly property real visualScale: scaleSpring.value

    readonly property bool _isPressed: control.down && control.enabled && !control.loading
    readonly property bool _isHovered: control.hovered && !AU.Theme.hoverSuppressed && control.enabled && !control.loading

    readonly property int _targetHeight: control.controlSize === AU.ControlSize.Small
        ? AU.ThemeScope.metrics.smallControlHeight
        : (control.controlSize === AU.ControlSize.Large
            ? AU.ThemeScope.metrics.controlHeight + 6
            : AU.ThemeScope.metrics.controlHeight)

    readonly property int _hPadding: control.controlSize === AU.ControlSize.Small
        ? Math.max(8, Math.round(AU.ThemeScope.metrics.formPaddingH * 0.85))
        : (control.controlSize === AU.ControlSize.Large
            ? AU.ThemeScope.metrics.formPaddingH + 6
            : AU.ThemeScope.metrics.formPaddingH + 2)

    readonly property int _iconSize: control.iconSize > 0
        ? control.iconSize
        : (control.controlSize === AU.ControlSize.Small
            ? Math.max(14, AU.ThemeScope.metrics.iconSizeButton - 2)
            : (control.controlSize === AU.ControlSize.Large
                ? AU.ThemeScope.metrics.iconSizeButton + 2
                : AU.ThemeScope.metrics.iconSizeButton))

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

    // Asymmetric physical scale: ~35ms instant bottom-out attack, crisp elastic release rebound
    readonly property real _rawPressScale: control.controlSize === AU.ControlSize.Small
        ? 0.920
        : (control.controlSize === AU.ControlSize.Large ? 0.945 : 0.935)
    readonly property real _pressScaleTarget: control.width > 180
        ? Math.max(control._rawPressScale, 1.0 - 8.0 / control.width)
        : control._rawPressScale
    readonly property real _hoverScaleTarget: (control.variant === AU.ButtonVariant.Filled || control.variant === AU.ButtonVariant.Elevated)
        ? 1.028
        : (control.variant === AU.ButtonVariant.Text ? 1.015 : 1.018)

    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : (control._isHovered ? 1100.0 : 950.0)
        dampingRatio: control._isPressed ? 1.0 : (control._isHovered ? 0.72 : 0.62)
        targetValue: control._isPressed
            ? control._pressScaleTarget
            : (control._isHovered ? control._hoverScaleTarget : 1.0)
    }

    // Physical vertical Z-axis travel (hover float -1.5px -> press sink +2.25px = ~3.75px total travel)
    property real _offsetY: control._isPressed
        ? (control.variant === AU.ButtonVariant.Text ? 1.0 : ((control.variant === AU.ButtonVariant.Filled || control.variant === AU.ButtonVariant.Elevated) ? 2.25 : 1.75))
        : (control._isHovered ? ((control.variant === AU.ButtonVariant.Filled || control.variant === AU.ButtonVariant.Elevated) ? -1.5 : (control.variant === AU.ButtonVariant.Text ? -0.5 : -1.0)) : 0.0)

    Behavior on _offsetY {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: control._isPressed ? 30 : 140
            easing.type: Easing.OutCubic
        }
    }

    // M3 Expressive corner-radius morph on press (clamped so pill / radiusFull still morphs visibly)
    readonly property real _effectiveHeight: control.height > 0 ? control.height : control._targetHeight
    readonly property real _rawBaseRadius: control.cornerRadius >= 0
        ? control.cornerRadius
        : (control.pill ? (control._effectiveHeight * 0.5) : AU.ThemeScope.metrics.radiusSm)
    readonly property real _baseRadius: Math.min(control._rawBaseRadius, control._effectiveHeight * 0.5)
    readonly property real _pressedRadius: Math.max(3.0, Math.min(control._baseRadius - 3.5, control._baseRadius * 0.62))

    AU.SpringBehavior {
        id: radiusSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : 950.0
        dampingRatio: control._isPressed ? 1.0 : 0.66
        targetValue: control._isPressed ? control._pressedRadius : control._baseRadius
    }

    // Apple iPadOS/visionOS magnetic cursor tracking & 3-depth parallax
    readonly property bool _magActive: control.magneticHover && !AU.Theme.reduceMotion && !AU.Theme.hoverSuppressed && pointerTracker.hovered && control.enabled && !control.loading
    readonly property real _normPtrX: control.width > 0
        ? Math.max(-1.0, Math.min(1.0, (pointerTracker.point.position.x - control.width * 0.5) / (control.width * 0.5)))
        : 0.0
    readonly property real _normPtrY: control.height > 0
        ? Math.max(-1.0, Math.min(1.0, (pointerTracker.point.position.y - control.height * 0.5) / (control.height * 0.5)))
        : 0.0
    readonly property real _magRangeX: control.variant === AU.ButtonVariant.Text ? 2.6 : 4.0
    readonly property real _magRangeY: control.variant === AU.ButtonVariant.Text ? 1.8 : 2.8
    readonly property real _magPressDamp: control._isPressed ? 0.50 : 1.0

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normPtrX * control._magRangeX * control._magPressDamp) : 0.0
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normPtrY * control._magRangeY * control._magPressDamp) : 0.0
    }

    implicitWidth: Math.max(control._targetHeight, control.implicitContentWidth + control.leftPadding + control.rightPadding)
    implicitHeight: control._targetHeight
    leftPadding: control._hPadding
    rightPadding: control._hPadding
    topPadding: 0
    bottomPadding: 0
    spacing: 6
    hoverEnabled: true

    HoverHandler {
        id: pointerTracker
        cursorShape: (control.enabled && !control.loading) ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    MouseArea {
        anchors.fill: parent
        z: 200
        enabled: control.loading
        visible: control.loading
        acceptedButtons: Qt.AllButtons
        preventStealing: true
        onPressed: (mouse) => { mouse.accepted = true }
    }

    Keys.onSpacePressed: (event) => {
        if (control.loading)
            event.accepted = true
    }

    Keys.onReturnPressed: (event) => {
        if (control.loading)
            event.accepted = true
    }

    Keys.onEnterPressed: (event) => {
        if (control.loading)
            event.accepted = true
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

            // Text-variant smooth capsule pill backdrop expansion on hover/press
            Rectangle {
                id: textHoverPill
                anchors.fill: bgRect
                radius: bgRect.radius
                visible: control.variant === AU.ButtonVariant.Text && control.enabled
                color: control._fgColor
                opacity: control._isPressed ? 0.13 : (control._isHovered ? 0.08 : (control.checked ? 0.08 : 0.0))
                scale: (control._isHovered || control._isPressed || control.checked) ? 1.0 : 0.90

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._isPressed ? 50 : 140
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on scale {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._isPressed ? 60 : 160
                        easing.type: Easing.OutCubic
                    }
                }
            }

            // Hover optical surface lift using MD3 state token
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

            // Cursor-following radial Gaussian specular sheen (iPadOS / visionOS desktop lift)
            Item {
                id: sheenClip
                anchors.fill: bgRect
                clip: true

                Image {
                    id: specularGlow
                    readonly property real glowSize: Math.min(bgRect.height * 0.90, bgRect.width * 0.88)
                    readonly property real safeMarginX: Math.min(bgRect.width * 0.5, Math.max(bgRect.radius, glowSize * 0.5))
                    readonly property real clampedDy: Math.max(
                        -bgRect.height * 0.04,
                        Math.min(bgRect.height * 0.04, (pointerTracker.point.position.y - bgRect.height * 0.5) * 0.12)
                    )
                    source: "qrc:/qt/qml/Aether/UI/assets/specular_glow.png"
                    width: glowSize
                    height: glowSize
                    x: Math.max(safeMarginX, Math.min(bgRect.width - safeMarginX, pointerTracker.point.position.x)) - glowSize * 0.5
                    y: (bgRect.height * 0.5 + clampedDy) - glowSize * 0.5
                    opacity: (control._isHovered && !control._isPressed)
                        ? (control.variant === AU.ButtonVariant.Filled ? 0.24 : (AU.ThemeScope.effectiveDark ? 0.16 : 0.14))
                        : 0.0
                    visible: opacity > 0.005
                    smooth: true

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation {
                            duration: 150
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            // Physical press darkening scrim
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
        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight
        scale: scaleSpring.value
        transform: Translate {
            x: magXSpring.value * 1.35
            y: control._offsetY + magYSpring.value * 1.35
        }

        RowLayout {
            id: contentRow
            width: Math.min(contentRow.implicitWidth, Math.max(0.0, contentContainer.width))
            anchors.centerIn: contentContainer
            spacing: control.spacing
            opacity: control.loading ? 0.0 : (control._isPressed ? 0.80 : 1.0)
            scale: control.loading ? 0.90 : 1.0

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: control.loading ? 130 : (control._isPressed ? 30 : 130)
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }

            AU.Icon {
                visible: control.iconName !== AU.IconName.None
                name: control.iconName
                filled: control.iconFilled
                size: control._iconSize
                color: control._fgColor
                Layout.alignment: Qt.AlignVCenter
            }

            AU.Text {
                visible: control.text.length > 0
                text: control.text
                typescale: control.controlSize === AU.ControlSize.Small ? "labelMedium" : "labelLarge"
                color: control._fgColor
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
            }

            AU.Icon {
                visible: control.trailingIconName !== AU.IconName.None
                name: control.trailingIconName
                filled: control.iconFilled
                size: control._iconSize
                color: control._fgColor
                Layout.alignment: Qt.AlignVCenter
            }
        }

        AU.BusyIndicator {
            id: busySpinner
            anchors.centerIn: contentContainer
            opacity: control.loading ? 1.0 : 0.0
            scale: control.loading ? 1.0 : 0.72
            visible: opacity > 0.01
            running: control.loading || opacity > 0.01
            indicatorColor: control._fgColor
            indicatorSize: control.controlSize === AU.ControlSize.Small ? 14 : (control.controlSize === AU.ControlSize.Large ? 18 : 16)

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 150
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
