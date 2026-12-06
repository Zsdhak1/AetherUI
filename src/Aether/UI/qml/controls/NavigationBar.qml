pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property var model: []
    property int currentIndex: 0
    property int tone: AU.Tone.Primary
    property int variant: AU.NavigationBarVariant.Docked
    property int labelBehavior: AU.NavigationBarLabelBehavior.AlwaysShow
    property bool hapticEnabled: true
    property real safeAreaBottom: AU.Theme.safeAreaBottom
    property bool floating: false
    property real floatingBottomOffset: 16
    property real floatingHorizontalMargin: 16
    property real floatingRadius: 22
    property real floatingMaxWidth: 460
    property bool dragToSwitch: true

    property int _hoveredIndex: -1
    property real _hoverTargetX: 0.0
    property int _pressedIndex: -1
    property bool _pointerInside: false
    property real _pointerX: 0.0
    property real _pointerY: 0.0
    property bool _hoverPillPrimed: false
    property bool _isDragging: false
    property bool _grabbedActive: false
    property real _pressStartX: 0.0
    property real _pressOriginPos: 0.0
    property real _dragPos: 0.0

    readonly property bool _isFloating: control.floating || control.variant === AU.NavigationBarVariant.Floating
    readonly property real _dockHeight: control.labelBehavior === AU.NavigationBarLabelBehavior.Hide ? 56 : 72
    readonly property real _floatingDockWidth: Math.min(
        Math.max(0.0, control.width - control.floatingHorizontalMargin * 2.0),
        control.floatingMaxWidth
    )

    readonly property int _itemCount: control._count()
    readonly property real _slotWidth: control._itemCount > 0
        ? (itemsArea.width / control._itemCount)
        : 0.0
    readonly property real _pillWidth: control._isFloating
        ? Math.max(48, Math.min(control._slotWidth - 6, 84))
        : (control.labelBehavior === AU.NavigationBarLabelBehavior.Hide ? 48 : 64)
    readonly property real _pillHeight: control._isFloating
        ? Math.max(36, itemsArea.height - 10)
        : 32
    readonly property real _pillRadius: control._isFloating
        ? Math.max(12, Math.min(control.floatingRadius - 5, control._pillHeight * 0.5))
        : Math.round(control._pillHeight * 0.5)
    readonly property real _pillY: control._isFloating
        ? 5
        : (control.labelBehavior === AU.NavigationBarLabelBehavior.Hide
            ? Math.round((itemsArea.height - control._pillHeight) * 0.5)
            : 10)
    readonly property real _targetPillX: control._itemCount > 0 && control.currentIndex >= 0 && control.currentIndex < control._itemCount
        ? control._pillXForPos(control.currentIndex)
        : 0.0

    readonly property int _visualIndex: control._isDragging
        ? Math.max(0, Math.min(Math.max(0, control._itemCount - 1), Math.round(control._dragPos)))
        : control.currentIndex

    readonly property bool _showHoverPill: control.enabled
        && control._pointerInside
        && !AU.Theme.hoverSuppressed
        && !control._isDragging
        && control._hoveredIndex >= 0
        && control._hoveredIndex !== control._visualIndex
        && control._hoveredIndex < control._itemCount
        && control._enabledAt(control._hoveredIndex)

    readonly property bool _pressOnHoverPill: control._showHoverPill
        && control._pressedIndex === control._hoveredIndex

    readonly property bool springRunning: pillXSpring.running
        || hoverXSpring.running
        || grabSpring.running
        || magXSpring.running
        || magYSpring.running

    signal activated(int index)
    signal reselected(int index)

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
            return control._isFloating
                ? control.AU.ThemeScope.colors.primaryContainer
                : control.AU.ThemeScope.colors.secondaryContainer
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
            return control._isFloating
                ? control.AU.ThemeScope.colors.onPrimaryContainer
                : control.AU.ThemeScope.colors.onSecondaryContainer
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
        }
        return ""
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
        return AU.Tone.Danger
    }

    function _enabledAt(idx: int): bool {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.enabled !== undefined)
            return entry.enabled !== false
        return true
    }

    function _pillXForPos(pos: real): real {
        return pos * control._slotWidth + (control._slotWidth - control._pillWidth) * 0.5
    }

    function _indexAtX(px: real): int {
        const cnt = control._count()
        if (cnt <= 0 || itemsArea.width <= 0)
            return -1
        const slot = itemsArea.width / cnt
        if (slot <= 0)
            return -1
        return Math.max(0, Math.min(cnt - 1, Math.floor(px / slot)))
    }

    function _nearestEnabled(idx: int): int {
        const cnt = control._count()
        if (cnt <= 0)
            return -1
        const clamped = Math.max(0, Math.min(cnt - 1, idx))
        if (control._enabledAt(clamped))
            return clamped
        for (let d = 1; d < cnt; ++d) {
            if (clamped - d >= 0 && control._enabledAt(clamped - d))
                return clamped - d
            if (clamped + d < cnt && control._enabledAt(clamped + d))
                return clamped + d
        }
        return -1
    }

    function _applyRubberBand(rawPos: real): real {
        const cnt = control._count()
        if (cnt <= 1)
            return 0.0
        const maxPos = cnt - 1
        if (rawPos < 0.0) {
            const over = -rawPos
            return -0.26 * (1.0 - Math.exp(-over / 0.45))
        }
        if (rawPos > maxPos) {
            const over = rawPos - maxPos
            return maxPos + 0.26 * (1.0 - Math.exp(-over / 0.45))
        }
        return rawPos
    }

    function _activateIndex(idx: int): void {
        if (!control.enabled || idx < 0 || idx >= control._count() || !control._enabledAt(idx))
            return
        if (control.hapticEnabled)
            AU.Haptics.trigger(AU.HapticStyle.Selection)
        if (idx === control.currentIndex) {
            control.reselected(idx)
        } else {
            control.currentIndex = idx
            control.activated(idx)
        }
    }

    function _stepEnabled(delta: int): int {
        const cnt = control._count()
        for (let i = control.currentIndex + delta; i >= 0 && i < cnt; i += delta) {
            if (control._enabledAt(i))
                return i
        }
        return -1
    }

    padding: 0
    focusPolicy: Qt.TabFocus
    implicitWidth: 360
    implicitHeight: control._dockHeight
        + (control._isFloating ? (control.floatingBottomOffset + 8 + control.safeAreaBottom) : control.safeAreaBottom)

    AU.SpringBehavior {
        id: pillXSpring
        preset: "custom"
        stiffness: control._isDragging ? 1800.0 : 680.0
        dampingRatio: control._isDragging ? 0.92 : 0.74
        targetValue: control._isDragging
            ? control._pillXForPos(control._dragPos)
            : control._targetPillX
    }

    on_HoveredIndexChanged: {
        if (control._hoveredIndex >= 0 && control._hoveredIndex < control._itemCount)
            control._hoverTargetX = control._pillXForPos(control._hoveredIndex)
    }

    AU.SpringBehavior {
        id: hoverXSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetX
    }

    AU.SpringBehavior {
        id: grabSpring
        preset: "custom"
        stiffness: control._grabbedActive ? 1600.0 : 950.0
        dampingRatio: 0.65
        targetValue: control._grabbedActive ? 1.0 : 0.0
    }

    readonly property real _velNorm: AU.Theme.reduceMotion ? 0.0 : Math.min(1.0, Math.abs(pillXSpring.velocity) / 1800.0)
    readonly property real _stretchX: 1.0 + control._velNorm * 0.10
    readonly property real _squashY: 1.0 - control._velNorm * 0.06

    readonly property bool _magActive: !AU.Theme.reduceMotion
        && control.enabled
        && control._pointerInside
        && !AU.Theme.hoverSuppressed
        && !control._isDragging
        && control._hoveredIndex === control.currentIndex
        && control._slotWidth > 1.0
    readonly property real _activeCenterX: (control.currentIndex + 0.5) * control._slotWidth
    readonly property real _normMagX: (control._magActive && control._slotWidth > 1.0)
        ? Math.max(-1.0, Math.min(1.0, (control._pointerX - control._activeCenterX) / (control._slotWidth * 0.5)))
        : 0.0
    readonly property real _normMagY: (control._magActive && itemsArea.height > 1.0)
        ? Math.max(-1.0, Math.min(1.0, (control._pointerY - itemsArea.height * 0.5) / (itemsArea.height * 0.5)))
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

    on_IsFloatingChanged: {
        pillXSpring.snapTo(control._targetPillX)
    }

    Component.onCompleted: {
        pillXSpring.snapTo(control._targetPillX)
    }

    Keys.onLeftPressed: (ev) => {
        const nextIdx = control._stepEnabled(-1)
        if (nextIdx >= 0) {
            control._activateIndex(nextIdx)
            ev.accepted = true
        }
    }

    Keys.onRightPressed: (ev) => {
        const nextIdx = control._stepEnabled(1)
        if (nextIdx >= 0) {
            control._activateIndex(nextIdx)
            ev.accepted = true
        }
    }

    background: Item {
        id: bgHost

        Rectangle {
            visible: !control._isFloating
            anchors.fill: bgHost
            color: control.AU.ThemeScope.colors.surfaceContainer

            AU.Divider {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
            }
        }

        Item {
            id: floatingDock
            objectName: "navBarFloatingDock"
            visible: control._isFloating
            anchors.horizontalCenter: bgHost.horizontalCenter
            anchors.bottom: bgHost.bottom
            anchors.bottomMargin: control.floatingBottomOffset + control.safeAreaBottom
            width: control._floatingDockWidth
            height: control._dockHeight

            AU.ElevationShadow {
                anchors.fill: floatingRect
                elevation: 2
                radius: floatingRect.radius
            }

            Rectangle {
                id: floatingRect
                anchors.fill: parent
                radius: Math.min(control.floatingRadius, floatingDock.height * 0.5)
                color: AU.Theme.withAlpha(
                    control.AU.ThemeScope.colors.surfaceContainerHigh,
                    AU.Theme.reduceTransparency ? 1.0 : (control.AU.ThemeScope.effectiveDark ? 0.94 : 0.96)
                )
                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                border.color: control.AU.ThemeScope.colors.outlineVariant
            }
        }
    }

    contentItem: Item {
        id: navContent
        implicitHeight: control.implicitHeight

        Item {
            id: itemsArea
            anchors.horizontalCenter: navContent.horizontalCenter
            anchors.bottom: navContent.bottom
            anchors.bottomMargin: (control._isFloating ? control.floatingBottomOffset : 0) + control.safeAreaBottom
            width: control._isFloating
                ? Math.max(0.0, control._floatingDockWidth - 12.0)
                : Math.max(0.0, navContent.width - 12.0)
            height: control._dockHeight
            onWidthChanged: {
                if (!pillXSpring.running && !control._isDragging)
                    pillXSpring.snapTo(control._targetPillX)
                if (control._hoveredIndex >= 0 && control._hoveredIndex < control._itemCount) {
                    control._hoverTargetX = control._pillXForPos(control._hoveredIndex)
                    if (!hoverXSpring.running)
                        hoverXSpring.snapTo(control._hoverTargetX)
                }
            }

            // Shared sliding rounded hover pill
            Rectangle {
                id: hoverPill
                objectName: "navBarHoverPill"
                z: 0
                visible: control._itemCount > 0 && hoverPill.opacity > 0.004
                x: Math.round(hoverXSpring.value)
                y: control._pillY
                width: control._pillWidth
                height: control._pillHeight
                radius: control._pillRadius
                color: control.AU.ThemeScope.colors.onSurface
                opacity: control._showHoverPill
                    ? (control._pressOnHoverPill ? 0.12 : 0.08)
                    : 0.0
                scale: control._pressOnHoverPill ? 0.96 : 1.0

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._pressOnHoverPill ? 45 : 140
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on scale {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: control._pressOnHoverPill ? 45 : 160
                        easing.type: Easing.OutCubic
                    }
                }
            }

            // Sliding active indicator (M3 icon pill in Docked mode; Apple rounded-rect pill in Floating mode)
            Rectangle {
                id: activeIndicator
                objectName: "navBarActiveIndicator"
                z: 1
                visible: control._itemCount > 0 && control.currentIndex >= 0 && control.currentIndex < control._itemCount
                x: Math.round(pillXSpring.value)
                y: control._pillY
                width: control._pillWidth
                height: control._pillHeight
                radius: control._pillRadius
                color: control._containerColor

                transform: [
                    Translate {
                        x: magXSpring.value
                        y: magYSpring.value
                    },
                    Scale {
                        origin.x: activeIndicator.width * 0.5
                        origin.y: activeIndicator.height * 0.5
                        xScale: (1.0 + grabSpring.value * 0.045) * control._stretchX
                        yScale: (1.0 + grabSpring.value * 0.045) * control._squashY
                    }
                ]
            }

            Repeater {
                model: control._itemCount

                Item {
                    id: tabItem
                    required property int index

                    readonly property bool isVisualActive: control._visualIndex === tabItem.index
                    readonly property bool isPressedUnselected: control._pressOnHoverPill
                        && control._hoveredIndex === tabItem.index
                    readonly property bool itemEnabled: control.enabled && control._enabledAt(tabItem.index)
                    readonly property string itemLabel: control._labelAt(tabItem.index)
                    readonly property int itemIcon: control._iconAt(tabItem.index)
                    readonly property int itemBadge: control._badgeAt(tabItem.index)
                    readonly property bool itemBadgeDot: control._badgeDotAt(tabItem.index)
                    readonly property int itemBadgeTone: control._badgeToneAt(tabItem.index)
                    readonly property bool showLabel: tabItem.itemLabel.length > 0
                        && (control.labelBehavior === AU.NavigationBarLabelBehavior.AlwaysShow
                            || (control.labelBehavior === AU.NavigationBarLabelBehavior.SelectedOnly && tabItem.isVisualActive))

                    objectName: "navBarItem_" + tabItem.index
                    x: Math.round(tabItem.index * control._slotWidth)
                    y: 0
                    width: Math.max(44, Math.round(control._slotWidth))
                    height: itemsArea.height
                    opacity: tabItem.itemEnabled ? (tabItem.isPressedUnselected ? 0.78 : 1.0) : 0.42
                    scale: tabItem.index === control.currentIndex
                        ? (1.0 + grabSpring.value * 0.04)
                        : (tabItem.isPressedUnselected ? 0.95 : 1.0)
                    z: 2

                    transform: Translate {
                        x: tabItem.index === control.currentIndex ? magXSpring.value * 1.2 : 0.0
                        y: tabItem.index === control.currentIndex ? magYSpring.value * 1.2 : 0.0
                    }

                    Behavior on scale {
                        enabled: !AU.Theme.reduceMotion && tabItem.index !== control.currentIndex
                        NumberAnimation {
                            duration: tabItem.isPressedUnselected ? 45 : 120
                            easing.type: Easing.OutCubic
                        }
                    }

                    Item {
                        id: iconZone
                        objectName: "navBarIconZone"
                        width: control._isFloating ? 44 : control._pillWidth
                        height: control._isFloating ? 26 : control._pillHeight
                        anchors.horizontalCenter: tabItem.horizontalCenter
                        y: control.labelBehavior === AU.NavigationBarLabelBehavior.Hide
                            ? Math.round((tabItem.height - height) * 0.5)
                            : (control._isFloating ? 10 : control._pillY)

                        AU.Icon {
                            anchors.centerIn: iconZone
                            name: tabItem.itemIcon
                            filled: tabItem.isVisualActive
                            size: control._isFloating ? 20 : 22
                            color: tabItem.isVisualActive
                                ? control._onContainerColor
                                : control.AU.ThemeScope.colors.onSurfaceVariant
                        }

                        AU.Badge {
                            visible: tabItem.itemBadgeDot || tabItem.itemBadge > 0
                            anchors.right: iconZone.right
                            anchors.top: iconZone.top
                            anchors.rightMargin: tabItem.itemBadgeDot ? (control._isFloating ? 8 : 12) : (control._isFloating ? 2 : 6)
                            anchors.topMargin: tabItem.itemBadgeDot ? 2 : 0
                            dot: tabItem.itemBadgeDot
                            count: tabItem.itemBadge
                            tone: tabItem.itemBadgeTone
                        }
                    }

                    AU.Text {
                        visible: tabItem.showLabel
                        anchors.left: tabItem.left
                        anchors.right: tabItem.right
                        anchors.leftMargin: 4
                        anchors.rightMargin: 4
                        anchors.top: iconZone.bottom
                        anchors.topMargin: control._isFloating ? 1 : 2
                        horizontalAlignment: Text.AlignHCenter
                        text: tabItem.itemLabel
                        typescale: control._isFloating ? "labelSmall" : "labelMedium"
                        elide: Text.ElideRight
                        color: tabItem.isVisualActive
                            ? (control._isFloating ? control._onContainerColor : control.AU.ThemeScope.colors.onSurface)
                            : control.AU.ThemeScope.colors.onSurfaceVariant
                    }
                }
            }

            // Unified direct-manipulation MouseArea (hover pill, magnetic tracking, tap & drag-to-switch)
            MouseArea {
                id: navPointerArea
                anchors.fill: itemsArea
                z: 4
                enabled: control.enabled
                hoverEnabled: true
                preventStealing: control._isDragging
                cursorShape: {
                    if (!control.enabled)
                        return Qt.ArrowCursor
                    if (control._isDragging)
                        return Qt.ClosedHandCursor
                    const idx = control._hoveredIndex
                    if (idx >= 0 && !control._enabledAt(idx))
                        return Qt.ArrowCursor
                    return Qt.PointingHandCursor
                }

                onPositionChanged: (mouse) => {
                    control._pointerX = mouse.x
                    control._pointerY = mouse.y
                    control._pointerInside = true
                    const idx = control._indexAtX(mouse.x)
                    if (!control._hoverPillPrimed && idx >= 0) {
                        hoverXSpring.snapTo(control._pillXForPos(idx))
                        control._hoverPillPrimed = true
                    }
                    control._hoveredIndex = idx

                    if (pressed && control.dragToSwitch && control._itemCount > 1) {
                        if (!control._isDragging && Math.abs(mouse.x - control._pressStartX) > 5.0) {
                            control._isDragging = true
                            control._grabbedActive = true
                            if (control._pressedIndex !== control.currentIndex && control._pressedIndex >= 0)
                                control._pressOriginPos = control._pressedIndex
                        }
                        if (control._isDragging && control._slotWidth > 0) {
                            const rawPos = control._pressOriginPos + (mouse.x - control._pressStartX) / control._slotWidth
                            control._dragPos = control._applyRubberBand(rawPos)
                        }
                    }
                }

                onExited: {
                    control._pointerInside = false
                    control._hoveredIndex = -1
                    control._hoverPillPrimed = false
                }

                onPressed: (mouse) => {
                    if (control._itemCount <= 0)
                        return
                    const idx = control._indexAtX(mouse.x)
                    control._pressedIndex = idx
                    control._pressStartX = mouse.x
                    control._pressOriginPos = control.currentIndex
                    control._dragPos = control.currentIndex
                    control._grabbedActive = (idx === control.currentIndex && control._enabledAt(idx))
                    control._isDragging = false
                }

                onReleased: (mouse) => {
                    const wasDragging = control._isDragging
                    const dropPos = control._dragPos
                    control._isDragging = false
                    control._grabbedActive = false
                    control._pressedIndex = -1

                    if (wasDragging) {
                        const targetIdx = control._nearestEnabled(Math.round(dropPos))
                        if (targetIdx >= 0 && targetIdx !== control.currentIndex) {
                            control._activateIndex(targetIdx)
                        }
                    } else {
                        const tapIdx = control._indexAtX(mouse.x)
                        if (tapIdx >= 0)
                            control._activateIndex(tapIdx)
                    }
                }

                onCanceled: {
                    control._isDragging = false
                    control._grabbedActive = false
                    control._pressedIndex = -1
                }
            }
        }

        AU.FocusRing {
            anchors.fill: control._isFloating ? itemsArea : navContent
            active: control.visualFocus
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            targetRadius: control._isFloating ? control.floatingRadius : control.AU.ThemeScope.metrics.radiusMd
            gap: -control.AU.ThemeScope.metrics.focusRingWidth
        }
    }
}
