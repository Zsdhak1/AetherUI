pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.ComboBox {
    id: control

    property int controlSize: AU.ControlSize.Standard
    property bool invalid: false
    property string placeholderText: ""
    property int leadingIcon: AU.IconName.None
    property bool pill: false
    property bool clearable: false
    property int popupMaxHeight: 260
    property bool morphEnabled: true
    property bool searchable: false
    property string searchPlaceholder: "Filter..."
    property bool multiSelect: false
    property list<int> selectedIndices: []
    readonly property var selectedValues: control._computeSelectedValues()
    readonly property var selectedTexts: control._computeSelectedTexts()
    property string _searchQuery: ""

    signal selectionChanged()

    property real _shakeX: 0.0
    property real _popupMorphTarget: 0.0
    property bool _openAbove: false
    property int _hoveredRowIndex: -1
    property bool _hadHighlighted: false
    property real _lastHlTargetY: 0.0

    readonly property bool _focused: control.activeFocus || control.popup.visible
    readonly property int _selectedCount: control.multiSelect
        ? control.selectedIndices.length
        : 0
    readonly property bool _showClear: control.clearable && control.enabled && (
        control.multiSelect
            ? control._selectedCount > 0
            : control.currentIndex >= 0
    )
    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return control.AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return control.AU.ThemeScope.metrics.controlHeight + 6
        return control.AU.ThemeScope.metrics.controlHeight
    }

    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : control.AU.ThemeScope.metrics.iconSizeButton
    readonly property int _clearBtnSize: Math.max(20, control._iconSize + 4)
    readonly property string _textTypescale: control.controlSize === AU.ControlSize.Small
        ? "bodySmall"
        : (control.controlSize === AU.ControlSize.Large ? "bodyLarge" : "bodyMedium")

    readonly property real _popupWP: control.morphEnabled ? popupWidthSpring.value : 1.0
    readonly property real _popupHP: control.morphEnabled ? popupHeightSpring.value : 1.0
    readonly property int _activeHighlightIdx: control._hoveredRowIndex >= 0
        ? control._hoveredRowIndex
        : control.highlightedIndex
    readonly property int _rowStride: control.AU.ThemeScope.metrics.menuItemHeight + 2
    readonly property bool _hasHighlighted: control.popup.visible
        && control._activeHighlightIdx >= 0
        && control._activeHighlightIdx < control.count
        && control.rowMatchesQuery(control._activeHighlightIdx)
    readonly property Item _hlItem: control._hasHighlighted
        ? popupList.itemAtIndex(control._activeHighlightIdx)
        : null
    readonly property real _hlTargetY: control._hlItem
        ? control._hlItem.y
        : (control._hasHighlighted ? control._activeHighlightIdx * control._rowStride : control._lastHlTargetY)

    on_HlTargetYChanged: {
        if (control._hasHighlighted)
            control._lastHlTargetY = control._hlTargetY
    }

    on_SearchQueryChanged: {
        if (control._hasHighlighted) {
            control._lastHlTargetY = control._hlTargetY
            if (AU.Theme.reduceMotion)
                highlightYSpring.snapTo(control._lastHlTargetY)
        }
    }

    readonly property real _chipsAvailWidth: Math.max(0,
        control.availableWidth
        - (control.leadingIcon !== AU.IconName.None ? control._iconSize + 6 : 0))
    readonly property int _maxVisibleChips: control._selectedCount <= 1
        ? control._selectedCount
        : (control._chipsAvailWidth >= 196 ? 2 : 1)
    readonly property int _overflowChipCount: Math.max(0, control._selectedCount - control._maxVisibleChips)
    readonly property real _overflowTagReserve: control._overflowChipCount > 0 ? 40 : 0
    readonly property real _perChipMaxWidth: control._maxVisibleChips > 0
        ? Math.max(48, Math.floor((control._chipsAvailWidth - control._overflowTagReserve - (control._maxVisibleChips - 1) * 4) / control._maxVisibleChips))
        : 0

    readonly property bool springRunning: focusExpandSpring.running
        || chevronSpring.running
        || clearSpring.running
        || popupWidthSpring.running
        || popupHeightSpring.running
        || highlightYSpring.running
        || highlightOpacitySpring.running
        || shakeAnim.running

    function rowMatchesQuery(idx: int): bool {
        if (!control.searchable)
            return true
        const q = control._searchQuery.trim().toLowerCase()
        if (q.length === 0)
            return true
        return control.textAt(idx).toLowerCase().indexOf(q) >= 0
    }

    function _matchingCount(): int {
        if (!control.searchable)
            return control.count
        let n = 0
        for (let i = 0; i < control.count; ++i) {
            if (control.rowMatchesQuery(i))
                n += 1
        }
        return n
    }

    function isIndexSelected(idx: int): bool {
        if (!control.multiSelect)
            return idx === control.currentIndex
        for (let i = 0; i < control.selectedIndices.length; ++i) {
            if (control.selectedIndices[i] === idx)
                return true
        }
        return false
    }

    function toggleIndex(idx: int): void {
        if (idx < 0 || idx >= control.count)
            return
        if (!control.multiSelect) {
            control.currentIndex = idx
            return
        }
        const cur = []
        for (let i = 0; i < control.selectedIndices.length; ++i)
            cur.push(control.selectedIndices[i])
        const pos = cur.indexOf(idx)
        if (pos >= 0)
            cur.splice(pos, 1)
        else
            cur.push(idx)
        cur.sort(function(a, b) { return a - b })
        control.selectedIndices = cur
        control.selectionChanged()
    }

    function clearSelection(): void {
        if (control.multiSelect) {
            control.selectedIndices = []
            control.selectionChanged()
        }
        control.currentIndex = -1
    }

    function _computeSelectedTexts(): list<string> {
        const res = []
        if (!control.multiSelect)
            return res
        for (let i = 0; i < control.selectedIndices.length; ++i) {
            const idx = control.selectedIndices[i]
            if (idx >= 0 && idx < control.count)
                res.push(control.textAt(idx))
        }
        return res
    }

    function _computeSelectedValues(): var {
        const res = []
        if (!control.multiSelect)
            return res
        for (let i = 0; i < control.selectedIndices.length; ++i) {
            const idx = control.selectedIndices[i]
            if (idx >= 0 && idx < control.count) {
                const val = control.valueAt(idx)
                res.push(val !== undefined ? val : control.textAt(idx))
            }
        }
        return res
    }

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
        id: chevronSpring
        preset: "custom"
        stiffness: 560.0
        dampingRatio: 0.56
        targetValue: control.popup.visible ? 180.0 : 0.0
    }

    AU.SpringBehavior {
        id: clearSpring
        preset: "custom"
        stiffness: 900.0
        dampingRatio: 0.56
        targetValue: control._showClear ? 1.0 : 0.0
    }

    // Width expands swiftly first on open; height unfolds elastically behind it
    AU.SpringBehavior {
        id: popupWidthSpring
        preset: "custom"
        stiffness: control._popupMorphTarget > 0.5 ? 680.0 : 780.0
        dampingRatio: control._popupMorphTarget > 0.5 ? 0.72 : 0.92
        targetValue: control._popupMorphTarget
    }

    AU.SpringBehavior {
        id: popupHeightSpring
        preset: "custom"
        stiffness: control._popupMorphTarget > 0.5 ? 340.0 : 1200.0
        dampingRatio: control._popupMorphTarget > 0.5 ? 0.64 : 0.94
        targetValue: control._popupMorphTarget
    }

    AU.SpringBehavior {
        id: highlightYSpring
        preset: "custom"
        stiffness: 1600.0
        dampingRatio: 0.85
        targetValue: control._lastHlTargetY
    }

    AU.SpringBehavior {
        id: highlightOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: control._hasHighlighted ? 1.0 : 0.0
    }

    on_ActiveHighlightIdxChanged: {
        if (control._hasHighlighted) {
            if (!control._hadHighlighted || AU.Theme.reduceMotion) {
                highlightYSpring.snapTo(control._hlTargetY)
            }
            control._hadHighlighted = true
        } else {
            control._hadHighlighted = false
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
    topPadding: 0
    bottomPadding: 0
    leftPadding: control.AU.ThemeScope.metrics.formPaddingH
    rightPadding: control.AU.ThemeScope.metrics.formPaddingH + 22
        + (control._showClear ? control._clearBtnSize + 4 : 0)

    implicitWidth: Math.max(168, control.implicitContentWidth + control.leftPadding + control.rightPadding)
    implicitHeight: control._targetHeight

    background: Item {
        id: bgHost
        implicitWidth: 168
        implicitHeight: control._targetHeight

        Rectangle {
            id: bgRect
            objectName: "comboBoxBackground"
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

            AU.StateLayer {
                hovered: control.enabled && control.hovered && !control.popup.visible
                pressed: control.enabled && control.down
                radius: bgRect.radius
                stateColor: control.AU.ThemeScope.colors.onSurface
            }

            Rectangle {
                id: focusHalo
                objectName: "comboBoxFocusHalo"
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

    contentItem: RowLayout {
        id: contentRow
        clip: true
        spacing: 6

        AU.Icon {
            visible: control.leadingIcon !== AU.IconName.None
            name: control.leadingIcon
            size: control._iconSize
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outline
                if (control.invalid)
                    return control.AU.ThemeScope.colors.danger
                if (control._focused)
                    return control.AU.ThemeScope.colors.primary
                return control.AU.ThemeScope.colors.onSurfaceVariant
            }
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
        }

        AU.Text {
            visible: !control.multiSelect || control._selectedCount === 0
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: (!control.multiSelect && control.currentIndex >= 0)
                ? control.displayText
                : control.placeholderText
            typescale: control._textTypescale
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outline
                if (!control.multiSelect && control.currentIndex >= 0)
                    return control.AU.ThemeScope.colors.onSurface
                return control.AU.ThemeScope.colors.onSurfaceVariant
            }
            elide: Text.ElideRight
        }

        RowLayout {
            id: multiChipsRow
            objectName: "comboMultiChips"
            visible: control.multiSelect && control._selectedCount > 0
            clip: true
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            Repeater {
                model: control._maxVisibleChips

                delegate: AU.Tag {
                    id: chipTag
                    required property int index
                    readonly property int _sourceIdx: Number(control.selectedIndices[chipTag.index])

                    controlSize: AU.ControlSize.Small
                    tone: AU.Tone.Primary
                    text: (control.count > chipTag._sourceIdx && chipTag._sourceIdx >= 0)
                        ? control.textAt(chipTag._sourceIdx)
                        : ""
                    closable: control.enabled
                    Layout.maximumWidth: Math.min(104, control._perChipMaxWidth)
                    Layout.alignment: Qt.AlignVCenter
                    onClosed: control.toggleIndex(chipTag._sourceIdx)
                }
            }

            AU.Tag {
                visible: control._overflowChipCount > 0
                controlSize: AU.ControlSize.Small
                tone: AU.Tone.Neutral
                tabularNumbers: true
                text: "+" + control._overflowChipCount
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
            }
        }
    }

    Item {
        id: clearButton
        objectName: "comboClearButton"
        z: 3
        visible: control._showClear || clearSpring.value > 0.02
        enabled: control._showClear
        width: control._clearBtnSize
        height: control._clearBtnSize
        x: indicatorItem.x - control._clearBtnSize - 4
        y: Math.round((control.height - clearButton.height) * 0.5)
        scale: Math.max(0.0, clearSpring.value)
        opacity: Math.max(0.0, Math.min(1.0, clearSpring.value))

        Rectangle {
            id: clearBg
            anchors.fill: clearButton
            radius: clearBg.width * 0.5
            color: "transparent"

            AU.StateLayer {
                hovered: clearMouse.containsMouse && clearButton.enabled
                pressed: clearMouse.pressed && clearButton.enabled
                radius: clearBg.radius
                stateColor: control.AU.ThemeScope.colors.onSurface
            }
        }

        AU.Icon {
            anchors.centerIn: clearButton
            name: AU.IconName.Close
            size: Math.max(12, control._iconSize - 2)
            color: control.AU.ThemeScope.colors.onSurfaceVariant
        }

        MouseArea {
            id: clearMouse
            anchors.fill: clearButton
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor
            onClicked: (mouse) => {
                mouse.accepted = true
                control.clearSelection()
            }
        }
    }

    indicator: Item {
        id: indicatorItem
        x: control.width - indicatorItem.width - control.AU.ThemeScope.metrics.formPaddingH
        y: Math.round((control.height - indicatorItem.height) * 0.5)
        width: 18
        height: 18
        z: 2

        AU.Icon {
            id: chevronGlyph
            objectName: "comboChevron"
            anchors.centerIn: indicatorItem
            name: AU.IconName.ExpandMore
            size: 18
            color: control.invalid
                ? control.AU.ThemeScope.colors.danger
                : (control.enabled
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline)
            rotation: chevronSpring.value
        }
    }

    delegate: T.ItemDelegate {
        id: itemDel
        required property int index

        readonly property bool isCurrent: control.multiSelect
            ? control.isIndexSelected(itemDel.index)
            : (itemDel.index === control.currentIndex)
        readonly property bool _matchesFilter: control.rowMatchesQuery(itemDel.index)

        visible: itemDel._matchesFilter
        width: ListView.view ? ListView.view.width : control.width
        height: itemDel._matchesFilter
            ? (control.AU.ThemeScope.metrics.menuItemHeight + (control.searchable ? 2 : 0))
            : 0
        implicitWidth: Math.max(120, delRow.implicitWidth + 20)
        implicitHeight: itemDel.height
        padding: 0
        topPadding: control.searchable ? 1 : 0
        bottomPadding: control.searchable ? 1 : 0
        leftPadding: 10
        rightPadding: 10
        hoverEnabled: itemDel._matchesFilter
        highlighted: control.highlightedIndex === itemDel.index

        onHoveredChanged: {
            if (itemDel.hovered && itemDel._matchesFilter) {
                control._hoveredRowIndex = itemDel.index
            } else if (control._hoveredRowIndex === itemDel.index) {
                control._hoveredRowIndex = -1
            }
        }

        background: Item {
            id: delBg

            Rectangle {
                id: delPill
                anchors.fill: delBg
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                anchors.topMargin: control.searchable ? 1 : 0
                anchors.bottomMargin: control.searchable ? 1 : 0
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: itemDel.isCurrent
                    ? control.AU.ThemeScope.colors.primaryContainer
                    : "transparent"

                AU.StateLayer {
                    hovered: false
                    pressed: itemDel.down || (control.multiSelect && multiToggleMouse.pressed)
                    radius: delPill.radius
                    stateColor: itemDel.isCurrent
                        ? control.AU.ThemeScope.colors.onPrimaryContainer
                        : control.AU.ThemeScope.colors.onSurface
                }
            }
        }

        contentItem: RowLayout {
            id: delRow
            spacing: 8

            AU.Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: control.textAt(itemDel.index)
                typescale: itemDel.isCurrent ? "labelLarge" : "bodyMedium"
                color: itemDel.isCurrent
                    ? control.AU.ThemeScope.colors.onPrimaryContainer
                    : control.AU.ThemeScope.colors.onSurface
                elide: Text.ElideRight
            }

            AU.Icon {
                visible: itemDel.isCurrent
                Layout.alignment: Qt.AlignVCenter
                name: AU.IconName.Check
                size: 16
                color: control.AU.ThemeScope.colors.onPrimaryContainer
            }
        }

        MouseArea {
            id: multiToggleMouse
            anchors.fill: itemDel
            visible: control.multiSelect && itemDel._matchesFilter
            enabled: control.multiSelect && itemDel._matchesFilter
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: {
                if (multiToggleMouse.containsMouse && itemDel._matchesFilter) {
                    control._hoveredRowIndex = itemDel.index
                } else if (control._hoveredRowIndex === itemDel.index && !itemDel.hovered) {
                    control._hoveredRowIndex = -1
                }
            }
            onClicked: (mouse) => {
                mouse.accepted = true
                control.toggleIndex(itemDel.index)
            }
        }
    }

    popup: T.Popup {
        id: comboPopup

        readonly property real _wClamped: Math.max(0.0, Math.min(1.0, control._popupWP))
        readonly property real _hClamped: Math.max(0.0, Math.min(1.0, control._popupHP))
        readonly property real _startW: Math.max(48, comboPopup.width * 0.72)
        readonly property real _startH: Math.max(24, Math.min(comboPopup.height * 0.24, control.height))
        readonly property real _morphW: Math.max(16, comboPopup._startW + (comboPopup.width - comboPopup._startW) * control._popupWP)
        readonly property real _morphH: Math.max(16, comboPopup._startH + (comboPopup.height - comboPopup._startH) * control._popupHP)
        readonly property real _morphX: (comboPopup.width - comboPopup._morphW) * 0.5
        readonly property real _morphY: control._openAbove ? (comboPopup.height - comboPopup._morphH) : 0.0
        readonly property real _morphRadius: Math.max(
            4,
            control.AU.ThemeScope.metrics.radiusSm
                + (control.AU.ThemeScope.metrics.radiusMd - control.AU.ThemeScope.metrics.radiusSm)
                * Math.min(comboPopup._wClamped, comboPopup._hClamped)
        )
        readonly property real _surfaceOpacity: control.morphEnabled
            ? Math.max(0.0, Math.min(1.0, Math.max(control._popupWP, control._popupHP) / 0.24))
            : 1.0
        readonly property real _contentOpacity: control.morphEnabled
            ? Math.max(0.0, Math.min(1.0, (control._popupWP * 0.55 + control._popupHP * 0.45 - 0.10) / 0.40))
            : 1.0
        readonly property real _contentUniformScale: control.morphEnabled
            ? (0.95 + 0.05 * Math.max(0.0, Math.min(1.02, control._popupHP)))
            : 1.0
        readonly property real _contentDriftY: control.morphEnabled
            ? (control._openAbove ? (1.0 - comboPopup._hClamped) * 6.0 : -(1.0 - comboPopup._hClamped) * 6.0)
            : 0.0
        readonly property real _searchHeaderH: control.searchable ? (searchFieldLoader.height + 4) : 0.0
        readonly property real _listBodyH: (control.searchable && control.count > 0 && control._matchingCount() === 0)
            ? control.AU.ThemeScope.metrics.menuItemHeight
            : popupList.contentHeight

        y: control._openAbove ? (-comboPopup.height - 6) : (control.height + 6)
        width: control.width
        implicitHeight: Math.min(comboPopup._listBodyH, control.popupMaxHeight)
            + comboPopup._searchHeaderH
            + comboPopup.topPadding + comboPopup.bottomPadding
        padding: 5

        onAboutToShow: {
            comboPopup.AU.ThemeScope.syncFrom(control)
            popupContentHost.AU.ThemeScope.syncFrom(control)
            popupBgRoot.AU.ThemeScope.syncFrom(control)

            control._searchQuery = ""

            const estH = Math.min(
                control.count * control._rowStride,
                control.popupMaxHeight
            ) + comboPopup._searchHeaderH + comboPopup.topPadding + comboPopup.bottomPadding
            const scenePos = control.mapToItem(null, 0, 0)
            const winH = control.Window.height > 0 ? control.Window.height : 800
            const spaceBelow = winH - (scenePos.y + control.height + 6)
            const spaceAbove = scenePos.y - 6
            control._openAbove = spaceBelow < estH && spaceAbove > spaceBelow
            control._hoveredRowIndex = -1
            control._hadHighlighted = false
            if (control.morphEnabled && !AU.Theme.reduceMotion) {
                control._popupMorphTarget = 0.0
                popupWidthSpring.snapTo(0.0)
                popupHeightSpring.snapTo(0.0)
                control._popupMorphTarget = 1.0
            } else {
                control._popupMorphTarget = 1.0
                popupWidthSpring.snapTo(1.0)
                popupHeightSpring.snapTo(1.0)
            }
        }

        onOpened: {
        }

        onAboutToHide: {
            control._popupMorphTarget = 0.0
            if (AU.Theme.reduceMotion || !control.morphEnabled) {
                popupWidthSpring.snapTo(0.0)
                popupHeightSpring.snapTo(0.0)
            }
        }

        onClosed: {
            control._hoveredRowIndex = -1
            control._hadHighlighted = false
            control._searchQuery = ""
        }

        enter: Transition {
            PauseAnimation { duration: 0 }
        }

        exit: Transition {
            PauseAnimation {
                duration: (AU.Theme.reduceMotion || !control.morphEnabled) ? 0 : 175
            }
        }

        contentItem: Item {
            id: popupContentHost
            implicitWidth: Math.max(120, control.width - comboPopup.leftPadding - comboPopup.rightPadding)
            implicitHeight: comboPopup._searchHeaderH + comboPopup._listBodyH

            Item {
                id: clipViewport
                objectName: "comboClipViewport"
                x: comboPopup._morphX - comboPopup.leftPadding
                y: comboPopup._morphY - comboPopup.topPadding
                width: comboPopup._morphW
                height: comboPopup._morphH
                clip: true

                Item {
                    id: popupInner
                    x: -clipViewport.x
                    y: -clipViewport.y + comboPopup._contentDriftY
                    width: popupContentHost.width
                    height: popupContentHost.height
                    opacity: comboPopup._contentOpacity

                    transform: Scale {
                        origin.x: popupInner.width * 0.5
                        origin.y: control._openAbove ? popupInner.height : 0.0
                        xScale: comboPopup._contentUniformScale
                        yScale: comboPopup._contentUniformScale
                    }

                    Loader {
                        id: searchFieldLoader
                        objectName: "comboSearchLoader"
                        active: control.searchable
                        visible: control.searchable
                        anchors.left: popupInner.left
                        anchors.right: popupInner.right
                        anchors.top: popupInner.top
                        anchors.leftMargin: 2
                        anchors.rightMargin: 2
                        height: control.searchable ? control.AU.ThemeScope.metrics.smallControlHeight : 0

                        sourceComponent: Component {
                            AU.TextField {
                                id: searchField
                                objectName: "comboSearchField"
                                clearable: true
                                controlSize: AU.ControlSize.Small
                                leadingIcon: AU.IconName.Search
                                placeholderText: control.searchPlaceholder
                                onTextChanged: control._searchQuery = searchField.text

                                Connections {
                                    target: comboPopup
                                    function onAboutToShow(): void {
                                        searchField.text = ""
                                    }
                                    function onOpened(): void {
                                        if (control.searchable)
                                            searchField.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }

                    ListView {
                        id: popupList
                        anchors.left: popupInner.left
                        anchors.right: popupInner.right
                        anchors.top: control.searchable ? searchFieldLoader.bottom : popupInner.top
                        anchors.topMargin: control.searchable ? 4 : 0
                        anchors.bottom: popupInner.bottom
                        clip: true
                        implicitHeight: popupList.contentHeight
                        model: comboPopup.visible ? control.delegateModel : null
                        currentIndex: control.highlightedIndex
                        spacing: control.searchable ? 0 : 2

                        Rectangle {
                            id: comboHoverPill
                            objectName: "comboHoverPill"
                            z: -1
                            x: 2
                            width: Math.max(0, popupList.width - 4)
                            y: highlightYSpring.value - popupList.contentY + (control.searchable ? 1 : 0)
                            height: control.AU.ThemeScope.metrics.menuItemHeight
                            radius: control.AU.ThemeScope.metrics.radiusSm
                            antialiasing: true
                            opacity: Math.max(0.0, Math.min(1.0, highlightOpacitySpring.value))
                            color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                        }

                        AU.Text {
                            visible: control.searchable && control.count > 0 && control._matchingCount() === 0
                            anchors.centerIn: popupList
                            text: "No matching options"
                            typescale: "bodySmall"
                            color: control.AU.ThemeScope.colors.onSurfaceVariant
                        }
                    }
                }
            }
        }

        background: Item {
            id: popupBgRoot

            AU.ElevationShadow {
                anchors.fill: popupBgRect
                elevation: 2
                radius: popupBgRect.radius
                opacity: comboPopup._surfaceOpacity
            }

            Rectangle {
                id: popupBgRect
                objectName: "comboPopupBackground"
                x: comboPopup._morphX
                y: comboPopup._morphY
                width: comboPopup._morphW
                height: comboPopup._morphH
                radius: comboPopup._morphRadius
                opacity: comboPopup._surfaceOpacity
                antialiasing: true
                color: control.AU.ThemeScope.colors.surfaceContainerHigh
                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                border.color: control.AU.ThemeScope.colors.outlineVariant
            }
        }
    }
}
