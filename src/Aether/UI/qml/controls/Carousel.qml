pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: control

    property var model: []
    property int currentIndex: 0
    property Component delegate: null
    property real itemWidth: 0
    property real peekWidth: 28
    property real itemSpacing: 12
    property bool showIndicator: true
    property bool showArrows: true
    property bool autoPlay: false
    property int autoPlayInterval: 4000
    property bool hapticEnabled: true

    property bool _syncingList: false

    readonly property int count: control._modelCount()
    readonly property real _effectiveItemWidth: control.itemWidth > 0
        ? Math.min(Math.max(120, control.width - 16), control.itemWidth)
        : Math.max(160, control.width - control.peekWidth * 2)
    readonly property bool springRunning: carouselList.moving

    signal pageChanged(int index)

    function _modelCount(): int {
        if (!control.model)
            return 0
        const len = control.model.length
        return typeof len === "number" ? len : 0
    }

    function _centerCurrent(): void {
        if (carouselList.count > 0 && control.currentIndex >= 0 && control.currentIndex < carouselList.count)
            carouselList.positionViewAtIndex(control.currentIndex, ListView.Center)
    }

    function goTo(idx: int): void {
        const cnt = control.count
        if (cnt <= 0)
            return
        const clamped = Math.max(0, Math.min(cnt - 1, idx))
        const changed = clamped !== control.currentIndex
        control._syncingList = true
        control.currentIndex = clamped
        carouselList.currentIndex = clamped
        control._syncingList = false
        if (changed) {
            if (control.hapticEnabled)
                AU.Haptics.trigger(AU.HapticStyle.Light)
            control.pageChanged(clamped)
        }
    }

    function next(): void {
        if (control.currentIndex + 1 < control.count)
            control.goTo(control.currentIndex + 1)
    }

    function previous(): void {
        if (control.currentIndex > 0)
            control.goTo(control.currentIndex - 1)
    }

    clip: true
    focus: true
    implicitWidth: 340
    implicitHeight: 204

    onCurrentIndexChanged: {
        const cnt = control.count
        if (cnt <= 0)
            return
        const clamped = Math.max(0, Math.min(cnt - 1, control.currentIndex))
        if (clamped !== control.currentIndex) {
            control.currentIndex = clamped
            return
        }
        if (carouselList.currentIndex !== clamped) {
            control._syncingList = true
            carouselList.currentIndex = clamped
            control._syncingList = false
        }
    }

    Keys.onLeftPressed: (ev) => {
        control.previous()
        ev.accepted = true
    }

    Keys.onRightPressed: (ev) => {
        control.next()
        ev.accepted = true
    }

    Timer {
        interval: Math.max(1000, control.autoPlayInterval)
        repeat: true
        running: control.autoPlay && control.visible && control.count > 1 && !carouselList.dragging
        onTriggered: {
            const nextIdx = (control.currentIndex + 1) % control.count
            control.goTo(nextIdx)
        }
    }

    ColumnLayout {
        anchors.fill: control
        spacing: 8

        Item {
            id: viewportHost
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: carouselList
                objectName: "carouselList"
                anchors.fill: viewportHost
                orientation: ListView.Horizontal
                flickableDirection: Flickable.HorizontalFlick
                spacing: control.itemSpacing
                clip: true
                snapMode: ListView.SnapToItem
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: (carouselList.width - control._effectiveItemWidth) * 0.5
                preferredHighlightEnd: (carouselList.width + control._effectiveItemWidth) * 0.5
                highlightMoveDuration: AU.Theme.reduceMotion ? 0 : 280
                boundsBehavior: Flickable.DragAndOvershootBounds
                model: control.model
                currentIndex: control.currentIndex

                Component.onCompleted: Qt.callLater(control._centerCurrent)
                onWidthChanged: if (!carouselList.dragging && !carouselList.flicking) Qt.callLater(control._centerCurrent)

                onCurrentIndexChanged: {
                    if (control._syncingList)
                        return
                    if (carouselList.currentIndex >= 0 && carouselList.currentIndex !== control.currentIndex) {
                        control.currentIndex = carouselList.currentIndex
                        if (control.hapticEnabled)
                            AU.Haptics.trigger(AU.HapticStyle.Light)
                        control.pageChanged(control.currentIndex)
                    }
                }

                delegate: Item {
                    id: slideWrap
                    required property int index
                    required property var modelData

                    readonly property real _centerX: slideWrap.x + slideWrap.width * 0.5 - carouselList.contentX
                    readonly property real _normDist: Math.min(1.0,
                        Math.abs(slideWrap._centerX - carouselList.width * 0.5) / Math.max(1.0, slideWrap.width))

                    width: control._effectiveItemWidth
                    height: carouselList.height
                    scale: 1.0 - slideWrap._normDist * 0.06
                    opacity: 1.0 - slideWrap._normDist * 0.26

                    Loader {
                        anchors.fill: slideWrap
                        sourceComponent: control.delegate !== null ? control.delegate : defaultSlideComp

                        Component {
                            id: defaultSlideComp

                            Rectangle {
                                id: cardSurface
                                readonly property var entry: slideWrap.modelData
                                readonly property string cardTitle: entry && typeof entry === "object" && entry.title !== undefined
                                    ? String(entry.title)
                                    : (typeof entry === "string" ? entry : ("Slide " + (slideWrap.index + 1)))
                                readonly property string cardSubtitle: entry && typeof entry === "object" && entry.subtitle !== undefined
                                    ? String(entry.subtitle)
                                    : ""
                                readonly property string cardTag: entry && typeof entry === "object" && entry.tag !== undefined
                                    ? String(entry.tag)
                                    : ""
                                readonly property int cardIcon: entry && typeof entry === "object" && typeof entry.icon === "number"
                                    ? entry.icon
                                    : AU.IconName.Layers

                                radius: 18
                                color: slideWrap.index === control.currentIndex
                                    ? control.AU.ThemeScope.colors.primaryContainer
                                    : control.AU.ThemeScope.colors.surfaceContainerHigh
                                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                                border.color: slideWrap.index === control.currentIndex
                                    ? AU.Theme.withAlpha(control.AU.ThemeScope.colors.primary, 0.42)
                                    : control.AU.ThemeScope.colors.outlineVariant

                                AU.StateLayer {
                                    hovered: slideMouse.containsMouse
                                    pressed: slideMouse.pressed
                                    radius: cardSurface.radius
                                    stateColor: slideWrap.index === control.currentIndex
                                        ? control.AU.ThemeScope.colors.onPrimaryContainer
                                        : control.AU.ThemeScope.colors.onSurface
                                }

                                ColumnLayout {
                                    anchors.fill: cardSurface
                                    anchors.margins: 16
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Rectangle {
                                            Layout.preferredWidth: 34
                                            Layout.preferredHeight: 34
                                            radius: 10
                                            color: slideWrap.index === control.currentIndex
                                                ? control.AU.ThemeScope.colors.primary
                                                : control.AU.ThemeScope.colors.surfaceContainerHighest

                                            AU.Icon {
                                                anchors.centerIn: parent
                                                name: cardSurface.cardIcon
                                                size: 18
                                                color: slideWrap.index === control.currentIndex
                                                    ? control.AU.ThemeScope.colors.onPrimary
                                                    : control.AU.ThemeScope.colors.onSurfaceVariant
                                            }
                                        }

                                        Item { Layout.fillWidth: true }

                                        AU.Tag {
                                            visible: cardSurface.cardTag.length > 0
                                            text: cardSurface.cardTag
                                            tone: slideWrap.index === control.currentIndex ? AU.Tone.Primary : AU.Tone.Neutral
                                        }
                                    }

                                    Item { Layout.fillHeight: true }

                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: cardSurface.cardTitle
                                        typescale: "titleMedium"
                                        color: slideWrap.index === control.currentIndex
                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                            : control.AU.ThemeScope.colors.onSurface
                                        elide: Text.ElideRight
                                    }

                                    AU.Text {
                                        visible: cardSurface.cardSubtitle.length > 0
                                        Layout.fillWidth: true
                                        text: cardSurface.cardSubtitle
                                        typescale: "bodySmall"
                                        color: slideWrap.index === control.currentIndex
                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                            : control.AU.ThemeScope.colors.onSurfaceVariant
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    id: slideMouse
                                    anchors.fill: cardSurface
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: control.goTo(slideWrap.index)
                                }
                            }
                        }
                    }
                }
            }

            AU.IconButton {
                id: prevBtn
                objectName: "carouselPrevBtn"
                visible: control.showArrows && control.count > 1 && !AU.Theme.hoverSuppressed
                enabled: control.currentIndex > 0
                anchors.left: viewportHost.left
                anchors.leftMargin: 6
                anchors.verticalCenter: viewportHost.verticalCenter
                iconName: AU.IconName.ChevronLeft
                circular: true
                variant: AU.ButtonVariant.Tonal
                controlSize: AU.ControlSize.Small
                onClicked: control.previous()
            }

            AU.IconButton {
                id: nextBtn
                objectName: "carouselNextBtn"
                visible: control.showArrows && control.count > 1 && !AU.Theme.hoverSuppressed
                enabled: control.currentIndex + 1 < control.count
                anchors.right: viewportHost.right
                anchors.rightMargin: 6
                anchors.verticalCenter: viewportHost.verticalCenter
                iconName: AU.IconName.ChevronRight
                circular: true
                variant: AU.ButtonVariant.Tonal
                controlSize: AU.ControlSize.Small
                onClicked: control.next()
            }
        }

        AU.PageIndicator {
            id: indicator
            objectName: "carouselIndicator"
            visible: control.showIndicator && control.count > 1
            Layout.alignment: Qt.AlignHCenter
            count: control.count
            currentIndex: control.currentIndex
            onPageSelected: (idx) => control.goTo(idx)
        }
    }
}
