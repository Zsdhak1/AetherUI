pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Popup {
    id: control

    AU.CommandModel {
        id: defaultModel
    }

    property AU.CommandModel model: defaultModel
    property string placeholderText: "Type a command or search..."
    property string shortcut: "Ctrl+K"
    property bool enableShortcut: true
    property bool showFooterHints: true
    property real maxListHeight: 340

    readonly property bool springRunning: widthSpring.running
        || heightSpring.running
        || slideSpring.running
        || hoverYSpring.running
        || hoverHSpring.running
        || hoverOpacitySpring.running

    signal executed(string commandId)

    property real _morphTarget: 0.0
    property int _highlightedRow: -1
    property int _hoveredRow: -1
    property bool _hadHover: false
    property real _hoverTargetY: 0.0
    property real _hoverTargetH: 42.0
    property Item _previousFocusItem: null

    readonly property real _parentW: control.parent
        ? control.parent.width
        : (bgRoot.Window.width > 0 ? bgRoot.Window.width : 1280)
    readonly property real _parentH: control.parent
        ? control.parent.height
        : (bgRoot.Window.height > 0 ? bgRoot.Window.height : 800)

    readonly property real _wP: widthSpring.value
    readonly property real _hP: heightSpring.value
    readonly property real _wClamped: Math.max(0.0, Math.min(1.0, control._wP))
    readonly property real _hClamped: Math.max(0.0, Math.min(1.0, control._hP))
    readonly property real _startW: Math.max(180, control.width * 0.84)
    readonly property real _startH: Math.max(52, Math.min(control.height * 0.36, 96))
    readonly property real _morphW: Math.max(16, control._startW + (control.width - control._startW) * control._wP)
    readonly property real _morphH: Math.max(16, control._startH + (control.height - control._startH) * control._hP)
    readonly property real _morphX: (control.width - control._morphW) * 0.5
    readonly property real _morphY: 0.0
    readonly property real _surfaceOpacity: Math.max(0.0, Math.min(1.0, Math.max(control._wP, control._hP) / 0.24))
    readonly property real _contentOpacity: Math.max(0.0, Math.min(1.0, (control._wP * 0.55 + control._hP * 0.45 - 0.10) / 0.40))
    readonly property real _contentScale: 0.96 + 0.04 * Math.max(0.0, Math.min(1.02, control._hP))

    readonly property int _rowCount: control.model ? control.model.count : 0
    readonly property bool _hoverPillActive: control.visible
        && control._hoveredRow >= 0
        && control._hoveredRow < control._rowCount
        && control._hoveredRow !== control._highlightedRow
        && !control._isHeaderRow(control._hoveredRow)

    readonly property real _searchBarH: 48
    readonly property real _footerH: control.showFooterHints ? 36 : 0
    readonly property real _listViewportH: control._rowCount > 0
        ? Math.min(control.maxListHeight, Math.max(40, resultList.contentHeight + 12))
        : 84

    function _capturePreviousFocus(): void {
        if (control._previousFocusItem !== null)
            return
        const win = bgRoot.Window.window
            ? bgRoot.Window.window
            : (control.parent ? control.parent.Window.window : null)
        if (win && win.activeFocusItem)
            control._previousFocusItem = win.activeFocusItem
    }

    function _restorePreviousFocus(): void {
        const prev = control._previousFocusItem
        control._previousFocusItem = null
        if (prev && prev.visible && prev.enabled)
            prev.forceActiveFocus()
    }

    function _isHeaderRow(row: int): bool {
        if (!control.model || row < 0 || row >= control.model.count)
            return false
        const idx = control.model.index(row, 0)
        return control.model.data(idx, AU.CommandModel.IsGroupHeaderRole) === true
    }

    function _moveHighlight(delta: int): void {
        if (!control.model || control.model.count <= 0) {
            control._highlightedRow = -1
            return
        }
        const nextRow = control.model.nextSelectableRow(control._highlightedRow, delta)
        control._highlightedRow = nextRow
        if (nextRow >= 0)
            resultList.positionViewAtIndex(nextRow, ListView.Contain)
    }

    function _executeRow(row: int): void {
        if (!control.model || row < 0 || row >= control.model.count)
            return
        if (control._isHeaderRow(row))
            return
        const idx = control.model.index(row, 0)
        const cmdId = String(control.model.data(idx, AU.CommandModel.CommandIdRole))
        if (cmdId.length === 0)
            return
        control.model.recordExecution(cmdId)
        control.executed(cmdId)
        control.close()
    }

    function _updateHoverRow(row: int): void {
        if (row < 0 || row >= control._rowCount || control._isHeaderRow(row)) {
            control._hoveredRow = -1
            control._hadHover = false
            return
        }
        const item = resultList.itemAtIndex(row)
        if (!item) {
            control._hoveredRow = -1
            control._hadHover = false
            return
        }
        const ty = item.y + 2
        const th = Math.max(24, item.height - 4)
        if (!control._hadHover || AU.Theme.reduceMotion) {
            hoverYSpring.snapTo(ty)
            hoverHSpring.snapTo(th)
        }
        control._hoverTargetY = ty
        control._hoverTargetH = th
        control._hoveredRow = row
        control._hadHover = true
    }

    function openPalette(initialQuery = ""): void {
        control._capturePreviousFocus()
        const q = initialQuery !== undefined && initialQuery !== null ? String(initialQuery) : ""
        searchInput.text = q
        if (control.model)
            control.model.query = q
        control._highlightedRow = control.model ? control.model.firstSelectableRow() : -1
        control.open()
    }

    function registerCommand(id,
                             title,
                             subtitle = "",
                             group = "",
                             iconName = "",
                             shortcut = "",
                             keywords = ""): void {
        if (!control.model)
            return
        control.model.registerCommand(
            String(id),
            String(title),
            subtitle !== undefined && subtitle !== null ? String(subtitle) : "",
            group !== undefined && group !== null ? String(group) : "",
            iconName !== undefined && iconName !== null ? String(iconName) : "",
            shortcut !== undefined && shortcut !== null ? String(shortcut) : "",
            keywords !== undefined && keywords !== null ? String(keywords) : ""
        )
    }

    function loadCommands(items: var): void {
        if (!control.model)
            return
        control.model.loadCommands(items)
    }

    parent: T.Overlay.overlay
    modal: true
    focus: true
    z: AU.OverlayZ.CommandPalette
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside
    padding: 0
    width: Math.max(280, Math.min(560, control._parentW - 48))
    x: Math.round((control._parentW - control.width) * 0.5)
    y: Math.round(Math.max(20, control._parentH * 0.14) + slideSpring.value)
    implicitWidth: Math.max(280, Math.min(560, control._parentW - 48))
    implicitHeight: control._searchBarH
        + AU.Theme.hairline
        + control._listViewportH
        + (control.showFooterHints ? (AU.Theme.hairline + control._footerH) : 0)

    Shortcut {
        sequence: control.shortcut
        context: Qt.ApplicationShortcut
        enabled: control.enableShortcut && !control.visible
        onActivated: control.openPalette("")
    }

    AU.SpringBehavior {
        id: widthSpring
        preset: "custom"
        stiffness: control._morphTarget > 0.5 ? 640.0 : 760.0
        dampingRatio: control._morphTarget > 0.5 ? 0.74 : 0.94
        targetValue: control._morphTarget
    }

    AU.SpringBehavior {
        id: heightSpring
        preset: "custom"
        stiffness: control._morphTarget > 0.5 ? 360.0 : 1200.0
        dampingRatio: control._morphTarget > 0.5 ? 0.68 : 0.94
        targetValue: control._morphTarget
    }

    AU.SpringBehavior {
        id: slideSpring
        preset: "custom"
        stiffness: 420.0
        dampingRatio: 0.76
        targetValue: 0.0
    }

    AU.SpringBehavior {
        id: hoverYSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetY
    }

    AU.SpringBehavior {
        id: hoverHSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetH
    }

    AU.SpringBehavior {
        id: hoverOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: control._hoverPillActive ? 1.0 : 0.0
    }

    onAboutToShow: {
        control._capturePreviousFocus()
        contentHost.AU.ThemeScope.syncFrom(control)
        bgRoot.AU.ThemeScope.syncFrom(control)
        control._hoveredRow = -1
        control._hadHover = false
        if (control.model) {
            if (control._highlightedRow < 0
                    || control._highlightedRow >= control.model.count
                    || control._isHeaderRow(control._highlightedRow)) {
                control._highlightedRow = control.model.firstSelectableRow()
            }
        }
        if (AU.Theme.reduceMotion) {
            control._morphTarget = 1.0
            widthSpring.snapTo(1.0)
            heightSpring.snapTo(1.0)
            slideSpring.snapTo(0.0)
        } else {
            control._morphTarget = 0.0
            widthSpring.snapTo(0.0)
            heightSpring.snapTo(0.0)
            control._morphTarget = 1.0
            slideSpring.snapTo(-12.0)
            slideSpring.solver.target = 0.0
        }
    }

    onOpened: {
        searchInput.forceActiveFocus()
        if (control._highlightedRow >= 0)
            resultList.positionViewAtIndex(control._highlightedRow, ListView.Contain)
    }

    onAboutToHide: {
        control._morphTarget = 0.0
        if (AU.Theme.reduceMotion) {
            widthSpring.snapTo(0.0)
            heightSpring.snapTo(0.0)
        }
        slideSpring.snapTo(0.0)
    }

    onClosed: {
        control._hoveredRow = -1
        control._hadHover = false
        slideSpring.snapTo(0.0)
        control._restorePreviousFocus()
    }

    T.Overlay.modal: Rectangle {
        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.scrim, control.AU.ThemeScope.effectiveDark ? 0.46 : 0.32)
    }

    enter: Transition {
        PauseAnimation { duration: 0 }
    }

    exit: Transition {
        PauseAnimation {
            duration: AU.Theme.reduceMotion ? 0 : 165
        }
    }

    background: Item {
        id: bgRoot

        AU.ElevationShadow {
            anchors.fill: bgRect
            elevation: 3
            radius: bgRect.radius
            opacity: control._surfaceOpacity
        }

        Rectangle {
            id: bgRect
            objectName: "commandPaletteBackground"
            x: control._morphX
            y: control._morphY
            width: control._morphW
            height: control._morphH
            radius: control.AU.ThemeScope.metrics.radiusLg
            opacity: control._surfaceOpacity
            antialiasing: true
            color: control.AU.ThemeScope.colors.surfaceContainerHigh
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant
        }
    }

    contentItem: Item {
        id: contentHost
        implicitWidth: control.width
        implicitHeight: control.implicitHeight

        Item {
            id: clipViewport
            objectName: "commandPaletteClipViewport"
            x: control._morphX
            y: control._morphY
            width: control._morphW
            height: control._morphH
            clip: true

            ColumnLayout {
                id: paletteColumn
                x: -clipViewport.x
                y: -clipViewport.y
                width: contentHost.width
                height: contentHost.height
                spacing: 0
                opacity: control._contentOpacity

                transform: Scale {
                    origin.x: paletteColumn.width * 0.5
                    origin.y: 0
                    xScale: control._contentScale
                    yScale: control._contentScale
                }

                Item {
                    id: searchHeader
                    objectName: "commandPaletteSearchHeader"
                    Layout.fillWidth: true
                    Layout.preferredHeight: control._searchBarH

                    RowLayout {
                        anchors.fill: searchHeader
                        anchors.leftMargin: 16
                        anchors.rightMargin: 12
                        spacing: 10

                        AU.Icon {
                            Layout.alignment: Qt.AlignVCenter
                            name: AU.IconName.Search
                            size: 18
                            color: searchInput.activeFocus
                                ? control.AU.ThemeScope.colors.primary
                                : control.AU.ThemeScope.colors.onSurfaceVariant
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            AU.Text {
                                anchors.fill: parent
                                text: control.placeholderText
                                font.family: AU.Theme.uiFontFamily
                                font.pixelSize: 14
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                                visible: searchInput.text.length === 0
                                    && searchInput.preeditText.length === 0
                            }

                            TextInput {
                                id: searchInput
                                objectName: "commandPaletteSearchInput"
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                selectByMouse: true
                                clip: true
                                font.family: AU.Theme.uiFontFamily
                                font.pixelSize: 14
                                font.preferTypoLineMetrics: true
                                font.contextFontMerging: true
                                color: control.AU.ThemeScope.colors.onSurface
                                selectionColor: control.AU.ThemeScope.colors.primaryContainer
                                selectedTextColor: control.AU.ThemeScope.colors.onPrimaryContainer

                                onTextChanged: {
                                    if (!control.model)
                                        return
                                    if (control.model.query !== searchInput.text)
                                        control.model.query = searchInput.text
                                    control._hoveredRow = -1
                                    control._hadHover = false
                                    control._highlightedRow = control.model.firstSelectableRow()
                                    if (control._highlightedRow >= 0)
                                        resultList.positionViewAtBeginning()
                                }

                                Keys.onUpPressed: (event) => {
                                    control._moveHighlight(-1)
                                    event.accepted = true
                                }

                                Keys.onDownPressed: (event) => {
                                    control._moveHighlight(1)
                                    event.accepted = true
                                }

                                Keys.onPressed: (event) => {
                                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        control._executeRow(control._highlightedRow)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Escape) {
                                        control.close()
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Home) {
                                        if (control.model) {
                                            control._highlightedRow = control.model.firstSelectableRow()
                                            if (control._highlightedRow >= 0)
                                                resultList.positionViewAtIndex(control._highlightedRow, ListView.Contain)
                                        }
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_End) {
                                        if (control.model) {
                                            control._highlightedRow = control.model.nextSelectableRow(-1, -1)
                                            if (control._highlightedRow >= 0)
                                                resultList.positionViewAtIndex(control._highlightedRow, ListView.Contain)
                                        }
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_PageUp) {
                                        control._moveHighlight(-5)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_PageDown) {
                                        control._moveHighlight(5)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                                        event.accepted = true
                                    }
                                }
                            }
                        }

                        AU.IconButton {
                            id: clearQueryBtn
                            objectName: "commandPaletteClearButton"
                            visible: searchInput.text.length > 0
                            Layout.alignment: Qt.AlignVCenter
                            iconName: AU.IconName.Close
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Text
                            onClicked: {
                                searchInput.text = ""
                                searchInput.forceActiveFocus()
                            }
                        }
                    }
                }

                AU.Divider {
                    Layout.fillWidth: true
                }

                Item {
                    id: listArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredHeight: control._listViewportH

                    ListView {
                        id: resultList
                        objectName: "commandPaletteList"
                        anchors.fill: listArea
                        topMargin: 6
                        bottomMargin: 6
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: control.model
                        currentIndex: control._highlightedRow
                        T.ScrollBar.vertical: AU.ScrollBar {}

                        HoverHandler {
                            id: listHoverHandler
                            enabled: control.visible

                            onHoveredChanged: {
                                if (!listHoverHandler.hovered)
                                    control._updateHoverRow(-1)
                            }

                            onPointChanged: {
                                const ptY = listHoverHandler.point.position.y + resultList.contentY
                                const rowIdx = resultList.indexAt(listHoverHandler.point.position.x, ptY)
                                control._updateHoverRow(rowIdx)
                            }
                        }

                        Rectangle {
                            id: commandHoverPill
                            objectName: "commandPaletteHoverPill"
                            z: -1
                            x: 8
                            width: Math.max(0, resultList.width - 16)
                            y: hoverYSpring.value - resultList.contentY
                            height: Math.max(0, hoverHSpring.value)
                            radius: control.AU.ThemeScope.metrics.radiusSm
                            antialiasing: true
                            color: control.AU.ThemeScope.colors.onSurface
                            opacity: Math.max(0.0, Math.min(1.0, hoverOpacitySpring.value))
                                * (control.AU.ThemeScope.effectiveDark ? 0.09 : 0.06)
                            visible: commandHoverPill.opacity > 0.004 && commandHoverPill.height > 0.5
                        }

                        delegate: Item {
                            id: rowDel
                            required property int index
                            required property string commandId
                            required property string title
                            required property string subtitle
                            required property string group
                            required property string iconName
                            required property string shortcut
                            required property bool isGroupHeader

                            readonly property bool isHighlighted: !rowDel.isGroupHeader
                                && rowDel.index === control._highlightedRow
                            readonly property string _glyph: (!rowDel.isGroupHeader && rowDel.iconName.length > 0)
                                ? AU.Theme.iconGlyphByName(rowDel.iconName)
                                : ""

                            objectName: rowDel.isGroupHeader
                                ? ("commandGroupHeader_" + rowDel.index)
                                : ("commandRow_" + rowDel.commandId)
                            width: resultList.width
                            height: rowDel.isGroupHeader
                                ? 26
                                : (rowDel.subtitle.length > 0 ? 50 : 40)
                            z: 1

                            AU.Text {
                                visible: rowDel.isGroupHeader
                                anchors.left: rowDel.left
                                anchors.right: rowDel.right
                                anchors.bottom: rowDel.bottom
                                anchors.leftMargin: 16
                                anchors.rightMargin: 16
                                anchors.bottomMargin: 4
                                text: rowDel.title
                                typescale: "labelSmall"
                                font.letterSpacing: 0.4
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                id: activePill
                                visible: !rowDel.isGroupHeader && rowDel.isHighlighted
                                anchors.fill: rowDel
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                anchors.topMargin: 2
                                anchors.bottomMargin: 2
                                radius: control.AU.ThemeScope.metrics.radiusSm
                                antialiasing: true
                                color: control.AU.ThemeScope.colors.primaryContainer

                                Rectangle {
                                    anchors.left: activePill.left
                                    anchors.leftMargin: 3
                                    anchors.verticalCenter: activePill.verticalCenter
                                    width: 3
                                    height: Math.max(12, Math.round(activePill.height * 0.52))
                                    radius: 1.5
                                    color: control.AU.ThemeScope.colors.primary
                                }
                            }

                            AU.StateLayer {
                                visible: !rowDel.isGroupHeader
                                anchors.fill: rowDel
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                anchors.topMargin: 2
                                anchors.bottomMargin: 2
                                hovered: false
                                pressed: !rowDel.isGroupHeader && rowMouse.pressed
                                selected: rowDel.isHighlighted
                                radius: control.AU.ThemeScope.metrics.radiusSm
                                stateColor: rowDel.isHighlighted
                                    ? control.AU.ThemeScope.colors.onPrimaryContainer
                                    : control.AU.ThemeScope.colors.onSurface
                            }

                            RowLayout {
                                visible: !rowDel.isGroupHeader
                                anchors.fill: rowDel
                                anchors.leftMargin: 18
                                anchors.rightMargin: 16
                                spacing: 10

                                Text {
                                    visible: rowDel._glyph.length > 0
                                    Layout.alignment: Qt.AlignVCenter
                                    Layout.preferredWidth: 18
                                    text: rowDel._glyph
                                    font.family: AU.Theme.iconOutlineFamily
                                    font.pixelSize: 18
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    renderType: Text.CurveRendering
                                    color: rowDel.isHighlighted
                                        ? control.AU.ThemeScope.colors.onPrimaryContainer
                                        : control.AU.ThemeScope.colors.onSurfaceVariant
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: 1

                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: rowDel.title
                                        typescale: "bodyMedium"
                                        font.weight: rowDel.isHighlighted ? Font.DemiBold : Font.Normal
                                        color: rowDel.isHighlighted
                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                            : control.AU.ThemeScope.colors.onSurface
                                        elide: Text.ElideRight
                                    }

                                    AU.Text {
                                        visible: rowDel.subtitle.length > 0
                                        Layout.fillWidth: true
                                        text: rowDel.subtitle
                                        typescale: "bodySmall"
                                        color: rowDel.isHighlighted
                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                            : control.AU.ThemeScope.colors.onSurfaceVariant
                                        opacity: rowDel.isHighlighted ? 0.85 : 1.0
                                        elide: Text.ElideRight
                                    }
                                }

                                Kbd {
                                    visible: rowDel.shortcut.length > 0
                                    Layout.alignment: Qt.AlignVCenter
                                    text: rowDel.shortcut
                                    split: true
                                    compact: true
                                    active: rowDel.isHighlighted
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: rowDel
                                enabled: !rowDel.isGroupHeader
                                visible: !rowDel.isGroupHeader
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton
                                cursorShape: Qt.PointingHandCursor

                                onEntered: control._updateHoverRow(rowDel.index)
                                onExited: {
                                    if (control._hoveredRow === rowDel.index)
                                        control._updateHoverRow(-1)
                                }
                                onClicked: {
                                    control._highlightedRow = rowDel.index
                                    control._executeRow(rowDel.index)
                                }
                            }
                        }
                    }

                    Column {
                        id: emptyState
                        objectName: "commandPaletteEmptyState"
                        visible: control._rowCount === 0
                        anchors.centerIn: listArea
                        spacing: 4

                        AU.Icon {
                            anchors.horizontalCenter: emptyState.horizontalCenter
                            name: AU.IconName.Search
                            size: 20
                            color: control.AU.ThemeScope.colors.outline
                        }

                        AU.Text {
                            anchors.horizontalCenter: emptyState.horizontalCenter
                            text: "No matching commands"
                            typescale: "bodyMedium"
                            color: control.AU.ThemeScope.colors.onSurfaceVariant
                        }
                    }
                }

                AU.Divider {
                    visible: control.showFooterHints
                    Layout.fillWidth: true
                }

                Item {
                    id: footerBar
                    objectName: "commandPaletteFooter"
                    visible: control.showFooterHints
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36

                    RowLayout {
                        anchors.fill: footerBar
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 14

                        Row {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 6

                            Kbd {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "↑↓"
                                compact: true
                            }

                            AU.Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Navigate"
                                typescale: "labelSmall"
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                            }
                        }

                        Row {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 6

                            Kbd {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "↵"
                                compact: true
                            }

                            AU.Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Execute"
                                typescale: "labelSmall"
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                            }
                        }

                        Row {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 6

                            Kbd {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Esc"
                                compact: true
                            }

                            AU.Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Close"
                                typescale: "labelSmall"
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    }
}
