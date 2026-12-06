pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Button {
    id: control

    property int variant: AU.ButtonVariant.Filled
    property int tone: AU.Tone.Primary
    property int controlSize: AU.ControlSize.Large
    property real heroSize: -1
    property int shape: AU.ExpressiveShapeType.Circle
    property int activeShape: AU.ExpressiveShapeType.Cookie9
    property int pressedShape: -1
    property bool running: false
    property bool spinWhenActive: true
    property real spinDegreesPerSecond: 24.0
    property bool pulseWhenActive: false
    property bool glowEnabled: true
    property real glowRadius: -1
    property real glowOpacity: -1
    property color customGlowColor: "transparent"
    property int iconName: AU.IconName.PlayArrow
    property int activeIconName: AU.IconName.Pause
    property bool iconFilled: true
    property int iconSize: -1
    property bool loading: false
    property bool magneticHover: true
    property alias badgeData: badgeSlot.data

    readonly property bool _isActive: control.running || control.checked
    readonly property bool _isPressed: control.down && control.enabled && !control.loading
    readonly property bool _isHovered: control.hovered && !AU.Theme.hoverSuppressed && control.enabled && !control.loading

    readonly property int currentShape: {
        if (control._isPressed && control.pressedShape >= 0)
            return control.pressedShape
        return control._isActive ? control.activeShape : control.shape
    }

    readonly property real visualScale: scaleSpring.value
    readonly property real visualOffsetX: magXSpring.value
    readonly property real visualOffsetY: control._offsetY + magYSpring.value
    readonly property real shapeRotationValue: shapeSurface.effectiveRotation
    readonly property bool springRunning: scaleSpring.running
        || iconPopSpring.running
        || magXSpring.running
        || magYSpring.running
        || shapeSurface.springRunning

    readonly property real _densityScale: control.AU.ThemeScope.metrics.controlHeight / 34.0
    readonly property int _baseHeroSize: control.heroSize > 0
        ? Math.round(control.heroSize)
        : Math.round((control.controlSize === AU.ControlSize.Small ? 44
            : (control.controlSize === AU.ControlSize.Large ? 72 : 56)) * control._densityScale)
    readonly property real _minDim: Math.min(
        control.width > 0 ? control.width : control._baseHeroSize,
        control.height > 0 ? control.height : control._baseHeroSize
    )
    readonly property int _effectiveIconSize: control.iconSize > 0
        ? control.iconSize
        : Math.max(16, Math.round(control._minDim * 0.40))
    readonly property int _resolvedIconName: (control._isActive && control.activeIconName !== AU.IconName.None)
        ? control.activeIconName
        : control.iconName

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

    readonly property color _toneTextFg: control.tone === AU.Tone.Neutral
        ? control.AU.ThemeScope.colors.onSurface
        : control._toneBase

    readonly property color _bgColor: !control.enabled
        ? ((control.variant === AU.ButtonVariant.Outlined || control.variant === AU.ButtonVariant.Text)
            ? "transparent"
            : control.AU.ThemeScope.colors.surfaceContainerHighest)
        : (control.variant === AU.ButtonVariant.Filled ? control._toneBase
        : (control.variant === AU.ButtonVariant.Tonal ? control._toneContainer
        : (control.variant === AU.ButtonVariant.Elevated ? control.AU.ThemeScope.colors.surfaceContainerLow
        : "transparent")))

    readonly property color _fgColor: !control.enabled
        ? control.AU.ThemeScope.colors.onSurfaceVariant
        : (control.variant === AU.ButtonVariant.Filled ? control._toneOnBase
        : (control.variant === AU.ButtonVariant.Tonal ? control._toneOnContainer
        : control._toneTextFg))

    readonly property color _borderColor: control.variant !== AU.ButtonVariant.Outlined
        ? "transparent"
        : (!control.enabled
            ? control.AU.ThemeScope.colors.outlineVariant
            : (control._isHovered || control._isPressed
                ? (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.onSurfaceVariant : control._toneBase)
                : (control.tone === AU.Tone.Neutral ? control.AU.ThemeScope.colors.outline : control._toneBase)))

    readonly property bool _effectiveGlowEnabled: control.enabled
        && control.glowEnabled
        && control.variant !== AU.ButtonVariant.Text
        && control.variant !== AU.ButtonVariant.Outlined

    readonly property color _effectiveGlowColor: control.customGlowColor.a > 0.01
        ? control.customGlowColor
        : control._toneBase

    readonly property real _effectiveGlowRadius: control.glowRadius >= 0
        ? control.glowRadius
        : Math.max(12.0, Math.round(control._minDim * 0.24))

    property real _pulsePhase: 0.0
    readonly property real _pulseWave: (control.pulseWhenActive && control._isActive && !AU.Theme.reduceMotion)
        ? (0.88 + 0.16 * Math.sin(control._pulsePhase))
        : 1.0

    readonly property real _baseGlowOpacity: control.glowOpacity >= 0
        ? control.glowOpacity
        : (control.AU.ThemeScope.effectiveDark
            ? (control._isActive ? 0.50 : 0.30)
            : (control._isActive ? 0.36 : 0.22))

    readonly property real _effectiveGlowOpacity: Math.max(
        0.0,
        Math.min(1.0,
            control._baseGlowOpacity
            * (control._isPressed ? 0.72 : (control._isHovered ? 1.15 : 1.0))
            * control._pulseWave
        )
    )

    readonly property color _overlayTint: control._isPressed
        ? Qt.rgba(0.0, 0.0, 0.0, 1.0)
        : (control.variant === AU.ButtonVariant.Filled
            ? Qt.rgba(1.0, 1.0, 1.0, 1.0)
            : control._fgColor)

    readonly property real _overlayStrength: !control.enabled
        ? 0.0
        : (control._isPressed
            ? (control.variant === AU.ButtonVariant.Filled ? 0.20 : 0.12)
            : (control._isHovered
                ? (control.variant === AU.ButtonVariant.Filled ? 0.12 : 0.08)
                : (control.variant === AU.ButtonVariant.Text && control._isActive ? 0.08 : 0.0)))

    property real _offsetY: control._isPressed
        ? 2.0
        : (control._isHovered ? -1.5 : 0.0)

    Behavior on _offsetY {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: control._isPressed ? 30 : 140
            easing.type: Easing.OutCubic
        }
    }

    on_ResolvedIconNameChanged: {
        if (!AU.Theme.reduceMotion && control.visible) {
            iconPopSpring.snapTo(0.72)
            iconPopSpring.solver.target = 1.0
        } else {
            iconPopSpring.snapTo(1.0)
        }
    }

    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: control._isPressed ? 11000.0 : (control._isHovered ? 1100.0 : 950.0)
        dampingRatio: control._isPressed ? 1.0 : (control._isHovered ? 0.72 : 0.62)
        targetValue: control._isPressed
            ? 0.90
            : (control._isHovered ? 1.055 : 1.0)
    }

    AU.SpringBehavior {
        id: iconPopSpring
        preset: "custom"
        stiffness: 780.0
        dampingRatio: 0.56
        targetValue: 1.0
    }

    readonly property bool _magActive: control.magneticHover && !AU.Theme.reduceMotion && !AU.Theme.hoverSuppressed && pointerTracker.hovered && control.enabled && !control.loading
    readonly property real _normPtrX: control.width > 0
        ? Math.max(-1.0, Math.min(1.0, (pointerTracker.point.position.x - control.width * 0.5) / (control.width * 0.5)))
        : 0.0
    readonly property real _normPtrY: control.height > 0
        ? Math.max(-1.0, Math.min(1.0, (pointerTracker.point.position.y - control.height * 0.5) / (control.height * 0.5)))
        : 0.0
    readonly property real _magRange: control.variant === AU.ButtonVariant.Text ? 2.4 : 4.2
    readonly property real _magPressDamp: control._isPressed ? 0.45 : 1.0

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normPtrX * control._magRange * control._magPressDamp) : 0.0
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normPtrY * control._magRange * control._magPressDamp) : 0.0
    }

    FrameAnimation {
        id: pulseTicker
        running: control.pulseWhenActive && control._isActive && control.enabled && !AU.Theme.reduceMotion && control.visible && control.AU.ViewportActivity.active
        onTriggered: {
            const dt = Math.min(frameTime, 0.05)
            control._pulsePhase = (control._pulsePhase + dt * 2.4) % (Math.PI * 2.0)
        }
    }

    implicitWidth: control._baseHeroSize
    implicitHeight: control._baseHeroSize
    padding: 0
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

        AU.ExpressiveShape {
            id: shapeSurface
            anchors.fill: bgRoot
            shape: control.currentShape
            fillColor: control._bgColor
            strokeColor: control._borderColor
            strokeWidth: control.variant === AU.ButtonVariant.Outlined ? control.AU.ThemeScope.metrics.focusRingWidth * 0.5 : 0.0
            glowEnabled: control._effectiveGlowEnabled
            glowColor: control._effectiveGlowColor
            glowRadius: control._effectiveGlowRadius
            glowOpacity: control._effectiveGlowOpacity
            overlayColor: control._overlayTint
            overlayOpacity: control._overlayStrength
            topSpecularEnabled: control.enabled && (control.variant === AU.ButtonVariant.Filled || control.variant === AU.ButtonVariant.Tonal || control.variant === AU.ButtonVariant.Elevated)
            topSpecularOpacity: control._isPressed ? 0.08 : (control._isHovered ? 0.95 : 0.65)
            amplitudeScale: (control._isPressed && control.pressedShape < 0) ? 0.78 : 1.0
            spinning: control.enabled && control._isActive && control.spinWhenActive
            spinDegreesPerSecond: control.spinDegreesPerSecond
            scale: scaleSpring.value
            transform: Translate {
                x: magXSpring.value
                y: control._offsetY + magYSpring.value
            }
        }

        // Organic outer focus ring following active silhouette and rotation
        AU.ExpressiveShape {
            id: organicFocusRing
            anchors.fill: bgRoot
            anchors.margins: -(control.AU.ThemeScope.metrics.focusRingGap + control.AU.ThemeScope.metrics.focusRingWidth)
            shape: control.currentShape
            shapeRotation: shapeSurface.effectiveRotation
            morphEnabled: true
            fillColor: "transparent"
            strokeColor: control.tone === AU.Tone.Danger
                ? control.AU.ThemeScope.colors.danger
                : control.AU.ThemeScope.colors.primary
            strokeWidth: control.AU.ThemeScope.metrics.focusRingWidth
            glowEnabled: false
            opacity: control.visualFocus ? 1.0 : 0.0
            visible: opacity > 0.005
            z: 100
            scale: scaleSpring.value
            transform: Translate {
                x: magXSpring.value
                y: control._offsetY + magYSpring.value
            }

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    contentItem: Item {
        id: contentHost
        implicitWidth: control._effectiveIconSize
        implicitHeight: control._effectiveIconSize
        scale: scaleSpring.value * iconPopSpring.value
        transform: Translate {
            x: magXSpring.value * 1.35
            y: control._offsetY + magYSpring.value * 1.35
        }

        AU.Icon {
            anchors.centerIn: contentHost
            name: control._resolvedIconName
            filled: control.iconFilled
            size: control._effectiveIconSize
            color: control._fgColor
            opacity: control.loading ? 0.0 : (control._isPressed ? 0.82 : 1.0)

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: control._isPressed ? 30 : 130
                    easing.type: Easing.OutCubic
                }
            }
        }

        AU.BusyIndicator {
            anchors.centerIn: contentHost
            visible: opacity > 0.01
            opacity: control.loading ? 1.0 : 0.0
            scale: control.loading ? 1.0 : 0.72
            running: control.loading || opacity > 0.01
            indicatorColor: control._fgColor
            indicatorSize: Math.max(16, Math.round(control._effectiveIconSize * 0.85))

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
            Behavior on scale {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
        }
    }

    Item {
        id: badgeSlot
        anchors.fill: parent
        z: 110
        scale: scaleSpring.value
        transform: Translate {
            x: magXSpring.value * 1.45
            y: control._offsetY + magYSpring.value * 1.45
        }
    }
}
