pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root

    property int compactColumns: 1
    property int mediumColumns: 2
    property int expandedColumns: 2
    property int largeColumns: 3
    property int extraLargeColumns: 4
    property real minItemWidth: 0
    property real columnSpacing: -1
    property real rowSpacing: -1
    property real maxContentWidth: 0
    property real breakpointWidth: -1

    default property alias contentData: grid.data

    readonly property int sizeClass: metrics.sizeClass
    readonly property int defaultGutter: metrics.gutter
    readonly property real _effColumnSpacing: root.columnSpacing >= 0 ? root.columnSpacing : metrics.gutter
    readonly property real _effRowSpacing: root.rowSpacing >= 0 ? root.rowSpacing : metrics.gutter
    readonly property real _constrainedW: root.maxContentWidth > 0 && root.width > 0
        ? Math.min(root.width, root.maxContentWidth)
        : root.width

    readonly property int effectiveColumns: {
        if (root.minItemWidth > 0 && root._constrainedW > 0) {
            const gap = root._effColumnSpacing
            const fit = Math.floor((root._constrainedW + gap) / (root.minItemWidth + gap))
            return Math.max(1, Math.min(Math.max(1, root.extraLargeColumns), fit))
        }
        switch (metrics.sizeClass) {
        case AU.WindowSizeClass.Compact:
            return Math.max(1, root.compactColumns)
        case AU.WindowSizeClass.Medium:
            return Math.max(1, root.mediumColumns)
        case AU.WindowSizeClass.Expanded:
            return Math.max(1, root.expandedColumns)
        case AU.WindowSizeClass.Large:
            return Math.max(1, root.largeColumns)
        case AU.WindowSizeClass.ExtraLarge:
        default:
            return Math.max(1, root.extraLargeColumns)
        }
    }

    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight

    AU.LayoutMetrics {
        id: metrics
        viewportWidth: root.breakpointWidth >= 0 ? root.breakpointWidth : root.width
        viewportHeight: root.height
    }

    GridLayout {
        id: grid
        width: root._constrainedW > 0 ? root._constrainedW : root.width
        anchors.horizontalCenter: root.horizontalCenter
        columns: root.effectiveColumns
        columnSpacing: root._effColumnSpacing
        rowSpacing: root._effRowSpacing
    }
}
