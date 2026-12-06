pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Menu {
    id: control

    property bool morphEnabled: true
    property int morphOrigin: Item.TopLeft
    property real morphStartWidth: 0
    property real morphStartHeight: 0
    property real morphStartRadius: -1
    property bool reserveIconSpace: true
    property bool adaptToMobileSheet: false

    readonly property bool _useMobileSheet: control.adaptToMobileSheet && (AU.Theme.isCompact || AU.Theme.touchActive)

    property real _measuredWidth: 196
    property real _measuredHeight: 0
    property bool _syncingList: false
    property real _morphTarget: 0.0
    property bool _hadActiveItem: false
    property real _hlTargetY: 0.0
    property real _hlTargetH: control.AU.ThemeScope.metrics.menuItemHeight

    readonly property bool springRunning: widthSpring.running
        || heightSpring.running
        || highlightYSpring.running
        || highlightHSpring.running
        || highlightOpacitySpring.running

    readonly property Item _currentMenuItem: (control.currentIndex >= 0 && control.currentIndex < control.count)
        ? control.itemAt(control.currentIndex)
        : null
    readonly property MenuItem _currentMenuItemTyped: control._currentMenuItem as MenuItem
    readonly property bool _hasActiveItem: control._currentMenuItem !== null
        && control._currentMenuItem.enabled
        && control._currentMenuItem.visible
    readonly property bool _activeIsDanger: control._hasActiveItem
        && control._currentMenuItemTyped !== null
        && control._currentMenuItemTyped.tone === AU.Tone.Danger
    readonly property real _liveHlY: control._hasActiveItem ? control._currentMenuItem.y : control._hlTargetY
    readonly property real _liveHlH: control._hasActiveItem ? control._currentMenuItem.height : control._hlTargetH

    on_LiveHlYChanged: {
        if (control._hasActiveItem)
            control._hlTargetY = control._liveHlY
    }
    on_LiveHlHChanged: {
        if (control._hasActiveItem)
            control._hlTargetH = control._liveHlH
    }

    // Decoupled X/Y spring progress (Apple non-uniform width-first, height-elastic morph)
    readonly property real _wP: control.morphEnabled ? widthSpring.value : 1.0
    readonly property real _hP: control.morphEnabled ? heightSpring.value : 1.0
    readonly property real _wClamped: Math.max(0.0, Math.min(1.0, control._wP))
    readonly property real _hClamped: Math.max(0.0, Math.min(1.0, control._hP))

    readonly property real _startW: control.morphStartWidth > 0
        ? Math.min(control.width, control.morphStartWidth)
        : Math.max(24, Math.min(control.width * 0.24, 56))
    readonly property real _startH: control.morphStartHeight > 0
        ? Math.min(control.height, control.morphStartHeight)
        : Math.max(22, Math.min(control.height * 0.16, 28))
    readonly property real _targetRadius: control.AU.ThemeScope.metrics.radiusMd
    readonly property real _startRadius: control.morphStartRadius >= 0
        ? control.morphStartRadius
        : control.AU.ThemeScope.metrics.radiusSm

    readonly property real _morphW: Math.max(16, control._startW + (control.width - control._startW) * control._wP)
    readonly property real _morphH: Math.max(16, control._startH + (control.height - control._startH) * control._hP)
    readonly property real _morphRadius: Math.max(
        4,
        control._startRadius + (control._targetRadius - control._startRadius) * Math.min(control._wClamped, control._hClamped)
    )

    readonly property bool _isRightOrigin: control.morphOrigin === Item.TopRight
        || control.morphOrigin === Item.BottomRight
        || control.morphOrigin === Item.Right
    readonly property bool _isBottomOrigin: control.morphOrigin === Item.BottomLeft
        || control.morphOrigin === Item.BottomRight
        || control.morphOrigin === Item.Bottom
    readonly property bool _isCenterXOrigin: control.morphOrigin === Item.Top
        || control.morphOrigin === Item.Bottom
        || control.morphOrigin === Item.Center
    readonly property bool _isCenterYOrigin: control.morphOrigin === Item.Left
        || control.morphOrigin === Item.Right
        || control.morphOrigin === Item.Center

    readonly property real _morphX: control._isRightOrigin
        ? (control.width - control._morphW)
        : (control._isCenterXOrigin ? (control.width - control._morphW) * 0.5 : 0.0)
    readonly property real _morphY: control._isBottomOrigin
        ? (control.height - control._morphH)
        : (control._isCenterYOrigin ? (control.height - control._morphH) * 0.5 : 0.0)

    readonly property real _surfaceOpacity: control.morphEnabled
        ? Math.max(0.0, Math.min(1.0, Math.max(control._wP, control._hP) / 0.24))
        : 1.0
    readonly property real _contentOpacity: control.morphEnabled
        ? Math.max(0.0, Math.min(1.0, (control._wP * 0.55 + control._hP * 0.45 - 0.10) / 0.42))
        : 1.0
    readonly property real _contentUniformScale: control.morphEnabled
        ? (0.94 + 0.06 * Math.max(0.0, Math.min(1.02, control._hP)))
        : 1.0
    readonly property real _contentDriftY: control.morphEnabled
        ? (control._isBottomOrigin ? (1.0 - control._hClamped) * 8.0 : -(1.0 - control._hClamped) * 8.0)
        : 0.0
    readonly property real _originX: control._isRightOrigin
        ? menuList.width
        : (control._isCenterXOrigin ? menuList.width * 0.5 : 0.0)
    readonly property real _originY: control._isBottomOrigin
        ? (menuList.height + control.bottomPadding)
        : (control._isCenterYOrigin ? menuList.height * 0.5 : -control.topPadding)

    function _recalcWidth(): void {
        let maxW = 196
        let sumH = 0
        for (let i = 0; i < control.count; ++i) {
            const it = control.itemAt(i)
            if (it) {
                if (it.implicitWidth > maxW)
                    maxW = it.implicitWidth
                sumH += Math.max(it.height, it.implicitHeight)
            }
        }
        control._measuredWidth = maxW
        control._measuredHeight = sumH
    }

    function _syncMenuList(): void {
        if (control._syncingList)
            return
        control._syncingList = true
        for (let i = contentHost.children.length - 1; i >= 0; --i) {
            const ch = contentHost.children[i]
            if (ch && ch !== clipViewport)
                ch.parent = menuList.contentItem
        }
        control._recalcWidth()
        menuList.forceLayout()
        control._syncingList = false
    }

    function popupFrom(anchorItem: Item): void {
        if (!anchorItem) {
            control.popup()
            return
        }
        control._syncMenuList()
        const menuW = Math.max(control.implicitWidth, control._measuredWidth)
        const contentH = Math.max(control.contentHeight, control._measuredHeight)
        const menuH = Math.max(control.implicitHeight, contentH + control.topPadding + control.bottomPadding)
        const scenePos = anchorItem.mapToItem(null, 0, 0)
        const win = menuList.Window.window ? menuList.Window.window : bgRoot.Window.window
        const winW = win ? win.width : 1280
        const winH = win ? win.height : 800

        if (control._useMobileSheet) {
            const sheetW = Math.max(menuW, Math.min(Math.max(240, winW - 24), 420))
            control.width = sheetW
            control.morphOrigin = Item.Bottom
            control.morphStartWidth = sheetW
            control.morphStartHeight = 28
            control.morphStartRadius = control.AU.ThemeScope.metrics.radiusLg
            const targetScreenX = Math.round((winW - sheetW) * 0.5)
            const targetScreenY = Math.round(Math.max(12, winH - menuH - 12 - AU.Theme.safeAreaBottom))
            control.popup(anchorItem, targetScreenX - scenePos.x, targetScreenY - scenePos.y)
            return
        }

        const spaceBelow = winH - (scenePos.y + anchorItem.height + 6)
        const spaceAbove = scenePos.y - 6
        const openAbove = spaceBelow < menuH && spaceAbove > spaceBelow

        const spaceRight = winW - scenePos.x
        const alignRight = spaceRight < menuW && (scenePos.x + anchorItem.width) >= menuW

        if (openAbove && alignRight)
            control.morphOrigin = Item.BottomRight
        else if (openAbove)
            control.morphOrigin = Item.BottomLeft
        else if (alignRight)
            control.morphOrigin = Item.TopRight
        else
            control.morphOrigin = Item.TopLeft

        control.morphStartWidth = Math.max(24, Math.min(menuW * 0.32, anchorItem.width, 68))
        control.morphStartHeight = Math.max(22, Math.min(menuH * 0.18, anchorItem.height, 30))
        control.morphStartRadius = Math.min(anchorItem.height * 0.5, control.AU.ThemeScope.metrics.radiusMd)

        const targetX = alignRight ? (anchorItem.width - menuW) : 0
        const targetY = openAbove ? (-menuH - 6) : (anchorItem.height + 6)
        control.popup(anchorItem, targetX, targetY)
    }

    // Width expands quickly first on open, trails height collapse on close
    AU.SpringBehavior {
        id: widthSpring
        preset: "custom"
        stiffness: control._morphTarget > 0.5 ? 640.0 : 760.0
        dampingRatio: control._morphTarget > 0.5 ? 0.77 : 0.94
        targetValue: control._morphTarget
    }

    // Height unfurls elastically after width leads on open, collapses first on close
    AU.SpringBehavior {
        id: heightSpring
        preset: "custom"
        stiffness: control._morphTarget > 0.5 ? 320.0 : 1250.0
        dampingRatio: control._morphTarget > 0.5 ? 0.71 : 0.94
        targetValue: control._morphTarget
    }

    AU.SpringBehavior {
        id: highlightYSpring
        preset: "custom"
        stiffness: 1600.0
        dampingRatio: 0.85
        targetValue: control._hlTargetY
    }

    AU.SpringBehavior {
        id: highlightHSpring
        preset: "custom"
        stiffness: 1600.0
        dampingRatio: 0.85
        targetValue: control._hlTargetH
    }

    AU.SpringBehavior {
        id: highlightOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: control._hasActiveItem ? 1.0 : 0.0
    }

    onCountChanged: control._syncMenuList()
    Component.onCompleted: control._syncMenuList()

    onCurrentIndexChanged: {
        if (control._hasActiveItem) {
            const it = control._currentMenuItem
            const ty = it.y
            const th = it.height
            if (!control._hadActiveItem || AU.Theme.reduceMotion) {
                highlightYSpring.snapTo(ty)
                highlightHSpring.snapTo(th)
            }
            control._hlTargetY = ty
            control._hlTargetH = th
            control._hadActiveItem = true
        } else {
            control._hadActiveItem = false
        }
    }

    onAboutToShow: {
        control._syncMenuList()
        control._hadActiveItem = false
        if (control.morphEnabled && !AU.Theme.reduceMotion) {
            control._morphTarget = 0.0
            widthSpring.snapTo(0.0)
            heightSpring.snapTo(0.0)
            control._morphTarget = 1.0
        } else {
            control._morphTarget = 1.0
            widthSpring.snapTo(1.0)
            heightSpring.snapTo(1.0)
        }
    }

    onAboutToHide: {
        control._morphTarget = 0.0
        if (AU.Theme.reduceMotion || !control.morphEnabled) {
            widthSpring.snapTo(0.0)
            heightSpring.snapTo(0.0)
        }
    }

    onClosed: {
        control.morphStartWidth = 0
        control.morphStartHeight = 0
        control.morphStartRadius = -1
        control._hadActiveItem = false
    }

    implicitWidth: Math.max(
        control.implicitBackgroundWidth + control.leftInset + control.rightInset,
        control._measuredWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.implicitBackgroundHeight + control.topInset + control.bottomInset,
        control.contentHeight + control.topPadding + control.bottomPadding
    )
    topPadding: 6
    bottomPadding: 6
    leftPadding: 0
    rightPadding: 0
    overlap: 4
    cascade: true

    delegate: MenuItem {
        reserveIconSpace: control.reserveIconSpace
    }

    enter: Transition {
        PauseAnimation { duration: 0 }
    }

    exit: Transition {
        PauseAnimation {
            duration: (AU.Theme.reduceMotion || !control.morphEnabled) ? 0 : 185
        }
    }

    contentItem: Item {
        id: contentHost
        implicitWidth: menuList.implicitWidth
        implicitHeight: Math.max(menuList.contentHeight, control._measuredHeight)
        onChildrenChanged: {
            if (!control._syncingList)
                control._syncMenuList()
        }

        Item {
            id: clipViewport
            objectName: "menuClipViewport"
            x: control._morphX
            y: control._morphY - control.topPadding
            width: control._morphW
            height: control._morphH
            clip: true

            ListView {
                id: menuList
                x: -clipViewport.x
                y: -clipViewport.y + control._contentDriftY
                width: contentHost.width
                height: Math.max(contentHost.height, control._measuredHeight)
                implicitHeight: menuList.contentHeight
                model: control.contentModel
                interactive: Window.window
                    ? (menuList.contentHeight + control.topPadding + control.bottomPadding > Window.window.height)
                    : false
                clip: true
                currentIndex: control.currentIndex
                opacity: control._contentOpacity

                transform: Scale {
                    origin.x: control._originX
                    origin.y: control._originY
                    xScale: control._contentUniformScale
                    yScale: control._contentUniformScale
                }

                Rectangle {
                    id: hoverPill
                    objectName: "menuHoverPill"
                    z: -1
                    x: 5
                    width: Math.max(0, menuList.width - 10)
                    y: highlightYSpring.value - menuList.contentY
                    height: Math.max(0, highlightHSpring.value)
                    radius: control.AU.ThemeScope.metrics.radiusSm
                    antialiasing: true
                    opacity: Math.max(0.0, Math.min(1.0, highlightOpacitySpring.value))
                    color: control._activeIsDanger
                        ? AU.Theme.withAlpha(control.AU.ThemeScope.colors.danger, 0.10)
                        : AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                }
            }
        }
    }

    background: Item {
        id: bgRoot
        implicitWidth: 196
        implicitHeight: 40

        AU.ElevationShadow {
            anchors.fill: bgRect
            elevation: 2
            radius: bgRect.radius
            opacity: control._surfaceOpacity
        }

        Rectangle {
            id: bgRect
            objectName: "menuBackground"
            x: control._morphX
            y: control._morphY
            width: control._morphW
            height: control._morphH
            radius: control._morphRadius
            opacity: control._surfaceOpacity
            antialiasing: true
            color: control.AU.ThemeScope.colors.surfaceContainerHigh
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant
        }
    }
}
