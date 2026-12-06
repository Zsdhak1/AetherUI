pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.RangeSlider {
    id: control

    property int tone: AU.Tone.Primary
    property bool showTicks: false
    property bool showValueBubble: true
    property bool alwaysShowBubble: false
    property string valuePrefix: ""
    property string valueSuffix: ""
    property int decimals: 0
    property real minSpan: 0.0
    property var valueFormatter: null
    property int controlSize: AU.ControlSize.Standard

    readonly property bool springRunning: firstPosSpring.running
        || secondPosSpring.running
        || firstPressSpring.running
        || secondPressSpring.running
        || firstBubbleSpring.running
        || secondBubbleSpring.running
        || mergedBubbleSpring.running

    readonly property int _handleSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : (control.controlSize === AU.ControlSize.Large ? 22 : 18)
    readonly property real _baseTrackH: control.controlSize === AU.ControlSize.Small
        ? 4.0
        : (control.controlSize === AU.ControlSize.Large ? 6.0 : 5.0)
    readonly property real _trackH: control._baseTrackH
        + Math.max(firstPressSpring.value, secondPressSpring.value) * 1.5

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

    readonly property bool _discreteSnapActive: control.stepSize > 0
        && control.snapMode === T.RangeSlider.SnapAlways

    property bool _clampingSpan: false
    property int _lastActiveHandle: 1

    function _formatValue(val: real): string {
        const fmt = control.valueFormatter
        if (typeof fmt === "function")
            return String(fmt.call(control, val))
        return control.valuePrefix + val.toFixed(control.decimals) + control.valueSuffix
    }

    function _enforceMinSpan(changedFirst: bool): void {
        if (control._clampingSpan || control.minSpan <= 0.0)
            return
        const lo = Math.min(control.from, control.to)
        const hi = Math.max(control.from, control.to)
        const total = hi - lo
        if (total <= 0.0)
            return
        const span = Math.min(control.minSpan, total)
        control._clampingSpan = true
        if (control.to >= control.from) {
            if (control.second.value - control.first.value < span - 1e-6) {
                if (changedFirst) {
                    if (control.first.pressed) {
                        control.first.value = Math.max(lo, Math.min(hi - span, control.second.value - span))
                    } else {
                        const pushedSecond = Math.min(hi, control.first.value + span)
                        control.second.value = pushedSecond
                        if (pushedSecond - control.first.value < span - 1e-6)
                            control.first.value = Math.max(lo, pushedSecond - span)
                    }
                } else {
                    if (control.second.pressed) {
                        control.second.value = Math.min(hi, Math.max(lo + span, control.first.value + span))
                    } else {
                        const pushedFirst = Math.max(lo, control.second.value - span)
                        control.first.value = pushedFirst
                        if (control.second.value - pushedFirst < span - 1e-6)
                            control.second.value = Math.min(hi, pushedFirst + span)
                    }
                }
            }
        } else {
            if (control.first.value - control.second.value < span - 1e-6) {
                if (changedFirst) {
                    if (control.first.pressed) {
                        control.first.value = Math.min(hi, Math.max(lo + span, control.second.value + span))
                    } else {
                        const pushedSecond = Math.max(lo, control.first.value - span)
                        control.second.value = pushedSecond
                        if (control.first.value - pushedSecond < span - 1e-6)
                            control.first.value = Math.min(hi, pushedSecond + span)
                    }
                } else {
                    if (control.second.pressed) {
                        control.second.value = Math.max(lo, Math.min(hi - span, control.first.value - span))
                    } else {
                        const pushedFirst = Math.min(hi, control.second.value + span)
                        control.first.value = pushedFirst
                        if (pushedFirst - control.second.value < span - 1e-6)
                            control.second.value = Math.max(lo, pushedFirst - span)
                    }
                }
            }
        }
        control._clampingSpan = false
    }

    onMinSpanChanged: control._enforceMinSpan(false)
    Component.onCompleted: control._enforceMinSpan(false)

    Connections {
        target: control.first
        function onPressedChanged(): void {
            if (control.first.pressed)
                control._lastActiveHandle = 1
        }
        function onValueChanged(): void {
            control._enforceMinSpan(true)
        }
        function onMoved(): void {
            control._enforceMinSpan(true)
        }
    }

    Connections {
        target: control.second
        function onPressedChanged(): void {
            if (control.second.pressed)
                control._lastActiveHandle = 2
        }
        function onValueChanged(): void {
            control._enforceMinSpan(false)
        }
        function onMoved(): void {
            control._enforceMinSpan(false)
        }
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 0
    snapMode: control.stepSize > 0 ? T.RangeSlider.SnapAlways : T.RangeSlider.NoSnap
    implicitWidth: 220
    implicitHeight: Math.max(control.AU.ThemeScope.metrics.smallControlHeight, control._handleSize + 6)

    AU.SpringBehavior {
        id: firstPosSpring
        preset: "custom"
        stiffness: control.first.pressed
            ? (control._discreteSnapActive ? 1100.0 : 2400.0)
            : 820.0
        dampingRatio: control.first.pressed
            ? (control._discreteSnapActive ? 0.72 : 0.94)
            : 0.72
        targetValue: control.first.visualPosition
    }

    AU.SpringBehavior {
        id: secondPosSpring
        preset: "custom"
        stiffness: control.second.pressed
            ? (control._discreteSnapActive ? 1100.0 : 2400.0)
            : 820.0
        dampingRatio: control.second.pressed
            ? (control._discreteSnapActive ? 0.72 : 0.94)
            : 0.72
        targetValue: control.second.visualPosition
    }

    AU.SpringBehavior {
        id: firstPressSpring
        preset: "custom"
        stiffness: control.first.pressed ? 1500.0 : 900.0
        dampingRatio: control.first.pressed ? 0.62 : 0.60
        targetValue: (control.enabled && control.first.pressed) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: secondPressSpring
        preset: "custom"
        stiffness: control.second.pressed ? 1500.0 : 900.0
        dampingRatio: control.second.pressed ? 0.62 : 0.60
        targetValue: (control.enabled && control.second.pressed) ? 1.0 : 0.0
    }

    readonly property real _effFirstPos: Math.max(0.0, Math.min(1.0, firstPosSpring.value))
    readonly property real _effSecondPos: Math.max(0.0, Math.min(1.0, secondPosSpring.value))
    readonly property real _minEffPos: Math.min(control._effFirstPos, control._effSecondPos)
    readonly property real _maxEffPos: Math.max(control._effFirstPos, control._effSecondPos)

    readonly property real _firstVelNorm: AU.Theme.reduceMotion
        ? 0.0
        : Math.min(1.0, Math.abs(firstPosSpring.velocity) / 16.0)
    readonly property real _firstStretchX: 1.0 + control._firstVelNorm * 0.12
    readonly property real _firstSquashY: 1.0 - control._firstVelNorm * 0.06

    readonly property real _secondVelNorm: AU.Theme.reduceMotion
        ? 0.0
        : Math.min(1.0, Math.abs(secondPosSpring.velocity) / 16.0)
    readonly property real _secondStretchX: 1.0 + control._secondVelNorm * 0.12
    readonly property real _secondSquashY: 1.0 - control._secondVelNorm * 0.06

    readonly property real _travelWidth: Math.max(0.0, control.availableWidth - control._handleSize)
    readonly property real _firstCenterX: control.leftPadding + control._handleSize * 0.5 + control._effFirstPos * control._travelWidth
    readonly property real _secondCenterX: control.leftPadding + control._handleSize * 0.5 + control._effSecondPos * control._travelWidth
    readonly property real _handleDistancePx: Math.abs(control._secondCenterX - control._firstCenterX)
    readonly property bool _bubblesClose: control._handleDistancePx < 44.0

    readonly property bool _firstWantsBubble: control.showValueBubble
        && control.enabled
        && (control.alwaysShowBubble || control.first.pressed || control.visualFocus)
    readonly property bool _secondWantsBubble: control.showValueBubble
        && control.enabled
        && (control.alwaysShowBubble || control.second.pressed || control.visualFocus)
    readonly property bool _mergedBubbleActive: control._bubblesClose
        && (control._firstWantsBubble || control._secondWantsBubble)
    readonly property bool _firstBubbleActive: control._firstWantsBubble && !control._bubblesClose
    readonly property bool _secondBubbleActive: control._secondWantsBubble && !control._bubblesClose

    AU.SpringBehavior {
        id: firstBubbleSpring
        preset: "custom"
        stiffness: control._firstBubbleActive ? 920.0 : 1200.0
        dampingRatio: control._firstBubbleActive ? 0.64 : 0.85
        targetValue: control._firstBubbleActive ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: secondBubbleSpring
        preset: "custom"
        stiffness: control._secondBubbleActive ? 920.0 : 1200.0
        dampingRatio: control._secondBubbleActive ? 0.64 : 0.85
        targetValue: control._secondBubbleActive ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: mergedBubbleSpring
        preset: "custom"
        stiffness: control._mergedBubbleActive ? 920.0 : 1200.0
        dampingRatio: control._mergedBubbleActive ? 0.64 : 0.85
        targetValue: control._mergedBubbleActive ? 1.0 : 0.0
    }

    HoverHandler {
        cursorShape: control.enabled
            ? ((control.first.pressed || control.second.pressed) ? Qt.ClosedHandCursor : Qt.PointingHandCursor)
            : Qt.ArrowCursor
    }

    WheelHandler {
        enabled: control.enabled && control.activeFocus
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
            const targetSecond = control._lastActiveHandle === 2 || control.second.hovered
            if (targetSecond) {
                control.second.value = Math.max(lo, Math.min(hi, control.second.value + dir * sign * step))
                control._enforceMinSpan(false)
            } else {
                control.first.value = Math.max(lo, Math.min(hi, control.first.value + dir * sign * step))
                control._enforceMinSpan(true)
            }
            event.accepted = true
        }
    }

    background: Item {
        id: bgItem
        implicitWidth: 220
        implicitHeight: Math.max(24, control._handleSize + 6)

        Rectangle {
            id: trackBg
            objectName: "rangeSliderTrack"
            x: control.leftPadding + control._handleSize * 0.5
            y: (bgItem.height - trackBg.height) * 0.5
            width: Math.max(0, control.availableWidth - control._handleSize)
            height: control._trackH
            radius: trackBg.height * 0.5
            antialiasing: true
            color: control.enabled
                ? control.AU.ThemeScope.colors.surfaceContainerHighest
                : control.AU.ThemeScope.colors.surfaceContainer

            Rectangle {
                id: activeBar
                objectName: "rangeSliderActiveBar"
                x: control._minEffPos * trackBg.width
                y: 0
                width: Math.max(0, (control._maxEffPos - control._minEffPos) * trackBg.width)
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
                    readonly property bool isFilled: tickDot.ratio >= control._minEffPos - 0.001
                        && tickDot.ratio <= control._maxEffPos + 0.001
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

        // Centered merged capsule ("min – max") when thumbs come within 44px
        Item {
            id: mergedBubbleWrap
            z: 60
            readonly property real _midX: (control._firstCenterX + control._secondCenterX) * 0.5
            readonly property real _bubbleProg: Math.max(0.0, Math.min(1.0, mergedBubbleSpring.value))
            readonly property real _handleTopY: Math.round((bgItem.height - control._handleSize) * 0.5)
            x: Math.round(mergedBubbleWrap._midX - mergedBubble.width * 0.5)
            y: mergedBubbleWrap._handleTopY - mergedBubble.height - 10 + (1.0 - mergedBubbleWrap._bubbleProg) * 6.0
            width: mergedBubble.width
            height: mergedBubble.height
            opacity: mergedBubbleWrap._bubbleProg
            visible: mergedBubbleWrap.opacity > 0.01
            scale: 0.82 + mergedBubbleWrap._bubbleProg * 0.18
            transformOrigin: Item.Bottom

            AU.ElevationShadow {
                anchors.fill: mergedBubble
                elevation: 2
                radius: mergedBubble.radius
            }

            Rectangle {
                id: mergedBubbleArrow
                x: Math.round((mergedBubble.width - mergedBubbleArrow.width) * 0.5)
                y: mergedBubble.height - 3
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: mergedBubble.color
            }

            Rectangle {
                id: mergedBubble
                objectName: "rangeSliderMergedBubble"
                width: Math.max(46, mergedBubbleText.implicitWidth + 16)
                height: Math.max(22, mergedBubbleText.implicitHeight + 6)
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control.AU.ThemeScope.colors.inverseSurface

                AU.Text {
                    id: mergedBubbleText
                    anchors.centerIn: mergedBubble
                    typescale: "labelSmall"
                    tabularNumbers: true
                    color: control.AU.ThemeScope.colors.inverseOnSurface
                    readonly property real _loVal: Math.min(control.first.value, control.second.value)
                    readonly property real _hiVal: Math.max(control.first.value, control.second.value)
                    text: control._formatValue(mergedBubbleText._loVal) + " \u2013 " + control._formatValue(mergedBubbleText._hiVal)
                }
            }
        }
    }

    first.handle: Item {
        id: firstHandle
        objectName: "rangeSliderFirstHandle"
        z: control.first.pressed ? 5 : (control.first.hovered ? 4 : 2)
        x: control.leftPadding + control._effFirstPos * (control.availableWidth - firstHandle.width)
        y: Math.round((control.height - firstHandle.height) * 0.5)
        implicitWidth: control._handleSize
        implicitHeight: control._handleSize
        width: control._handleSize
        height: control._handleSize

        Item {
            anchors.centerIn: firstHandle
            width: control._handleSize + 12
            height: control._handleSize + 12

            AU.StateLayer {
                hovered: control.enabled && control.first.hovered
                pressed: control.enabled && control.first.pressed
                radius: (control._handleSize + 12) * 0.5
                stateColor: control._toneColor
            }
        }

        AU.ElevationShadow {
            x: firstThumb.x
            y: firstThumb.y
            width: firstThumb.width
            height: firstThumb.height
            elevation: !control.enabled ? 0 : (control.first.pressed ? 3 : 1)
            radius: firstThumb.radius
            transform: Scale {
                origin.x: firstThumb.width * 0.5
                origin.y: firstThumb.height * 0.5
                xScale: firstThumb.pressScale * control._firstStretchX
                yScale: firstThumb.pressScale * control._firstSquashY
            }
        }

        Rectangle {
            id: firstThumb
            z: 2
            readonly property real pressScale: control.enabled
                ? (1.0 + firstPressSpring.value * 0.22 + (!control.first.pressed && control.first.hovered ? 0.10 : 0.0))
                : 1.0

            anchors.fill: firstHandle
            radius: control._handleSize * 0.5
            antialiasing: true
            color: control._thumbFill
            border.width: control.first.pressed ? 2.5 : 2
            border.color: control.enabled
                ? control._toneColor
                : control.AU.ThemeScope.colors.outlineVariant

            transform: Scale {
                origin.x: firstThumb.width * 0.5
                origin.y: firstThumb.height * 0.5
                xScale: firstThumb.pressScale * control._firstStretchX
                yScale: firstThumb.pressScale * control._firstSquashY
            }

            AU.FocusRing {
                active: control.visualFocus
                tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
                targetRadius: firstThumb.radius
                gap: control.AU.ThemeScope.metrics.focusRingGap
                ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
            }
        }

        Item {
            id: firstBubbleWrap
            z: 50
            readonly property real _prog: Math.max(0.0, Math.min(1.0, firstBubbleSpring.value))
            x: Math.round((firstHandle.width - firstBubble.width) * 0.5)
            y: -firstBubble.height - 10 + (1.0 - firstBubbleWrap._prog) * 6.0
            width: firstBubble.width
            height: firstBubble.height
            opacity: firstBubbleWrap._prog
            visible: firstBubbleWrap.opacity > 0.01
            scale: 0.82 + firstBubbleWrap._prog * 0.18
            transformOrigin: Item.Bottom

            AU.ElevationShadow {
                anchors.fill: firstBubble
                elevation: 2
                radius: firstBubble.radius
            }

            Rectangle {
                id: firstBubbleArrow
                x: Math.round((firstBubble.width - firstBubbleArrow.width) * 0.5)
                y: firstBubble.height - 3
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: firstBubble.color
            }

            Rectangle {
                id: firstBubble
                objectName: "rangeSliderFirstBubble"
                width: Math.max(30, firstBubbleText.implicitWidth + 14)
                height: Math.max(22, firstBubbleText.implicitHeight + 6)
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control.AU.ThemeScope.colors.inverseSurface

                AU.Text {
                    id: firstBubbleText
                    anchors.centerIn: firstBubble
                    typescale: "labelSmall"
                    tabularNumbers: true
                    color: control.AU.ThemeScope.colors.inverseOnSurface
                    text: control._formatValue(control.first.value)
                }
            }
        }
    }

    second.handle: Item {
        id: secondHandle
        objectName: "rangeSliderSecondHandle"
        z: control.second.pressed ? 5 : (control.second.hovered ? 4 : 3)
        x: control.leftPadding + control._effSecondPos * (control.availableWidth - secondHandle.width)
        y: Math.round((control.height - secondHandle.height) * 0.5)
        implicitWidth: control._handleSize
        implicitHeight: control._handleSize
        width: control._handleSize
        height: control._handleSize

        Item {
            anchors.centerIn: secondHandle
            width: control._handleSize + 12
            height: control._handleSize + 12

            AU.StateLayer {
                hovered: control.enabled && control.second.hovered
                pressed: control.enabled && control.second.pressed
                radius: (control._handleSize + 12) * 0.5
                stateColor: control._toneColor
            }
        }

        AU.ElevationShadow {
            x: secondThumb.x
            y: secondThumb.y
            width: secondThumb.width
            height: secondThumb.height
            elevation: !control.enabled ? 0 : (control.second.pressed ? 3 : 1)
            radius: secondThumb.radius
            transform: Scale {
                origin.x: secondThumb.width * 0.5
                origin.y: secondThumb.height * 0.5
                xScale: secondThumb.pressScale * control._secondStretchX
                yScale: secondThumb.pressScale * control._secondSquashY
            }
        }

        Rectangle {
            id: secondThumb
            z: 2
            readonly property real pressScale: control.enabled
                ? (1.0 + secondPressSpring.value * 0.22 + (!control.second.pressed && control.second.hovered ? 0.10 : 0.0))
                : 1.0

            anchors.fill: secondHandle
            radius: control._handleSize * 0.5
            antialiasing: true
            color: control._thumbFill
            border.width: control.second.pressed ? 2.5 : 2
            border.color: control.enabled
                ? control._toneColor
                : control.AU.ThemeScope.colors.outlineVariant

            transform: Scale {
                origin.x: secondThumb.width * 0.5
                origin.y: secondThumb.height * 0.5
                xScale: secondThumb.pressScale * control._secondStretchX
                yScale: secondThumb.pressScale * control._secondSquashY
            }

            AU.FocusRing {
                active: control.visualFocus
                tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
                targetRadius: secondThumb.radius
                gap: control.AU.ThemeScope.metrics.focusRingGap
                ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
            }
        }

        Item {
            id: secondBubbleWrap
            z: 50
            readonly property real _prog: Math.max(0.0, Math.min(1.0, secondBubbleSpring.value))
            x: Math.round((secondHandle.width - secondBubble.width) * 0.5)
            y: -secondBubble.height - 10 + (1.0 - secondBubbleWrap._prog) * 6.0
            width: secondBubble.width
            height: secondBubble.height
            opacity: secondBubbleWrap._prog
            visible: secondBubbleWrap.opacity > 0.01
            scale: 0.82 + secondBubbleWrap._prog * 0.18
            transformOrigin: Item.Bottom

            AU.ElevationShadow {
                anchors.fill: secondBubble
                elevation: 2
                radius: secondBubble.radius
            }

            Rectangle {
                id: secondBubbleArrow
                x: Math.round((secondBubble.width - secondBubbleArrow.width) * 0.5)
                y: secondBubble.height - 3
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: secondBubble.color
            }

            Rectangle {
                id: secondBubble
                objectName: "rangeSliderSecondBubble"
                width: Math.max(30, secondBubbleText.implicitWidth + 14)
                height: Math.max(22, secondBubbleText.implicitHeight + 6)
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control.AU.ThemeScope.colors.inverseSurface

                AU.Text {
                    id: secondBubbleText
                    anchors.centerIn: secondBubble
                    typescale: "labelSmall"
                    tabularNumbers: true
                    color: control.AU.ThemeScope.colors.inverseOnSurface
                    text: control._formatValue(control.second.value)
                }
            }
        }
    }
}
