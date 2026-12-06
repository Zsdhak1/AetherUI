pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Popup {
    id: control

    property string title: ""
    property string message: ""
    property var actions: []
    property bool showCancel: true
    property string cancelText: "Cancel"
    property real maxWidth: 440
    property real safeAreaBottom: AU.Theme.safeAreaBottom
    property bool hapticEnabled: true
    property bool showDragHandle: true

    property real _reveal: 0.0
    property bool _actionChosen: false
    property int _activeIndex: -1
    property bool _pressedInRows: false
    property real _dragY: 0.0
    property bool _headerDragging: false
    property real _dragStartGlobalY: 0.0
    property double _dragStartTime: 0.0

    readonly property real _effectiveDragY: control._headerDragging
        ? control._dragY
        : dragReturnSpring.value
    readonly property real dragOffsetY: control._effectiveDragY
    readonly property bool springRunning: highlightYSpring.running
        || dragReturnSpring.running
        || (control.opened && control._reveal < 0.995)
    readonly property int _actionCount: control._count()
    readonly property real _parentW: control.parent && control.parent.width > 0 ? control.parent.width : 800
    readonly property real _parentH: control.parent && control.parent.height > 0 ? control.parent.height : 600
    readonly property bool _hasAnyIcon: control._detectAnyIcon()

    signal actionTriggered(int index, string actionId)
    signal canceled()

    function _count(): int {
        if (!control.actions)
            return 0
        const len = control.actions.length
        return typeof len === "number" ? len : 0
    }

    function _entryAt(idx: int): var {
        if (!control.actions || idx < 0 || idx >= control._count())
            return null
        return control.actions[idx]
    }

    function _detectAnyIcon(): bool {
        const cnt = control._count()
        for (let i = 0; i < cnt; ++i) {
            if (control._iconAt(i) !== AU.IconName.None)
                return true
        }
        return false
    }

    function _labelAt(idx: int): string {
        const entry = control._entryAt(idx)
        if (entry === null || entry === undefined)
            return ""
        if (typeof entry === "string")
            return entry
        if (typeof entry === "object") {
            if (entry.label !== undefined && entry.label !== null)
                return String(entry.label)
            if (entry.text !== undefined && entry.text !== null)
                return String(entry.text)
            if (entry.title !== undefined && entry.title !== null)
                return String(entry.title)
        }
        return ""
    }

    function _subtitleAt(idx: int): string {
        const entry = control._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.subtitle !== undefined && entry.subtitle !== null)
            return String(entry.subtitle)
        return ""
    }

    function _idAt(idx: int): string {
        const entry = control._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.id !== undefined && entry.id !== null)
            return String(entry.id)
        return String(idx)
    }

    function _iconAt(idx: int): int {
        const entry = control._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object") {
            if (typeof entry.icon === "number")
                return entry.icon
            if (typeof entry.iconName === "number")
                return entry.iconName
        }
        return AU.IconName.None
    }

    function _destructiveAt(idx: int): bool {
        const entry = control._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object")
            return entry.destructive === true || entry.tone === AU.Tone.Danger
        return false
    }

    function _enabledAt(idx: int): bool {
        const entry = control._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.enabled !== undefined)
            return entry.enabled !== false
        return true
    }

    function _rowHeightAt(idx: int): real {
        return control._subtitleAt(idx).length > 0 ? 58 : 50
    }

    function _rowYAt(idx: int): real {
        let sum = 0.0
        for (let i = 0; i < idx && i < control._actionCount; ++i)
            sum += control._rowHeightAt(i)
        return sum
    }

    function _indexAtY(py: real): int {
        if (py < 0)
            return -1
        let sum = 0.0
        for (let i = 0; i < control._actionCount; ++i) {
            const h = control._rowHeightAt(i)
            if (py >= sum && py < sum + h)
                return control._enabledAt(i) ? i : -1
            sum += h
        }
        return -1
    }

    function _triggerRow(idx: int): void {
        if (idx < 0 || idx >= control._actionCount || !control._enabledAt(idx))
            return
        control._actionChosen = true
        if (control.hapticEnabled) {
            AU.Haptics.trigger(control._destructiveAt(idx)
                ? AU.HapticStyle.Warning
                : AU.HapticStyle.Selection)
        }
        control.actionTriggered(idx, control._idAt(idx))
        control.close()
    }

    function _stepEnabled(delta: int): int {
        const cnt = control._actionCount
        if (cnt <= 0)
            return -1
        let idx = control._activeIndex
        if (idx < 0 || idx >= cnt)
            idx = delta > 0 ? -1 : cnt
        for (let step = 0; step < cnt; ++step) {
            idx = (idx + delta + cnt) % cnt
            if (control._enabledAt(idx))
                return idx
        }
        return -1
    }

    parent: T.Overlay.overlay
    modal: true
    focus: true
    padding: 0
    margins: 0
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

    width: Math.min(Math.max(260, control._parentW - 24), control.maxWidth)
    height: sheetStack.implicitHeight
    x: Math.round((control._parentW - control.width) * 0.5)
    y: Math.max(12, Math.round(control._parentH - control.height - 12 - control.safeAreaBottom))

    onAboutToShow: {
        control._actionChosen = false
        control._activeIndex = -1
        control._pressedInRows = false
        control._headerDragging = false
        control._dragY = 0.0
        dragReturnSpring.snapTo(0.0)
        if (AU.Theme.reduceMotion)
            control._reveal = 1.0
    }

    onOpened: {
        sheetStack.forceActiveFocus()
    }

    onClosed: {
        control._activeIndex = -1
        control._pressedInRows = false
        control._headerDragging = false
        control._dragY = 0.0
        dragReturnSpring.snapTo(0.0)
        if (!control._actionChosen)
            control.canceled()
    }

    AU.SpringBehavior {
        id: highlightYSpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.86
        targetValue: control._activeIndex >= 0 ? control._rowYAt(control._activeIndex) : 0.0
    }

    AU.SpringBehavior {
        id: dragReturnSpring
        preset: "sheetSmooth"
        targetValue: 0.0
    }

    T.Overlay.modal: Rectangle {
        objectName: "actionSheetScrim"
        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.scrim, control.AU.ThemeScope.effectiveDark ? 0.46 : 0.32)
        opacity: Math.max(0.0, Math.min(1.0,
            control._reveal * (1.0 - control._effectiveDragY / Math.max(160.0, control.height))))
    }

    enter: Transition {
        NumberAnimation {
            target: control
            property: "_reveal"
            from: 0.0
            to: 1.0
            duration: AU.Theme.reduceMotion ? 0 : 240
            easing.type: Easing.OutQuint
        }
    }

    exit: Transition {
        NumberAnimation {
            target: control
            property: "_reveal"
            from: control._reveal
            to: 0.0
            duration: AU.Theme.reduceMotion ? 0 : 165
            easing.type: Easing.InCubic
        }
    }

    background: Item {}

    contentItem: ColumnLayout {
        id: sheetStack
        spacing: 8
        focus: true
        opacity: Math.min(1.0, control._reveal * 2.2)

        transform: [
            Translate {
                y: Math.round((1.0 - control._reveal) * (sheetStack.height + 28) + control._effectiveDragY)
            },
            Scale {
                origin.x: sheetStack.width * 0.5
                origin.y: sheetStack.height
                xScale: 0.965 + 0.035 * control._reveal
                yScale: 0.965 + 0.035 * control._reveal
            }
        ]

        Keys.onUpPressed: (ev) => {
            const nextIdx = control._stepEnabled(-1)
            if (nextIdx >= 0) {
                control._activeIndex = nextIdx
                ev.accepted = true
            }
        }

        Keys.onDownPressed: (ev) => {
            const nextIdx = control._stepEnabled(1)
            if (nextIdx >= 0) {
                control._activeIndex = nextIdx
                ev.accepted = true
            }
        }

        Keys.onReturnPressed: (ev) => {
            if (control._activeIndex >= 0) {
                control._triggerRow(control._activeIndex)
                ev.accepted = true
            }
        }

        Keys.onEnterPressed: (ev) => {
            if (control._activeIndex >= 0) {
                control._triggerRow(control._activeIndex)
                ev.accepted = true
            }
        }

        Keys.onSpacePressed: (ev) => {
            if (control._activeIndex >= 0) {
                control._triggerRow(control._activeIndex)
                ev.accepted = true
            }
        }

        // Primary Grouped Actions Card
        Item {
            id: actionsCardHost
            Layout.fillWidth: true
            implicitHeight: actionsCardRect.implicitHeight

            AU.ElevationShadow {
                anchors.fill: actionsCardRect
                elevation: 2
                radius: actionsCardRect.radius
            }

            Rectangle {
                id: actionsCardRect
                anchors.left: actionsCardHost.left
                anchors.right: actionsCardHost.right
                implicitHeight: actionsCol.implicitHeight
                radius: control.AU.ThemeScope.metrics.radiusLgIncreased
                color: AU.Theme.withAlpha(
                    control.AU.ThemeScope.colors.surfaceContainerHigh,
                    AU.Theme.reduceTransparency ? 1.0 : (control.AU.ThemeScope.effectiveDark ? 0.96 : 0.98)
                )
                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                border.color: control.AU.ThemeScope.colors.outlineVariant

                ColumnLayout {
                    id: actionsCol
                    width: actionsCardRect.width
                    spacing: 0

                    // Top Grabber + Title / Message Header (swipe down to dismiss)
                    Item {
                        id: headerDragZone
                        objectName: "actionSheetDragHandle"
                        visible: control.showDragHandle || control.title.length > 0 || control.message.length > 0
                        Layout.fillWidth: true
                        implicitHeight: (control.showDragHandle ? 16 : 6)
                            + ((control.title.length > 0 || control.message.length > 0) ? (headerTexts.implicitHeight + 16) : 2)

                        Rectangle {
                            visible: control.showDragHandle
                            anchors.horizontalCenter: headerDragZone.horizontalCenter
                            anchors.top: headerDragZone.top
                            anchors.topMargin: 8
                            width: 34
                            height: 4
                            radius: 2
                            color: control.AU.ThemeScope.colors.outlineVariant
                        }

                        ColumnLayout {
                            id: headerTexts
                            visible: control.title.length > 0 || control.message.length > 0
                            anchors.left: headerDragZone.left
                            anchors.right: headerDragZone.right
                            anchors.bottom: headerDragZone.bottom
                            anchors.leftMargin: 18
                            anchors.rightMargin: 18
                            anchors.bottomMargin: 10
                            spacing: 2

                            AU.Text {
                                visible: control.title.length > 0
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: control.title
                                typescale: "titleSmall"
                                color: control.AU.ThemeScope.colors.onSurface
                                elide: Text.ElideRight
                            }

                            AU.Text {
                                visible: control.message.length > 0
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: control.message
                                typescale: "bodySmall"
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                                wrapMode: Text.WordWrap
                            }
                        }

                        MouseArea {
                            anchors.fill: headerDragZone
                            preventStealing: true
                            cursorShape: Qt.SizeVerCursor

                            onPressed: (mouse) => {
                                const host = control.parent ? control.parent : sheetStack
                                control._dragStartGlobalY = mapToItem(host, mouse.x, mouse.y).y
                                control._dragStartTime = Date.now()
                                dragReturnSpring.snapTo(0.0)
                                control._dragY = 0.0
                                control._headerDragging = true
                            }

                            onPositionChanged: (mouse) => {
                                if (!pressed)
                                    return
                                const host = control.parent ? control.parent : sheetStack
                                const dy = mapToItem(host, mouse.x, mouse.y).y - control._dragStartGlobalY
                                control._dragY = dy >= 0.0
                                    ? dy
                                    : (-32.0 * (1.0 - Math.exp(dy / 140.0)))
                            }

                            onReleased: {
                                const releaseY = control._dragY
                                const elapsed = Math.max(1.0, Date.now() - control._dragStartTime)
                                const shouldDismiss = releaseY >= 64.0 || (releaseY >= 24.0 && elapsed < 220.0)
                                if (shouldDismiss) {
                                    // Hold releaseY while exit transition slides the sheet off-screen (no upward jump frame)
                                    dragReturnSpring.snapTo(releaseY)
                                    control._dragY = 0.0
                                    control._headerDragging = false
                                    if (control.hapticEnabled)
                                        AU.Haptics.trigger(AU.HapticStyle.Light)
                                    control.close()
                                } else {
                                    control._dragY = 0.0
                                    control._headerDragging = false
                                    if (AU.Theme.reduceMotion) {
                                        dragReturnSpring.snapTo(0.0)
                                    } else {
                                        dragReturnSpring.snapTo(releaseY)
                                        dragReturnSpring.solver.target = 0.0
                                    }
                                }
                            }

                            onCanceled: {
                                const releaseY = control._dragY
                                control._dragY = 0.0
                                control._headerDragging = false
                                if (AU.Theme.reduceMotion) {
                                    dragReturnSpring.snapTo(0.0)
                                } else {
                                    dragReturnSpring.snapTo(releaseY)
                                    dragReturnSpring.solver.target = 0.0
                                }
                            }
                        }

                        AU.Divider {
                            visible: control.title.length > 0 || control.message.length > 0
                            anchors.left: headerDragZone.left
                            anchors.right: headerDragZone.right
                            anchors.bottom: headerDragZone.bottom
                        }
                    }

                    // Actions Stack with Spring Sliding Highlight Pill & Slide-to-Scrub Gesture
                    Item {
                        id: rowsHost
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        Layout.bottomMargin: 4
                        implicitHeight: rowsCol.implicitHeight

                        // Sliding Rounded Highlight Pill (zero 90-deg corner bleed)
                        Rectangle {
                            id: highlightPill
                            readonly property bool activeValid: control._activeIndex >= 0
                                && control._activeIndex < control._actionCount
                            readonly property bool activeDestructive: activeValid
                                && control._destructiveAt(control._activeIndex)

                            x: 6
                            y: Math.round(highlightYSpring.value) + 3
                            width: Math.max(0, rowsHost.width - 12)
                            height: activeValid ? Math.max(36, control._rowHeightAt(control._activeIndex) - 6) : 44
                            radius: 12
                            visible: opacity > 0.001
                            opacity: activeValid ? (control._pressedInRows ? 1.0 : 0.80) : 0.0
                            color: activeDestructive
                                ? AU.Theme.withAlpha(control.AU.ThemeScope.colors.danger, control._pressedInRows ? 0.16 : 0.11)
                                : AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface,
                                    control.AU.ThemeScope.effectiveDark
                                        ? (control._pressedInRows ? 0.12 : 0.08)
                                        : (control._pressedInRows ? 0.09 : 0.06))
                            z: 1

                            Behavior on opacity {
                                enabled: !AU.Theme.reduceMotion
                                NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                            }

                            Behavior on height {
                                id: highlightHAnim
                                enabled: !AU.Theme.reduceMotion
                                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                            }
                        }

                        ColumnLayout {
                            id: rowsCol
                            width: rowsHost.width
                            spacing: 0
                            z: 2

                            Repeater {
                                model: control._actionCount

                                Item {
                                    id: rowItem
                                    required property int index

                                    readonly property bool itemEnabled: control._enabledAt(rowItem.index)
                                    readonly property bool destructive: control._destructiveAt(rowItem.index)
                                    readonly property int itemIcon: control._iconAt(rowItem.index)
                                    readonly property string itemLabel: control._labelAt(rowItem.index)
                                    readonly property string itemSub: control._subtitleAt(rowItem.index)
                                    readonly property bool isActiveRow: control._activeIndex === rowItem.index
                                    readonly property color fgColor: !rowItem.itemEnabled
                                        ? control.AU.ThemeScope.colors.onSurfaceVariant
                                        : (rowItem.destructive
                                            ? control.AU.ThemeScope.colors.danger
                                            : control.AU.ThemeScope.colors.onSurface)

                                    objectName: "actionSheetItem_" + rowItem.index
                                    Layout.fillWidth: true
                                    implicitHeight: control._rowHeightAt(rowItem.index)
                                    opacity: rowItem.itemEnabled ? 1.0 : 0.45

                                    RowLayout {
                                        anchors.fill: rowItem
                                        anchors.leftMargin: control._hasAnyIcon ? 14 : 18
                                        anchors.rightMargin: 16
                                        spacing: 12

                                        Rectangle {
                                            visible: rowItem.itemIcon !== AU.IconName.None
                                            Layout.alignment: Qt.AlignVCenter
                                            Layout.preferredWidth: 32
                                            Layout.preferredHeight: 32
                                            radius: 10
                                            color: rowItem.destructive
                                                ? control.AU.ThemeScope.colors.dangerContainer
                                                : control.AU.ThemeScope.colors.surfaceContainerHighest

                                            AU.Icon {
                                                anchors.centerIn: parent
                                                name: rowItem.itemIcon
                                                size: 18
                                                color: rowItem.destructive
                                                    ? control.AU.ThemeScope.colors.onDangerContainer
                                                    : control.AU.ThemeScope.colors.onSurface
                                            }
                                        }

                                        Item {
                                            visible: control._hasAnyIcon && rowItem.itemIcon === AU.IconName.None
                                            Layout.preferredWidth: 32
                                            Layout.preferredHeight: 32
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                            spacing: 1

                                            AU.Text {
                                                Layout.fillWidth: true
                                                horizontalAlignment: control._hasAnyIcon ? Text.AlignLeft : Text.AlignHCenter
                                                text: rowItem.itemLabel
                                                typescale: "titleSmall"
                                                color: rowItem.fgColor
                                                elide: Text.ElideRight
                                            }

                                            AU.Text {
                                                visible: rowItem.itemSub.length > 0
                                                Layout.fillWidth: true
                                                horizontalAlignment: control._hasAnyIcon ? Text.AlignLeft : Text.AlignHCenter
                                                text: rowItem.itemSub
                                                typescale: "labelSmall"
                                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }

                                    AU.Divider {
                                        visible: rowItem.index < control._actionCount - 1
                                        anchors.left: rowItem.left
                                        anchors.right: rowItem.right
                                        anchors.bottom: rowItem.bottom
                                        anchors.leftMargin: control._hasAnyIcon ? 58 : 16
                                        anchors.rightMargin: 16
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: rowsGestureArea
                            anchors.fill: rowsHost
                            z: 5
                            hoverEnabled: !AU.Theme.hoverSuppressed
                            preventStealing: true
                            cursorShape: control._activeIndex >= 0 ? Qt.PointingHandCursor : Qt.ArrowCursor

                            function _syncHoverFromY(py: real, triggerScrubHaptic: bool): void {
                                const hit = control._indexAtY(py)
                                if (hit !== control._activeIndex) {
                                    if (control._activeIndex < 0 && hit >= 0)
                                        highlightYSpring.snapTo(control._rowYAt(hit))
                                    control._activeIndex = hit
                                    if (triggerScrubHaptic && hit >= 0 && control.hapticEnabled)
                                        AU.Haptics.trigger(AU.HapticStyle.Light)
                                }
                            }

                            onPressed: (mouse) => {
                                control._pressedInRows = true
                                _syncHoverFromY(mouse.y, false)
                            }

                            onPositionChanged: (mouse) => {
                                if (pressed) {
                                    _syncHoverFromY(mouse.y, true)
                                } else if (!AU.Theme.hoverSuppressed) {
                                    _syncHoverFromY(mouse.y, false)
                                }
                            }

                            onExited: {
                                if (!pressed)
                                    control._activeIndex = -1
                            }

                            onReleased: (mouse) => {
                                const hit = control._indexAtY(mouse.y)
                                control._pressedInRows = false
                                control._activeIndex = -1
                                if (hit >= 0)
                                    control._triggerRow(hit)
                            }

                            onCanceled: {
                                control._pressedInRows = false
                                control._activeIndex = -1
                            }
                        }
                    }
                }
            }
        }

        // Detached Cancel Pill Card
        Item {
            id: cancelCardHost
            objectName: "actionSheetCancelButton"
            visible: control.showCancel
            Layout.fillWidth: true
            implicitHeight: 50
            scale: cancelTap.pressed ? 0.985 : 1.0

            Behavior on scale {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 75; easing.type: Easing.OutCubic }
            }

            AU.ElevationShadow {
                anchors.fill: cancelRect
                elevation: 2
                radius: cancelRect.radius
            }

            Rectangle {
                id: cancelRect
                anchors.fill: cancelCardHost
                radius: control.AU.ThemeScope.metrics.radiusLgIncreased
                color: AU.Theme.withAlpha(
                    control.AU.ThemeScope.colors.surfaceContainerHigh,
                    AU.Theme.reduceTransparency ? 1.0 : (control.AU.ThemeScope.effectiveDark ? 0.96 : 0.98)
                )
                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                border.color: control.AU.ThemeScope.colors.outlineVariant

                AU.StateLayer {
                    hovered: cancelHover.hovered
                    pressed: cancelTap.pressed
                    radius: cancelRect.radius
                    stateColor: control.AU.ThemeScope.colors.primary
                }

                AU.Text {
                    anchors.centerIn: cancelRect
                    text: control.cancelText
                    typescale: "titleSmall"
                    font.weight: Font.DemiBold
                    color: control.AU.ThemeScope.colors.primary
                }

                HoverHandler {
                    id: cancelHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    id: cancelTap
                    onTapped: {
                        control._actionChosen = true
                        if (control.hapticEnabled)
                            AU.Haptics.trigger(AU.HapticStyle.Light)
                        control.canceled()
                        control.close()
                    }
                }
            }
        }
    }
}
