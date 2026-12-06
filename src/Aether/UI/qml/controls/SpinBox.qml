pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.SpinBox {
    id: control

    property int controlSize: AU.ControlSize.Standard
    property bool invalid: false
    property string prefix: ""
    property string suffix: ""
    property bool pill: false
    property bool monospace: false
    property bool tabularNumbers: true

    property real _shakeX: 0.0
    property bool _initialized: false
    property int _lastValue: 0

    readonly property bool _focused: control.activeFocus || valueInput.activeFocus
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
        && (control.wrap || (control.from <= control.to ? control.value > control.from : control.value < control.from))
    readonly property bool _upEnabled: control.enabled
        && (control.wrap || (control.from <= control.to ? control.value < control.to : control.value > control.to))
    readonly property bool _hasPrefix: control.prefix.length > 0
    readonly property bool _hasSuffix: control.suffix.length > 0
    readonly property bool springRunning: focusExpandSpring.running
        || downPressSpring.running
        || upPressSpring.running
        || valueKickSpring.running
        || shakeAnim.running

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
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
        stiffness: (control.down.pressed && control._downEnabled) ? 1600.0 : 760.0
        dampingRatio: (control.down.pressed && control._downEnabled) ? 0.72 : 0.48
        targetValue: (control.down.pressed && control._downEnabled) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: upPressSpring
        preset: "custom"
        stiffness: (control.up.pressed && control._upEnabled) ? 1600.0 : 760.0
        dampingRatio: (control.up.pressed && control._upEnabled) ? 0.72 : 0.48
        targetValue: (control.up.pressed && control._upEnabled) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: valueKickSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.46
        targetValue: 0.0
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: control; property: "_shakeX"; to: -7; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 6; duration: 56; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: -4; duration: 52; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 2; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 0; duration: 46; easing.type: Easing.OutQuad }
    }

    transform: Translate {
        x: control._shakeX
    }

    Component.onCompleted: {
        control._lastValue = control.value
        control._initialized = true
    }

    onValueChanged: {
        if (control._initialized && !AU.Theme.reduceMotion && control.value !== control._lastValue) {
            const kick = control.value > control._lastValue ? 3.5 : -3.5
            valueKickSpring.snapTo(kick)
            valueKickSpring.solver.target = 0.0
        }
        control._lastValue = control.value
    }

    hoverEnabled: true
    activeFocusOnTab: true
    wheelEnabled: control._focused
    inputMethodHints: Qt.ImhFormattedNumbersOnly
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

    down.indicator: Item {
        id: downBtn
        objectName: "spinBoxDownButton"
        x: 1
        y: 1
        width: control._btnWidth
        height: Math.max(0, control.height - 2)
        z: 2

        Rectangle {
            id: downClip
            anchors.fill: downBtn
            anchors.margins: 3
            radius: control.pill
                ? Math.round(downClip.height * 0.5)
                : Math.max(2, control.AU.ThemeScope.metrics.radiusSm - 2)
            color: "transparent"

            AU.StateLayer {
                hovered: control.down.hovered && control._downEnabled
                pressed: control.down.pressed && control._downEnabled
                stateColor: control.AU.ThemeScope.colors.onSurface
                radius: downClip.radius
            }
        }

        AU.Icon {
            id: downGlyph
            objectName: "spinBoxDownGlyph"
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
    }

    up.indicator: Item {
        id: upBtn
        objectName: "spinBoxUpButton"
        x: control.width - upBtn.width - 1
        y: 1
        width: control._btnWidth
        height: Math.max(0, control.height - 2)
        z: 2

        Rectangle {
            id: upClip
            anchors.fill: upBtn
            anchors.margins: 3
            radius: control.pill
                ? Math.round(upClip.height * 0.5)
                : Math.max(2, control.AU.ThemeScope.metrics.radiusSm - 2)
            color: "transparent"

            AU.StateLayer {
                hovered: control.up.hovered && control._upEnabled
                pressed: control.up.pressed && control._upEnabled
                stateColor: control.AU.ThemeScope.colors.onSurface
                radius: upClip.radius
            }
        }

        AU.Icon {
            id: upGlyph
            objectName: "spinBoxUpGlyph"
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
    }

    contentItem: TextInput {
        id: valueInput
        z: 2
        clip: true
        font: control.font
        color: control.enabled
            ? control.AU.ThemeScope.colors.onSurface
            : control.AU.ThemeScope.colors.onSurfaceVariant
        selectionColor: control.AU.ThemeScope.colors.primaryContainer
        selectedTextColor: control.AU.ThemeScope.colors.onPrimaryContainer
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: control.inputMethodHints
        selectByMouse: control.editable
        activeFocusOnPress: control.editable
        activeFocusOnTab: false
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        renderType: Text.NativeRendering

        transform: Translate {
            y: valueKickSpring.value
        }

        Binding {
            target: valueInput
            property: "text"
            value: control.displayText
        }
    }

    AU.Text {
        id: prefixLabel
        objectName: "spinBoxPrefix"
        z: 2
        visible: control._hasPrefix
        text: control.prefix
        typescale: "labelMedium"
        monospace: control.monospace
        tabularNumbers: control.tabularNumbers
        color: control.enabled
            ? control.AU.ThemeScope.colors.onSurfaceVariant
            : control.AU.ThemeScope.colors.outline
        x: Math.max(
            control._btnWidth + 6,
            valueInput.x + Math.round((valueInput.width - valueInput.contentWidth) * 0.5) - prefixLabel.width - 4
        )
        y: Math.round((control.height - prefixLabel.height) * 0.5)
    }

    AU.Text {
        id: suffixLabel
        objectName: "spinBoxSuffix"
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
            objectName: "spinBoxBackground"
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
                objectName: "spinBoxFocusHalo"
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
                border.color: Qt.rgba(haloAccent.r, haloAccent.g, haloAccent.b,
                                      control.AU.ThemeScope.effectiveDark ? 0.26 : 0.18)
                opacity: _haloOpacity
                visible: opacity > 0.005
                antialiasing: true
            }
        }
    }
}
