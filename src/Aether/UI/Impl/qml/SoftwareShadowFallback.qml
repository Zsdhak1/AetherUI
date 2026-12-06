pragma ComponentBehavior: Bound
import QtQuick

// Pure QtQuick 3-layer soft shadow fallback for Software scenegraph rendering.
// Guarantees zero white screen, zero black quads, and zero ShaderEffect usage.
Item {
    id: root

    property real targetRadius: 10
    property real elevation: 1
    property color shadowColor: "#28000000"
    property color borderColor: "#14FFFFFF"
    property real hairlineWidth: 1

    readonly property int clampedElevation: Math.max(0, Math.min(4, Math.round(elevation)))
    readonly property real layerAlpha: clampedElevation === 0 ? 0.0
        : (clampedElevation === 1 ? 0.06 : (clampedElevation === 2 ? 0.08 : (clampedElevation === 3 ? 0.10 : 0.13)))
    readonly property real yOffset: clampedElevation === 0 ? 0
        : (clampedElevation === 1 ? 1 : (clampedElevation === 2 ? 2 : (clampedElevation === 3 ? 4 : 6)))

    visible: clampedElevation > 0 && width > 0 && height > 0

    Rectangle {
        anchors.fill: parent
        anchors.margins: -(root.clampedElevation * 3 + 2)
        anchors.topMargin: -(root.clampedElevation * 2) + root.yOffset
        anchors.bottomMargin: -(root.clampedElevation * 4 + 2) - root.yOffset
        radius: root.targetRadius + root.clampedElevation * 3
        color: root.shadowColor
        opacity: root.layerAlpha * 0.45
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -(root.clampedElevation * 2 + 1)
        anchors.topMargin: -(root.clampedElevation + 1) + root.yOffset
        anchors.bottomMargin: -(root.clampedElevation * 2 + 2) - root.yOffset * 0.7
        radius: root.targetRadius + root.clampedElevation * 2
        color: root.shadowColor
        opacity: root.layerAlpha * 0.75
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        anchors.topMargin: 0
        anchors.bottomMargin: -Math.max(1, root.yOffset * 0.6)
        radius: root.targetRadius + 1
        color: root.shadowColor
        opacity: root.layerAlpha
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        anchors.topMargin: 0
        anchors.bottomMargin: -Math.max(1, root.yOffset * 0.6)
        radius: root.targetRadius + 1
        color: "transparent"
        border.width: root.hairlineWidth
        border.color: root.borderColor
    }
}
