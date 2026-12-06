pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property var items: []
    property int maxVisibleItems: 4
    property int separatorIcon: AU.IconName.ChevronRight

    readonly property bool springRunning: hoverXSpring.running
        || hoverWSpring.running
        || hoverOpacitySpring.running

    signal itemActivated(int index)

    property int _hoveredSegIdx: -1
    property bool _hadHover: false
    property real _hoverTargetX: 0.0
    property real _hoverTargetW: 0.0

    readonly property int _segmentCount: segmentModel.count
    readonly property int _collapsedCount: collapsedModel.count

    ListModel {
        id: segmentModel
    }

    ListModel {
        id: collapsedModel
    }

    function _rebuildSegments(): void {
        segmentModel.clear()
        collapsedModel.clear()
        const list = control.items
        if (!list || typeof list.length !== "number" || list.length <= 0)
            return
        const total = list.length
        const maxVis = Math.max(1, control.maxVisibleItems)

        if (total <= maxVis) {
            for (let i = 0; i < total; ++i) {
                segmentModel.append({
                    isEllipsis: false,
                    origIndex: i,
                    isLast: i === total - 1,
                    segLabel: control._labelFor(list[i]),
                    segIcon: control._iconFor(list[i]),
                    segIconStr: control._iconStringFor(list[i])
                })
            }
            return
        }

        if (maxVis === 1) {
            segmentModel.append({
                isEllipsis: false,
                origIndex: total - 1,
                isLast: true,
                segLabel: control._labelFor(list[total - 1]),
                segIcon: control._iconFor(list[total - 1]),
                segIconStr: control._iconStringFor(list[total - 1])
            })
            return
        }

        if (maxVis === 2) {
            segmentModel.append({
                isEllipsis: true,
                origIndex: -1,
                isLast: false,
                segLabel: "...",
                segIcon: AU.IconName.None,
                segIconStr: ""
            })
            segmentModel.append({
                isEllipsis: false,
                origIndex: total - 1,
                isLast: true,
                segLabel: control._labelFor(list[total - 1]),
                segIcon: control._iconFor(list[total - 1]),
                segIconStr: control._iconStringFor(list[total - 1])
            })
            for (let c = 0; c < total - 1; ++c) {
                collapsedModel.append({
                    origIndex: c,
                    entryLabel: control._labelFor(list[c]),
                    entryIcon: control._iconFor(list[c])
                })
            }
            return
        }

        const tailCount = maxVis - 2
        const tailStart = total - tailCount
        segmentModel.append({
            isEllipsis: false,
            origIndex: 0,
            isLast: false,
            segLabel: control._labelFor(list[0]),
            segIcon: control._iconFor(list[0]),
            segIconStr: control._iconStringFor(list[0])
        })
        segmentModel.append({
            isEllipsis: true,
            origIndex: -1,
            isLast: false,
            segLabel: "...",
            segIcon: AU.IconName.None,
            segIconStr: ""
        })
        for (let t = tailStart; t < total; ++t) {
            segmentModel.append({
                isEllipsis: false,
                origIndex: t,
                isLast: t === total - 1,
                segLabel: control._labelFor(list[t]),
                segIcon: control._iconFor(list[t]),
                segIconStr: control._iconStringFor(list[t])
            })
        }
        for (let c = 1; c < tailStart; ++c) {
            collapsedModel.append({
                origIndex: c,
                entryLabel: control._labelFor(list[c]),
                entryIcon: control._iconFor(list[c])
            })
        }
    }

    readonly property bool _hoverPillVisible: control.enabled
        && control._hoveredSegIdx >= 0
        && control._hoveredSegIdx < segmentModel.count - 1
        && control._hoverTargetW > 0.5

    function _labelFor(entry: var): string {
        if (entry === null || entry === undefined)
            return ""
        if (typeof entry === "string")
            return entry
        if (typeof entry === "object") {
            if (entry.label !== undefined && entry.label !== null)
                return String(entry.label)
            if (entry.title !== undefined && entry.title !== null)
                return String(entry.title)
            if (entry.text !== undefined && entry.text !== null)
                return String(entry.text)
        }
        return String(entry)
    }

    function _iconFor(entry: var): int {
        if (entry !== null && entry !== undefined && typeof entry === "object") {
            if (typeof entry.icon === "number")
                return entry.icon
            if (typeof entry.iconName === "number")
                return entry.iconName
        }
        return AU.IconName.None
    }

    function _iconStringFor(entry: var): string {
        if (entry !== null && entry !== undefined && typeof entry === "object") {
            if (typeof entry.icon === "string" && entry.icon.length > 0)
                return AU.Theme.iconGlyphByName(entry.icon)
            if (typeof entry.iconName === "string" && entry.iconName.length > 0)
                return AU.Theme.iconGlyphByName(entry.iconName)
        }
        return ""
    }

    function _updateHoverSegment(segIdx: int): void {
        if (!control.enabled || segIdx < 0 || segIdx >= segRepeater.count - 1) {
            control._hoveredSegIdx = -1
            control._hadHover = false
            return
        }
        const segItem = segRepeater.itemAt(segIdx) as BreadcrumbSegment
        if (!segItem || segItem.buttonWidth <= 0) {
            control._hoveredSegIdx = -1
            control._hadHover = false
            return
        }
        const mapped = segItem.buttonItem.mapToItem(segmentHost, 0, 0)
        const targetX = mapped.x
        const targetW = segItem.buttonWidth
        if (!control._hadHover || AU.Theme.reduceMotion) {
            hoverXSpring.snapTo(targetX)
            hoverWSpring.snapTo(targetW)
        }
        control._hoverTargetX = targetX
        control._hoverTargetW = targetW
        control._hoveredSegIdx = segIdx
        control._hadHover = true
    }

    function _segIndexAtPoint(localX: real): int {
        for (let i = 0; i < segRepeater.count; ++i) {
            const segItem = segRepeater.itemAt(i) as BreadcrumbSegment
            if (!segItem || segItem.buttonWidth <= 0)
                continue
            const btnX = segItem.buttonItem.mapToItem(segmentHost, 0, 0).x
            if (localX >= btnX && localX <= btnX + segItem.buttonWidth)
                return i
        }
        return -1
    }

    component BreadcrumbSegment: Item {
        id: segWrapper
        required property int index
        required property bool isEllipsis
        required property bool isLast
        required property int origIndex
        required property string segLabel
        required property int segIcon
        required property string segIconStr

        readonly property real buttonWidth: segBtn.width
        readonly property Item buttonItem: segBtn
        readonly property bool interactive: control.enabled && !segWrapper.isLast

        objectName: segWrapper.isEllipsis
            ? "breadcrumbEllipsis"
            : ("breadcrumbItem_" + segWrapper.origIndex)

        implicitWidth: segRow.implicitWidth
        implicitHeight: Math.max(26, segBtn.implicitHeight)
        width: implicitWidth
        height: implicitHeight

        Row {
            id: segRow
            spacing: 2
            anchors.verticalCenter: segWrapper.verticalCenter

            Item {
                id: segBtn
                objectName: segWrapper.isEllipsis
                    ? "breadcrumbEllipsisButton"
                    : ("breadcrumbButton_" + segWrapper.origIndex)
                implicitWidth: segBtnContent.implicitWidth + (segWrapper.isEllipsis ? 14 : 16)
                implicitHeight: 26
                width: implicitWidth
                height: implicitHeight

                MouseArea {
                    id: segMouse
                    anchors.fill: segBtn
                    enabled: segWrapper.interactive
                    hoverEnabled: true
                    cursorShape: segWrapper.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

                    onClicked: {
                        if (segWrapper.isEllipsis)
                            collapsedMenu.popupFrom(segBtn)
                        else if (!segWrapper.isLast)
                            control.itemActivated(segWrapper.origIndex)
                    }
                }

                RowLayout {
                    id: segBtnContent
                    anchors.centerIn: segBtn
                    spacing: 5
                    scale: (segWrapper.interactive && segMouse.pressed) ? 0.96 : 1.0

                    Behavior on scale {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
                    }

                    AU.Icon {
                        visible: segWrapper.isEllipsis
                        Layout.alignment: Qt.AlignVCenter
                        name: AU.IconName.MoreHoriz
                        size: 16
                        color: (control._hoveredSegIdx === segWrapper.index)
                            ? control.AU.ThemeScope.colors.onSurface
                            : control.AU.ThemeScope.colors.onSurfaceVariant
                    }

                    AU.Icon {
                        visible: !segWrapper.isEllipsis && segWrapper.segIcon !== AU.IconName.None
                        Layout.alignment: Qt.AlignVCenter
                        name: segWrapper.segIcon
                        size: 15
                        color: segWrapper.isLast
                            ? control.AU.ThemeScope.colors.onSurface
                            : ((control._hoveredSegIdx === segWrapper.index)
                                ? control.AU.ThemeScope.colors.onSurface
                                : control.AU.ThemeScope.colors.onSurfaceVariant)
                    }

                    Text {
                        visible: !segWrapper.isEllipsis
                            && segWrapper.segIcon === AU.IconName.None
                            && segWrapper.segIconStr.length > 0
                        Layout.alignment: Qt.AlignVCenter
                        text: segWrapper.segIconStr
                        font.family: AU.Theme.iconOutlineFamily
                        font.pixelSize: 15
                        color: segWrapper.isLast
                            ? control.AU.ThemeScope.colors.onSurface
                            : ((control._hoveredSegIdx === segWrapper.index)
                                ? control.AU.ThemeScope.colors.onSurface
                                : control.AU.ThemeScope.colors.onSurfaceVariant)
                        renderType: Text.CurveRendering
                    }

                    AU.Text {
                        visible: !segWrapper.isEllipsis && segWrapper.segLabel.length > 0
                        Layout.alignment: Qt.AlignVCenter
                        text: segWrapper.segLabel
                        typescale: segWrapper.isLast ? "labelLarge" : "bodyMedium"
                        font.weight: segWrapper.isLast ? Font.DemiBold : Font.Normal
                        color: !control.enabled
                            ? control.AU.ThemeScope.colors.outline
                            : (segWrapper.isLast
                                ? control.AU.ThemeScope.colors.onSurface
                                : ((control._hoveredSegIdx === segWrapper.index)
                                    ? control.AU.ThemeScope.colors.onSurface
                                    : control.AU.ThemeScope.colors.onSurfaceVariant))
                    }
                }
            }

            Item {
                id: sepSlot
                visible: !segWrapper.isLast
                width: 16
                height: segBtn.height

                AU.Icon {
                    id: sepGlyph
                    anchors.centerIn: sepSlot
                    name: control.separatorIcon
                    size: 14
                    color: control.AU.ThemeScope.colors.outline

                    transform: Scale {
                        origin.x: sepGlyph.width * 0.5
                        origin.y: sepGlyph.height * 0.5
                        xScale: control.LayoutMirroring.enabled ? -1.0 : 1.0
                    }
                }
            }
        }
    }

    AU.SpringBehavior {
        id: hoverXSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetX
    }

    AU.SpringBehavior {
        id: hoverWSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetW
    }

    AU.SpringBehavior {
        id: hoverOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: control._hoverPillVisible ? 1.0 : 0.0
    }

    hoverEnabled: true
    padding: 2
    implicitWidth: Math.max(80, segmentRow.implicitWidth + control.leftPadding + control.rightPadding)
    implicitHeight: Math.max(28, segmentRow.implicitHeight + control.topPadding + control.bottomPadding)

    onItemsChanged: {
        control._hoveredSegIdx = -1
        control._hadHover = false
        control._rebuildSegments()
    }

    onMaxVisibleItemsChanged: {
        control._hoveredSegIdx = -1
        control._hadHover = false
        control._rebuildSegments()
    }

    Component.onCompleted: control._rebuildSegments()

    contentItem: Item {
        id: segmentHost
        implicitWidth: segmentRow.implicitWidth
        implicitHeight: segmentRow.implicitHeight

        HoverHandler {
            id: barHoverHandler
            enabled: control.enabled

            onHoveredChanged: {
                if (!barHoverHandler.hovered) {
                    control._hoveredSegIdx = -1
                    control._hadHover = false
                }
            }

            onPointChanged: {
                const idx = control._segIndexAtPoint(barHoverHandler.point.position.x)
                control._updateHoverSegment(idx)
            }
        }

        Rectangle {
            id: hoverPill
            objectName: "breadcrumbHoverPill"
            z: 0
            visible: hoverPill.opacity > 0.004 && hoverPill.width > 0.5
            x: hoverXSpring.value
            y: segmentRow.y
            width: Math.max(0, hoverWSpring.value)
            height: segmentRow.height
            radius: control.AU.ThemeScope.metrics.radiusSm
            antialiasing: true
            color: control.AU.ThemeScope.colors.onSurface
            opacity: Math.max(0.0, Math.min(1.0, hoverOpacitySpring.value))
                * (control.AU.ThemeScope.effectiveDark ? 0.09 : 0.06)
        }

        Row {
            id: segmentRow
            z: 1
            anchors.verticalCenter: segmentHost.verticalCenter
            spacing: 2
            LayoutMirroring.enabled: control.LayoutMirroring.enabled
            LayoutMirroring.childrenInherit: true

            Repeater {
                id: segRepeater
                model: segmentModel
                delegate: BreadcrumbSegment {}
            }
        }
    }

    Menu {
        id: collapsedMenu
        objectName: "breadcrumbCollapsedMenu"
        reserveIconSpace: false

        Instantiator {
            model: collapsedModel

            delegate: MenuItem {
                required property int origIndex
                required property string entryLabel
                required property int entryIcon
                text: entryLabel
                iconName: entryIcon
                onTriggered: control.itemActivated(origIndex)
            }

            onObjectAdded: (index, object) => {
                const mi = object as T.MenuItem
                if (mi)
                    collapsedMenu.insertItem(index, mi)
            }
            onObjectRemoved: (index, object) => {
                const mi = object as T.MenuItem
                if (mi)
                    collapsedMenu.removeItem(mi)
            }
        }
    }
}
