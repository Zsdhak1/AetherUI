pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Slider {
    id: control

    property int tone: AU.Tone.Primary
    property bool showTicks: false
    property bool showValueBubble: true
    property int valueDecimals: 0
    property bool centered: false
    property string valuePrefix: ""
    property string valueSuffix: ""
    property bool alwaysShowBubble: false
    property bool resetOnDoubleClick: false
    property real defaultValue: 0.0
    property int controlSize: AU.ControlSize.Standard

    readonly property bool springRunning: posSpring.running
        || pressSpring.running
        || bubbleSpring.running

    readonly property int _handleSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : (control.controlSize === AU.ControlSize.Large ? 22 : 18)
    readonly property real _baseTrackH: control.controlSize === AU.ControlSize.Small
        ? 4.0
        : (control.controlSize === AU.ControlSize.Large ? 6.0 : 5.0)
    readonly property real _trackH: control._baseTrackH + pressSpring.value * 1.5

    readonly property bool _bubbleActive: control.showValueBubble
        && control.enabled
        && (control.alwaysShowBubble || control.pressed || control.visualFocus)

    readonly property color _toneColor: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.secondary
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _onToneColor: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfo
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccess
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDanger
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.onSecondary
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.onPrimary
        }
    }

    readonly property color _thumbFill: !control.enabled
        ? control.AU.ThemeScope.colors.surfaceContainerLow
        : (control.AU.ThemeScope.effectiveDark
            ? control.AU.ThemeScope.colors.onSurface
            : control.AU.ThemeScope.colors.surfaceContainerLowest)

    readonly property real _range: Math.abs(control.to - control.from)
    readonly property int _rawStepCount: (control.stepSize > 0 && control._range > 0)
        ? Math.floor(control._range / control.stepSize + 0.0001) + 1
        : 0
    readonly property int _tickCount: (control.showTicks && control.stepSize > 0 && control._rawStepCount > 1)
        ? Math.min(25, control._rawStepCount)
        : 0

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 0
    snapMode: control.stepSize > 0 ? T.Slider.SnapAlways : T.Slider.NoSnap
    implicitWidth: 200
    implicitHeight: Math.max(control.AU.ThemeScope.metrics.smallControlHeight, control._handleSize + 6)

    readonly property bool _discreteSnapActive: control.stepSize > 0
        && control.snapMode === T.Slider.SnapAlways

    AU.SpringBehavior {
        id: posSpring
        preset: "custom"
        stiffness: control.pressed
            ? (control._discreteSnapActive ? 1100.0 : 2400.0)
            : 820.0
        dampingRatio: control.pressed
            ? (control._discreteSnapActive ? 0.72 : 0.94)
            : 0.72
        targetValue: control.visualPosition
    }

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: control.pressed ? 1500.0 : 900.0
        dampingRatio: control.pressed ? 0.62 : 0.60
        targetValue: (control.enabled && control.pressed) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: bubbleSpring
        preset: "custom"
        stiffness: control._bubbleActive ? 920.0 : 1200.0
        dampingRatio: control._bubbleActive ? 0.64 : 0.85
        targetValue: control._bubbleActive ? 1.0 : 0.0
    }

    readonly property real _effPos: Math.max(0.0, Math.min(1.0, posSpring.value))
    readonly property real _velNorm: AU.Theme.reduceMotion
        ? 0.0
        : Math.min(1.0, Math.abs(posSpring.velocity) / 16.0)
    readonly property real _stretchX: 1.0 + control._velNorm * 0.12
    readonly property real _squashY: 1.0 - control._velNorm * 0.06

    property double _lastClickReleaseMs: 0.0
    property real _lastClickPos: -1.0
    property bool _pendingReset: false
    property real _pressStartPos: 0.0

    onPressedChanged: {
        if (control.pressed) {
            const now = Date.now()
            control._pressStartPos = control.visualPosition
            if (control.enabled
                    && control.resetOnDoubleClick
                    && control._lastClickReleaseMs > 0.0
                    && (now - control._lastClickReleaseMs) < 380.0
                    && Math.abs(control.visualPosition - control._lastClickPos) < 0.05) {
                control._pendingReset = true
                control._lastClickReleaseMs = 0.0
            } else {
                control._pendingReset = false
            }
        } else {
            const moved = Math.abs(control.visualPosition - control._pressStartPos)
            if (control._pendingReset) {
                control._pendingReset = false
                if (control.enabled && control.resetOnDoubleClick && moved < 0.03) {
                    control.value = control.defaultValue
                    control.moved()
                }
            } else if (control.enabled && control.resetOnDoubleClick) {
                control._lastClickReleaseMs = Date.now()
                control._lastClickPos = control.visualPosition
            } else {
                control._lastClickReleaseMs = 0.0
            }
        }
    }

    Keys.onPressed: (event) => {
        if (!control.enabled)
            return
        if (event.key === Qt.Key_Home) {
            event.accepted = true
            control.value = control.from
            control.moved()
        } else if (event.key === Qt.Key_End) {
            event.accepted = true
            control.value = control.to
            control.moved()
        }
    }

    HoverHandler {
        cursorShape: control.enabled
            ? (control.pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor)
            : Qt.ArrowCursor
    }

    WheelHandler {
        enabled: control.enabled && !control.wheelEnabled && control.activeFocus
        onWheel: (event) => {
            const deltaSteps = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x
            if (deltaSteps === 0)
                return
            const step = control.stepSize > 0
                ? control.stepSize
                : (control._range > 0 ? control._range * 0.02 : 0.0)
            if (step <= 0)
                return
            const dir = deltaSteps > 0 ? 1 : -1
            const lo = Math.min(control.from, control.to)
            const hi = Math.max(control.from, control.to)
            const sign = control.to >= control.from ? 1 : -1
            control.value = Math.max(lo, Math.min(hi, control.value + dir * sign * step))
            control.moved()
            event.accepted = true
        }
    }

    background: Item {
        id: bgItem
        implicitWidth: 200
        implicitHeight: Math.max(24, control._handleSize + 6)

        Rectangle {
            id: trackBg
            objectName: "sliderTrack"
            x: control.leftPadding + handleItem.width * 0.5
            y: (bgItem.height - trackBg.height) * 0.5
            width: Math.max(0, control.availableWidth - handleItem.width)
            height: control._trackH
            radius: trackBg.height * 0.5
            antialiasing: true
            color: control.enabled
                ? control.AU.ThemeScope.colors.surfaceContainerHighest
                : control.AU.ThemeScope.colors.surfaceContainer

            // Center origin notch for bipolar sliders
            Rectangle {
                visible: control.centered && trackBg.width > 12
                x: Math.round(trackBg.width * 0.5 - 1)
                y: Math.round((trackBg.height - height) * 0.5)
                width: 2
                height: trackBg.height + 4
                radius: 1
                color: control.enabled
                    ? control.AU.ThemeScope.colors.outline
                    : control.AU.ThemeScope.colors.outlineVariant
            }

            Rectangle {
                id: activeFill
                objectName: "sliderActiveFill"
                x: control.centered
                    ? Math.min(0.5, control._effPos) * trackBg.width
                    : 0.0
                y: 0
                width: Math.max(
                    0,
                    Math.min(
                        trackBg.width,
                        (control.centered
                            ? Math.abs(control._effPos - 0.5)
                            : control._effPos) * trackBg.width
                    )
                )
                height: trackBg.height
                radius: trackBg.radius
                color: control.enabled
                    ? control._toneColor
                    : control.AU.ThemeScope.colors.outlineVariant
            }

            Repeater {
                id: tickRepeater
                model: control._tickCount
                delegate: Rectangle {
                    id: tickDot
                    required property int index
                    readonly property real ratio: control._tickCount > 1
                        ? tickDot.index / (control._tickCount - 1)
                        : 0.0
                    readonly property bool isFilled: control.centered
                        ? (tickDot.ratio >= Math.min(0.5, control._effPos) - 0.001
                            && tickDot.ratio <= Math.max(0.5, control._effPos) + 0.001)
                        : (tickDot.ratio <= control._effPos + 0.001)
                    width: 3
                    height: 3
                    radius: 1.5
                    x: Math.round(tickDot.ratio * (trackBg.width - tickDot.width))
                    y: Math.round((trackBg.height - tickDot.height) * 0.5)
                    color: tickDot.isFilled
                        ? control._onToneColor
                        : control.AU.ThemeScope.colors.onSurfaceVariant
                    opacity: control.enabled ? 0.72 : 0.35
                }
            }
        }
    }

    handle: Item {
        id: handleItem
        x: control.leftPadding + control._effPos * (control.availableWidth - handleItem.width)
        y: Math.round((control.height - handleItem.height) * 0.5)
        implicitWidth: control._handleSize
        implicitHeight: control._handleSize
        width: control._handleSize
        height: control._handleSize

        Item {
            anchors.centerIn: handleItem
            width: control._handleSize + 12
            height: control._handleSize + 12

            AU.StateLayer {
                hovered: control.enabled && control.hovered
                pressed: control.enabled && control.pressed
                radius: (control._handleSize + 12) * 0.5
                stateColor: control._toneColor
            }
        }

        AU.ElevationShadow {
            id: thumbShadow
            z: 1
            x: thumbVisual.x
            y: thumbVisual.y
            width: thumbVisual.width
            height: thumbVisual.height
            elevation: !control.enabled ? 0 : (control.pressed ? 3 : 1)
            radius: thumbVisual.radius
            transform: Scale {
                origin.x: thumbVisual.width * 0.5
                origin.y: thumbVisual.height * 0.5
                xScale: thumbVisual.pressScale * control._stretchX
                yScale: thumbVisual.pressScale * control._squashY
            }
        }

        Rectangle {
            id: thumbVisual
            z: 2
            objectName: "sliderThumb"
            readonly property real pressScale: control.enabled
                ? (1.0 + pressSpring.value * 0.22 + (!control.pressed && control.hovered ? 0.10 : 0.0))
                : 1.0

            anchors.fill: handleItem
            radius: control._handleSize * 0.5
            antialiasing: true
            color: control._thumbFill
            border.width: control.pressed ? 2.5 : 2
            border.color: control.enabled
                ? control._toneColor
                : control.AU.ThemeScope.colors.outlineVariant

            transform: Scale {
                origin.x: thumbVisual.width * 0.5
                origin.y: thumbVisual.height * 0.5
                xScale: thumbVisual.pressScale * control._stretchX
                yScale: thumbVisual.pressScale * control._squashY
            }

            AU.FocusRing {
                id: focusRing
                active: control.visualFocus
                tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
                targetRadius: thumbVisual.radius
                gap: control.AU.ThemeScope.metrics.focusRingGap
                ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
            }
        }

        Item {
            id: valueBubbleWrap
            z: 50
            x: Math.round((handleItem.width - valueBubble.width) * 0.5)
            y: -valueBubble.height - 10 + (1.0 - bubbleSpring.value) * 6.0
            width: valueBubble.width
            height: valueBubble.height
            opacity: Math.max(0.0, Math.min(1.0, bubbleSpring.value))
            visible: valueBubbleWrap.opacity > 0.01
            scale: 0.82 + bubbleSpring.value * 0.18
            transformOrigin: Item.Bottom

            AU.ElevationShadow {
                anchors.fill: valueBubble
                elevation: 2
                radius: valueBubble.radius
            }

            Rectangle {
                id: bubbleArrow
                x: Math.round((valueBubble.width - bubbleArrow.width) * 0.5)
                y: valueBubble.height - 3
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: valueBubble.color
            }

            Rectangle {
                id: valueBubble
                objectName: "sliderValueBubble"
                width: Math.max(30, bubbleText.implicitWidth + 14)
                height: Math.max(22, bubbleText.implicitHeight + 6)
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control.AU.ThemeScope.colors.inverseSurface

                AU.Text {
                    id: bubbleText
                    objectName: "sliderValueBubbleText"
                    anchors.centerIn: valueBubble
                    typescale: "labelSmall"
                    tabularNumbers: true
                    color: control.AU.ThemeScope.colors.inverseOnSurface
                    text: control.valuePrefix + control.value.toFixed(control.valueDecimals) + control.valueSuffix
                }
            }
        }
    }
}
