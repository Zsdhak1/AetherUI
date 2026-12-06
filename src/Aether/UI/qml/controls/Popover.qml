pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Popup {
    id: control

    property Item target: null
    property int preferredEdge: AU.PopoverEdge.Auto
    property bool showArrow: true
    property real offset: 8
    property int elevation: 2
    property bool morphEnabled: true

    default property alias contentData: bodyHost.data

    readonly property bool springRunning: widthSpring.running || heightSpring.running

    property int _resolvedEdge: AU.PopoverEdge.Bottom
    property real _arrowOffset: 0.0
    property real _morphTarget: 0.0

    readonly property real _wP: control.morphEnabled ? widthSpring.value : 1.0
    readonly property real _hP: control.morphEnabled ? heightSpring.value : 1.0
    readonly property real _wClamped: Math.max(0.0, Math.min(1.0, control._wP))
    readonly property real _hClamped: Math.max(0.0, Math.min(1.0, control._hP))

    readonly property real _startW: Math.max(24, Math.min(control.width * 0.28, 56))
    readonly property real _startH: Math.max(22, Math.min(control.height * 0.22, 32))
    readonly property real _targetRadius: control.AU.ThemeScope.metrics.radiusMd
    readonly property real _startRadius: control.AU.ThemeScope.metrics.radiusSm

    readonly property real _morphW: Math.max(16, control._startW + (control.width - control._startW) * control._wP)
    readonly property real _morphH: Math.max(16, control._startH + (control.height - control._startH) * control._hP)
    readonly property real _morphRadius: Math.max(
        4,
        control._startRadius + (control._targetRadius - control._startRadius) * Math.min(control._wClamped, control._hClamped)
    )

    readonly property real _anchorNormX: control.width > 0
        ? Math.max(0.0, Math.min(1.0, (control.width * 0.5 + control._arrowOffset) / control.width))
        : 0.5
    readonly property real _anchorNormY: control.height > 0
        ? Math.max(0.0, Math.min(1.0, (control.height * 0.5 + control._arrowOffset) / control.height))
        : 0.5

    readonly property real _morphX: {
        if (control._resolvedEdge === AU.PopoverEdge.Right)
            return 0.0
        if (control._resolvedEdge === AU.PopoverEdge.Left)
            return control.width - control._morphW
        return (control.width - control._morphW) * control._anchorNormX
    }

    readonly property real _morphY: {
        if (control._resolvedEdge === AU.PopoverEdge.Bottom)
            return 0.0
        if (control._resolvedEdge === AU.PopoverEdge.Top)
            return control.height - control._morphH
        return (control.height - control._morphH) * control._anchorNormY
    }

    readonly property real _surfaceOpacity: control.morphEnabled
        ? Math.max(0.0, Math.min(1.0, Math.max(control._wP, control._hP) / 0.24))
        : 1.0
    readonly property real _contentOpacity: control.morphEnabled
        ? Math.max(0.0, Math.min(1.0, (control._wP * 0.55 + control._hP * 0.45 - 0.10) / 0.42))
        : 1.0
    readonly property real _arrowOpacity: control.morphEnabled
        ? Math.max(0.0, Math.min(1.0, (Math.min(control._wClamped, control._hClamped) - 0.30) / 0.40))
        : 1.0
    readonly property real _contentUniformScale: control.morphEnabled
        ? (0.95 + 0.05 * Math.max(0.0, Math.min(1.02, control._hP)))
        : 1.0
    readonly property real _contentDriftX: {
        if (!control.morphEnabled)
            return 0.0
        if (control._resolvedEdge === AU.PopoverEdge.Right)
            return -(1.0 - control._wClamped) * 6.0
        if (control._resolvedEdge === AU.PopoverEdge.Left)
            return (1.0 - control._wClamped) * 6.0
        return 0.0
    }
    readonly property real _contentDriftY: {
        if (!control.morphEnabled)
            return 0.0
        if (control._resolvedEdge === AU.PopoverEdge.Bottom)
            return -(1.0 - control._hClamped) * 6.0
        if (control._resolvedEdge === AU.PopoverEdge.Top)
            return (1.0 - control._hClamped) * 6.0
        return 0.0
    }

    readonly property color _bgColor: control.AU.ThemeScope.colors.surfaceContainerHigh
    readonly property color _borderColor: control.AU.ThemeScope.colors.outlineVariant

    function _updatePlacement(anchorItem: Item): void {
        if (!anchorItem)
            return

        const ov = T.Overlay.overlay
        const win = anchorItem.Window.window
            ? anchorItem.Window.window
            : (bgRoot.Window.window ? bgRoot.Window.window : null)
        const coordParent = control.parent ? control.parent : ov
        const boundsW = (coordParent && coordParent.width > 0)
            ? coordParent.width
            : (win && win.width > 0 ? win.width : 1280)
        const boundsH = (coordParent && coordParent.height > 0)
            ? coordParent.height
            : (win && win.height > 0 ? win.height : 800)

        const anchorPos = coordParent
            ? anchorItem.mapToItem(coordParent, 0, 0)
            : anchorItem.mapToItem(null, 0, 0)
        const anchorW = anchorItem.width
        const anchorH = anchorItem.height

        const popW = Math.max(control.implicitWidth, control.width > 0 ? control.width : 0)
        const popH = Math.max(control.implicitHeight, control.height > 0 ? control.height : 0)
        const margin = Math.max(4.0, control.margins)

        const spaceTop = anchorPos.y - margin
        const spaceBottom = boundsH - margin - (anchorPos.y + anchorH)
        const spaceLeft = anchorPos.x - margin
        const spaceRight = boundsW - margin - (anchorPos.x + anchorW)

        const needH = popH + control.offset
        const needW = popW + control.offset

        let edge = control.preferredEdge
        if (edge === AU.PopoverEdge.Bottom) {
            if (spaceBottom < needH && spaceTop > spaceBottom)
                edge = AU.PopoverEdge.Top
        } else if (edge === AU.PopoverEdge.Top) {
            if (spaceTop < needH && spaceBottom > spaceTop)
                edge = AU.PopoverEdge.Bottom
        } else if (edge === AU.PopoverEdge.Right) {
            if (spaceRight < needW && spaceLeft > spaceRight)
                edge = AU.PopoverEdge.Left
        } else if (edge === AU.PopoverEdge.Left) {
            if (spaceLeft < needW && spaceRight > spaceLeft)
                edge = AU.PopoverEdge.Right
        } else {
            if (spaceBottom >= needH) {
                edge = AU.PopoverEdge.Bottom
            } else if (spaceTop >= needH) {
                edge = AU.PopoverEdge.Top
            } else if (spaceRight >= needW) {
                edge = AU.PopoverEdge.Right
            } else if (spaceLeft >= needW) {
                edge = AU.PopoverEdge.Left
            } else {
                const verticalBest = Math.max(spaceBottom, spaceTop)
                const horizontalBest = Math.max(spaceRight, spaceLeft)
                if (verticalBest >= horizontalBest) {
                    edge = spaceBottom >= spaceTop ? AU.PopoverEdge.Bottom : AU.PopoverEdge.Top
                } else {
                    edge = spaceRight >= spaceLeft ? AU.PopoverEdge.Right : AU.PopoverEdge.Left
                }
            }
        }

        control._resolvedEdge = edge

        const anchorCx = anchorPos.x + anchorW * 0.5
        const anchorCy = anchorPos.y + anchorH * 0.5

        let rawX = 0.0
        let rawY = 0.0
        if (edge === AU.PopoverEdge.Top) {
            rawX = anchorCx - popW * 0.5
            rawY = anchorPos.y - popH - control.offset
        } else if (edge === AU.PopoverEdge.Right) {
            rawX = anchorPos.x + anchorW + control.offset
            rawY = anchorCy - popH * 0.5
        } else if (edge === AU.PopoverEdge.Left) {
            rawX = anchorPos.x - popW - control.offset
            rawY = anchorCy - popH * 0.5
        } else {
            rawX = anchorCx - popW * 0.5
            rawY = anchorPos.y + anchorH + control.offset
        }

        const maxX = Math.max(margin, boundsW - margin - popW)
        const maxY = Math.max(margin, boundsH - margin - popH)
        const clampedX = Math.round(Math.max(margin, Math.min(maxX, rawX)))
        const clampedY = Math.round(Math.max(margin, Math.min(maxY, rawY)))

        control.x = clampedX
        control.y = clampedY

        const edgePad = control.AU.ThemeScope.metrics.radiusLg + 8
        if (edge === AU.PopoverEdge.Top || edge === AU.PopoverEdge.Bottom) {
            const desired = anchorCx - (clampedX + popW * 0.5)
            const maxOff = Math.max(0.0, popW * 0.5 - edgePad)
            control._arrowOffset = Math.max(-maxOff, Math.min(maxOff, desired))
        } else {
            const desired = anchorCy - (clampedY + popH * 0.5)
            const maxOff = Math.max(0.0, popH * 0.5 - edgePad)
            control._arrowOffset = Math.max(-maxOff, Math.min(maxOff, desired))
        }
    }

    function openFor(anchorItem: Item): void {
        if (!anchorItem) {
            control.open()
            return
        }
        control.target = anchorItem
        control.AU.ThemeScope.syncFrom(anchorItem)
        control._updatePlacement(anchorItem)
        control.open()
    }

    function toggleFor(anchorItem: Item): void {
        if (control.opened && control.target === anchorItem) {
            control.close()
            return
        }
        control.openFor(anchorItem)
    }

    AU.SpringBehavior {
        id: widthSpring
        preset: "custom"
        stiffness: control._morphTarget > 0.5 ? 640.0 : 760.0
        dampingRatio: control._morphTarget > 0.5 ? 0.74 : 0.92
        targetValue: control._morphTarget
    }

    AU.SpringBehavior {
        id: heightSpring
        preset: "custom"
        stiffness: control._morphTarget > 0.5 ? 320.0 : 1220.0
        dampingRatio: control._morphTarget > 0.5 ? 0.68 : 0.94
        targetValue: control._morphTarget
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged(): void {
            if (AU.Theme.reduceMotion) {
                const v = control.opened ? 1.0 : 0.0
                control._morphTarget = v
                widthSpring.snapTo(v)
                heightSpring.snapTo(v)
            }
        }
    }

    onAboutToShow: {
        if (control.target) {
            control.AU.ThemeScope.syncFrom(control.target)
            control._updatePlacement(control.target)
        }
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

    parent: T.Overlay.overlay
    z: AU.OverlayZ.Popover
    margins: 8
    padding: 12
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

    implicitWidth: Math.max(
        control.implicitBackgroundWidth + control.leftInset + control.rightInset,
        control.implicitContentWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.implicitBackgroundHeight + control.topInset + control.bottomInset,
        control.implicitContentHeight + control.topPadding + control.bottomPadding
    )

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
        implicitWidth: bodyHost.implicitWidth
        implicitHeight: bodyHost.implicitHeight

        Item {
            id: clipViewport
            objectName: "popoverClipViewport"
            x: control._morphX - control.leftPadding
            y: control._morphY - control.topPadding
            width: control._morphW
            height: control._morphH
            clip: true

            Item {
                id: bodyHost
                x: -clipViewport.x + control._contentDriftX
                y: -clipViewport.y + control._contentDriftY
                width: contentHost.width
                height: contentHost.height
                opacity: control._contentOpacity

                readonly property real _singleChildW: bodyHost.children.length === 1
                    ? bodyHost.children[0].implicitWidth
                    : 0
                readonly property real _singleChildH: bodyHost.children.length === 1
                    ? bodyHost.children[0].implicitHeight
                    : 0

                implicitWidth: Math.max(bodyHost.childrenRect.width, bodyHost._singleChildW)
                implicitHeight: Math.max(bodyHost.childrenRect.height, bodyHost._singleChildH)

                transform: Scale {
                    origin.x: bodyHost.width * control._anchorNormX
                    origin.y: {
                        if (control._resolvedEdge === AU.PopoverEdge.Bottom)
                            return -control.topPadding
                        if (control._resolvedEdge === AU.PopoverEdge.Top)
                            return bodyHost.height + control.bottomPadding
                        return bodyHost.height * control._anchorNormY
                    }
                    xScale: control._contentUniformScale
                    yScale: control._contentUniformScale
                }
            }
        }
    }

    background: Item {
        id: bgRoot
        implicitWidth: 24
        implicitHeight: 24

        AU.ElevationShadow {
            anchors.fill: popupBgRect
            elevation: control.elevation
            radius: popupBgRect.radius
            opacity: control._surfaceOpacity
        }

        Rectangle {
            id: arrowRect
            objectName: "popoverArrow"
            visible: control.showArrow && popupBgRect.width >= 24 && popupBgRect.height >= 24
            opacity: control._surfaceOpacity * control._arrowOpacity
            width: 10
            height: 10
            radius: 2
            rotation: 45
            antialiasing: true
            color: control._bgColor
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control._borderColor
            x: {
                if (control._resolvedEdge === AU.PopoverEdge.Right)
                    return popupBgRect.x - 4.0
                if (control._resolvedEdge === AU.PopoverEdge.Left)
                    return popupBgRect.x + popupBgRect.width - 6.0
                return Math.round(popupBgRect.x + popupBgRect.width * 0.5 + control._arrowOffset - 5.0)
            }
            y: {
                if (control._resolvedEdge === AU.PopoverEdge.Bottom)
                    return popupBgRect.y - 4.0
                if (control._resolvedEdge === AU.PopoverEdge.Top)
                    return popupBgRect.y + popupBgRect.height - 6.0
                return Math.round(popupBgRect.y + popupBgRect.height * 0.5 + control._arrowOffset - 5.0)
            }
        }

        Rectangle {
            id: popupBgRect
            objectName: "popoverBackground"
            x: control._morphX
            y: control._morphY
            width: control._morphW
            height: control._morphH
            radius: control._morphRadius
            opacity: control._surfaceOpacity
            antialiasing: true
            color: control._bgColor
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control._borderColor

            Rectangle {
                id: seamCover
                z: 1
                visible: arrowRect.visible
                color: control._bgColor
                x: {
                    if (control._resolvedEdge === AU.PopoverEdge.Right)
                        return 0
                    if (control._resolvedEdge === AU.PopoverEdge.Left)
                        return popupBgRect.width - 2.5
                    return arrowRect.x - popupBgRect.x - 1
                }
                y: {
                    if (control._resolvedEdge === AU.PopoverEdge.Bottom)
                        return 0
                    if (control._resolvedEdge === AU.PopoverEdge.Top)
                        return popupBgRect.height - 2.5
                    return arrowRect.y - popupBgRect.y - 1
                }
                width: (control._resolvedEdge === AU.PopoverEdge.Left || control._resolvedEdge === AU.PopoverEdge.Right) ? 2.5 : 12
                height: (control._resolvedEdge === AU.PopoverEdge.Left || control._resolvedEdge === AU.PopoverEdge.Right) ? 12 : 2.5
            }
        }
    }
}
