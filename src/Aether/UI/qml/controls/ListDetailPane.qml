pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root

    property bool detailActive: false
    property real listWidth: 320
    property real minListWidth: 220
    property real maxListWidth: 440
    property real compactBreakpoint: 600
    property real paneSpacing: 16
    property string detailTitle: ""
    property bool showCompactBackHeader: true
    property bool resizable: true

    property alias listContent: listSlot.data
    property alias detailContent: detailSlot.data

    readonly property bool isCompact: root.width < root.compactBreakpoint
    readonly property bool isDualPane: !root.isCompact
    readonly property bool springRunning: slideSpring.running
    readonly property real _effectiveListW: root.isCompact
        ? root.width
        : Math.max(
            Math.min(root.minListWidth, root.width * 0.4),
            Math.min(root.listWidth, Math.min(root.maxListWidth, root.width * 0.48))
        )

    signal backRequested()

    implicitWidth: 720
    implicitHeight: 440
    clip: true

    AU.SpringBehavior {
        id: slideSpring
        preset: "sheetSmooth"
        targetValue: root.detailActive ? 1.0 : 0.0
    }

    onIsCompactChanged: {
        if (!root.isCompact)
            slideSpring.snapTo(root.detailActive ? 1.0 : 0.0)
    }

    Rectangle {
        id: listContainer
        objectName: "listDetailListPane"
        x: root.isCompact ? Math.round(-slideSpring.value * root.width * 0.28) : 0
        y: 0
        width: Math.max(0, root._effectiveListW)
        height: root.height
        radius: root.AU.ThemeScope.metrics.radiusLg
        color: root.AU.ThemeScope.colors.surfaceContainerLow
        opacity: root.isCompact ? Math.max(0.0, 1.0 - slideSpring.value * 0.35) : 1.0
        visible: root.isDualPane || slideSpring.value < 0.995
        clip: true

        Item {
            id: listSlot
            anchors.fill: listContainer
            anchors.margins: 12
        }
    }

    Item {
        id: dragHandle
        objectName: "listDetailDragHandle"
        visible: root.isDualPane && root.resizable
        x: listContainer.width
        y: 0
        width: Math.max(8, root.paneSpacing)
        height: root.height

        Rectangle {
            anchors.centerIn: dragHandle
            width: 4
            height: 28
            radius: 2
            color: (handleHover.hovered || handleArea.pressed)
                ? root.AU.ThemeScope.colors.onSurfaceVariant
                : root.AU.ThemeScope.colors.outlineVariant
            opacity: (handleHover.hovered || handleArea.pressed) ? 0.95 : 0.65

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120 }
            }
        }

        HoverHandler {
            id: handleHover
            cursorShape: Qt.SplitHCursor
        }

        MouseArea {
            id: handleArea
            anchors.fill: dragHandle
            cursorShape: Qt.SplitHCursor
            preventStealing: true
            property real _pressGlobalX: 0.0
            property real _pressStartW: 320.0

            onPressed: (mouse) => {
                const pt = handleArea.mapToItem(root, mouse.x, mouse.y)
                handleArea._pressGlobalX = pt.x
                handleArea._pressStartW = root._effectiveListW
            }

            onPositionChanged: (mouse) => {
                if (!handleArea.pressed)
                    return
                const pt = handleArea.mapToItem(root, mouse.x, mouse.y)
                const delta = pt.x - handleArea._pressGlobalX
                const upper = Math.min(root.maxListWidth, Math.max(root.minListWidth, root.width * 0.55))
                root.listWidth = Math.max(root.minListWidth, Math.min(upper, Math.round(handleArea._pressStartW + delta)))
            }
        }
    }

    Rectangle {
        id: detailContainer
        objectName: "listDetailDetailPane"
        x: root.isCompact
            ? Math.round((1.0 - slideSpring.value) * root.width)
            : (listContainer.width + root.paneSpacing)
        y: 0
        width: Math.max(0, root.isCompact ? root.width : (root.width - listContainer.width - root.paneSpacing))
        height: root.height
        radius: root.AU.ThemeScope.metrics.radiusLg
        color: root.AU.ThemeScope.colors.surfaceContainer
        visible: root.isDualPane || slideSpring.value > 0.005 || root.detailActive
        clip: true

        ColumnLayout {
            anchors.fill: detailContainer
            anchors.margins: 14
            spacing: 10

            RowLayout {
                id: compactBackBar
                objectName: "listDetailBackBar"
                visible: root.isCompact && root.showCompactBackHeader
                Layout.fillWidth: true
                spacing: 8

                AU.IconButton {
                    id: backBtn
                    objectName: "listDetailBackButton"
                    iconName: AU.IconName.ArrowBack
                    variant: AU.ButtonVariant.Text
                    controlSize: AU.ControlSize.Small
                    onClicked: {
                        root.detailActive = false
                        root.backRequested()
                    }
                }

                AU.Text {
                    Layout.fillWidth: true
                    text: root.detailTitle.length > 0 ? root.detailTitle : "Details"
                    typescale: "titleMedium"
                    elide: Text.ElideRight
                }
            }

            Item {
                id: detailSlot
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
