pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property real value: 0.0
    property real from: 0.0
    property real to: 100.0
    property real stepSize: 0.1
    property int decimals: 2
    property string prefix: ""
    property string suffix: ""
    property bool editable: true
    property bool wrap: false
    property bool scrubbable: true
    property real shiftMultiplier: 10.0
    property real ctrlMultiplier: 0.1
    property bool allowExpressions: true
    property int controlSize: AU.ControlSize.Standard
    property bool invalid: false
    property bool pill: false
    property bool monospace: false
    property bool tabularNumbers: true

    signal valueModified(real value)

    property real _shakeX: 0.0
    property bool _initialized: false
    property real _lastValue: 0.0
    property bool _scrubbing: false
    property real _scrubLastX: 0.0
    property real _scrubAccumPx: 0.0
    property bool _repeatDirectionUp: true
    property bool _repeatPrimed: false

    readonly property bool _focused: control.activeFocus || valueInput.activeFocus
    readonly property real _minVal: Math.min(control.from, control.to)
    readonly property real _maxVal: Math.max(control.from, control.to)
    readonly property string displayText: helper.formatValue(control.value, control.decimals, false)

    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return control.AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return control.AU.ThemeScope.metrics.controlHeight + 6
        return control.AU.ThemeScope.metrics.controlHeight
    }

    readonly property int _btnWidth: Math.max(22, control._targetHeight - 2)
    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small ? 14 : 16
    readonly property bool _downEnabled: control.enabled
        && (control.wrap || control.value > control._minVal + 1e-12)
    readonly property bool _upEnabled: control.enabled
        && (control.wrap || control.value < control._maxVal - 1e-12)
    readonly property bool _hasPrefix: control.prefix.length > 0
    readonly property bool _hasSuffix: control.suffix.length > 0
    readonly property bool springRunning: focusExpandSpring.running
        || downPressSpring.running
        || upPressSpring.running
        || valueKickSpring.running
        || scrubGrabSpring.running
        || shakeAnim.running

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    function _clampAndRound(raw: real): real {
        return helper.stepValue(raw, 0.0, 0.0, control.decimals, control.from, control.to, false)
    }

    function _modifierFactor(modifiers: int): real {
        let mult = 1.0
        if (modifiers & Qt.ShiftModifier)
            mult *= control.shiftMultiplier
        if (modifiers & Qt.ControlModifier)
            mult *= control.ctrlMultiplier
        return mult
    }

    function _applyStep(signedFactor: real, emitModified: bool): void {
        if (!control.enabled)
            return
        const next = helper.stepValue(
            control.value,
            control.stepSize,
            signedFactor,
            control.decimals,
            control.from,
            control.to,
            control.wrap
        )
        const changed = next !== control.value
        if (changed) {
            control.value = next
            if (emitModified) {
                control.valueModified(control.value)
            }
        }
        valueInput.text = control.displayText
    }

    function increase(factor: real): void {
        const eff = (factor !== undefined && !isNaN(factor)) ? factor : 1.0
        control._applyStep(eff, false)
    }

    function decrease(factor: real): void {
        const eff = (factor !== undefined && !isNaN(factor)) ? factor : 1.0
        control._applyStep(-eff, false)
    }

    function _userStep(signedFactor: real): void {
        control._applyStep(signedFactor, true)
    }

    function _commitInput(shakeOnInvalid: bool): void {
        const parsed = helper.parseInput(valueInput.text, control.allowExpressions)
        if (parsed.ok) {
            const next = control._clampAndRound(Number(parsed.value))
            const changed = next !== control.value
            if (changed) {
                control.value = next
                control.valueModified(control.value)
            }
            valueInput.text = control.displayText
        } else {
            if (shakeOnInvalid && valueInput.text.trim().length > 0) {
                control.shake()
            }
            valueInput.text = control.displayText
        }
    }

    function _commitIfDirty(): void {
        if (valueInput.activeFocus && valueInput.text !== control.displayText) {
            control._commitInput(false)
        }
    }

    function _beginScrub(sourceItem: Item, localX: real): void {
        control._commitIfDirty()
        control.forceActiveFocus(Qt.MouseFocusReason)
        control._scrubbing = true
        control._scrubLastX = sourceItem.mapToItem(control, localX, 0).x
        control._scrubAccumPx = 0.0
    }

    function _updateScrub(sourceItem: Item, localX: real, modifiers: int): void {
        if (!control._scrubbing)
            return
        const curX = sourceItem.mapToItem(control, localX, 0).x
        const dx = curX - control._scrubLastX
        control._scrubLastX = curX
        control._scrubAccumPx += dx
        const pxPerStep = 4.0
        if (Math.abs(control._scrubAccumPx) >= pxPerStep) {
            const steps = Math.trunc(control._scrubAccumPx / pxPerStep)
            control._scrubAccumPx -= steps * pxPerStep
            control._userStep(steps * control._modifierFactor(modifiers))
        }
    }

    function _endScrub(): void {
        control._scrubbing = false
        control._scrubAccumPx = 0.0
    }

    AU.DoubleSpinHelper {
        id: helper
    }

    AU.SpringBehavior {
        id: focusExpandSpring
        preset: "custom"
        stiffness: control._focused ? 520.0 : 560.0
        dampingRatio: control._focused ? 0.42 : 0.52
        targetValue: (control.enabled && control._focused) ? 1.0 : 0.0
    }

    readonly property real _focusExpand: focusExpandSpring.value * 2.0

    on_FocusedChanged: {
        if (control.enabled && control._focused && !AU.Theme.reduceMotion) {
            focusExpandSpring.solver.velocity = Math.max(focusExpandSpring.solver.velocity, 12.0)
        }
    }

    AU.SpringBehavior {
        id: downPressSpring
        preset: "custom"
        stiffness: (downMouse.pressed && control._downEnabled) ? 1600.0 : 760.0
        dampingRatio: (downMouse.pressed && control._downEnabled) ? 0.72 : 0.48
        targetValue: (downMouse.pressed && control._downEnabled) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: upPressSpring
        preset: "custom"
        stiffness: (upMouse.pressed && control._upEnabled) ? 1600.0 : 760.0
        dampingRatio: (upMouse.pressed && control._upEnabled) ? 0.72 : 0.48
        targetValue: (upMouse.pressed && control._upEnabled) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: valueKickSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.46
        targetValue: 0.0
    }

    AU.SpringBehavior {
        id: scrubGrabSpring
        preset: "custom"
        stiffness: control._scrubbing ? 1600.0 : 950.0
        dampingRatio: control._scrubbing ? 0.66 : 0.64
        targetValue: (control.enabled && control._scrubbing) ? 1.0 : 0.0
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: control; property: "_shakeX"; to: -7; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 6; duration: 56; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: -4; duration: 52; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 2; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 0; duration: 46; easing.type: Easing.OutQuad }
    }

    Timer {
        id: repeatTimer
        interval: control._repeatPrimed ? 75 : 420
        repeat: true
        onTriggered: {
            control._repeatPrimed = true
            if (control._repeatDirectionUp) {
                if (control._upEnabled) {
                    control._userStep(1.0)
                } else {
                    repeatTimer.stop()
                }
            } else {
                if (control._downEnabled) {
                    control._userStep(-1.0)
                } else {
                    repeatTimer.stop()
                }
            }
        }
    }

    transform: Translate {
        x: control._shakeX
    }

    Component.onCompleted: {
        control.value = control._clampAndRound(control.value)
        control._lastValue = control.value
        control._initialized = true
        valueInput.text = control.displayText
    }

    onValueChanged: {
        if (control._initialized && !AU.Theme.reduceMotion && control.value !== control._lastValue) {
            const mag = control._scrubbing ? 1.5 : 3.5
            const kick = control.value > control._lastValue ? mag : -mag
            valueKickSpring.snapTo(kick)
            valueKickSpring.solver.target = 0.0
        }
        control._lastValue = control.value
    }

    onFromChanged: {
        if (control._initialized) {
            control.value = control._clampAndRound(control.value)
        }
    }

    onToChanged: {
        if (control._initialized) {
            control.value = control._clampAndRound(control.value)
        }
    }

    onDecimalsChanged: {
        if (control._initialized) {
            control.value = control._clampAndRound(control.value)
        }
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.StrongFocus
    topPadding: 0
    bottomPadding: 0
    leftPadding: control._btnWidth + (control._hasPrefix ? Math.ceil(prefixLabel.implicitWidth) + 10 : 6)
    rightPadding: control._btnWidth + (control._hasSuffix ? Math.ceil(suffixLabel.implicitWidth) + 10 : 6)

    implicitWidth: Math.max(
        132,
        valueInput.implicitWidth
        + (control._hasPrefix ? Math.ceil(prefixLabel.implicitWidth) + 6 : 0)
        + (control._hasSuffix ? Math.ceil(suffixLabel.implicitWidth) + 6 : 0)
        + control._btnWidth * 2 + 16
    )
    implicitHeight: control._targetHeight

    font.family: control.monospace ? AU.Theme.monoFontFamily : AU.Theme.uiFontFamily
    font.pixelSize: control.controlSize === AU.ControlSize.Small
        ? 12
        : (control.controlSize === AU.ControlSize.Large ? 14 : 13)
    font.preferTypoLineMetrics: true
    font.contextFontMerging: true
    font.features: control.tabularNumbers ? ({ "tnum": 1 }) : ({})

    Keys.onUpPressed: (event) => {
        if (!control.enabled)
            return
        control._commitIfDirty()
        control._userStep(control._modifierFactor(event.modifiers))
        event.accepted = true
    }

    Keys.onDownPressed: (event) => {
        if (!control.enabled)
            return
        control._commitIfDirty()
        control._userStep(-control._modifierFactor(event.modifiers))
        event.accepted = true
    }

    WheelHandler {
        id: wheelHandler
        enabled: control.enabled && control._focused
        onWheel: (event) => {
            const dy = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x
            if (dy === 0)
                return
            const dir = dy > 0 ? 1.0 : -1.0
            const factor = control._modifierFactor(event.modifiers)
            control._commitIfDirty()
            control._userStep(dir * factor)
            event.accepted = true
        }
    }

    Item {
        id: downBtn
        objectName: "doubleSpinBoxDownButton"
        x: 1
        y: 1
        width: control._btnWidth
        height: Math.max(0, control.height - 2)
        z: 3

        Rectangle {
            id: downClip
            anchors.fill: downBtn
            anchors.margins: 3
            radius: control.pill
                ? Math.round(downClip.height * 0.5)
                : Math.max(2, control.AU.ThemeScope.metrics.radiusSm - 2)
            color: "transparent"

            AU.StateLayer {
                hovered: downMouse.containsMouse && control._downEnabled
                pressed: downMouse.pressed && control._downEnabled
                stateColor: control.AU.ThemeScope.colors.onSurface
                radius: downClip.radius
            }
        }

        AU.Icon {
            id: downGlyph
            objectName: "doubleSpinBoxDownGlyph"
            anchors.centerIn: downBtn
            name: AU.IconName.Remove
            size: control._iconSize
            scale: 1.0 - downPressSpring.value * 0.20
            color: control._downEnabled
                ? control.AU.ThemeScope.colors.onSurface
                : control.AU.ThemeScope.colors.outline
        }

        Rectangle {
            anchors.right: downBtn.right
            y: Math.round(downBtn.height * 0.22)
            height: Math.round(downBtn.height * 0.56)
            width: AU.Theme.hairline
            color: control.AU.ThemeScope.colors.outlineVariant
        }

        MouseArea {
            id: downMouse
            anchors.fill: downBtn
            enabled: control.enabled
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: control._downEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onPressed: (mouse) => {
                if (!control._downEnabled)
                    return
                control._commitIfDirty()
                control._userStep(-control._modifierFactor(mouse.modifiers))
                control._repeatDirectionUp = false
                control._repeatPrimed = false
                repeatTimer.restart()
            }
            onReleased: repeatTimer.stop()
            onCanceled: repeatTimer.stop()
        }
    }

    Item {
        id: upBtn
        objectName: "doubleSpinBoxUpButton"
        x: control.width - upBtn.width - 1
        y: 1
        width: control._btnWidth
        height: Math.max(0, control.height - 2)
        z: 3

        Rectangle {
            id: upClip
            anchors.fill: upBtn
            anchors.margins: 3
            radius: control.pill
                ? Math.round(upClip.height * 0.5)
                : Math.max(2, control.AU.ThemeScope.metrics.radiusSm - 2)
            color: "transparent"

            AU.StateLayer {
                hovered: upMouse.containsMouse && control._upEnabled
                pressed: upMouse.pressed && control._upEnabled
                stateColor: control.AU.ThemeScope.colors.onSurface
                radius: upClip.radius
            }
        }

        AU.Icon {
            id: upGlyph
            objectName: "doubleSpinBoxUpGlyph"
            anchors.centerIn: upBtn
            name: AU.IconName.Add
            size: control._iconSize
            scale: 1.0 - upPressSpring.value * 0.20
            color: control._upEnabled
                ? control.AU.ThemeScope.colors.onSurface
                : control.AU.ThemeScope.colors.outline
        }

        Rectangle {
            anchors.left: upBtn.left
            y: Math.round(upBtn.height * 0.22)
            height: Math.round(upBtn.height * 0.56)
            width: AU.Theme.hairline
            color: control.AU.ThemeScope.colors.outlineVariant
        }

        MouseArea {
            id: upMouse
            anchors.fill: upBtn
            enabled: control.enabled
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: control._upEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onPressed: (mouse) => {
                if (!control._upEnabled)
                    return
                control._commitIfDirty()
                control._userStep(control._modifierFactor(mouse.modifiers))
                control._repeatDirectionUp = true
                control._repeatPrimed = false
                repeatTimer.restart()
            }
            onReleased: repeatTimer.stop()
            onCanceled: repeatTimer.stop()
        }
    }

    contentItem: TextInput {
        id: valueInput
        objectName: "doubleSpinBoxInput"
        z: 2
        clip: true
        focus: control.editable
        font: control.font
        color: control.enabled
            ? control.AU.ThemeScope.colors.onSurface
            : control.AU.ThemeScope.colors.onSurfaceVariant
        selectionColor: control.AU.ThemeScope.colors.primaryContainer
        selectedTextColor: control.AU.ThemeScope.colors.onPrimaryContainer
        readOnly: !control.editable
        inputMethodHints: control.allowExpressions ? Qt.ImhNone : Qt.ImhFormattedNumbersOnly
        selectByMouse: control.editable
        activeFocusOnPress: control.editable
        activeFocusOnTab: false
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        renderType: Text.NativeRendering
        scale: 1.0 + scrubGrabSpring.value * 0.04

        transform: Translate {
            y: valueKickSpring.value
        }

        Binding {
            target: valueInput
            property: "text"
            when: !valueInput.activeFocus
            value: control.displayText
        }

        onAccepted: {
            control._commitInput(true)
        }

        onActiveFocusChanged: {
            if (!valueInput.activeFocus && control._initialized) {
                control._commitInput(false)
            }
        }

        Keys.onEscapePressed: (event) => {
            valueInput.text = control.displayText
            valueInput.deselect()
            event.accepted = true
        }

        Keys.onUpPressed: (event) => {
            if (!control.enabled)
                return
            control._commitIfDirty()
            control._userStep(control._modifierFactor(event.modifiers))
            event.accepted = true
        }

        Keys.onDownPressed: (event) => {
            if (!control.enabled)
                return
            control._commitIfDirty()
            control._userStep(-control._modifierFactor(event.modifiers))
            event.accepted = true
        }
    }

    MouseArea {
        id: bodyScrubMouse
        objectName: "doubleSpinBoxBodyScrubArea"
        z: 2
        x: control._btnWidth + 1
        y: 0
        width: Math.max(0, control.width - control._btnWidth * 2 - 2)
        height: control.height
        enabled: control.enabled && !control.editable && control.scrubbable
        hoverEnabled: true
        preventStealing: true
        acceptedButtons: Qt.LeftButton
        cursorShape: bodyScrubMouse.enabled ? Qt.SizeHorCursor : Qt.ArrowCursor

        onPressed: (mouse) => control._beginScrub(bodyScrubMouse, mouse.x)
        onPositionChanged: (mouse) => control._updateScrub(bodyScrubMouse, mouse.x, mouse.modifiers)
        onReleased: control._endScrub()
        onCanceled: control._endScrub()
    }

    AU.Text {
        id: prefixLabel
        objectName: "doubleSpinBoxPrefix"
        z: 3
        visible: control._hasPrefix
        text: control.prefix
        typescale: "labelMedium"
        monospace: control.monospace
        tabularNumbers: control.tabularNumbers
        scale: 1.0 + scrubGrabSpring.value * 0.08
        color: control._scrubbing
            ? control.AU.ThemeScope.colors.primary
            : (control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline)
        x: Math.max(
            control._btnWidth + 6,
            valueInput.x + Math.round((valueInput.width - valueInput.contentWidth) * 0.5) - prefixLabel.width - 4
        )
        y: Math.round((control.height - prefixLabel.height) * 0.5)

        MouseArea {
            id: prefixScrubMouse
            objectName: "doubleSpinBoxPrefixScrubArea"
            anchors.fill: prefixLabel
            anchors.margins: -4
            enabled: control.enabled && control._hasPrefix && control.scrubbable
            hoverEnabled: true
            preventStealing: true
            acceptedButtons: Qt.LeftButton
            cursorShape: prefixScrubMouse.enabled ? Qt.SizeHorCursor : Qt.ArrowCursor

            onPressed: (mouse) => control._beginScrub(prefixScrubMouse, mouse.x)
            onPositionChanged: (mouse) => control._updateScrub(prefixScrubMouse, mouse.x, mouse.modifiers)
            onReleased: control._endScrub()
            onCanceled: control._endScrub()
        }
    }

    AU.Text {
        id: suffixLabel
        objectName: "doubleSpinBoxSuffix"
        z: 2
        visible: control._hasSuffix
        text: control.suffix
        typescale: "labelMedium"
        monospace: control.monospace
        tabularNumbers: control.tabularNumbers
        color: control.enabled
            ? control.AU.ThemeScope.colors.onSurfaceVariant
            : control.AU.ThemeScope.colors.outline
        x: Math.min(
            control.width - control._btnWidth - suffixLabel.width - 6,
            valueInput.x + Math.round((valueInput.width + valueInput.contentWidth) * 0.5) + 4
        )
        y: Math.round((control.height - suffixLabel.height) * 0.5)
    }

    background: Item {
        id: bgHost
        implicitWidth: 132
        implicitHeight: control._targetHeight

        Rectangle {
            id: bgRect
            objectName: "doubleSpinBoxBackground"
            x: -control._focusExpand
            y: -control._focusExpand
            width: Math.max(0.0, bgHost.width + control._focusExpand * 2.0)
            height: Math.max(0.0, bgHost.height + control._focusExpand * 2.0)
            radius: control.pill
                ? bgRect.height * 0.5
                : (control.AU.ThemeScope.metrics.radiusSm + Math.max(0.0, control._focusExpand) * 0.5)
            antialiasing: true
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.surfaceContainer
                return control.AU.ThemeScope.effectiveDark
                    ? control.AU.ThemeScope.colors.surfaceContainerLow
                    : control.AU.ThemeScope.colors.surfaceContainerLowest
            }
            border.width: AU.Theme.hairline
            border.color: {
                if (control.invalid)
                    return control.AU.ThemeScope.colors.danger
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outlineVariant
                if (control._focused)
                    return control.AU.ThemeScope.colors.primary
                if (control.hovered)
                    return control.AU.ThemeScope.colors.outline
                return control.AU.ThemeScope.colors.outline
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                id: focusHalo
                objectName: "doubleSpinBoxFocusHalo"
                z: -1
                readonly property real _haloSpread: Math.max(0.0, focusExpandSpring.value)
                readonly property real _haloOpacity: Math.min(1.0, _haloSpread)
                anchors.fill: bgRect
                anchors.margins: -3.0 * _haloSpread
                radius: bgRect.radius + 3.0 * _haloSpread
                color: "transparent"
                readonly property color haloAccent: control.invalid
                    ? control.AU.ThemeScope.colors.danger
                    : control.AU.ThemeScope.colors.primary
                border.width: 4
                border.color: AU.Theme.withAlpha(haloAccent, control.AU.ThemeScope.effectiveDark ? 0.26 : 0.18)
                opacity: _haloOpacity
                visible: opacity > 0.005
                antialiasing: true
            }
        }
    }
}
