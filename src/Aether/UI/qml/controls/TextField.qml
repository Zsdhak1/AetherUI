pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.TextField {
    id: control

    property int leadingIcon: AU.IconName.None
    property int trailingIcon: AU.IconName.None
    property string prefixText: ""
    property string suffixText: ""
    property bool clearable: false
    property bool passwordToggle: false
    property bool showCounter: false
    property bool invalid: false
    property bool pill: false
    property bool clearOnEscape: true
    property bool monospace: false
    property bool tabularNumbers: false
    property int controlSize: AU.ControlSize.Standard
    property bool _passwordRevealed: false

    property real _shakeX: 0.0
    readonly property bool springRunning: clearSpring.running
        || focusExpandSpring.running
        || shakeAnim.running

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return control.AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return control.AU.ThemeScope.metrics.controlHeight + 6
        return control.AU.ThemeScope.metrics.controlHeight
    }

    readonly property int _basePadH: control.AU.ThemeScope.metrics.formPaddingH
    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small
        ? 16
        : control.AU.ThemeScope.metrics.iconSizeButton
    readonly property int _slotGap: control.AU.ThemeScope.metrics.space6
    readonly property int _adornmentBtnSize: Math.max(20, control._iconSize + 4)

    readonly property bool _hasLeadingIcon: control.leadingIcon !== AU.IconName.None
    readonly property bool _hasPrefix: control.prefixText.length > 0
    readonly property bool _showClear: control.clearable
        && control.text.length > 0
        && !control.readOnly
        && control.enabled
    readonly property bool _showPasswordToggle: control.passwordToggle
    readonly property bool _showCounterBadge: control.showCounter
        && control.maximumLength > 0
        && control.maximumLength < 32767
    readonly property bool _hasSuffix: control.suffixText.length > 0
    readonly property bool _showTrailingIcon: control.trailingIcon !== AU.IconName.None

    readonly property int _leftSlotsCount: (control._hasLeadingIcon ? 1 : 0)
        + (control._hasPrefix ? 1 : 0)
    readonly property int _leftSlotsTotalWidth: (control._hasLeadingIcon ? control._iconSize : 0)
        + (control._hasPrefix ? Math.ceil(prefixLabel.implicitWidth) : 0)
        + (control._leftSlotsCount > 1 ? control._slotGap : 0)

    readonly property int _rightSlotsCount: (control._showClear ? 1 : 0)
        + (control._showPasswordToggle ? 1 : 0)
        + (control._showCounterBadge ? 1 : 0)
        + (control._hasSuffix ? 1 : 0)
        + (control._showTrailingIcon ? 1 : 0)
    readonly property int _rightSlotsTotalWidth: (control._showClear ? control._adornmentBtnSize : 0)
        + (control._showPasswordToggle ? control._adornmentBtnSize : 0)
        + (control._showCounterBadge ? Math.ceil(counterLabel.implicitWidth) : 0)
        + (control._hasSuffix ? Math.ceil(suffixLabel.implicitWidth) : 0)
        + (control._showTrailingIcon ? control._iconSize : 0)
        + (control._rightSlotsCount > 1 ? (control._rightSlotsCount - 1) * control._slotGap : 0)

    readonly property color _leadingTint: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        if (control.invalid)
            return control.AU.ThemeScope.colors.danger
        if (control.activeFocus)
            return control.AU.ThemeScope.colors.primary
        return control.AU.ThemeScope.colors.onSurfaceVariant
    }

    AU.SpringBehavior {
        id: clearSpring
        preset: "custom"
        stiffness: 900.0
        dampingRatio: 0.56
        targetValue: control._showClear ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: focusExpandSpring
        preset: "custom"
        stiffness: control.activeFocus ? 520.0 : 560.0
        dampingRatio: control.activeFocus ? 0.42 : 0.52
        targetValue: (control.activeFocus && !control.readOnly) ? 1.0 : 0.0
    }

    readonly property real _focusExpand: focusExpandSpring.value * 2.0

    onActiveFocusChanged: {
        if (control.activeFocus && !control.readOnly && !AU.Theme.reduceMotion) {
            focusExpandSpring.solver.velocity = Math.max(focusExpandSpring.solver.velocity, 12.0)
        }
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

    hoverEnabled: true
    activeFocusOnTab: true
    selectByMouse: true
    topPadding: 0
    bottomPadding: 0
    leftPadding: control._leftSlotsCount > 0
        ? (control._basePadH + control._leftSlotsTotalWidth + control._slotGap)
        : control._basePadH
    rightPadding: control._rightSlotsCount > 0
        ? (control._basePadH + control._rightSlotsTotalWidth + control._slotGap)
        : control._basePadH
    verticalAlignment: TextInput.AlignVCenter

    implicitWidth: Math.max(200, control.contentWidth + control.leftPadding + control.rightPadding)
    implicitHeight: control._targetHeight

    font.family: control.monospace ? AU.Theme.monoFontFamily : AU.Theme.uiFontFamily
    font.pixelSize: control.controlSize === AU.ControlSize.Small
        ? 12
        : (control.controlSize === AU.ControlSize.Large ? 14 : 13)
    font.preferTypoLineMetrics: true
    font.contextFontMerging: true
    font.features: control.tabularNumbers ? ({ "tnum": 1 }) : ({})

    color: control.enabled
        ? control.AU.ThemeScope.colors.onSurface
        : control.AU.ThemeScope.colors.onSurfaceVariant
    placeholderTextColor: control.AU.ThemeScope.colors.onSurfaceVariant
    selectionColor: control.AU.ThemeScope.colors.primaryContainer
    selectedTextColor: control.AU.ThemeScope.colors.onPrimaryContainer

    Keys.onEscapePressed: (event) => {
        if (control.enabled
                && !control.readOnly
                && control.clearable
                && control.clearOnEscape
                && control.text.length > 0) {
            control.clear()
            event.accepted = true
        }
    }

    Binding {
        target: control
        property: "echoMode"
        when: control.passwordToggle
        value: control._passwordRevealed ? TextInput.Normal : TextInput.Password
    }

    Text {
        id: placeholderLabel
        x: control.leftPadding
        y: control.topPadding
        width: Math.max(0, control.width - control.leftPadding - control.rightPadding)
        height: Math.max(0, control.height - control.topPadding - control.bottomPadding)
        text: control.placeholderText
        font: control.font
        color: control.placeholderTextColor
        verticalAlignment: control.verticalAlignment
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        visible: control.length === 0
            && control.preeditText.length === 0
            && control.placeholderText.length > 0
    }

    Rectangle {
        id: leftAdornmentMask
        visible: control._leftSlotsCount > 0
        x: 2
        y: 2
        width: Math.max(0, control.leftPadding - 4)
        height: Math.max(0, control.height - 4)
        radius: Math.max(0, bgRect.radius - 2)
        color: bgRect.color
        z: 1
    }

    Row {
        id: leftSlotsRow
        visible: control._leftSlotsCount > 0
        x: control._basePadH
        y: Math.round((control.height - leftSlotsRow.height) * 0.5)
        height: control._adornmentBtnSize
        spacing: control._slotGap
        z: 2

        Item {
            visible: control._hasLeadingIcon
            width: control._iconSize
            height: control._adornmentBtnSize

            AU.Icon {
                id: leadingGlyph
                anchors.centerIn: parent
                name: control.leadingIcon
                size: control._iconSize
                color: control._leadingTint

                Behavior on color {
                    enabled: !AU.Theme.reduceMotion
                    ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
                }
            }
        }

        AU.Text {
            id: prefixLabel
            objectName: "textFieldPrefix"
            visible: control._hasPrefix
            anchors.verticalCenter: parent.verticalCenter
            text: control.prefixText
            typescale: "labelMedium"
            monospace: control.monospace
            tabularNumbers: control.tabularNumbers
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline
        }
    }

    Rectangle {
        id: rightAdornmentMask
        visible: control._rightSlotsCount > 0
        x: control.width - control.rightPadding + 2
        y: 2
        width: Math.max(0, control.rightPadding - 4)
        height: Math.max(0, control.height - 4)
        radius: Math.max(0, bgRect.radius - 2)
        color: bgRect.color
        z: 1
    }

    Row {
        id: rightSlotsRow
        visible: control._rightSlotsCount > 0
        x: control.width - control._basePadH - control._rightSlotsTotalWidth
        y: Math.round((control.height - rightSlotsRow.height) * 0.5)
        height: control._adornmentBtnSize
        spacing: control._slotGap
        z: 2

        Item {
            id: clearButton
            objectName: "clearButton"
            visible: control._showClear
            width: control._adornmentBtnSize
            height: control._adornmentBtnSize

            Rectangle {
                id: clearBg
                anchors.fill: clearButton
                radius: clearButton.width * 0.5
                color: "transparent"

                AU.StateLayer {
                    id: clearStateLayer
                    radius: clearBg.radius
                    hovered: clearMouse.containsMouse
                    pressed: clearMouse.pressed
                    stateColor: control.AU.ThemeScope.colors.onSurface
                }
            }

            AU.Icon {
                id: clearIcon
                anchors.centerIn: clearButton
                name: AU.IconName.Close
                size: control._iconSize - 2
                scale: clearSpring.value * 0.45 + 0.55
                opacity: Math.max(0.0, Math.min(1.0, clearSpring.value))
                color: control.AU.ThemeScope.colors.onSurfaceVariant
            }

            MouseArea {
                id: clearMouse
                anchors.fill: clearButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    control.clear()
                    control.forceActiveFocus()
                }
            }
        }

        Item {
            id: passwordToggleButton
            objectName: "passwordToggleButton"
            visible: control._showPasswordToggle
            width: control._adornmentBtnSize
            height: control._adornmentBtnSize

            Rectangle {
                id: pwBg
                anchors.fill: passwordToggleButton
                radius: passwordToggleButton.width * 0.5
                color: "transparent"

                AU.StateLayer {
                    id: pwStateLayer
                    radius: pwBg.radius
                    hovered: control.enabled && pwMouse.containsMouse
                    pressed: control.enabled && pwMouse.pressed
                    stateColor: control.AU.ThemeScope.colors.onSurface
                }
            }

            AU.Icon {
                id: pwIcon
                anchors.centerIn: passwordToggleButton
                name: control._passwordRevealed
                    ? AU.IconName.VisibilityOff
                    : AU.IconName.Visibility
                size: control._iconSize
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline
            }

            MouseArea {
                id: pwMouse
                anchors.fill: passwordToggleButton
                enabled: control.enabled
                hoverEnabled: true
                cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    control._passwordRevealed = !control._passwordRevealed
                }
            }
        }

        AU.Text {
            id: counterLabel
            objectName: "textFieldCounter"
            visible: control._showCounterBadge
            anchors.verticalCenter: parent.verticalCenter
            text: control.text.length + "/" + control.maximumLength
            typescale: "labelSmall"
            tabularNumbers: true
            color: (control.invalid || control.text.length >= control.maximumLength)
                ? control.AU.ThemeScope.colors.danger
                : control.AU.ThemeScope.colors.onSurfaceVariant
        }

        AU.Text {
            id: suffixLabel
            objectName: "textFieldSuffix"
            visible: control._hasSuffix
            anchors.verticalCenter: parent.verticalCenter
            text: control.suffixText
            typescale: "labelMedium"
            monospace: control.monospace
            tabularNumbers: control.tabularNumbers
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline
        }

        Item {
            id: trailingSlot
            visible: control._showTrailingIcon
            width: control._iconSize
            height: control._adornmentBtnSize

            AU.Icon {
                id: trailingGlyph
                anchors.centerIn: trailingSlot
                name: control.trailingIcon
                size: control._iconSize
                color: control.invalid
                    ? control.AU.ThemeScope.colors.danger
                    : (control.enabled
                        ? control.AU.ThemeScope.colors.onSurfaceVariant
                        : control.AU.ThemeScope.colors.outline)
            }
        }
    }

    background: Item {
        id: bgHost
        implicitWidth: 200
        implicitHeight: control._targetHeight

        Rectangle {
            id: bgRect
            objectName: "textFieldBackground"
            x: -control._focusExpand
            y: -control._focusExpand
            width: Math.max(0.0, bgHost.width + control._focusExpand * 2.0)
            height: Math.max(0.0, bgHost.height + control._focusExpand * 2.0)
            radius: control.pill
                ? bgRect.height * 0.5
                : (control.AU.ThemeScope.metrics.radiusSm + Math.max(0.0, control._focusExpand) * 0.5)
            antialiasing: true
            color: {
                if (!control.enabled || control.readOnly)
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
                if (control.activeFocus)
                    return control.AU.ThemeScope.colors.primary
                if (control.hovered && !control.readOnly)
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
                objectName: "textFieldFocusHalo"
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
