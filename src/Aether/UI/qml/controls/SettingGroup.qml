pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: group
    objectName: "settingGroup"

    property string title: ""
    property string subtitle: ""
    property int variant: AU.CardVariant.Outlined
    property int elevation: -1
    property real cornerRadius: -1

    default property alias rowsData: rowsColumn.data

    implicitWidth: Math.max(240, outerCol.implicitWidth)
    implicitHeight: outerCol.implicitHeight

    readonly property bool springRunning: hoverYSpring.running
        || hoverHSpring.running
        || hoverOpacitySpring.running

    property SettingRow _hoveredRow: null
    property real _hlY: 0.0
    property real _hlH: 48.0
    property list<SettingRow> _wiredRows: []

    readonly property bool _hasHeader: group.title.length > 0 || group.subtitle.length > 0

    function _syncRows(): void {
        const kids = rowsColumn.children
        let lastVis = null
        const wired = []
        for (let i = 0; i < kids.length; ++i) {
            const row = kids[i] as SettingRow
            if (!row)
                continue
            wired.push(row)
            row._inGroup = true
            row.Layout.fillWidth = true
            if (row.visible)
                lastVis = row
            if (group._wiredRows.indexOf(row) === -1) {
                row.visibleChanged.connect(group._updateDividers)
                row.yChanged.connect(group._refreshHoveredGeometry)
                row.heightChanged.connect(group._refreshHoveredGeometry)
            }
        }
        group._wiredRows = wired
        for (let i = 0; i < kids.length; ++i) {
            const row = kids[i] as SettingRow
            if (row)
                row._suppressDivider = (row === lastVis)
        }
        group._updateHoveredRow()
    }

    function _updateDividers(): void {
        const kids = rowsColumn.children
        let lastVis = null
        for (let i = 0; i < kids.length; ++i) {
            const row = kids[i] as SettingRow
            if (row && row.visible)
                lastVis = row
        }
        for (let i = 0; i < kids.length; ++i) {
            const row = kids[i] as SettingRow
            if (row)
                row._suppressDivider = (row === lastVis)
        }
        group._updateHoveredRow()
    }

    function _refreshHoveredGeometry(): void {
        const row = group._hoveredRow
        if (!row)
            return
        group._hlY = row.y + 2
        group._hlH = Math.max(0, row.height - 4)
    }

    function _rowAtY(py: real): SettingRow {
        const kids = rowsColumn.children
        for (let i = 0; i < kids.length; ++i) {
            const row = kids[i] as SettingRow
            if (!row || !row.visible || !row.enabled)
                continue
            if (py >= row.y && py <= row.y + row.height)
                return row
        }
        return null
    }

    function _updateHoveredRow(): void {
        if (!group.enabled || !rowsHover.hovered) {
            group._hoveredRow = null
            return
        }
        const nextRow = group._rowAtY(rowsHover.point.position.y)
        const prevRow = group._hoveredRow
        if (nextRow === prevRow) {
            group._refreshHoveredGeometry()
            return
        }
        if (nextRow !== null) {
            const ty = nextRow.y + 2
            const th = Math.max(0, nextRow.height - 4)
            if (prevRow === null || AU.Theme.reduceMotion) {
                hoverYSpring.snapTo(ty)
                hoverHSpring.snapTo(th)
            }
            group._hlY = ty
            group._hlH = th
        }
        group._hoveredRow = nextRow
    }

    Component.onCompleted: group._syncRows()

    AU.Card {
        id: cardFrame
        anchors.fill: group
        variant: group.variant
        elevation: group.elevation
        cornerRadius: group.cornerRadius
        padding: 0
        interactive: false

        ColumnLayout {
            id: outerCol
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0

        ColumnLayout {
            id: headerCol
            visible: group._hasHeader
            Layout.fillWidth: true
            Layout.leftMargin: 16
            Layout.rightMargin: 16
            Layout.topMargin: 14
            Layout.bottomMargin: 10
            spacing: 2

            AU.Text {
                id: headerTitle
                objectName: "settingGroupTitle"
                visible: group.title.length > 0
                Layout.fillWidth: true
                text: group.title
                typescale: "titleSmall"
                color: group.AU.ThemeScope.colors.onSurface
            }

            AU.Text {
                id: headerSubtitle
                objectName: "settingGroupSubtitle"
                visible: group.subtitle.length > 0
                Layout.fillWidth: true
                text: group.subtitle
                typescale: "bodySmall"
                wrapMode: Text.WordWrap
                color: group.AU.ThemeScope.colors.onSurfaceVariant
            }
        }

        AU.Divider {
            visible: group._hasHeader
            Layout.fillWidth: true
        }

        Item {
            id: rowsHost
            Layout.fillWidth: true
            Layout.preferredHeight: rowsColumn.implicitHeight
            implicitWidth: rowsColumn.implicitWidth
            implicitHeight: rowsColumn.implicitHeight

            HoverHandler {
                id: rowsHover
                enabled: group.enabled
                onHoveredChanged: {
                    if (!rowsHover.hovered)
                        group._hoveredRow = null
                }
                onPointChanged: group._updateHoveredRow()
            }

            Rectangle {
                id: sharedHoverPill
                objectName: "settingGroupHoverPill"
                z: -1
                x: 4
                width: Math.max(0, rowsHost.width - 8)
                y: AU.Theme.reduceMotion ? group._hlY : hoverYSpring.value
                height: Math.max(0, AU.Theme.reduceMotion ? group._hlH : hoverHSpring.value)
                radius: group.AU.ThemeScope.metrics.radiusSm
                antialiasing: true
                color: group.AU.ThemeScope.effectiveDark ? "#14FFFFFF" : "#0B0F172A"
                opacity: AU.Theme.reduceMotion
                    ? (group._hoveredRow !== null ? 1.0 : 0.0)
                    : Math.max(0.0, Math.min(1.0, hoverOpacitySpring.value))
                visible: opacity > 0.005
            }

            ColumnLayout {
                id: rowsColumn
                anchors.left: rowsHost.left
                anchors.right: rowsHost.right
                spacing: 0
                onChildrenChanged: syncTimer.restart()
            }
        }
        }
    }

    AU.SpringBehavior {
        id: hoverYSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: group._hlY
    }

    AU.SpringBehavior {
        id: hoverHSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: group._hlH
    }

    AU.SpringBehavior {
        id: hoverOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: group._hoveredRow !== null ? 1.0 : 0.0
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged() {
            if (AU.Theme.reduceMotion) {
                hoverYSpring.snapTo(group._hlY)
                hoverHSpring.snapTo(group._hlH)
                hoverOpacitySpring.snapTo(group._hoveredRow !== null ? 1.0 : 0.0)
            }
        }
    }

    Timer {
        id: syncTimer
        interval: 0
        repeat: false
        onTriggered: group._syncRows()
    }
}
