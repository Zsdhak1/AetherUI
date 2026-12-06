pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property var model: []
    property int currentIndex: 0
    property bool expanded: true
    property bool collapsible: true
    property string title: ""
    property string subtitle: ""
    property int brandIcon: AU.IconName.AutoAwesome
    property int tone: AU.Tone.Primary
    property bool showActiveAccent: true
    property bool showTooltipsWhenCollapsed: true
    property bool dragToSwitch: true
    property alias headerContent: headerSlot.data
    property alias footerContent: footerSlot.data

    readonly property bool springRunning: indicatorYSpring.running
        || indicatorHSpring.running
        || hoverYSpring.running
        || hoverHSpring.running
        || grabSpring.running
        || widthAnim.running

    signal activated(int index)

    property bool _springsSnapped: false
    property real _activeTargetY: 0.0
    property real _activeTargetH: 36.0
    property int _hoveredIndex: -1
    property int _pressedIndex: -1
    property bool _hoverPrimed: false
    property real _hoverTargetY: 0.0
    property real _hoverTargetH: 36.0

    property bool _isDragging: false
    property real _dragStartPtrY: 0.0
    property real _dragOriginCenterY: 0.0
    property real _dragY: 0.0
    property real _dragH: 36.0
    property int _dragTargetIndex: -1
    property real _pointerX: 0.0
    property real _pointerY: 0.0
    property bool _pointerInside: false

    readonly property bool _isOverflowing: navViewport.contentHeight > navViewport.height + 1
    readonly property int _visualIndex: (control._isDragging && control._dragTargetIndex >= 0)
        ? control._dragTargetIndex
        : control.currentIndex
    readonly property bool _grabbedActive: control.enabled
        && (control._isDragging || control._pressedIndex === control.currentIndex)

    readonly property real _collapsedW: AU.ThemeScope.metrics.railCollapsedWidth
    readonly property real _expandedW: AU.ThemeScope.metrics.railExpandedWidth
    readonly property real _collapsedInnerW: Math.max(24, control._collapsedW - control.leftPadding - control.rightPadding)
    readonly property real _expandProgress: Math.max(
        0.0,
        Math.min(1.0, (control.width - control._collapsedW) / Math.max(1.0, control._expandedW - control._collapsedW))
    )
    readonly property real _labelOpacity: Math.max(0.0, Math.min(1.0, (control._expandProgress - 0.22) / 0.62))

    readonly property bool _showHoverPill: control.enabled
        && !control._isDragging
        && control._hoveredIndex >= 0
        && control._hoveredIndex !== control._visualIndex
        && control._hoveredIndex < control._count()
        && control._enabledAt(control._hoveredIndex)
        && control._hoverTargetH > 0.5

    readonly property bool _pressOnHoverPill: control._showHoverPill
        && control._pressedIndex === control._hoveredIndex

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

    function _count(): int {
        if (!control.model)
            return 0
        const len = control.model.length
        return typeof len === "number" ? len : 0
    }

    function _itemAt(idx: int): var {
        const cnt = control._count()
        if (!control.model || idx < 0 || idx >= cnt)
            return null
        return control.model[idx]
    }

    function _labelAt(idx: int): string {
        const entry = control._itemAt(idx)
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
            return ""
        }
        return String(entry)
    }

    function _iconAt(idx: int): int {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object") {
            if (typeof entry.icon === "number")
                return entry.icon
            if (typeof entry.iconName === "number")
                return entry.iconName
        }
        return AU.IconName.None
    }

    function _badgeAt(idx: int): int {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object") {
            if (typeof entry.badge === "number")
                return entry.badge
            if (typeof entry.badgeCount === "number")
                return entry.badgeCount
        }
        return 0
    }

    function _badgeDotAt(idx: int): bool {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object")
            return entry.badgeDot === true
        return false
    }

    function _badgeToneAt(idx: int): int {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && typeof entry.badgeTone === "number")
            return entry.badgeTone
        return control.tone
    }

    function _sectionAt(idx: int): string {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.section !== undefined && entry.section !== null)
            return String(entry.section)
        return ""
    }

    function _enabledAt(idx: int): bool {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.enabled !== undefined)
            return entry.enabled !== false
        return true
    }

    function _tooltipAt(idx: int): string {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.tooltip !== undefined && entry.tooltip !== null)
            return String(entry.tooltip)
        return control._labelAt(idx)
    }

    function _shortcutAt(idx: int): string {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.shortcut !== undefined && entry.shortcut !== null)
            return String(entry.shortcut)
        return ""
    }

    function _firstEnabledIndex(): int {
        const cnt = control._count()
        for (let i = 0; i < cnt; ++i) {
            if (control._enabledAt(i))
                return i
        }
        return -1
    }

    function _lastEnabledIndex(): int {
        for (let i = control._count() - 1; i >= 0; --i) {
            if (control._enabledAt(i))
                return i
        }
        return -1
    }

    function _stepEnabledIndex(fromIdx: int, delta: int): int {
        const cnt = control._count()
        for (let i = fromIdx + delta; i >= 0 && i < cnt; i += delta) {
            if (control._enabledAt(i))
                return i
        }
        return -1
    }

    function _rowH(): real {
        return Math.max(36, control.AU.ThemeScope.metrics.rowHeight)
    }

    function _rowYAt(idx: int): real {
        const it = navRepeater.itemAt(idx)
        if (!it)
            return 0.0
        const rh = control._rowH()
        return it.y + Math.max(0, it.height - rh)
    }

    function _enabledIndexAtY(contentYPos: real): int {
        const cnt = control._count()
        const rh = control._rowH()
        let bestIdx = -1
        let bestDist = 1e9
        for (let i = 0; i < cnt; ++i) {
            if (!control._enabledAt(i))
                continue
            const ry = control._rowYAt(i)
            if (contentYPos >= ry && contentYPos <= ry + rh)
                return i
            const dist = Math.abs(contentYPos - (ry + rh * 0.5))
            if (dist < bestDist) {
                bestDist = dist
                bestIdx = i
            }
        }
        return bestIdx
    }

    function _applyRubberBand(rawY: real, minY: real, maxY: real): real {
        if (rawY < minY) {
            const over = (minY - rawY) / 64.0
            return minY - 64.0 * ((over * 0.22) / (1.0 + over * 0.45))
        }
        if (rawY > maxY) {
            const over = (rawY - maxY) / 64.0
            return maxY + 64.0 * ((over * 0.22) / (1.0 + over * 0.45))
        }
        return rawY
    }

    function _updateDragAt(contentYPos: real): void {
        const firstIdx = control._firstEnabledIndex()
        const lastIdx = control._lastEnabledIndex()
        if (firstIdx < 0 || lastIdx < 0)
            return
        const rh = control._rowH()
        const minCenter = control._rowYAt(firstIdx) + rh * 0.5
        const maxCenter = control._rowYAt(lastIdx) + rh * 0.5
        const rawCenter = control._dragOriginCenterY + (contentYPos - control._dragStartPtrY)
        const c = control._applyRubberBand(rawCenter, minCenter, maxCenter)
        control._dragH = rh
        control._dragY = c - rh * 0.5
        control._dragTargetIndex = control._enabledIndexAtY(c)
    }

    function _selectIndex(idx: int): void {
        const cnt = control._count()
        if (!control.enabled || cnt <= 0)
            return
        const clamped = Math.max(0, Math.min(cnt - 1, idx))
        if (!control._enabledAt(clamped))
            return
        if (clamped !== control.currentIndex)
            control.currentIndex = clamped
        control.activated(clamped)
    }

    function _ensureVisible(targetY: real, targetH: real): void {
        if (navViewport.contentHeight <= navViewport.height + 1 || navViewport.height <= 0)
            return
        const maxY = Math.max(0, navViewport.contentHeight - navViewport.height)
        if (targetY < navViewport.contentY) {
            navViewport.contentY = Math.max(0, targetY)
        } else if (targetY + targetH > navViewport.contentY + navViewport.height) {
            navViewport.contentY = Math.min(maxY, targetY + targetH - navViewport.height)
        }
    }

    function _syncActiveMetrics(targetY: real, targetH: real): void {
        if (targetH <= 0)
            return
        control._activeTargetY = targetY
        control._activeTargetH = targetH
        if (!control._springsSnapped) {
            indicatorYSpring.snapTo(targetY)
            indicatorHSpring.snapTo(targetH)
            control._springsSnapped = true
        }
        control._ensureVisible(targetY, targetH)
    }

    function _syncHoverMetrics(idx: int, targetY: real, targetH: real): void {
        control._hoveredIndex = idx
        control._hoverTargetY = targetY
        control._hoverTargetH = targetH
        if (!control._hoverPrimed && targetH > 0) {
            hoverYSpring.snapTo(targetY)
            hoverHSpring.snapTo(targetH)
            control._hoverPrimed = true
        }
    }

    on_HoveredIndexChanged: {
        if (control._hoveredIndex < 0)
            control._hoverPrimed = false
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 10

    implicitWidth: control.expanded
        ? control._expandedW
        : control._collapsedW
    implicitHeight: Math.max(
        240,
        headerArea.implicitHeight
            + headerSlot.implicitHeight
            + navColumn.implicitHeight
            + footerSlot.implicitHeight
            + 44
    )

    Behavior on implicitWidth {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            id: widthAnim
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    AU.SpringBehavior {
        id: indicatorYSpring
        preset: "custom"
        stiffness: control._isDragging ? 1800.0 : 720.0
        dampingRatio: control._isDragging ? 0.92 : 0.74
        targetValue: control._isDragging ? control._dragY : control._activeTargetY
    }

    AU.SpringBehavior {
        id: indicatorHSpring
        preset: "custom"
        stiffness: control._isDragging ? 1800.0 : 720.0
        dampingRatio: control._isDragging ? 0.92 : 0.74
        targetValue: control._isDragging ? control._dragH : control._activeTargetH
    }

    AU.SpringBehavior {
        id: grabSpring
        preset: "custom"
        stiffness: control._grabbedActive ? 1600.0 : 950.0
        dampingRatio: control._grabbedActive ? 0.66 : 0.64
        targetValue: control._grabbedActive ? 1.0 : 0.0
    }

    readonly property real _activeVelNorm: AU.Theme.reduceMotion
        ? 0.0
        : Math.min(1.0, Math.abs(indicatorYSpring.velocity) / 1400.0)
    readonly property real _activeStretchY: 1.0 + control._activeVelNorm * 0.08
    readonly property real _activeSquashX: 1.0 - control._activeVelNorm * 0.015

    AU.SpringBehavior {
        id: hoverYSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.76
        targetValue: control._hoverTargetY
    }

    AU.SpringBehavior {
        id: hoverHSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.76
        targetValue: control._hoverTargetH
    }

    readonly property real _hoverVelNorm: AU.Theme.reduceMotion
        ? 0.0
        : Math.min(1.0, Math.abs(hoverYSpring.velocity) / 1400.0)
    readonly property real _hoverStretchY: 1.0 + control._hoverVelNorm * 0.05

    readonly property bool _magActive: !AU.Theme.reduceMotion
        && control.enabled
        && control._pointerInside
        && !control._isDragging
        && control._hoveredIndex === control.currentIndex
        && navViewport.width > 1
        && control._activeTargetH > 1
    readonly property real _normMagX: control._magActive
        ? Math.max(-1.0, Math.min(1.0, (control._pointerX - navViewport.width * 0.5) / (navViewport.width * 0.5)))
        : 0.0
    readonly property real _normMagY: control._magActive
        ? Math.max(-1.0, Math.min(1.0, (control._pointerY - (control._activeTargetY + control._activeTargetH * 0.5)) / (control._activeTargetH * 0.5)))
        : 0.0
    readonly property real _magDamp: control._grabbedActive ? 0.45 : 1.0

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normMagX * 1.8 * control._magDamp) : 0.0
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normMagY * 1.2 * control._magDamp) : 0.0
    }

    Keys.onUpPressed: (event) => {
        if (!control.enabled || control._count() <= 0)
            return
        event.accepted = true
        const nextIdx = control._stepEnabledIndex(control.currentIndex, -1)
        if (nextIdx >= 0)
            control._selectIndex(nextIdx)
    }

    Keys.onDownPressed: (event) => {
        if (!control.enabled || control._count() <= 0)
            return
        event.accepted = true
        const nextIdx = control._stepEnabledIndex(control.currentIndex, 1)
        if (nextIdx >= 0)
            control._selectIndex(nextIdx)
    }

    Keys.onPressed: (event) => {
        if (!control.enabled || control._count() <= 0)
            return
        if (event.key === Qt.Key_Home) {
            event.accepted = true
            const firstIdx = control._firstEnabledIndex()
            if (firstIdx >= 0)
                control._selectIndex(firstIdx)
        } else if (event.key === Qt.Key_End) {
            event.accepted = true
            const lastIdx = control._lastEnabledIndex()
            if (lastIdx >= 0)
                control._selectIndex(lastIdx)
        }
    }

    background: Rectangle {
        id: railBg
        color: control.AU.ThemeScope.colors.surfaceContainerLow

        AU.Divider {
            orientation: Qt.Vertical
            anchors.top: railBg.top
            anchors.bottom: railBg.bottom
            anchors.right: railBg.right
        }

        AU.FocusRing {
            active: control.visualFocus
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            targetRadius: control.AU.ThemeScope.metrics.radiusSm
            gap: -control.AU.ThemeScope.metrics.focusRingWidth
            ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
        }
    }

    contentItem: ColumnLayout {
        id: railColumn
        spacing: 8

        Item {
            id: headerArea
            Layout.fillWidth: true
            implicitHeight: Math.max(
                28,
                titleCol.implicitHeight,
                toggleBtn.visible ? toggleBtn.implicitHeight : 0
            )

            Rectangle {
                id: brandTile
                visible: !control.collapsible || control._expandProgress > 0.08
                opacity: control.collapsible ? control._labelOpacity : 1.0
                x: Math.round((control._collapsedInnerW - brandTile.width) * 0.5)
                y: Math.round((headerArea.height - brandTile.height) * 0.5)
                width: 28
                height: 28
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control._accentColor

                AU.Icon {
                    anchors.centerIn: brandTile
                    name: control.brandIcon
                    size: 16
                    color: control.tone === AU.Tone.Neutral
                        ? control.AU.ThemeScope.colors.surface
                        : control.AU.ThemeScope.colors.onPrimary
                }
            }

            Column {
                id: titleCol
                visible: (control.title.length > 0 || control.subtitle.length > 0)
                    && (!control.collapsible || control._expandProgress > 0.12)
                opacity: control.collapsible ? control._labelOpacity : 1.0
                x: control._collapsedInnerW + 2
                y: Math.round((headerArea.height - titleCol.height) * 0.5)
                width: Math.max(0, (toggleBtn.visible ? toggleBtn.x : headerArea.width) - titleCol.x - 6)
                spacing: 0

                AU.Text {
                    visible: control.title.length > 0
                    width: titleCol.width
                    text: control.title
                    typescale: "titleSmall"
                    color: control.AU.ThemeScope.colors.onSurface
                    elide: Text.ElideRight
                }

                AU.Text {
                    visible: control.subtitle.length > 0
                    width: titleCol.width
                    text: control.subtitle
                    typescale: "labelSmall"
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    elide: Text.ElideRight
                }
            }

            AU.IconButton {
                id: toggleBtn
                objectName: "navRailToggleButton"
                visible: control.collapsible
                iconName: AU.IconName.ViewSidebar
                controlSize: AU.ControlSize.Small
                variant: AU.ButtonVariant.Text
                x: Math.round(
                    ((control._collapsedInnerW - toggleBtn.width) * 0.5) * (1.0 - control._expandProgress)
                    + (headerArea.width - toggleBtn.width) * control._expandProgress
                )
                y: Math.round((headerArea.height - toggleBtn.height) * 0.5)
                onClicked: control.expanded = !control.expanded

                AU.Tooltip {
                    placement: Qt.AlignRight
                    offset: 10
                    text: control.expanded ? "Collapse rail" : "Expand rail"
                    visible: toggleBtn.hovered
                }
            }
        }

        Item {
            id: headerSlot
            visible: headerSlot.children.length > 0
            Layout.fillWidth: true
            implicitHeight: headerSlot.childrenRect.height
        }

        Flickable {
            id: navViewport
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: control._isOverflowing
            contentWidth: navViewport.width
            contentHeight: navColumn.implicitHeight
            interactive: control._isOverflowing
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick

            WheelHandler {
                enabled: control._isOverflowing
                onWheel: (event) => {
                    const maxY = Math.max(0, navViewport.contentHeight - navViewport.height)
                    navViewport.contentY = Math.max(0, Math.min(maxY, navViewport.contentY - event.angleDelta.y * 0.5))
                    event.accepted = true
                }
            }

            HoverHandler {
                id: railListHover
                enabled: control.enabled

                onHoveredChanged: {
                    control._pointerInside = railListHover.hovered
                    if (!railListHover.hovered) {
                        control._hoveredIndex = -1
                        control._hoverPrimed = false
                    }
                }

                onPointChanged: {
                    control._pointerInside = railListHover.hovered
                    control._pointerX = railListHover.point.position.x
                    control._pointerY = railListHover.point.position.y + navViewport.contentY
                }
            }

            DragHandler {
                id: navDrag
                enabled: control.enabled
                    && control.dragToSwitch
                    && control._count() > 1
                    && !control._isOverflowing
                target: null
                acceptedButtons: Qt.LeftButton
                dragThreshold: 5
                xAxis.enabled: false
                yAxis.enabled: true

                onActiveChanged: {
                    if (navDrag.active) {
                        const pressY = navDrag.centroid.pressPosition.y + navViewport.contentY
                        const originIdx = control._enabledIndexAtY(pressY)
                        const useIdx = originIdx >= 0 ? originIdx : control.currentIndex
                        const rh = control._rowH()
                        control._dragStartPtrY = pressY
                        control._dragOriginCenterY = (useIdx >= 0 && useIdx < control._count())
                            ? (control._rowYAt(useIdx) + rh * 0.5)
                            : pressY
                        control._dragTargetIndex = useIdx
                        control._isDragging = true
                        control._updateDragAt(navDrag.centroid.position.y + navViewport.contentY)
                    } else if (control._isDragging) {
                        const commitIdx = control._dragTargetIndex
                        control._isDragging = false
                        control._dragTargetIndex = -1
                        if (commitIdx >= 0 && commitIdx < control._count())
                            control._selectIndex(commitIdx)
                    }
                }

                onCentroidChanged: {
                    if (navDrag.active && control._isDragging)
                        control._updateDragAt(navDrag.centroid.position.y + navViewport.contentY)
                }
            }

            // Shared elastic sliding hover pill
            Rectangle {
                id: navHoverPill
                objectName: "navHoverPill"
                z: 0
                visible: control._count() > 0 && navHoverPill.opacity > 0.004 && navHoverPill.height > 0.5
                x: 0
                y: hoverYSpring.value
                width: navViewport.width
                height: Math.max(0, hoverHSpring.value)
                radius: control.AU.ThemeScope.metrics.radiusSm
                color: control.AU.ThemeScope.colors.onSurface
                opacity: control._showHoverPill
                    ? (control._pressOnHoverPill
                        ? (control.AU.ThemeScope.effectiveDark ? 0.12 : 0.10)
                        : (control.AU.ThemeScope.effectiveDark ? 0.08 : 0.06))
                    : 0.0

                property real _pillScale: control._showHoverPill
                    ? (control._pressOnHoverPill ? 0.975 : 1.0)
                    : 0.96

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._pressOnHoverPill ? 45 : 140
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on _pillScale {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._pressOnHoverPill ? 45 : 160
                        easing.type: Easing.OutCubic
                    }
                }

                transform: Scale {
                    origin.x: navHoverPill.width * 0.5
                    origin.y: navHoverPill.height * 0.5
                    xScale: navHoverPill._pillScale
                    yScale: navHoverPill._pillScale * control._hoverStretchY
                }
            }

            // Shared spring-gliding active pill indicator + grab lift + left accent bar
            Item {
                id: navActiveIndicator
                objectName: "navActiveIndicator"
                z: 1
                visible: control.currentIndex >= 0
                    && control.currentIndex < control._count()
                    && indicatorHSpring.value > 0.5
                x: 0
                y: indicatorYSpring.value
                width: navViewport.width
                height: Math.max(0, indicatorHSpring.value)

                AU.ElevationShadow {
                    visible: control.enabled
                        && (control._grabbedActive || grabSpring.value > 0.01)
                        && activePillBg.width > 0
                    anchors.fill: activePillBg
                    elevation: !control.enabled ? 0 : (control._isDragging ? 3 : (control._grabbedActive ? 2 : 0))
                    radius: activePillBg.radius
                    transform: [
                        Scale {
                            origin.x: activePillBg.width * 0.5
                            origin.y: activePillBg.height * 0.5
                            xScale: activePillBg.grabScaleX * control._activeSquashX
                            yScale: activePillBg.grabScaleY * control._activeStretchY
                        },
                        Translate {
                            x: magXSpring.value * 0.70
                            y: magYSpring.value * 0.70
                        }
                    ]
                }

                Rectangle {
                    id: activePillBg
                    objectName: "navActivePill"
                    readonly property real grabScaleX: 1.0 + grabSpring.value * (8.0 / Math.max(24.0, activePillBg.width))
                    readonly property real grabScaleY: 1.0 + grabSpring.value * (8.0 / Math.max(16.0, activePillBg.height))

                    anchors.fill: navActiveIndicator
                    radius: control.AU.ThemeScope.metrics.radiusSm
                    color: control._containerColor
                    opacity: control.enabled ? 1.0 : 0.45

                    transform: [
                        Scale {
                            origin.x: activePillBg.width * 0.5
                            origin.y: activePillBg.height * 0.5
                            xScale: activePillBg.grabScaleX * control._activeSquashX
                            yScale: activePillBg.grabScaleY * control._activeStretchY
                        },
                        Translate {
                            x: magXSpring.value
                            y: magYSpring.value
                        }
                    ]

                    Rectangle {
                        id: activeAccent
                        objectName: "navActiveAccent"
                        visible: control.showActiveAccent && control.enabled
                        x: 0
                        y: Math.round(activePillBg.height * 0.22)
                        width: 3
                        height: Math.max(10, Math.round(activePillBg.height * 0.56))
                        radius: 1.5
                        color: control._accentColor
                    }
                }
            }

            Column {
                id: navColumn
                z: 2
                width: navViewport.width
                spacing: 4

                Repeater {
                    id: navRepeater
                    model: control._count()

                    delegate: Column {
                        id: navItem
                        required property int index

                        readonly property bool isSelected: navItem.index === control.currentIndex
                        readonly property bool isVisualSelected: navItem.index === control._visualIndex
                        readonly property bool isEnabled: control._enabledAt(navItem.index)
                        readonly property string navSection: control._sectionAt(navItem.index)
                        readonly property string navLabelText: control._labelAt(navItem.index)
                        readonly property int navIcon: control._iconAt(navItem.index)
                        readonly property int navBadge: control._badgeAt(navItem.index)
                        readonly property bool navBadgeDot: control._badgeDotAt(navItem.index)
                        readonly property int navBadgeTone: control._badgeToneAt(navItem.index)
                        readonly property string navTooltipText: control._tooltipAt(navItem.index)
                        readonly property string navShortcut: control._shortcutAt(navItem.index)

                        function _syncMe(): void {
                            if (navBtn.height <= 0)
                                return
                            if (navItem.isSelected)
                                control._syncActiveMetrics(navItem.y + navBtn.y, navBtn.height)
                            if (navItem.index === control._hoveredIndex)
                                control._syncHoverMetrics(navItem.index, navItem.y + navBtn.y, navBtn.height)
                        }

                        width: navColumn.width
                        spacing: 2

                        onIsSelectedChanged: navItem._syncMe()
                        onYChanged: navItem._syncMe()
                        Component.onCompleted: navItem._syncMe()

                        // Optional group section header (cross-fades to compact divider when collapsed)
                        Item {
                            id: sectionHdr
                            visible: navItem.navSection.length > 0
                            width: navItem.width
                            height: navItem.navSection.length > 0 ? (navItem.index > 0 ? 24 : 20) : 0

                            AU.Text {
                                visible: control._labelOpacity > 0.02
                                opacity: control._labelOpacity * 0.85
                                x: Math.round((control._collapsedInnerW - 20) * 0.5)
                                anchors.bottom: sectionHdr.bottom
                                anchors.bottomMargin: 4
                                width: Math.max(0, sectionHdr.width - x - 8)
                                text: navItem.navSection
                                typescale: "labelSmall"
                                font.letterSpacing: 0.6
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                                elide: Text.ElideRight
                            }

                            AU.Divider {
                                visible: (1.0 - control._labelOpacity) > 0.02
                                opacity: 1.0 - control._labelOpacity
                                anchors.centerIn: sectionHdr
                                width: Math.min(20, sectionHdr.width - 12)
                            }
                        }

                        Item {
                            id: navBtn
                            width: navItem.width
                            height: control._rowH()
                            opacity: (!control.enabled || !navItem.isEnabled)
                                ? 0.45
                                : ((!navItem.isVisualSelected && navTap.pressed) ? 0.82 : 1.0)

                            onYChanged: navItem._syncMe()
                            onHeightChanged: navItem._syncMe()

                            property real _unselectedScale: (control.enabled && navItem.isEnabled && !navItem.isVisualSelected && navTap.pressed)
                                ? 0.965
                                : 1.0

                            Behavior on opacity {
                                enabled: !AU.Theme.reduceMotion && control.enabled && navItem.isEnabled
                                NumberAnimation {
                                    duration: navTap.pressed ? 45 : 120
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on _unselectedScale {
                                enabled: !AU.Theme.reduceMotion
                                NumberAnimation {
                                    duration: navTap.pressed ? 45 : 140
                                    easing.type: Easing.OutCubic
                                }
                            }

                            transform: [
                                Scale {
                                    origin.x: navBtn.width * 0.5
                                    origin.y: navBtn.height * 0.5
                                    xScale: navItem.isVisualSelected
                                        ? (1.0 + grabSpring.value * 0.035)
                                        : navBtn._unselectedScale
                                    yScale: navItem.isVisualSelected
                                        ? (1.0 + grabSpring.value * 0.035)
                                        : navBtn._unselectedScale
                                },
                                Translate {
                                    x: navItem.index === control.currentIndex ? magXSpring.value * 1.25 : 0.0
                                    y: navItem.index === control.currentIndex ? magYSpring.value * 1.25 : 0.0
                                }
                            ]

                            Item {
                                id: navIconSlot
                                visible: navItem.navIcon !== AU.IconName.None
                                width: control.AU.ThemeScope.metrics.iconSizeNav
                                height: control.AU.ThemeScope.metrics.iconSizeNav
                                x: Math.round((control._collapsedInnerW - navIconSlot.width) * 0.5)
                                y: Math.round((navBtn.height - navIconSlot.height) * 0.5)

                                AU.Icon {
                                    anchors.centerIn: navIconSlot
                                    name: navItem.navIcon
                                    filled: navItem.isVisualSelected
                                    size: control.AU.ThemeScope.metrics.iconSizeNav
                                    color: (!control.enabled || !navItem.isEnabled)
                                        ? control.AU.ThemeScope.colors.outline
                                        : (navItem.isVisualSelected
                                            ? control._onContainerColor
                                            : (navHover.hovered
                                                ? control.AU.ThemeScope.colors.onSurface
                                                : control.AU.ThemeScope.colors.onSurfaceVariant))
                                }
                            }

                            AU.Text {
                                id: navLabel
                                visible: navItem.navLabelText.length > 0 && control._labelOpacity > 0.01
                                opacity: control._labelOpacity
                                x: control._collapsedInnerW + 2
                                y: Math.round((navBtn.height - navLabel.implicitHeight) * 0.5)
                                width: Math.max(
                                    0,
                                    navBtn.width - navLabel.x - (navBadgeItem.visible ? (navBadgeItem.width + 18) : 10)
                                )
                                text: navItem.navLabelText
                                typescale: "labelLarge"
                                font.weight: navItem.isVisualSelected ? Font.DemiBold : Font.Medium
                                color: (!control.enabled || !navItem.isEnabled)
                                    ? control.AU.ThemeScope.colors.outline
                                    : (navItem.isVisualSelected
                                        ? control._onContainerColor
                                        : control.AU.ThemeScope.colors.onSurface)
                                elide: Text.ElideRight
                            }

                            AU.Badge {
                                id: navBadgeItem
                                visible: navItem.navBadge > 0 || navItem.navBadgeDot
                                dot: !control.expanded || (navItem.navBadgeDot && navItem.navBadge <= 0)
                                count: navItem.navBadge
                                tone: navItem.navBadgeTone
                                bordered: false
                                x: control.expanded
                                    ? (navBtn.width - navBadgeItem.width - 10)
                                    : (navBtn.width - navBadgeItem.width - 5)
                                y: control.expanded
                                    ? Math.round((navBtn.height - navBadgeItem.height) * 0.5)
                                    : 5
                            }

                            AU.Tooltip {
                                id: navTooltip
                                placement: Qt.AlignRight
                                offset: 10
                                visible: control.showTooltipsWhenCollapsed
                                    && !control.expanded
                                    && !control._isDragging
                                    && navHover.hovered
                                    && navItem.navTooltipText.length > 0
                                text: navItem.navTooltipText
                                shortcut: navItem.navShortcut
                            }

                            HoverHandler {
                                id: navHover
                                enabled: control.enabled
                                cursorShape: (control.enabled && navItem.isEnabled)
                                    ? (control._isDragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor)
                                    : Qt.ArrowCursor

                                onHoveredChanged: {
                                    if (navHover.hovered) {
                                        control._syncHoverMetrics(navItem.index, navItem.y + navBtn.y, navBtn.height)
                                    } else if (control._hoveredIndex === navItem.index) {
                                        control._hoveredIndex = -1
                                    }
                                }
                            }

                            TapHandler {
                                id: navTap
                                enabled: control.enabled && navItem.isEnabled
                                onPressedChanged: {
                                    if (navTap.pressed)
                                        control._pressedIndex = navItem.index
                                    else if (control._pressedIndex === navItem.index)
                                        control._pressedIndex = -1
                                }
                                onTapped: control._selectIndex(navItem.index)
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: footerSlot
            visible: footerSlot.children.length > 0
            Layout.fillWidth: true
            implicitHeight: footerSlot.childrenRect.height
        }
    }
}
