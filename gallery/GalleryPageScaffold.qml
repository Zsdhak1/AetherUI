pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root

    // Array of { label: string, target: Item }
    property var anchorsModel: []
    property real maxContentWidth: 1120
    default property alias pageContent: innerCol.data
    readonly property alias scrollView: pageScroll
    readonly property Flickable flickable: pageScroll.contentItem as Flickable

    function jumpTo(targetItem: Item): void {
        if (!targetItem)
            return
        const pos = targetItem.mapToItem(contentHost, 0, 0)
        const flick = root.flickable
        if (!flick)
            return
        const maxY = Math.max(0, flick.contentHeight - pageScroll.availableHeight)
        scrollAnim.stop()
        scrollAnim.to = Math.max(0, Math.min(maxY, pos.y - 12))
        scrollAnim.start()
    }

    function snapTo(targetItem: Item, extraOffsetY: real): void {
        const flick = root.flickable
        if (!flick)
            return
        scrollAnim.stop()
        if (!targetItem) {
            flick.contentY = 0
            return
        }
        const pos = targetItem.mapToItem(contentHost, 0, 0)
        const maxY = Math.max(0, flick.contentHeight - pageScroll.availableHeight)
        flick.contentY = Math.max(0, Math.min(maxY, pos.y + (extraOffsetY || 0) - 12))
    }

    function snapToBottom(): void {
        const flick = root.flickable
        if (!flick)
            return
        scrollAnim.stop()
        flick.contentY = Math.max(0, flick.contentHeight - pageScroll.availableHeight)
    }

    NumberAnimation {
        id: scrollAnim
        target: root.flickable
        property: "contentY"
        duration: AU.Theme.reduceMotion ? 0 : 220
        easing.type: Easing.OutCubic
    }

    AU.LayoutMetrics {
        id: metrics
        viewportWidth: root.width
        viewportHeight: root.height
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Single-row horizontally scrollable jump strip (never wraps into cluttered rows)
        Item {
            id: anchorBar
            visible: root.anchorsModel && root.anchorsModel.length > 0
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? 40 : 0
            clip: true

            Flickable {
                id: anchorFlick
                anchors.fill: parent
                anchors.leftMargin: metrics.pageMargin
                anchors.rightMargin: metrics.pageMargin
                contentWidth: anchorRow.implicitWidth
                contentHeight: anchorFlick.height
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Row {
                    id: anchorRow
                    height: anchorFlick.height
                    spacing: 6

                    Repeater {
                        model: root.anchorsModel ? root.anchorsModel : []

                        delegate: AU.Tag {
                            id: jumpTag
                            required property var modelData
                            anchors.verticalCenter: anchorRow.verticalCenter
                            text: jumpTag.modelData.label
                            controlSize: AU.ControlSize.Small
                            checkable: false
                            outlined: false
                            onClicked: root.jumpTo(jumpTag.modelData.target)
                        }
                    }
                }
            }
        }

        AU.ScrollView {
            id: pageScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: pageScroll.availableWidth

            Item {
                id: contentHost
                width: pageScroll.availableWidth
                implicitHeight: innerCol.implicitHeight + metrics.pageMargin * 2

                ColumnLayout {
                    id: innerCol
                    anchors.horizontalCenter: contentHost.horizontalCenter
                    y: metrics.pageMargin
                    width: Math.max(240, Math.min(
                        Math.max(240, contentHost.width - metrics.pageMargin * 2),
                        root.maxContentWidth > 0 ? root.maxContentWidth : 99999
                    ))
                    spacing: metrics.isCompact ? 14 : 20
                }
            }
        }
    }
}
