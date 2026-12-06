pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.TabBar {
    id: control

    property bool pillStyle: false
    property bool showBottomDivider: true
    property bool insetIndicator: true
    property bool dragToSwitch: true
    property int tone: AU.Tone.Primary
    property alias trailingContent: trailingSlot.data

    readonly property bool springRunning: indicatorXSpring.running
        || indicatorWSpring.running
        || grabSpring.running

    property bool _springsSnapped: false
    property int _hoveredIndex: -1
    property bool _hoverPrimed: false
    property real _hoverTargetX: 0.0
    property real _hoverTargetW: 0.0
    property real _pointerX: 0.0
    property real _pointerY: 0.0
    property bool _pointerInside: false

    property bool _isDragging: false
    property real _dragStartPtrX: 0.0
    property real _dragOriginCenterX: 0.0
    property real _dragX: 0.0
    property real _dragW: 0.0
    property int _dragTargetIndex: -1

    readonly property int _visualIndex: (control._isDragging && control._dragTargetIndex >= 0)
        ? control._dragTargetIndex
        : control.currentIndex

    readonly property bool _isOverflowing: tabList.contentWidth > tabList.width + 1
    readonly property T.AbstractButton _activeButton: control.currentItem as T.AbstractButton

    readonly property bool _grabbedActive: control.enabled
        && (control._isDragging
            || (control._activeButton !== null && control._activeButton.down)
            || (barPoint.active && control._hoveredIndex === control.currentIndex))

    readonly property bool _hoveredItemEnabled: control._hoveredIndex >= 0
        && control._hoveredIndex < control.count
        && control.itemAt(control._hoveredIndex) !== null
        && control.itemAt(control._hoveredIndex).enabled

    readonly property bool _showHoverPill: control.enabled
        && control._pointerInside
        && !control._isDragging
        && control._hoveredIndex >= 0
        && control._hoveredIndex !== control._visualIndex
        && control._hoveredItemEnabled
        && control.count > 0
        && control._hoverTargetW > 0.5

    readonly property bool _pressOnHoverPill: control._showHoverPill && barPoint.active

    readonly property real _basePad: control.pillStyle ? 3 : 0
    readonly property real _trailingReserve: trailingSlot.children.length > 0
        ? (trailingSlot.implicitWidth + 8)
        : 0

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

    readonly property color _pillContainerColor: {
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

    readonly property color _fadeEdgeColor: control.pillStyle
        ? control.AU.ThemeScope.colors.surfaceContainer
        : control.AU.ThemeScope.colors.surface

    function _firstVisibleIndex(): int {
        for (let i = 0; i < control.count; ++i) {
            const it = control.itemAt(i)
            if (it && it.visible)
                return i
        }
        return -1
    }

    function _lastVisibleIndex(): int {
        for (let i = control.count - 1; i >= 0; --i) {
            const it = control.itemAt(i)
            if (it && it.visible)
                return i
        }
        return -1
    }

    function _tabIndexAt(contentXPos: real): int {
        for (let i = 0; i < control.count; ++i) {
            const it = control.itemAt(i)
            if (!it || !it.visible || !it.enabled)
                continue
            if (contentXPos >= it.x && contentXPos <= it.x + it.width)
                return i
        }
        return -1
    }

    function _tabIndexForDrag(contentXPos: real): int {
        let firstVis = -1
        let lastVis = -1
        for (let i = 0; i < control.count; ++i) {
            const it = control.itemAt(i)
            if (!it || !it.visible)
                continue
            if (firstVis < 0)
                firstVis = i
            lastVis = i
            if (contentXPos >= it.x && contentXPos <= it.x + it.width)
                return i
        }
        if (firstVis < 0)
            return -1
        const firstIt = control.itemAt(firstVis)
        if (firstIt && contentXPos < firstIt.x)
            return firstVis
        return lastVis
    }

    function _applyRubberBand(rawX: real, minX: real, maxX: real): real {
        if (rawX < minX) {
            const over = (minX - rawX) / 80.0
            return minX - 80.0 * ((over * 0.22) / (1.0 + over * 0.45))
        }
        if (rawX > maxX) {
            const over = (rawX - maxX) / 80.0
            return maxX + 80.0 * ((over * 0.22) / (1.0 + over * 0.45))
        }
        return rawX
    }

    function _updateDragAt(localX: real): void {
        const firstIdx = control._firstVisibleIndex()
        const lastIdx = control._lastVisibleIndex()
        if (firstIdx < 0 || lastIdx < 0)
            return
        const firstIt = control.itemAt(firstIdx)
        const lastIt = control.itemAt(lastIdx)
        if (!firstIt || !lastIt)
            return

        const minCenter = firstIt.x - tabList.contentX + firstIt.width * 0.5
        const maxCenter = lastIt.x - tabList.contentX + lastIt.width * 0.5
        const rawCenter = control._dragOriginCenterX + (localX - control._dragStartPtrX)
        const c = control._applyRubberBand(rawCenter, minCenter, maxCenter)

        if (c <= minCenter) {
            control._dragW = firstIt.width
            control._dragX = c - control._dragW * 0.5
            control._dragTargetIndex = firstIdx
            return
        }
        if (c >= maxCenter) {
            control._dragW = lastIt.width
            control._dragX = c - control._dragW * 0.5
            control._dragTargetIndex = lastIdx
            return
        }

        let prevIdx = firstIdx
        let prevIt = firstIt
        let prevC = minCenter
        for (let i = firstIdx + 1; i <= lastIdx; ++i) {
            const curIt = control.itemAt(i)
            if (!curIt || !curIt.visible)
                continue
            const curC = curIt.x - tabList.contentX + curIt.width * 0.5
            if (c <= curC) {
                const span = Math.max(1.0, curC - prevC)
                const t = Math.max(0.0, Math.min(1.0, (c - prevC) / span))
                control._dragW = prevIt.width + (curIt.width - prevIt.width) * t
                control._dragX = c - control._dragW * 0.5
                control._dragTargetIndex = t < 0.5 ? prevIdx : i
                return
            }
            prevIdx = i
            prevIt = curIt
            prevC = curC
        }
    }

    function _syncInitialIndicator(): void {
        if (control._springsSnapped || !control.currentItem || control.currentItem.width <= 0)
            return
        indicatorXSpring.snapTo(control.currentItem.x - tabList.contentX)
        indicatorWSpring.snapTo(control.currentItem.width)
        control._springsSnapped = true
    }

    implicitHeight: Math.max(
        control.pillStyle ? 40 : 38,
        control.AU.ThemeScope.metrics.controlHeight + (control.pillStyle ? 6 : 4)
    )
    implicitWidth: Math.max(
        200,
        tabList.contentWidth + control.leftPadding + control.rightPadding
    )
    spacing: control.pillStyle ? 4 : 2
    leftPadding: control._basePad
    rightPadding: control._basePad + control._trailingReserve
    topPadding: control._basePad
    bottomPadding: control._basePad

    onCurrentItemChanged: control._syncInitialIndicator()

    onCurrentIndexChanged: {
        if (control.currentIndex >= 0)
            tabList.positionViewAtIndex(control.currentIndex, ListView.Contain)
    }

    // Closed-form springs for active indicator x & width (direct during drag, crisp elastic snap on release/tap)
    AU.SpringBehavior {
        id: indicatorXSpring
        preset: "custom"
        stiffness: control._isDragging ? 1800.0 : 780.0
        dampingRatio: control._isDragging ? 0.92 : 0.70
        targetValue: control._isDragging
            ? control._dragX
            : (control.currentItem ? (control.currentItem.x - tabList.contentX) : 0)
    }

    AU.SpringBehavior {
        id: indicatorWSpring
        preset: "custom"
        stiffness: control._isDragging ? 1800.0 : 780.0
        dampingRatio: control._isDragging ? 0.92 : 0.70
        targetValue: control._isDragging
            ? control._dragW
            : (control.currentItem ? control.currentItem.width : 0)
    }

    AU.SpringBehavior {
        id: grabSpring
        preset: "custom"
        stiffness: control._grabbedActive ? 1600.0 : 950.0
        dampingRatio: control._grabbedActive ? 0.66 : 0.64
        targetValue: control._grabbedActive ? 1.0 : 0.0
    }

    // Velocity-proportional volume-preserving squash & stretch
    readonly property real _velNorm: AU.Theme.reduceMotion ? 0.0 : Math.min(1.0, Math.abs(indicatorXSpring.velocity) / 1800.0)
    readonly property real _stretchX: 1.0 + control._velNorm * 0.10
    readonly property real _squashY: 1.0 - control._velNorm * 0.06

    readonly property Item _hoveredTabItem: (control._hoveredIndex >= 0 && control._hoveredIndex < control.count)
        ? control.itemAt(control._hoveredIndex)
        : null
    readonly property real _liveHoverX: control._hoveredTabItem
        ? (control._hoveredTabItem.x - tabList.contentX)
        : control._hoverTargetX
    readonly property real _liveHoverW: control._hoveredTabItem
        ? control._hoveredTabItem.width
        : control._hoverTargetW

    on_LiveHoverXChanged: {
        if (control._hoveredTabItem)
            control._hoverTargetX = control._liveHoverX
    }
    on_LiveHoverWChanged: {
        if (control._hoveredTabItem)
            control._hoverTargetW = control._liveHoverW
    }

    // Shared elastic sliding hover pill springs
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

    readonly property real _hoverVelNorm: AU.Theme.reduceMotion ? 0.0 : Math.min(1.0, Math.abs(hoverXSpring.velocity) / 1800.0)
    readonly property real _hoverStretchX: 1.0 + control._hoverVelNorm * 0.06
    readonly property real _hoverSquashY: 1.0 - control._hoverVelNorm * 0.04

    // Subtle magnetic pointer parallax on active pill
    readonly property bool _magActive: control.pillStyle
        && !AU.Theme.reduceMotion
        && control.enabled
        && control._pointerInside
        && !control._isDragging
        && control._hoveredIndex === control.currentIndex
        && control.currentItem !== null
        && control.currentItem.width > 1
    readonly property real _activeCenterX: control.currentItem
        ? (control.currentItem.x - tabList.contentX + control.currentItem.width * 0.5)
        : 0.0
    readonly property real _normMagX: control._magActive
        ? Math.max(-1.0, Math.min(1.0, (control._pointerX - control._activeCenterX) / (control.currentItem.width * 0.5)))
        : 0.0
    readonly property real _normMagY: (control._magActive && tabList.height > 0)
        ? Math.max(-1.0, Math.min(1.0, (control._pointerY - tabList.height * 0.5) / (tabList.height * 0.5)))
        : 0.0
    readonly property real _magDamp: control._grabbedActive ? 0.45 : 1.0

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normMagX * 2.0 * control._magDamp) : 0.0
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normMagY * 1.0 * control._magDamp) : 0.0
    }

    contentItem: ListView {
        id: tabList
        implicitWidth: tabList.contentWidth
        orientation: ListView.Horizontal
        spacing: control.spacing
        model: control.contentModel
        currentIndex: control.currentIndex
        clip: control._isOverflowing
        interactive: control._isOverflowing
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.HorizontalFlick

        PointHandler {
            id: barPoint
            target: null
            acceptedButtons: Qt.LeftButton
            enabled: control.enabled
        }

        HoverHandler {
            id: barHover
            enabled: control.enabled

            onHoveredChanged: {
                control._pointerInside = barHover.hovered
                if (!barHover.hovered) {
                    control._hoveredIndex = -1
                    control._hoverPrimed = false
                }
            }

            onPointChanged: {
                control._pointerInside = barHover.hovered
                control._pointerX = barHover.point.position.x
                control._pointerY = barHover.point.position.y
                const idx = control._tabIndexAt(barHover.point.position.x + tabList.contentX)
                control._hoveredIndex = idx
                if (idx >= 0) {
                    const it = control.itemAt(idx)
                    if (it) {
                        control._hoverTargetX = it.x - tabList.contentX
                        control._hoverTargetW = it.width
                        if (!control._hoverPrimed) {
                            hoverXSpring.snapTo(control._hoverTargetX)
                            hoverWSpring.snapTo(control._hoverTargetW)
                            control._hoverPrimed = true
                        }
                    }
                }
            }
        }

        DragHandler {
            id: barDrag
            enabled: control.enabled
                && control.dragToSwitch
                && control.count > 1
                && !control._isOverflowing
            target: null
            acceptedButtons: Qt.LeftButton
            dragThreshold: 5
            xAxis.enabled: true
            yAxis.enabled: false

            onActiveChanged: {
                if (barDrag.active) {
                    const pressX = barDrag.centroid.pressPosition.x
                    const originIdx = control._tabIndexForDrag(pressX + tabList.contentX)
                    const useIdx = originIdx >= 0 ? originIdx : control.currentIndex
                    const originIt = control.itemAt(useIdx)
                    control._dragStartPtrX = pressX
                    control._dragOriginCenterX = originIt
                        ? (originIt.x - tabList.contentX + originIt.width * 0.5)
                        : pressX
                    control._dragTargetIndex = useIdx
                    control._isDragging = true
                    control._updateDragAt(barDrag.centroid.position.x)
                } else if (control._isDragging) {
                    const commitIdx = control._dragTargetIndex
                    control._isDragging = false
                    control._dragTargetIndex = -1
                    if (commitIdx >= 0 && commitIdx < control.count)
                        control.currentIndex = commitIdx
                }
            }

            onCentroidChanged: {
                if (barDrag.active && control._isDragging)
                    control._updateDragAt(barDrag.centroid.position.x)
            }
        }

        WheelHandler {
            enabled: tabList.contentWidth > tabList.width
            onWheel: (event) => {
                const maxX = Math.max(0, tabList.contentWidth - tabList.width)
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x
                tabList.contentX = Math.max(0, Math.min(maxX, tabList.contentX - delta * 0.5))
                event.accepted = true
            }
        }
    }

    background: Item {
        id: bgRoot

        Rectangle {
            id: pillTray
            visible: control.pillStyle
            anchors.fill: bgRoot
            radius: control.AU.ThemeScope.metrics.radiusMd
            color: control.AU.ThemeScope.effectiveDark
                ? control.AU.ThemeScope.colors.surfaceContainerLow
                : control.AU.ThemeScope.colors.surfaceContainerHigh
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant
        }

        AU.Divider {
            visible: control.showBottomDivider && !control.pillStyle
            anchors.left: bgRoot.left
            anchors.right: bgRoot.right
            anchors.bottom: bgRoot.bottom
        }

        Item {
            id: indicatorClip
            objectName: "tabIndicatorClip"
            x: control.leftPadding
            y: control.topPadding
            width: control.availableWidth
            height: control.availableHeight
            clip: control._isOverflowing

            // Smart inter-tab hairline dividers for pillStyle (auto-fade near active or hover pill)
            Repeater {
                model: control.pillStyle ? Math.max(0, control.count - 1) : 0

                delegate: Rectangle {
                    id: interDiv
                    required property int index

                    readonly property Item _leftTab: control.itemAt(interDiv.index)
                    readonly property Item _rightTab: control.itemAt(interDiv.index + 1)
                    readonly property bool _bothVis: _leftTab !== null
                        && _rightTab !== null
                        && _leftTab.visible
                        && _rightTab.visible
                    readonly property real _divX: _leftTab
                        ? (_leftTab.x - tabList.contentX + _leftTab.width + control.spacing * 0.5)
                        : 0
                    readonly property bool _nearActive: activeIndicator.visible
                        && _divX >= (activeIndicator.x - 6)
                        && _divX <= (activeIndicator.x + activeIndicator.width + 6)
                    readonly property bool _nearHover: hoverCapsule.visible
                        && _divX >= (hoverCapsule.x - 6)
                        && _divX <= (hoverCapsule.x + hoverCapsule.width + 6)

                    visible: interDiv._bothVis
                    x: Math.round(interDiv._divX)
                    y: Math.round((indicatorClip.height - height) * 0.5)
                    width: AU.Theme.hairline
                    height: Math.round(indicatorClip.height * 0.44)
                    color: control.AU.ThemeScope.colors.outlineVariant
                    opacity: (interDiv._nearActive || interDiv._nearHover)
                        ? 0.0
                        : (control.AU.ThemeScope.effectiveDark ? 0.65 : 0.75)

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                    }
                }
            }

            // Shared elastic sliding hover pill (SegmentedControl-matched)
            Rectangle {
                id: hoverCapsule
                objectName: "tabHoverPill"
                visible: control.count > 0 && hoverCapsule.opacity > 0.004 && hoverCapsule.width > 0.5
                x: hoverXSpring.value
                y: control.pillStyle ? 0 : 2
                width: Math.max(0, hoverWSpring.value)
                height: control.pillStyle ? indicatorClip.height : Math.max(0, indicatorClip.height - 5)
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control.AU.ThemeScope.colors.onSurface
                opacity: control._showHoverPill
                    ? (control._pressOnHoverPill
                        ? (control.AU.ThemeScope.effectiveDark ? 0.12 : 0.10)
                        : (control.AU.ThemeScope.effectiveDark ? 0.08 : 0.06))
                    : 0.0

                property real _pillScale: control._showHoverPill
                    ? (control._pressOnHoverPill ? 0.96 : 1.0)
                    : 0.94

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._pressOnHoverPill ? 40 : 140
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on _pillScale {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._pressOnHoverPill ? 40 : 160
                        easing.type: Easing.OutCubic
                    }
                }

                transform: Scale {
                    origin.x: hoverCapsule.width * 0.5
                    origin.y: hoverCapsule.height * 0.5
                    xScale: hoverCapsule._pillScale * control._hoverStretchX
                    yScale: hoverCapsule._pillScale * control._hoverSquashY
                }
            }

            // Active indicator wrapper (preserves exact x & width geometry for tests & layout)
            Item {
                id: activeIndicator
                objectName: "tabIndicator"
                visible: control.currentItem !== null && indicatorWSpring.value > 0.5
                x: indicatorXSpring.value
                y: 0
                width: Math.max(0, indicatorWSpring.value)
                height: indicatorClip.height

                AU.ElevationShadow {
                    visible: control.pillStyle && control.enabled && pillFill.width > 0
                    anchors.fill: pillFill
                    elevation: !control.enabled ? 0 : (control._isDragging ? 3 : (control._grabbedActive ? 2 : 1))
                    radius: pillFill.radius
                    transform: [
                        Scale {
                            origin.x: pillFill.width * 0.5
                            origin.y: pillFill.height * 0.5
                            xScale: pillFill.grabScaleX * control._stretchX
                            yScale: pillFill.grabScaleY * control._squashY
                        },
                        Translate {
                            x: magXSpring.value * 0.70
                            y: magYSpring.value * 0.70
                        }
                    ]
                }

                // Clean MD3 Pill active fill (grab lift + velocity stretch + subtle magnetic parallax)
                Rectangle {
                    id: pillFill
                    objectName: "tabPillFill"
                    visible: control.pillStyle
                    anchors.fill: activeIndicator
                    radius: control.AU.ThemeScope.metrics.radiusSm
                    color: control._pillContainerColor

                    readonly property real grabScaleX: 1.0 + grabSpring.value * (10.0 / Math.max(24.0, pillFill.width))
                    readonly property real grabScaleY: 1.0 + grabSpring.value * (10.0 / Math.max(16.0, pillFill.height))

                    transform: [
                        Scale {
                            origin.x: pillFill.width * 0.5
                            origin.y: pillFill.height * 0.5
                            xScale: pillFill.grabScaleX * control._stretchX
                            yScale: pillFill.grabScaleY * control._squashY
                        },
                        Translate {
                            x: magXSpring.value
                            y: magYSpring.value
                        }
                    ]
                }

                // Clean MD3 top-rounded underline bar (velocity stretch + active grab lift)
                Rectangle {
                    id: underlineBar
                    readonly property real _in: (control.insetIndicator && activeIndicator.width > 40) ? 10 : 0
                    visible: !control.pillStyle
                    x: _in
                    y: activeIndicator.height - 3
                    width: Math.max(12, activeIndicator.width - _in * 2)
                    height: control._grabbedActive ? 3.5 : 3
                    topLeftRadius: 3
                    topRightRadius: 3
                    bottomLeftRadius: 0
                    bottomRightRadius: 0
                    color: control._accentColor

                    transform: Scale {
                        origin.x: underlineBar.width * 0.5
                        origin.y: underlineBar.height
                        xScale: control._stretchX
                        yScale: control._squashY
                    }
                }
            }
        }
    }

    data: [
        Rectangle {
            id: leftScrollFade
            visible: tabList.contentWidth > tabList.width && tabList.contentX > 2
            x: control.leftPadding
            y: control.topPadding
            width: 16
            height: control.availableHeight
            z: 4

            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: control._fadeEdgeColor }
                GradientStop { position: 1.0; color: Qt.rgba(control._fadeEdgeColor.r, control._fadeEdgeColor.g, control._fadeEdgeColor.b, 0.0) }
            }
        },
        Rectangle {
            id: rightScrollFade
            visible: tabList.contentWidth > tabList.width
                && (tabList.contentX < tabList.contentWidth - tabList.width - 2)
            x: control.leftPadding + control.availableWidth - 16
            y: control.topPadding
            width: 16
            height: control.availableHeight
            z: 4

            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(control._fadeEdgeColor.r, control._fadeEdgeColor.g, control._fadeEdgeColor.b, 0.0) }
                GradientStop { position: 1.0; color: control._fadeEdgeColor }
            }
        },
        Item {
            id: trailingSlot
            visible: trailingSlot.children.length > 0
            z: 5
            readonly property real _singleW: trailingSlot.children.length === 1
                ? trailingSlot.children[0].implicitWidth
                : 0
            readonly property real _singleH: trailingSlot.children.length === 1
                ? trailingSlot.children[0].implicitHeight
                : 0
            implicitWidth: trailingSlot.children.length === 1
                ? trailingSlot._singleW
                : trailingSlot.childrenRect.width
            implicitHeight: trailingSlot.children.length === 1
                ? trailingSlot._singleH
                : trailingSlot.childrenRect.height
            x: control.width - control._basePad - trailingSlot.width
            y: Math.round((control.height - trailingSlot.height) * 0.5)
            width: trailingSlot.implicitWidth
            height: trailingSlot.implicitHeight
        }
    ]
}
