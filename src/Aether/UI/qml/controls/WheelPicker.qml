pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: control

    property var model: []
    property int currentIndex: 0
    property real itemHeight: 38
    property int visibleRows: 5
    property bool hapticEnabled: true
    property bool tabularNumbers: true
    property string label: ""
    property real radius: control.AU.ThemeScope.metrics.radiusMd

    property bool _syncingList: false

    readonly property int count: control._modelCount()
    readonly property string currentText: control._textAt(control.currentIndex)
    readonly property bool springRunning: wheelList.moving

    signal activated(int index, string text)

    function _modelCount(): int {
        if (!control.model)
            return 0
        const len = control.model.length
        return typeof len === "number" ? len : 0
    }

    function _textAt(idx: int): string {
        if (!control.model || idx < 0 || idx >= control._modelCount())
            return ""
        const entry = control.model[idx]
        if (entry === null || entry === undefined)
            return ""
        if (typeof entry === "object") {
            if (entry.label !== undefined && entry.label !== null)
                return String(entry.label)
            if (entry.text !== undefined && entry.text !== null)
                return String(entry.text)
        }
        return String(entry)
    }

    function _centerCurrent(): void {
        if (wheelList.count > 0 && control.currentIndex >= 0 && control.currentIndex < wheelList.count)
            wheelList.positionViewAtIndex(control.currentIndex, ListView.Center)
    }

    function selectIndex(idx: int): void {
        const cnt = control.count
        if (cnt <= 0)
            return
        const clamped = Math.max(0, Math.min(cnt - 1, idx))
        const changed = clamped !== control.currentIndex
        control._syncingList = true
        control.currentIndex = clamped
        wheelList.currentIndex = clamped
        if (AU.Theme.reduceMotion)
            wheelList.positionViewAtIndex(clamped, ListView.Center)
        control._syncingList = false
        if (changed) {
            if (control.hapticEnabled)
                AU.Haptics.trigger(AU.HapticStyle.Selection)
            control.activated(clamped, control._textAt(clamped))
        }
    }

    focus: true
    activeFocusOnTab: true
    implicitWidth: 112
    implicitHeight: (control.label.length > 0 ? 22 : 0) + control.itemHeight * Math.max(3, control.visibleRows)

    onCurrentIndexChanged: {
        const cnt = control.count
        if (cnt <= 0)
            return
        const clamped = Math.max(0, Math.min(cnt - 1, control.currentIndex))
        if (clamped !== control.currentIndex) {
            control.currentIndex = clamped
            return
        }
        if (wheelList.currentIndex !== clamped) {
            control._syncingList = true
            wheelList.currentIndex = clamped
            control._syncingList = false
        }
    }

    Keys.onUpPressed: (ev) => {
        control.selectIndex(control.currentIndex - 1)
        ev.accepted = true
    }

    Keys.onDownPressed: (ev) => {
        control.selectIndex(control.currentIndex + 1)
        ev.accepted = true
    }

    ColumnLayout {
        anchors.fill: control
        spacing: 4

        AU.Text {
            visible: control.label.length > 0
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: control.label
            typescale: "labelSmall"
            color: control.AU.ThemeScope.colors.onSurfaceVariant
            elide: Text.ElideRight
        }

        Rectangle {
            id: wheelFrame
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            radius: control.radius
            color: control.AU.ThemeScope.effectiveDark
                ? control.AU.ThemeScope.colors.surfaceContainerHigh
                : control.AU.ThemeScope.colors.surfaceContainerLowest
            border.width: (control.activeFocus || AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
            border.color: control.activeFocus
                ? control.AU.ThemeScope.colors.primary
                : control.AU.ThemeScope.colors.outlineVariant
            onHeightChanged: {
                if (!wheelList.dragging && !wheelList.flicking)
                    Qt.callLater(control._centerCurrent)
            }

            // Center selection band pill
            Rectangle {
                id: centerBand
                anchors.verticalCenter: wheelFrame.verticalCenter
                anchors.left: wheelFrame.left
                anchors.right: wheelFrame.right
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                height: Math.max(24, control.itemHeight - 4)
                radius: Math.max(6, control.radius - 3)
                color: AU.Theme.withAlpha(
                    control.AU.ThemeScope.colors.primaryContainer,
                    control.AU.ThemeScope.effectiveDark ? 0.45 : 0.72
                )
                border.width: 0
                border.color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.primary, 0.35)
            }

            ListView {
                id: wheelList
                objectName: "wheelPickerList"
                anchors.fill: wheelFrame
                clip: true
                model: control.model
                snapMode: ListView.SnapToItem
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: (wheelFrame.height - control.itemHeight) * 0.5
                preferredHighlightEnd: (wheelFrame.height + control.itemHeight) * 0.5
                highlightMoveDuration: AU.Theme.reduceMotion ? 0 : 180
                boundsBehavior: Flickable.DragAndOvershootBounds
                currentIndex: control.currentIndex

                Component.onCompleted: Qt.callLater(control._centerCurrent)
                onCountChanged: Qt.callLater(control._centerCurrent)

                onCurrentIndexChanged: {
                    if (control._syncingList)
                        return
                    if (wheelList.currentIndex >= 0 && wheelList.currentIndex !== control.currentIndex) {
                        control.currentIndex = wheelList.currentIndex
                        if (control.hapticEnabled)
                            AU.Haptics.trigger(AU.HapticStyle.Selection)
                        control.activated(control.currentIndex, control._textAt(control.currentIndex))
                    }
                }

                delegate: Item {
                    id: wheelRow
                    required property int index
                    required property var modelData
                    readonly property string rowText: {
                        if (modelData === null || modelData === undefined)
                            return ""
                        if (typeof modelData === "object") {
                            if (modelData.label !== undefined && modelData.label !== null)
                                return String(modelData.label)
                            if (modelData.text !== undefined && modelData.text !== null)
                                return String(modelData.text)
                        }
                        return String(modelData)
                    }
                    readonly property real _centerDist: Math.abs(
                        (wheelRow.y + wheelRow.height * 0.5 - wheelList.contentY) - wheelList.height * 0.5
                    ) / Math.max(1.0, control.itemHeight)
                    readonly property bool _isCurrent: wheelRow.index === wheelList.currentIndex

                    width: wheelList.width
                    height: control.itemHeight

                    Item {
                        anchors.fill: wheelRow
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        anchors.topMargin: 2
                        anchors.bottomMargin: 2

                        AU.StateLayer {
                            hovered: rowMouse.containsMouse
                            pressed: rowMouse.pressed
                            radius: Math.max(6, control.radius - 3)
                            stateColor: control.AU.ThemeScope.colors.primary
                        }
                    }

                    AU.Text {
                        anchors.centerIn: wheelRow
                        width: Math.max(20, wheelRow.width - 18)
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: wheelRow.rowText
                        tabularNumbers: control.tabularNumbers
                        typescale: wheelRow._isCurrent ? "titleSmall" : "bodyMedium"
                        color: wheelRow._isCurrent
                            ? control.AU.ThemeScope.colors.primary
                            : control.AU.ThemeScope.colors.onSurface
                        opacity: wheelRow._isCurrent ? 1.0 : Math.max(0.28, 1.0 - wheelRow._centerDist * 0.34)
                        scale: wheelRow._isCurrent ? 1.0 : Math.max(0.84, 1.0 - wheelRow._centerDist * 0.08)
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: wheelRow
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            control.forceActiveFocus()
                            control.selectIndex(wheelRow.index)
                        }
                    }
                }
            }

            // Soft top fade overlay
            Rectangle {
                anchors.left: wheelFrame.left
                anchors.right: wheelFrame.right
                anchors.top: wheelFrame.top
                height: Math.min(wheelFrame.height * 0.34, control.itemHeight * 1.15)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: AU.Theme.withAlpha(wheelFrame.color, 0.94) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            // Soft bottom fade overlay
            Rectangle {
                anchors.left: wheelFrame.left
                anchors.right: wheelFrame.right
                anchors.bottom: wheelFrame.bottom
                height: Math.min(wheelFrame.height * 0.34, control.itemHeight * 1.15)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: AU.Theme.withAlpha(wheelFrame.color, 0.94) }
                }
            }

            WheelHandler {
                onWheel: (ev) => {
                    const step = ev.angleDelta.y > 0 ? -1 : 1
                    control.selectIndex(control.currentIndex + step)
                    ev.accepted = true
                }
            }
        }
    }
}
