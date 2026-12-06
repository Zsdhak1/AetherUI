pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property var columns: []
    property var rows: []
    property int currentRow: -1
    property int sortColumn: -1
    property bool sortAscending: true
    property bool striped: true
    property string emptyText: "No data available"
    property string emptySubtitle: ""
    property int emptyIcon: AU.IconName.Storage
    property int tone: AU.Tone.Primary
    property bool showSelectedIndicator: true
    property bool resizableColumns: true
    property bool showColumnDividers: false
    property bool showRowDividers: true
    property bool loading: false
    property bool showFooter: false
    property alias footerContent: footerSlot.data

    property int selectionMode: AU.TableSelectionMode.SingleRow
    property list<int> selectedRows: []
    property string filterText: ""
    property bool movableColumns: true
    property Component emptyComponent: null

    signal rowClicked(int rowIndex)
    signal rowDoubleClicked(int rowIndex)
    signal sortRequested(int columnIndex, bool ascending)
    signal selectionChanged()
    signal rowToggled(int rowIndex, bool selected)
    signal columnMoved(int fromIndex, int toIndex)

    property var _colWidthOverrides: ({})
    property int _layoutRevision: 0
    property int _hoveredVisualRow: -1
    property bool _hadHoveredRow: false
    property int _dragFromCol: -1
    property int _dragTargetCol: -1
    property bool _draggingCol: false
    property bool _syncingSelection: false

    readonly property bool _multiSelectMode: control.selectionMode === AU.TableSelectionMode.MultiRow
    readonly property int _checkColWidth: control._multiSelectMode ? 36 : 0
    readonly property real _innerRadius: Math.max(0, control.AU.ThemeScope.metrics.radiusMd - 1)
    readonly property bool springRunning: tableHoverYSpring.running || tableHoverOpacitySpring.running

    readonly property list<int> _filteredRowIndices: control._computeFilteredRowIndices()

    function _computeFilteredRowIndices(): list<int> {
        const total = control._totalRowCount()
        const q = control.filterText.trim().toLowerCase()
        const res = []
        if (q.length === 0) {
            for (let r = 0; r < total; ++r)
                res.push(r)
            return res
        }
        const cols = control._colCount()
        for (let r = 0; r < total; ++r) {
            let matched = false
            for (let c = 0; c < cols; ++c) {
                if (control._cellText(r, c).toLowerCase().indexOf(q) >= 0) {
                    matched = true
                    break
                }
            }
            if (matched)
                res.push(r)
        }
        return res
    }

    function _indexOfInt(arr: list<int>, val: int): int {
        for (let i = 0; i < arr.length; ++i) {
            if (arr[i] === val)
                return i
        }
        return -1
    }

    readonly property int _hoveredSourceRow: (control._hoveredVisualRow >= 0
            && control._hoveredVisualRow < control._rowCount())
        ? Number(control._filteredRowIndices[control._hoveredVisualRow])
        : -1
    readonly property bool _hoverPillActive: control.enabled
        && control._hoveredVisualRow >= 0
        && control._hoveredVisualRow < control._rowCount()
        && !control.isRowSelected(control._hoveredSourceRow)

    readonly property bool _allVisibleSelected: {
        const count = control._rowCount()
        if (!control._multiSelectMode || count <= 0)
            return false
        for (let i = 0; i < count; ++i) {
            if (!control.isRowSelected(Number(control._filteredRowIndices[i])))
                return false
        }
        return true
    }

    readonly property bool _someVisibleSelected: {
        if (!control._multiSelectMode || control._allVisibleSelected)
            return false
        const count = control._rowCount()
        for (let i = 0; i < count; ++i) {
            if (control.isRowSelected(Number(control._filteredRowIndices[i])))
                return true
        }
        return false
    }

    readonly property color _accentColor: {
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
            return control.AU.ThemeScope.colors.onSurface
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _containerColor: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primaryContainer
        }
    }

    readonly property color _onContainerColor: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.onSurface
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        }
    }

    function _colCount(): int {
        if (!control.columns)
            return 0
        const len = control.columns.length
        return typeof len === "number" ? len : 0
    }

    function _totalRowCount(): int {
        if (!control.rows)
            return 0
        const len = control.rows.length
        return typeof len === "number" ? len : 0
    }

    function _rowCount(): int {
        return control._filteredRowIndices.length
    }

    function isRowSelected(sourceRow: int): bool {
        if (control.selectionMode === AU.TableSelectionMode.None || sourceRow < 0)
            return false
        if (control._multiSelectMode)
            return control._indexOfInt(control.selectedRows, sourceRow) >= 0
        return sourceRow === control.currentRow
    }

    function _selectSingleRow(sourceRow: int): void {
        if (control.selectionMode === AU.TableSelectionMode.None)
            return
        control._syncingSelection = true
        control.currentRow = sourceRow
        control.selectedRows = sourceRow >= 0 ? [sourceRow] : []
        control._syncingSelection = false
        control.selectionChanged()
    }

    function toggleRowSelection(sourceRow: int): void {
        if (control.selectionMode === AU.TableSelectionMode.None || sourceRow < 0 || sourceRow >= control._totalRowCount())
            return
        if (!control._multiSelectMode) {
            control._selectSingleRow(sourceRow)
            return
        }
        const cur = []
        for (let i = 0; i < control.selectedRows.length; ++i)
            cur.push(control.selectedRows[i])
        const pos = cur.indexOf(sourceRow)
        let nowSelected = false
        if (pos >= 0) {
            cur.splice(pos, 1)
            nowSelected = false
        } else {
            cur.push(sourceRow)
            cur.sort(function(a, b) { return a - b })
            nowSelected = true
        }
        control._syncingSelection = true
        control.selectedRows = cur
        control.currentRow = sourceRow
        control._syncingSelection = false
        control.rowToggled(sourceRow, nowSelected)
        control.selectionChanged()
    }

    function selectRangeTo(targetSourceRow: int): void {
        if (!control._multiSelectMode) {
            control._selectSingleRow(targetSourceRow)
            return
        }
        const anchorVis = control.currentRow >= 0 ? control._indexOfInt(control._filteredRowIndices, control.currentRow) : 0
        const targetVis = control._indexOfInt(control._filteredRowIndices, targetSourceRow)
        if (targetVis < 0)
            return
        const lo = Math.min(Math.max(0, anchorVis), targetVis)
        const hi = Math.max(Math.max(0, anchorVis), targetVis)
        const next = []
        for (let i = lo; i <= hi; ++i)
            next.push(control._filteredRowIndices[i])
        next.sort(function(a, b) { return a - b })
        control._syncingSelection = true
        control.selectedRows = next
        control.currentRow = targetSourceRow
        control._syncingSelection = false
        control.selectionChanged()
    }

    function selectAll(): void {
        if (!control._multiSelectMode)
            return
        const next = []
        const count = control._rowCount()
        for (let i = 0; i < count; ++i)
            next.push(Number(control._filteredRowIndices[i]))
        control._syncingSelection = true
        control.selectedRows = next
        control._syncingSelection = false
        control.selectionChanged()
    }

    function clearSelection(): void {
        control._syncingSelection = true
        control.selectedRows = []
        control.currentRow = -1
        control._syncingSelection = false
        control.selectionChanged()
    }

    function _colObj(c: int): var {
        if (!control.columns || c < 0 || c >= control._colCount())
            return null
        return control.columns[c]
    }

    function _colTitle(c: int): string {
        const col = control._colObj(c)
        if (!col || typeof col !== "object")
            return ""
        if (col.title !== undefined && col.title !== null)
            return String(col.title)
        if (col.key !== undefined && col.key !== null)
            return String(col.key)
        return ""
    }

    function _colSortable(c: int): bool {
        const col = control._colObj(c)
        if (!col || typeof col !== "object")
            return false
        return col.sortable === true
    }

    function _colNumeric(c: int): bool {
        const col = control._colObj(c)
        if (!col || typeof col !== "object")
            return false
        return col.numeric === true
    }

    function _colIsBadge(c: int): bool {
        const col = control._colObj(c)
        if (!col || typeof col !== "object")
            return false
        return col.badge === true
    }

    function _colAlign(c: int): int {
        const col = control._colObj(c)
        if (!col || typeof col !== "object")
            return Text.AlignLeft
        if (typeof col.align === "number")
            return col.align
        if (col.align === "right")
            return Text.AlignRight
        if (col.align === "center" || col.align === "hcenter")
            return Text.AlignHCenter
        if (col.numeric === true)
            return Text.AlignRight
        return Text.AlignLeft
    }

    function _snapshotColWidths(totalW: real): var {
        const count = control._colCount()
        const arr = []
        for (let i = 0; i < count; ++i)
            arr.push(control._colWidth(i, totalW, control._layoutRevision))
        return arr
    }

    function _applyPairResize(c: int, startWidths: var, delta: real): void {
        const count = control._colCount()
        if (c < 0 || c + 1 >= count || !startWidths || startWidths.length !== count)
            return
        const minW = 56.0
        const wL = Number(startWidths[c])
        const wR = Number(startWidths[c + 1])
        const clamped = Math.max(minW - wL, Math.min(wR - minW, delta))
        const next = ({})
        for (let i = 0; i < count; ++i)
            next[String(i)] = Number(startWidths[i])
        next[String(c)] = wL + clamped
        next[String(c + 1)] = wR - clamped
        control._colWidthOverrides = next
        control._layoutRevision += 1
    }

    function _resetColWidthOverrides(): void {
        control._colWidthOverrides = ({})
        control._layoutRevision += 1
    }

    function _colAtRowX(rowX: real, totalW: real): int {
        const count = control._colCount()
        if (count <= 0)
            return -1
        let acc = 0.0
        for (let i = 0; i < count; ++i) {
            const w = control._colWidth(i, totalW, control._layoutRevision)
            if (rowX < acc + w || i === count - 1)
                return i
            acc += w
        }
        return count - 1
    }

    function _colDropX(targetCol: int, fromCol: int, totalW: real): real {
        const count = control._colCount()
        if (targetCol < 0 || targetCol >= count)
            return 0.0
        let acc = 0.0
        for (let i = 0; i < targetCol; ++i)
            acc += control._colWidth(i, totalW, control._layoutRevision)
        if (targetCol > fromCol)
            acc += control._colWidth(targetCol, totalW, control._layoutRevision)
        return acc
    }

    function _moveColumn(fromIdx: int, toIdx: int): void {
        const count = control._colCount()
        if (fromIdx < 0 || fromIdx >= count || toIdx < 0 || toIdx >= count || fromIdx === toIdx)
            return
        const nextCols = []
        for (let i = 0; i < count; ++i)
            nextCols.push(control.columns[i])
        const moved = nextCols.splice(fromIdx, 1)[0]
        nextCols.splice(toIdx, 0, moved)

        if (control.sortColumn === fromIdx) {
            control.sortColumn = toIdx
        } else if (control.sortColumn > fromIdx && control.sortColumn <= toIdx) {
            control.sortColumn -= 1
        } else if (control.sortColumn < fromIdx && control.sortColumn >= toIdx) {
            control.sortColumn += 1
        }
        control.columns = nextCols
        control.columnMoved(fromIdx, toIdx)
    }

    function _colWidth(c: int, totalW: real, rev: int): real {
        void rev
        const count = control._colCount()
        if (c < 0 || c >= count)
            return 0
        const ovMap = control._colWidthOverrides
        let ovCount = 0
        let ovSum = 0.0
        for (let i = 0; i < count; ++i) {
            const ovVal = ovMap ? ovMap[String(i)] : undefined
            if (typeof ovVal === "number" && ovVal > 0) {
                ovCount += 1
                ovSum += Number(ovVal)
            }
        }
        if (ovCount === count && count > 0) {
            const extra = totalW - ovSum
            if (Math.abs(extra) < 0.5)
                return Number(ovMap[String(c)])
            let flexTotal = 0.0
            for (let i = 0; i < count; ++i) {
                const col = control._colObj(i)
                const isFixed = col !== null && typeof col === "object"
                    && typeof col.width === "number" && col.width > 0 && col.fill !== true
                if (!isFixed)
                    flexTotal += Number(ovMap[String(i)])
            }
            if (flexTotal > 0.0) {
                const colC = control._colObj(c)
                const cFixed = colC !== null && typeof colC === "object"
                    && typeof colC.width === "number" && colC.width > 0 && colC.fill !== true
                if (cFixed)
                    return Number(ovMap[String(c)])
                return Math.max(56.0, Number(ovMap[String(c)]) + extra * (Number(ovMap[String(c)]) / flexTotal))
            }
            return Math.max(56.0, Number(ovMap[String(c)]) + extra * (Number(ovMap[String(c)]) / Math.max(1.0, ovSum)))
        }
        let fixedSum = 0.0
        let flexCount = 0
        let targetFixed = -1.0
        for (let i = 0; i < count; ++i) {
            const col = control._colObj(i)
            const hasFixed = col !== null && typeof col === "object"
                && typeof col.width === "number" && col.width > 0 && col.fill !== true
            if (hasFixed) {
                const w = Number(col.width)
                fixedSum += w
                if (i === c)
                    targetFixed = w
            } else {
                flexCount += 1
            }
        }
        if (targetFixed >= 0)
            return targetFixed
        const remaining = Math.max(0.0, totalW - fixedSum)
        return flexCount > 0 ? remaining / flexCount : 0.0
    }

    function _cellText(r: int, c: int): string {
        if (!control.rows || r < 0 || r >= control._totalRowCount())
            return ""
        const row = control.rows[r]
        if (row === null || row === undefined)
            return ""
        if (Array.isArray(row)) {
            if (c < 0 || c >= row.length)
                return ""
            const arrVal = row[c]
            return (arrVal === null || arrVal === undefined) ? "" : String(arrVal)
        }
        const col = control._colObj(c)
        if (typeof row === "object" && col !== null && typeof col === "object"
                && col.key !== undefined && col.key !== null) {
            const val = row[String(col.key)]
            return (val === null || val === undefined) ? "" : String(val)
        }
        return ""
    }

    function _cellTone(r: int, c: int): int {
        const col = control._colObj(c)
        if (control.rows && r >= 0 && r < control._totalRowCount()) {
            const row = control.rows[r]
            if (row !== null && typeof row === "object" && col !== null && typeof col === "object") {
                if (col.toneKey !== undefined && col.toneKey !== null) {
                    const tkVal = row[String(col.toneKey)]
                    if (typeof tkVal === "number")
                        return tkVal
                }
                if (col.key !== undefined && col.key !== null) {
                    const altVal = row[String(col.key) + "Tone"]
                    if (typeof altVal === "number")
                        return altVal
                }
            }
        }
        if (col !== null && typeof col === "object" && typeof col.tone === "number")
            return col.tone
        return AU.Tone.Neutral
    }

    function _toggleSort(c: int): void {
        if (!control.enabled || !control._colSortable(c))
            return
        const nextAsc = (control.sortColumn === c) ? !control.sortAscending : true
        control.sortColumn = c
        control.sortAscending = nextAsc
        control.sortRequested(c, nextAsc)
    }

    function _moveSelection(delta: int): void {
        const count = control._rowCount()
        if (!control.enabled || count <= 0 || control.selectionMode === AU.TableSelectionMode.None)
            return
        let visIdx = control.currentRow >= 0 ? control._indexOfInt(control._filteredRowIndices, control.currentRow) : -1
        if (visIdx < 0)
            visIdx = delta >= 0 ? 0 : count - 1
        else
            visIdx = Math.max(0, Math.min(count - 1, visIdx + delta))
        const nextSource = Number(control._filteredRowIndices[visIdx])
        if (control._multiSelectMode) {
            control.currentRow = nextSource
        } else {
            control._selectSingleRow(nextSource)
        }
        tableList.positionViewAtIndex(visIdx, ListView.Contain)
    }

    onColumnsChanged: {
        control._colWidthOverrides = ({})
        control._layoutRevision += 1
    }

    onCurrentRowChanged: {
        if (!control._syncingSelection && control.selectionMode === AU.TableSelectionMode.SingleRow) {
            control._syncingSelection = true
            control.selectedRows = control.currentRow >= 0 ? [control.currentRow] : []
            control._syncingSelection = false
        }
    }

    onSelectionModeChanged: {
        if (control.selectionMode === AU.TableSelectionMode.None) {
            control.clearSelection()
        } else if (control.selectionMode === AU.TableSelectionMode.SingleRow) {
            control._syncingSelection = true
            control.selectedRows = control.currentRow >= 0 ? [control.currentRow] : []
            control._syncingSelection = false
        }
    }

    Timer {
        id: hoverLeaveTimer
        interval: 24
        repeat: false
        onTriggered: {
            control._hoveredVisualRow = -1
            control._hadHoveredRow = false
        }
    }

    onEnabledChanged: {
        if (!control.enabled) {
            hoverLeaveTimer.stop()
            control._hoveredVisualRow = -1
            control._hadHoveredRow = false
        }
    }

    property real _hoverTargetY: 0.0

    on_HoveredVisualRowChanged: {
        if (control._hoveredVisualRow >= 0) {
            const targetY = control._hoveredVisualRow * control.AU.ThemeScope.metrics.rowHeight
            control._hoverTargetY = targetY
            if (!control._hadHoveredRow || AU.Theme.reduceMotion)
                tableHoverYSpring.snapTo(targetY)
            control._hadHoveredRow = true
        }
    }

    Connections {
        target: control.AU.ThemeScope.metrics
        function onRowHeightChanged() {
            if (control._hoveredVisualRow >= 0)
                control._hoverTargetY = control._hoveredVisualRow * control.AU.ThemeScope.metrics.rowHeight
        }
    }

    AU.SpringBehavior {
        id: tableHoverYSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetY
    }

    AU.SpringBehavior {
        id: tableHoverOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: control._hoverPillActive ? 1.0 : 0.0
    }

    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: AU.Theme.hairline
    implicitWidth: 420
    implicitHeight: Math.max(
        160,
        headerBar.implicitHeight
            + Math.min(control._rowCount(), 6) * control.AU.ThemeScope.metrics.rowHeight
            + (footerBar.visible ? footerBar.implicitHeight : 0)
            + 4
    )

    Keys.onUpPressed: (event) => {
        if (control._rowCount() <= 0)
            return
        event.accepted = true
        control._moveSelection(-1)
    }

    Keys.onDownPressed: (event) => {
        if (control._rowCount() <= 0)
            return
        event.accepted = true
        control._moveSelection(1)
    }

    Keys.onPressed: (event) => {
        const count = control._rowCount()
        if (!control.enabled || count <= 0)
            return
        const pageStep = Math.max(1, Math.floor(bodyArea.height / Math.max(1, control.AU.ThemeScope.metrics.rowHeight)))
        if (event.key === Qt.Key_Home) {
            event.accepted = true
            const firstSrc = Number(control._filteredRowIndices[0])
            if (control._multiSelectMode)
                control.currentRow = firstSrc
            else
                control._selectSingleRow(firstSrc)
            tableList.positionViewAtIndex(0, ListView.Contain)
        } else if (event.key === Qt.Key_End) {
            event.accepted = true
            const lastSrc = Number(control._filteredRowIndices[count - 1])
            if (control._multiSelectMode)
                control.currentRow = lastSrc
            else
                control._selectSingleRow(lastSrc)
            tableList.positionViewAtIndex(count - 1, ListView.Contain)
        } else if (event.key === Qt.Key_PageUp) {
            event.accepted = true
            control._moveSelection(-pageStep)
        } else if (event.key === Qt.Key_PageDown) {
            event.accepted = true
            control._moveSelection(pageStep)
        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                   && control.currentRow >= 0 && control.currentRow < control._totalRowCount()) {
            event.accepted = true
            if (control._multiSelectMode && event.key === Qt.Key_Space)
                control.toggleRowSelection(control.currentRow)
            else
                control.rowClicked(control.currentRow)
        }
    }

    background: Rectangle {
        id: tableBg
        radius: control.AU.ThemeScope.metrics.radiusMd
        color: control.AU.ThemeScope.effectiveDark
            ? control.AU.ThemeScope.colors.surfaceContainerLow
            : control.AU.ThemeScope.colors.surfaceContainerLowest
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: control.AU.ThemeScope.colors.outlineVariant

        AU.FocusRing {
            active: control.visualFocus
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            targetRadius: tableBg.radius
            gap: control.AU.ThemeScope.metrics.focusRingGap
            ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
        }
    }

    contentItem: ColumnLayout {
        id: tableCol
        spacing: 0

        Rectangle {
            id: headerBar
            Layout.fillWidth: true
            implicitHeight: Math.max(32, control.AU.ThemeScope.metrics.rowHeight)
            radius: Math.max(0, control.AU.ThemeScope.metrics.radiusMd - 1)
            color: control.AU.ThemeScope.colors.surfaceContainerHigh

            Rectangle {
                anchors.left: headerBar.left
                anchors.right: headerBar.right
                anchors.bottom: headerBar.bottom
                height: headerBar.radius
                color: headerBar.color
            }

            Item {
                id: headerSelectAllCell
                objectName: "dataTableSelectAll"
                visible: control._multiSelectMode
                anchors.left: headerBar.left
                anchors.top: headerBar.top
                anchors.bottom: headerBar.bottom
                anchors.bottomMargin: AU.Theme.hairline
                width: control._checkColWidth

                AU.StateLayer {
                    hovered: selectAllMouse.containsMouse && control.enabled
                    pressed: selectAllMouse.pressed && control.enabled
                    topLeftRadius: control._innerRadius
                    topRightRadius: 0
                    bottomLeftRadius: 0
                    bottomRightRadius: 0
                    stateColor: control.AU.ThemeScope.colors.onSurface
                }

                AU.Icon {
                    anchors.centerIn: headerSelectAllCell
                    name: control._allVisibleSelected
                        ? AU.IconName.CheckBox
                        : (control._someVisibleSelected
                            ? AU.IconName.IndeterminateCheckBox
                            : AU.IconName.CheckBoxOutlineBlank)
                    size: 16
                    color: (control._allVisibleSelected || control._someVisibleSelected)
                        ? control._accentColor
                        : control.AU.ThemeScope.colors.onSurfaceVariant
                }

                MouseArea {
                    id: selectAllMouse
                    anchors.fill: headerSelectAllCell
                    enabled: control.enabled && control._multiSelectMode
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (control._allVisibleSelected)
                            control.clearSelection()
                        else
                            control.selectAll()
                    }
                }
            }

            Row {
                id: headerRow
                anchors.left: headerSelectAllCell.visible ? headerSelectAllCell.right : headerBar.left
                anchors.right: headerBar.right
                anchors.top: headerBar.top
                anchors.bottom: headerBar.bottom
                anchors.bottomMargin: AU.Theme.hairline

                Repeater {
                    id: headerRepeater
                    model: control._colCount()

                    delegate: Item {
                        id: hCell
                        required property int index

                        readonly property bool isSorted: control.sortColumn === hCell.index
                        readonly property bool sortable: control._colSortable(hCell.index)
                        readonly property int cellAlign: control._colAlign(hCell.index)

                        objectName: "dataTableHeader_" + hCell.index
                        width: control._colWidth(hCell.index, headerRow.width, control._layoutRevision)
                        height: headerRow.height
                        z: (resizeArea.pressed || hDragArea.pressed)
                            ? (control._colCount() + 4)
                            : Math.max(1, control._colCount() - hCell.index)
                        opacity: (control._draggingCol && control._dragFromCol === hCell.index) ? 0.55 : 1.0

                        AU.StateLayer {
                            visible: hCell.sortable && control.enabled && !resizeArea.containsMouse && !resizeArea.pressed
                            hovered: hDragArea.containsMouse
                            pressed: hDragArea.pressed
                            topLeftRadius: (!control._multiSelectMode && hCell.index === 0) ? control._innerRadius : 0
                            topRightRadius: (hCell.index === control._colCount() - 1) ? control._innerRadius : 0
                            bottomLeftRadius: 0
                            bottomRightRadius: 0
                            stateColor: control.AU.ThemeScope.colors.onSurface
                        }

                        RowLayout {
                            anchors.fill: hCell
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 4

                            Item {
                                Layout.fillWidth: true
                                visible: hCell.cellAlign === Text.AlignRight
                                    || hCell.cellAlign === Text.AlignHCenter
                            }

                            AU.Text {
                                Layout.maximumWidth: Math.max(
                                    0,
                                    hCell.width - 24 - (hCell.sortable ? 18 : 0)
                                )
                                Layout.alignment: Qt.AlignVCenter
                                text: control._colTitle(hCell.index)
                                typescale: "labelMedium"
                                color: hCell.isSorted
                                    ? control._accentColor
                                    : control.AU.ThemeScope.colors.onSurfaceVariant
                                elide: Text.ElideRight
                            }

                            AU.Icon {
                                visible: hCell.sortable
                                opacity: hCell.isSorted ? 1.0 : (hDragArea.containsMouse ? 0.42 : 0.0)
                                Layout.alignment: Qt.AlignVCenter
                                name: AU.IconName.ArrowUpward
                                size: 14
                                rotation: (hCell.isSorted && !control.sortAscending) ? 180 : 0
                                transformOrigin: Item.Center
                                color: hCell.isSorted
                                    ? control._accentColor
                                    : control.AU.ThemeScope.colors.onSurfaceVariant

                                Behavior on opacity {
                                    enabled: !AU.Theme.reduceMotion
                                    NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                                }

                                Behavior on rotation {
                                    enabled: !AU.Theme.reduceMotion
                                    NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                visible: hCell.cellAlign !== Text.AlignRight
                            }
                        }

                        MouseArea {
                            id: hDragArea
                            anchors.fill: hCell
                            anchors.leftMargin: (control.resizableColumns && hCell.index > 0) ? 4 : 0
                            anchors.rightMargin: resizeHandle.visible ? 4 : 0
                            enabled: control.enabled && (hCell.sortable || control.movableColumns)
                            hoverEnabled: true
                            preventStealing: control.movableColumns
                            acceptedButtons: Qt.LeftButton
                            cursorShape: hDragArea.pressed && control._draggingCol
                                ? Qt.ClosedHandCursor
                                : ((hCell.sortable && control.enabled) ? Qt.PointingHandCursor : Qt.ArrowCursor)

                            property real _pressRowX: 0.0
                            property bool _dragMoved: false

                            onPressed: (mouse) => {
                                hDragArea._pressRowX = hDragArea.mapToItem(headerRow, mouse.x, 0).x
                                hDragArea._dragMoved = false
                                mouse.accepted = true
                            }

                            onPositionChanged: (mouse) => {
                                if (!hDragArea.pressed || !control.movableColumns || control._colCount() <= 1)
                                    return
                                const curRowX = hDragArea.mapToItem(headerRow, mouse.x, 0).x
                                if (!hDragArea._dragMoved && Math.abs(curRowX - hDragArea._pressRowX) > 6) {
                                    hDragArea._dragMoved = true
                                    control._draggingCol = true
                                    control._dragFromCol = hCell.index
                                }
                                if (hDragArea._dragMoved) {
                                    control._dragTargetCol = control._colAtRowX(curRowX, headerRow.width)
                                }
                            }

                            onReleased: {
                                if (hDragArea._dragMoved) {
                                    const fromIdx = control._dragFromCol
                                    const toIdx = control._dragTargetCol
                                    hDragArea._dragMoved = false
                                    control._draggingCol = false
                                    control._dragFromCol = -1
                                    control._dragTargetCol = -1
                                    if (fromIdx >= 0 && toIdx >= 0 && fromIdx !== toIdx)
                                        control._moveColumn(fromIdx, toIdx)
                                } else if (hCell.sortable) {
                                    control._toggleSort(hCell.index)
                                }
                            }

                            onCanceled: {
                                hDragArea._dragMoved = false
                                control._draggingCol = false
                                control._dragFromCol = -1
                                control._dragTargetCol = -1
                            }
                        }

                        Item {
                            id: resizeHandle
                            objectName: "dataTableColResize_" + hCell.index
                            visible: control.resizableColumns && hCell.index < control._colCount() - 1
                            z: 6
                            x: hCell.width - 4
                            y: 0
                            width: 8
                            height: hCell.height

                            Rectangle {
                                anchors.horizontalCenter: resizeHandle.horizontalCenter
                                anchors.top: resizeHandle.top
                                anchors.bottom: resizeHandle.bottom
                                anchors.topMargin: (resizeArea.containsMouse || resizeArea.pressed) ? 4 : 7
                                anchors.bottomMargin: (resizeArea.containsMouse || resizeArea.pressed) ? 4 : 7
                                width: (resizeArea.containsMouse || resizeArea.pressed) ? 2 : AU.Theme.hairline
                                radius: 1
                                color: (resizeArea.containsMouse || resizeArea.pressed)
                                    ? control._accentColor
                                    : control.AU.ThemeScope.colors.outlineVariant
                                opacity: (resizeArea.containsMouse || resizeArea.pressed) ? 1.0 : 0.7
                            }

                            MouseArea {
                                id: resizeArea
                                anchors.fill: resizeHandle
                                enabled: control.enabled && resizeHandle.visible
                                hoverEnabled: true
                                preventStealing: true
                                cursorShape: Qt.SplitHCursor

                                property real _startRowX: 0.0
                                property var _startWidths: []

                                onPressed: (mouse) => {
                                    resizeArea._startRowX = resizeHandle.mapToItem(headerRow, mouse.x, 0).x
                                    resizeArea._startWidths = control._snapshotColWidths(headerRow.width)
                                    mouse.accepted = true
                                }

                                onPositionChanged: (mouse) => {
                                    if (!resizeArea.pressed)
                                        return
                                    const curRowX = resizeHandle.mapToItem(headerRow, mouse.x, 0).x
                                    control._applyPairResize(hCell.index, resizeArea._startWidths, curRowX - resizeArea._startRowX)
                                }

                                onDoubleClicked: control._resetColWidthOverrides()
                            }
                        }
                    }
                }

                Rectangle {
                    id: colDropIndicator
                    objectName: "dataTableColDropIndicator"
                    visible: control._draggingCol
                        && control._dragFromCol >= 0
                        && control._dragTargetCol >= 0
                        && control._dragTargetCol !== control._dragFromCol
                    z: 8
                    x: Math.max(0, Math.min(headerRow.width - 2,
                        control._colDropX(control._dragTargetCol, control._dragFromCol, headerRow.width) - 1))
                    y: 4
                    width: 2
                    height: Math.max(0, headerRow.height - 8)
                    radius: 1
                    color: control._accentColor
                }
            }

            AU.Divider {
                anchors.left: headerBar.left
                anchors.right: headerBar.right
                anchors.bottom: headerBar.bottom
                color: control.AU.ThemeScope.colors.outlineVariant
            }

            AU.ProgressBar {
                id: loadingBar
                objectName: "dataTableLoadingBar"
                visible: control.loading
                anchors.left: headerBar.left
                anchors.right: headerBar.right
                anchors.bottom: headerBar.bottom
                indeterminate: true
                tone: control.tone
                trackHeight: 2
                showStopIndicator: false
            }
        }

        Item {
            id: bodyArea
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: tableList
                anchors.fill: bodyArea
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: control._rowCount()
                T.ScrollBar.vertical: AU.ScrollBar {}

                Rectangle {
                    id: tableHoverPill
                    objectName: "dataTableHoverPill"
                    z: 1
                    x: 0
                    width: tableList.width
                    y: tableList.originY + tableHoverYSpring.value - tableList.contentY
                    height: control.AU.ThemeScope.metrics.rowHeight
                    topLeftRadius: 0
                    topRightRadius: 0
                    bottomLeftRadius: (!footerBar.visible && control._hoveredVisualRow === control._rowCount() - 1) ? control._innerRadius : 0
                    bottomRightRadius: (!footerBar.visible && control._hoveredVisualRow === control._rowCount() - 1) ? control._innerRadius : 0
                    color: control.AU.ThemeScope.colors.onSurface
                    opacity: Math.max(0.0, Math.min(1.0, tableHoverOpacitySpring.value))
                        * (control.AU.ThemeScope.effectiveDark ? 0.08 : 0.06)
                    visible: tableHoverPill.opacity > 0.005
                }

                delegate: Item {
                    id: rowDel
                    required property int index

                    readonly property int sourceRowIndex: (rowDel.index >= 0 && rowDel.index < control._rowCount())
                        ? Number(control._filteredRowIndices[rowDel.index])
                        : rowDel.index
                    readonly property bool isSelected: control.isRowSelected(rowDel.sourceRowIndex)
                    readonly property bool isEvenStriped: control.striped && (rowDel.index % 2 === 1)
                    readonly property real bottomCornerRadius: (!footerBar.visible && rowDel.index === control._rowCount() - 1)
                        ? control._innerRadius
                        : 0

                    objectName: "dataTableRow_" + rowDel.sourceRowIndex
                    width: tableList.width
                    height: control.AU.ThemeScope.metrics.rowHeight
                    z: 2

                    Rectangle {
                        anchors.fill: rowDel
                        topLeftRadius: 0
                        topRightRadius: 0
                        bottomLeftRadius: rowDel.bottomCornerRadius
                        bottomRightRadius: rowDel.bottomCornerRadius
                        color: control.AU.ThemeScope.colors.surfaceContainer
                        opacity: (!rowDel.isSelected && rowDel.isEvenStriped) ? 0.68 : 0.0
                    }

                    Rectangle {
                        anchors.fill: rowDel
                        topLeftRadius: 0
                        topRightRadius: 0
                        bottomLeftRadius: rowDel.bottomCornerRadius
                        bottomRightRadius: rowDel.bottomCornerRadius
                        color: control._containerColor
                        opacity: rowDel.isSelected ? 1.0 : 0.0

                        Behavior on opacity {
                            enabled: !AU.Theme.reduceMotion
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }
                    }

                    AU.StateLayer {
                        hovered: false
                        pressed: control.enabled && rowMouse.pressed
                        selected: rowDel.isSelected
                        topLeftRadius: 0
                        topRightRadius: 0
                        bottomLeftRadius: rowDel.bottomCornerRadius
                        bottomRightRadius: rowDel.bottomCornerRadius
                        stateColor: rowDel.isSelected
                            ? control._onContainerColor
                            : control.AU.ThemeScope.colors.onSurface
                    }

                    Rectangle {
                        id: selectedAccent
                        objectName: "dataTableSelectedAccent"
                        visible: control.showSelectedIndicator && rowDel.isSelected && control.enabled
                        z: 2
                        x: 0
                        y: Math.round(rowDel.height * 0.18)
                        width: 3
                        height: Math.max(10, Math.round(rowDel.height * 0.64))
                        radius: 1.5
                        color: control._accentColor
                    }

                    Item {
                        id: rowCheckSlot
                        visible: control._multiSelectMode
                        anchors.left: rowDel.left
                        anchors.top: rowDel.top
                        anchors.bottom: rowDel.bottom
                        anchors.bottomMargin: control.showRowDividers ? AU.Theme.hairline : 0
                        width: control._checkColWidth
                        z: 4

                        AU.Icon {
                            anchors.centerIn: rowCheckSlot
                            name: rowDel.isSelected
                                ? AU.IconName.CheckBox
                                : AU.IconName.CheckBoxOutlineBlank
                            size: 16
                            color: rowDel.isSelected
                                ? control._accentColor
                                : control.AU.ThemeScope.colors.onSurfaceVariant
                        }

                        MouseArea {
                            id: checkMouse
                            anchors.fill: rowCheckSlot
                            enabled: control.enabled && control._multiSelectMode
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.PointingHandCursor
                            onContainsMouseChanged: {
                                if (checkMouse.containsMouse) {
                                    hoverLeaveTimer.stop()
                                    control._hoveredVisualRow = rowDel.index
                                } else if (control._hoveredVisualRow === rowDel.index && !rowMouse.containsMouse) {
                                    hoverLeaveTimer.restart()
                                }
                            }
                            onClicked: (mouse) => {
                                mouse.accepted = true
                                control.toggleRowSelection(rowDel.sourceRowIndex)
                                control.rowClicked(rowDel.sourceRowIndex)
                            }
                        }
                    }

                    Row {
                        id: cellRow
                        anchors.left: rowCheckSlot.visible ? rowCheckSlot.right : rowDel.left
                        anchors.right: rowDel.right
                        anchors.top: rowDel.top
                        anchors.bottom: rowDel.bottom
                        anchors.bottomMargin: control.showRowDividers ? AU.Theme.hairline : 0

                        Repeater {
                            model: control._colCount()

                            delegate: Item {
                                id: cellDel
                                required property int index

                                readonly property bool isBadgeCell: control._colIsBadge(cellDel.index)
                                readonly property int cellAlign: control._colAlign(cellDel.index)

                                width: control._colWidth(cellDel.index, cellRow.width, control._layoutRevision)
                                height: cellRow.height

                                AU.Text {
                                    visible: !cellDel.isBadgeCell
                                    anchors.fill: cellDel
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    text: control._cellText(rowDel.sourceRowIndex, cellDel.index)
                                    typescale: rowDel.isSelected ? "labelLarge" : "bodyMedium"
                                    tabularNumbers: control._colNumeric(cellDel.index)
                                    horizontalAlignment: cellDel.cellAlign
                                    verticalAlignment: Text.AlignVCenter
                                    elide: Text.ElideRight
                                    color: rowDel.isSelected
                                        ? control._onContainerColor
                                        : control.AU.ThemeScope.colors.onSurface
                                }

                                AU.Tag {
                                    id: cellTag
                                    objectName: "dataTableCellTag_" + rowDel.sourceRowIndex + "_" + cellDel.index
                                    visible: cellDel.isBadgeCell
                                    anchors.verticalCenter: cellDel.verticalCenter
                                    x: {
                                        if (cellDel.cellAlign === Text.AlignRight)
                                            return Math.max(12, cellDel.width - cellTag.width - 12)
                                        if (cellDel.cellAlign === Text.AlignHCenter)
                                            return Math.round((cellDel.width - cellTag.width) * 0.5)
                                        return 12
                                    }
                                    text: control._cellText(rowDel.sourceRowIndex, cellDel.index)
                                    tone: control._cellTone(rowDel.sourceRowIndex, cellDel.index)
                                }

                                AU.Divider {
                                    visible: control.showColumnDividers && cellDel.index < control._colCount() - 1
                                    orientation: Qt.Vertical
                                    anchors.top: cellDel.top
                                    anchors.bottom: cellDel.bottom
                                    anchors.right: cellDel.right
                                    opacity: 0.45
                                }
                            }
                        }
                    }

                    AU.Divider {
                        visible: control.showRowDividers
                        anchors.left: rowDel.left
                        anchors.right: rowDel.right
                        anchors.bottom: rowDel.bottom
                        color: control.AU.ThemeScope.colors.outlineVariant
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.left: rowCheckSlot.visible ? rowCheckSlot.right : rowDel.left
                        anchors.right: rowDel.right
                        anchors.top: rowDel.top
                        anchors.bottom: rowDel.bottom
                        enabled: control.enabled
                        hoverEnabled: true
                        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                        onContainsMouseChanged: {
                            if (rowMouse.containsMouse) {
                                hoverLeaveTimer.stop()
                                control._hoveredVisualRow = rowDel.index
                            } else if (control._hoveredVisualRow === rowDel.index && !(rowCheckSlot.visible && checkMouse.containsMouse)) {
                                hoverLeaveTimer.restart()
                            }
                        }

                        onClicked: (mouse) => {
                            if (control._multiSelectMode) {
                                if (mouse.modifiers & Qt.ControlModifier)
                                    control.toggleRowSelection(rowDel.sourceRowIndex)
                                else if (mouse.modifiers & Qt.ShiftModifier)
                                    control.selectRangeTo(rowDel.sourceRowIndex)
                                else
                                    control._selectSingleRow(rowDel.sourceRowIndex)
                            } else if (control.selectionMode === AU.TableSelectionMode.SingleRow) {
                                control._selectSingleRow(rowDel.sourceRowIndex)
                            }
                            control.rowClicked(rowDel.sourceRowIndex)
                        }

                        onDoubleClicked: {
                            if (control.selectionMode === AU.TableSelectionMode.SingleRow)
                                control._selectSingleRow(rowDel.sourceRowIndex)
                            else if (control._multiSelectMode && !control.isRowSelected(rowDel.sourceRowIndex))
                                control._selectSingleRow(rowDel.sourceRowIndex)
                            control.rowDoubleClicked(rowDel.sourceRowIndex)
                        }
                    }
                }
            }

            // Sticky top shadow gradient when table scrolls down
            Rectangle {
                z: 3
                visible: control._rowCount() > 0 && opacity > 0.01
                anchors.left: bodyArea.left
                anchors.right: bodyArea.right
                anchors.top: bodyArea.top
                height: 6
                opacity: tableList.contentY > 2 ? 1.0 : 0.0

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                gradient: Gradient {
                    GradientStop { position: 0.0; color: control.AU.ThemeScope.effectiveDark ? "#40000000" : "#18000000" }
                    GradientStop { position: 1.0; color: "#00000000" }
                }
            }

            Loader {
                id: customEmptyLoader
                objectName: "dataTableCustomEmptyLoader"
                anchors.centerIn: bodyArea
                active: control._rowCount() === 0 && !control.loading && control.emptyComponent !== null
                visible: customEmptyLoader.active
                sourceComponent: control.emptyComponent
            }

            Column {
                visible: control._rowCount() === 0 && !control.loading && control.emptyComponent === null
                anchors.centerIn: bodyArea
                width: Math.max(0, bodyArea.width - 32)
                spacing: 6

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 36
                    height: 36
                    radius: 18
                    color: control.AU.ThemeScope.colors.surfaceContainerHigh

                    AU.Icon {
                        anchors.centerIn: parent
                        name: control.emptyIcon
                        size: 18
                        color: control.AU.ThemeScope.colors.onSurfaceVariant
                    }
                }

                AU.Text {
                    id: emptyLabel
                    objectName: "dataTableEmptyText"
                    width: parent.width
                    text: control.emptyText
                    typescale: "labelLarge"
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }

                AU.Text {
                    visible: control.emptySubtitle.length > 0
                    width: parent.width
                    text: control.emptySubtitle
                    typescale: "bodySmall"
                    color: control.AU.ThemeScope.colors.outline
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }
        }

        Rectangle {
            id: footerBar
            objectName: "dataTableFooter"
            visible: control.showFooter || footerSlot.children.length > 0
            Layout.fillWidth: true
            implicitHeight: 30
            radius: Math.max(0, control.AU.ThemeScope.metrics.radiusMd - 1)
            color: control.AU.ThemeScope.colors.surfaceContainerLow

            Rectangle {
                anchors.left: footerBar.left
                anchors.right: footerBar.right
                anchors.top: footerBar.top
                height: footerBar.radius
                color: footerBar.color
            }

            AU.Divider {
                anchors.left: footerBar.left
                anchors.right: footerBar.right
                anchors.top: footerBar.top
            }

            Item {
                id: footerSlot
                anchors.fill: footerBar
                anchors.leftMargin: 12
                anchors.rightMargin: 12
            }
        }
    }
}
