pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Popup {
    id: control

    property string title: ""
    property string subtitle: ""
    property bool showDragHandle: true
    property bool showCloseButton: false
    property bool dismissible: true
    property int detent: AU.BottomSheetDetent.Half
    property real peekRatio: 0.32
    property real halfRatio: 0.56
    property real fullRatio: 0.90
    property real maxWidth: 640
    property real safeAreaBottom: AU.Theme.safeAreaBottom
    property bool hapticEnabled: true
    property Flickable nestedFlickable: null

    default property alias contentData: bodySlot.data
    property alias headerExtra: headerExtraSlot.data
    property alias footerContent: footerSlot.data

    property real _dragHeightOverride: -1.0
    property real _dragOffsetY: 0.0
    property real _slideOffsetY: 0.0
    property real _dragStartGlobalY: 0.0
    property double _dragStartTime: 0.0
    property real _dragStartHeight: 0.0
    property bool _snapOnHeightChange: true

    readonly property bool dragging: dragHandleArea.pressed
    readonly property real sheetHeight: control.height
    readonly property real _visualTranslateY: Math.round((control.dragging ? control._dragOffsetY : offsetSpring.value) + control._slideOffsetY)
    readonly property bool springRunning: heightSpring.running
        || offsetSpring.running
        || (control.opened && control._slideOffsetY > 0.5)

    signal detentChangedByUser(int detent)

    function _ratioForDetent(d: int): real {
        if (d === AU.BottomSheetDetent.Peek)
            return control.peekRatio
        if (d === AU.BottomSheetDetent.Full)
            return control.fullRatio
        return control.halfRatio
    }

    readonly property real _parentH: control.parent && control.parent.height > 0 ? control.parent.height : 600
    readonly property real _parentW: control.parent && control.parent.width > 0 ? control.parent.width : 800
    readonly property real _peekHeight: Math.max(160, Math.round(control._parentH * control.peekRatio))
    readonly property real _halfHeight: Math.max(control._peekHeight + 40, Math.round(control._parentH * control.halfRatio))
    readonly property real _fullHeight: Math.max(control._halfHeight + 40, Math.round(control._parentH * control.fullRatio))
    readonly property real _targetHeight: Math.max(
        160,
        Math.round(control._parentH * control._ratioForDetent(control.detent))
    )

    AU.SpringBehavior {
        id: heightSpring
        preset: "sheetSmooth"
        targetValue: control._targetHeight
    }

    AU.SpringBehavior {
        id: offsetSpring
        preset: "sheetSmooth"
        targetValue: 0.0
    }

    parent: T.Overlay.overlay
    modal: true
    padding: 0
    margins: 0
    closePolicy: control.dismissible
        ? (T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside)
        : T.Popup.CloseOnEscape

    width: Math.min(control._parentW, control.maxWidth)
    height: Math.max(140, Math.round(control.dragging && control._dragHeightOverride > 0
        ? control._dragHeightOverride
        : heightSpring.value))
    x: Math.round((control._parentW - control.width) * 0.5)
    y: Math.round(control._parentH - control.height)

    onAboutToShow: {
        control._dragHeightOverride = -1.0
        control._dragOffsetY = 0.0
        offsetSpring.snapTo(0.0)
        heightSpring.snapTo(control._targetHeight)
        if (AU.Theme.reduceMotion)
            control._slideOffsetY = 0.0
    }

    onClosed: {
        control._dragHeightOverride = -1.0
        control._dragOffsetY = 0.0
        offsetSpring.snapTo(0.0)
    }

    T.Overlay.modal: Rectangle {
        objectName: "bottomSheetScrim"
        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.scrim, control.AU.ThemeScope.effectiveDark ? 0.46 : 0.32)
        opacity: Math.max(0.0, Math.min(1.0,
            1.0 - control._visualTranslateY / Math.max(120.0, control.height)))
    }

    enter: Transition {
        NumberAnimation {
            target: control
            property: "_slideOffsetY"
            from: control._targetHeight + 24
            to: 0.0
            duration: AU.Theme.reduceMotion ? 0 : 280
            easing.type: Easing.OutQuint
        }
    }

    exit: Transition {
        NumberAnimation {
            target: control
            property: "_slideOffsetY"
            from: 0.0
            to: control.height + 24
            duration: AU.Theme.reduceMotion ? 0 : 200
            easing.type: Easing.InCubic
        }
    }

    background: Item {
        id: bgRoot

        transform: Translate {
            y: control._visualTranslateY
        }

        AU.ElevationShadow {
            anchors.fill: sheetSurface
            elevation: 2
            radius: sheetSurface.radius
        }

        Rectangle {
            id: sheetSurface
            objectName: "bottomSheetSurface"
            anchors.fill: bgRoot
            radius: control.AU.ThemeScope.metrics.radiusXl
            color: control.AU.ThemeScope.colors.surfaceContainerLow
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant

            // Square off bottom corners flush against the viewport edge
            Rectangle {
                anchors.left: sheetSurface.left
                anchors.right: sheetSurface.right
                anchors.bottom: sheetSurface.bottom
                height: sheetSurface.radius
                color: sheetSurface.color
            }
        }
    }

    contentItem: Item {
        id: sheetContentHost

        transform: Translate {
            y: control._visualTranslateY
        }

        ColumnLayout {
            id: sheetCol
            anchors.fill: sheetContentHost
            spacing: 0

        // Top Drag Handle Zone (34px touch-friendly hit height)
        Item {
            id: dragHandleBox
            objectName: "bottomSheetDragHandle"
            visible: control.showDragHandle
            Layout.fillWidth: true
            Layout.preferredHeight: 34

            Rectangle {
                anchors.centerIn: dragHandleBox
                width: 38
                height: 4
                radius: 2
                color: dragHandleArea.pressed
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outlineVariant
            }

            MouseArea {
                id: dragHandleArea
                anchors.fill: dragHandleBox
                preventStealing: true
                cursorShape: Qt.SizeVerCursor

                onPressed: (mouse) => {
                    const host = control.parent ? control.parent : control.contentItem
                    const pt = dragHandleArea.mapToItem(host, mouse.x, mouse.y)
                    control._dragStartGlobalY = pt.y
                    control._dragStartTime = Date.now()
                    control._dragStartHeight = control.height
                    offsetSpring.snapTo(0.0)
                    heightSpring.snapTo(control.height)
                    control._dragHeightOverride = control.height
                    control._dragOffsetY = 0.0
                }

                onPositionChanged: (mouse) => {
                    if (!dragHandleArea.pressed)
                        return
                    const host = control.parent ? control.parent : control.contentItem
                    const pt = dragHandleArea.mapToItem(host, mouse.x, mouse.y)
                    const dy = pt.y - control._dragStartGlobalY // positive = drag down, negative = drag up
                    const desiredH = control._dragStartHeight - dy

                    if (desiredH >= control._peekHeight) {
                        control._dragOffsetY = 0.0
                        control._dragHeightOverride = desiredH <= control._fullHeight
                            ? desiredH
                            : Math.min(control._parentH - 12,
                                control._fullHeight + 28.0 * (1.0 - Math.exp(-(desiredH - control._fullHeight) / 140.0)))
                    } else {
                        control._dragHeightOverride = control._peekHeight
                        const overflowDown = control._peekHeight - desiredH
                        control._dragOffsetY = control.dismissible
                            ? Math.max(0.0, overflowDown)
                            : Math.max(0.0, Math.min(40.0, overflowDown * 0.25))
                    }
                }

                onReleased: {
                    const releaseOffset = control._dragOffsetY
                    const elapsed = Math.max(1.0, Date.now() - control._dragStartTime)
                    const curH = control._dragHeightOverride > 0 ? control._dragHeightOverride : control.height
                    const movedDown = curH < control._dragStartHeight - 24
                    const fastDismiss = control.dismissible
                        && ((releaseOffset > 72) || (releaseOffset > 28 && elapsed < 260)
                            || (movedDown && curH <= control._peekHeight + 12 && elapsed < 240))

                    control._dragHeightOverride = -1.0
                    control._dragOffsetY = 0.0

                    if (fastDismiss) {
                        offsetSpring.snapTo(releaseOffset)
                        if (control.hapticEnabled)
                            AU.Haptics.trigger(AU.HapticStyle.Light)
                        control.close()
                        return
                    }

                    // Snap to nearest detent among {Peek, Half, Full}
                    const dPeek = Math.abs(curH - control._peekHeight)
                    const dHalf = Math.abs(curH - control._halfHeight)
                    const dFull = Math.abs(curH - control._fullHeight)
                    let nextDetent = AU.BottomSheetDetent.Half
                    if (dFull <= dHalf && dFull <= dPeek)
                        nextDetent = AU.BottomSheetDetent.Full
                    else if (dPeek <= dHalf && dPeek <= dFull)
                        nextDetent = AU.BottomSheetDetent.Peek

                    if (nextDetent !== control.detent) {
                        control.detent = nextDetent
                        control.detentChangedByUser(nextDetent)
                        if (control.hapticEnabled)
                            AU.Haptics.trigger(AU.HapticStyle.Selection)
                    }

                    if (AU.Theme.reduceMotion) {
                        heightSpring.snapTo(control._targetHeight)
                        offsetSpring.snapTo(0.0)
                    } else {
                        heightSpring.snapTo(curH)
                        heightSpring.solver.target = control._targetHeight
                        offsetSpring.snapTo(releaseOffset)
                        offsetSpring.solver.target = 0.0
                    }
                }

                onCanceled: {
                    const releaseOffset = control._dragOffsetY
                    const curH = control._dragHeightOverride > 0 ? control._dragHeightOverride : control.height
                    control._dragHeightOverride = -1.0
                    control._dragOffsetY = 0.0
                    if (AU.Theme.reduceMotion) {
                        heightSpring.snapTo(control._targetHeight)
                        offsetSpring.snapTo(0.0)
                    } else {
                        heightSpring.snapTo(curH)
                        heightSpring.solver.target = control._targetHeight
                        offsetSpring.snapTo(releaseOffset)
                        offsetSpring.solver.target = 0.0
                    }
                }
            }
        }

        // Optional Sheet Header
        Item {
            id: sheetHeader
            visible: control.title.length > 0
                || control.subtitle.length > 0
                || control.showCloseButton
                || headerExtraSlot.children.length > 0
            Layout.fillWidth: true
            Layout.topMargin: control.showDragHandle ? 0 : 12
            Layout.bottomMargin: 8
            Layout.leftMargin: 18
            Layout.rightMargin: 14
            implicitHeight: Math.max(36, headerRow.implicitHeight)

            RowLayout {
                id: headerRow
                anchors.fill: sheetHeader
                spacing: 10

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    AU.Text {
                        visible: control.title.length > 0
                        Layout.fillWidth: true
                        text: control.title
                        typescale: "titleMedium"
                        elide: Text.ElideRight
                    }

                    AU.Text {
                        visible: control.subtitle.length > 0
                        Layout.fillWidth: true
                        text: control.subtitle
                        typescale: "bodySmall"
                        color: control.AU.ThemeScope.colors.onSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                RowLayout {
                    id: headerExtraSlot
                    visible: headerExtraSlot.children.length > 0
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 6
                }

                AU.IconButton {
                    id: closeBtn
                    objectName: "bottomSheetCloseButton"
                    visible: control.showCloseButton
                    Layout.alignment: Qt.AlignVCenter
                    iconName: AU.IconName.Close
                    controlSize: AU.ControlSize.Small
                    variant: AU.ButtonVariant.Text
                    onClicked: control.close()
                }
            }
        }

        AU.Divider {
            visible: sheetHeader.visible
            Layout.fillWidth: true
        }

        Item {
            id: bodySlot
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 18
            Layout.rightMargin: 18
            Layout.topMargin: 10
            Layout.bottomMargin: footerSlot.visible ? 10 : Math.max(14, control.safeAreaBottom + 12)
            clip: true
        }

        AU.Divider {
            visible: footerSlot.children.length > 0
            Layout.fillWidth: true
        }

        Item {
            id: footerSlot
            visible: footerSlot.children.length > 0
            Layout.fillWidth: true
            Layout.leftMargin: 18
            Layout.rightMargin: 18
            Layout.topMargin: 10
            Layout.bottomMargin: Math.max(12, control.safeAreaBottom + 10)
            implicitHeight: footerSlot.childrenRect.height
        }
        }
    }
}
