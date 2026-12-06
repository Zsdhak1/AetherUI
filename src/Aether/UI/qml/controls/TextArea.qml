pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string text: ""
    property string placeholderText: ""
    property bool readOnly: false
    property int maximumLength: -1
    property bool autoResize: false
    property int minLines: 3
    property int maxLines: 8
    property bool monospace: false
    property bool showCounter: false
    property bool invalid: false
    property bool tabMovesFocus: true
    property int wrapMode: TextEdit.Wrap

    readonly property int length: textEdit.length
    readonly property bool springRunning: focusExpandSpring.running
        || autoHeightSpring.running
        || shakeAnim.running

    signal textEdited()
    signal submitRequested()

    property bool _programmaticUpdate: false
    property bool _initialized: false
    property real _shakeX: 0.0

    readonly property bool _focused: control.activeFocus || textEdit.activeFocus
    readonly property int _padH: control.AU.ThemeScope.metrics.formPaddingH
    readonly property int _padV: control.AU.ThemeScope.metrics.space8
    readonly property int _counterReserve: control.showCounter ? 20 : 0
    readonly property real _lineHeight: Math.max(18.0, Math.ceil(textMetrics.height))
    readonly property int _effMinLines: Math.max(1, control.minLines)
    readonly property int _effMaxLines: Math.max(control._effMinLines, control.maxLines)
    readonly property real _totalPadV: control._padV * 2 + 2 + control._counterReserve
    readonly property real _minBoxHeight: control._effMinLines * control._lineHeight + control._totalPadV
    readonly property real _maxBoxHeight: control._effMaxLines * control._lineHeight + control._totalPadV
    readonly property real _rawAutoHeight: Math.max(
        control._minBoxHeight,
        Math.min(
            control._maxBoxHeight,
            Math.ceil(textEdit.contentHeight) + control._totalPadV
        )
    )
    readonly property real _targetBoxHeight: control.autoResize
        ? control._rawAutoHeight
        : control._minBoxHeight

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    function clear(): void {
        control._programmaticUpdate = true
        textEdit.clear()
        if (control.text !== "") {
            control.text = ""
        }
        control._programmaticUpdate = false
    }

    function selectAll(): void {
        textEdit.selectAll()
    }

    function _focusTarget(target: var, reason: int): void {
        if (target && target !== control && target !== scrollView && target !== textEdit) {
            target.forceActiveFocus(reason)
        }
    }

    function _focusChainStep(forward: bool, reason: int): void {
        control._focusTarget(control.nextItemInFocusChain(forward), reason)
    }

    function _enforceMaximumLength(emitEdited: bool): void {
        if (control.maximumLength <= 0 || textEdit.inputMethodComposing)
            return
        if (textEdit.text.length <= control.maximumLength)
            return

        const prevPos = textEdit.cursorPosition
        const truncated = textEdit.text.slice(0, control.maximumLength)
        control._programmaticUpdate = true
        textEdit.text = truncated
        textEdit.cursorPosition = Math.min(prevPos, truncated.length)
        const changed = control.text !== truncated
        if (changed) {
            control.text = truncated
        }
        control._programmaticUpdate = false
        if (emitEdited && changed) {
            control.textEdited()
        }
    }

    FontMetrics {
        id: textMetrics
        font: textEdit.font
    }

    AU.SpringBehavior {
        id: focusExpandSpring
        preset: "custom"
        stiffness: control._focused ? 520.0 : 560.0
        dampingRatio: control._focused ? 0.42 : 0.52
        targetValue: (control._focused && !control.readOnly && control.enabled) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: autoHeightSpring
        preset: "custom"
        stiffness: 620.0
        dampingRatio: 0.80
        targetValue: control._targetBoxHeight
    }

    readonly property real _focusExpand: focusExpandSpring.value * 2.0

    on_FocusedChanged: {
        if (control._focused && !control.readOnly && control.enabled && !AU.Theme.reduceMotion) {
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
    focusPolicy: Qt.StrongFocus
    padding: 0
    topPadding: 1
    leftPadding: 1
    rightPadding: 1
    bottomPadding: control.showCounter ? 22 : 1

    implicitWidth: Math.max(240, control.leftPadding + control.rightPadding + 160)
    implicitHeight: Math.round(autoHeightSpring.value)

    font.family: control.monospace ? AU.Theme.monoFontFamily : AU.Theme.uiFontFamily
    font.pixelSize: 13
    font.preferTypoLineMetrics: true
    font.contextFontMerging: true

    onTextChanged: {
        if (control._programmaticUpdate)
            return
        control._programmaticUpdate = true
        let next = control.text
        if (control.maximumLength > 0 && !textEdit.inputMethodComposing && next.length > control.maximumLength) {
            next = next.slice(0, control.maximumLength)
            control.text = next
        }
        if (textEdit.text !== next) {
            const oldPos = textEdit.cursorPosition
            textEdit.text = next
            textEdit.cursorPosition = Math.min(oldPos, next.length)
        }
        control._programmaticUpdate = false
    }

    onMaximumLengthChanged: {
        if (control._initialized) {
            control._enforceMaximumLength(false)
        }
    }

    Component.onCompleted: {
        control._programmaticUpdate = true
        let initial = control.text
        if (control.maximumLength > 0 && initial.length > control.maximumLength) {
            initial = initial.slice(0, control.maximumLength)
            control.text = initial
        }
        if (textEdit.text !== initial) {
            textEdit.text = initial
        }
        control._programmaticUpdate = false
        control._initialized = true
        autoHeightSpring.snapTo(control._targetBoxHeight)
    }

    contentItem: AU.ScrollView {
        id: scrollView
        objectName: "textAreaScrollView"
        focus: true
        activeFocusOnTab: false
        focusPolicy: Qt.NoFocus
        verticalPolicy: T.ScrollBar.AsNeeded
        horizontalPolicy: control.wrapMode === TextEdit.NoWrap
            ? T.ScrollBar.AsNeeded
            : T.ScrollBar.AlwaysOff

        Flickable {
            id: flickable
            interactive: false
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: control.wrapMode === TextEdit.NoWrap
                ? Flickable.AutoFlickIfNeeded
                : Flickable.VerticalFlick
            clip: true

            T.TextArea.flickable: T.TextArea {
                id: textEdit
                objectName: "textAreaEdit"
                focus: true
                activeFocusOnTab: false
                readOnly: control.readOnly
                enabled: control.enabled
                wrapMode: control.wrapMode
                selectByMouse: true
                persistentSelection: true
                topPadding: control._padV
                bottomPadding: control._padV
                leftPadding: control._padH
                rightPadding: control._padH + 4
                font: control.font
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurface
                    : control.AU.ThemeScope.colors.onSurfaceVariant
                placeholderTextColor: control.AU.ThemeScope.colors.onSurfaceVariant
                selectionColor: control.AU.ThemeScope.colors.primaryContainer
                selectedTextColor: control.AU.ThemeScope.colors.onPrimaryContainer
                renderType: Text.NativeRendering

                onTextChanged: {
                    if (control._programmaticUpdate)
                        return
                    if (control.maximumLength > 0 && !textEdit.inputMethodComposing && textEdit.text.length > control.maximumLength) {
                        control._enforceMaximumLength(true)
                        return
                    }
                    if (control.text !== textEdit.text) {
                        control._programmaticUpdate = true
                        control.text = textEdit.text
                        control._programmaticUpdate = false
                        control.textEdited()
                    }
                }

                onInputMethodComposingChanged: {
                    if (!textEdit.inputMethodComposing) {
                        control._enforceMaximumLength(true)
                    }
                }

                Keys.onTabPressed: (event) => {
                    if (control.tabMovesFocus) {
                        control._focusChainStep(true, Qt.TabFocusReason)
                        event.accepted = true
                    }
                }

                Keys.onBacktabPressed: (event) => {
                    if (control.tabMovesFocus) {
                        control._focusChainStep(false, Qt.BacktabFocusReason)
                        event.accepted = true
                    }
                }

                Keys.onPressed: (event) => {
                    if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                            && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) {
                        control.submitRequested()
                        event.accepted = true
                    }
                }

                TapHandler {
                    acceptedButtons: Qt.RightButton
                    enabled: control.enabled
                    onTapped: {
                        textEdit.forceActiveFocus(Qt.MouseFocusReason)
                        contextMenu.popup()
                    }
                }

                Text {
                    id: placeholderLabel
                    objectName: "textAreaPlaceholder"
                    x: textEdit.leftPadding
                    y: textEdit.topPadding
                    width: Math.max(0, textEdit.width - textEdit.leftPadding - textEdit.rightPadding)
                    height: Math.max(0, textEdit.height - textEdit.topPadding - textEdit.bottomPadding)
                    text: control.placeholderText
                    font: textEdit.font
                    color: textEdit.placeholderTextColor
                    wrapMode: control.wrapMode
                    verticalAlignment: Text.AlignTop
                    renderType: Text.NativeRendering
                    visible: textEdit.length === 0
                        && textEdit.preeditText.length === 0
                        && control.placeholderText.length > 0
                }
            }
        }
    }

    AU.Text {
        id: counterLabel
        objectName: "textAreaCounter"
        z: 3
        visible: control.showCounter
        anchors.right: control.right
        anchors.rightMargin: control._padH
        anchors.bottom: control.bottom
        anchors.bottomMargin: 4
        text: control.maximumLength > 0
            ? (control.length + "/" + control.maximumLength)
            : String(control.length)
        typescale: "labelSmall"
        tabularNumbers: true
        color: (control.invalid || (control.maximumLength > 0 && control.length >= control.maximumLength))
            ? control.AU.ThemeScope.colors.danger
            : control.AU.ThemeScope.colors.onSurfaceVariant
    }

    AU.Menu {
        id: contextMenu
        objectName: "textAreaContextMenu"

        AU.MenuItem {
            objectName: "textAreaUndoItem"
            text: "Undo"
            iconName: AU.IconName.Undo
            shortcutText: "Ctrl+Z"
            enabled: control.enabled && !control.readOnly && textEdit.canUndo
            onTriggered: textEdit.undo()
        }

        AU.MenuItem {
            objectName: "textAreaRedoItem"
            text: "Redo"
            iconName: AU.IconName.Redo
            shortcutText: "Ctrl+Y"
            enabled: control.enabled && !control.readOnly && textEdit.canRedo
            onTriggered: textEdit.redo()
        }

        AU.MenuItem {
            objectName: "textAreaCutItem"
            text: "Cut"
            iconName: AU.IconName.ContentCut
            shortcutText: "Ctrl+X"
            enabled: control.enabled && !control.readOnly && textEdit.selectedText.length > 0
            onTriggered: textEdit.cut()
        }

        AU.MenuItem {
            objectName: "textAreaCopyItem"
            text: "Copy"
            iconName: AU.IconName.ContentCopy
            shortcutText: "Ctrl+C"
            enabled: textEdit.selectedText.length > 0
            onTriggered: textEdit.copy()
        }

        AU.MenuItem {
            objectName: "textAreaPasteItem"
            text: "Paste"
            iconName: AU.IconName.ContentPaste
            shortcutText: "Ctrl+V"
            enabled: control.enabled && !control.readOnly && textEdit.canPaste
            onTriggered: textEdit.paste()
        }

        AU.MenuItem {
            objectName: "textAreaSelectAllItem"
            text: "Select All"
            iconName: AU.IconName.DoneAll
            shortcutText: "Ctrl+A"
            enabled: textEdit.length > 0
            onTriggered: textEdit.selectAll()
        }
    }

    background: Item {
        id: bgHost
        implicitWidth: 240
        implicitHeight: control._minBoxHeight

        Rectangle {
            id: bgRect
            objectName: "textAreaBackground"
            x: -control._focusExpand
            y: -control._focusExpand
            width: Math.max(0.0, bgHost.width + control._focusExpand * 2.0)
            height: Math.max(0.0, bgHost.height + control._focusExpand * 2.0)
            radius: control.AU.ThemeScope.metrics.radiusSm + Math.max(0.0, control._focusExpand) * 0.5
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
                if (control._focused)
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
                objectName: "textAreaFocusHalo"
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
