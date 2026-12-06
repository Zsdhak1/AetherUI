pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Drawer {
    id: control

    property string title: ""
    property string subtitle: ""
    property int iconName: AU.IconName.None
    property int tone: AU.Tone.Primary
    property bool showCloseButton: true
    property bool floating: false
    property bool resizable: false
    property real minDrawerWidth: 260
    property real maxDrawerWidth: 640
    property real minDrawerHeight: 200
    property real maxDrawerHeight: 560
    property bool dismissOnOutsideClick: true
    property bool swipeToClose: true
    property alias headerExtra: headerExtraSlot.data
    property alias drawerContent: bodySlot.data
    property alias footerContent: footerSlot.data

    readonly property bool resizing: resizeArea._resizing
    readonly property bool springRunning: iconPopSpring.running
        || (control.position > 0.001 && control.position < 0.999)

    readonly property bool _horizontalEdge: control.edge === Qt.TopEdge || control.edge === Qt.BottomEdge
    readonly property real _floatInset: control.floating ? 12 : 0
    readonly property real _r: control.AU.ThemeScope.metrics.radiusLg
    readonly property real _tlR: (control.floating || control.edge === Qt.RightEdge || control.edge === Qt.BottomEdge) ? control._r : 0
    readonly property real _trR: (control.floating || control.edge === Qt.LeftEdge || control.edge === Qt.BottomEdge) ? control._r : 0
    readonly property real _blR: (control.floating || control.edge === Qt.RightEdge || control.edge === Qt.TopEdge) ? control._r : 0
    readonly property real _brR: (control.floating || control.edge === Qt.LeftEdge || control.edge === Qt.TopEdge) ? control._r : 0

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
            return control.AU.ThemeScope.colors.outlineVariant
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _badgeBg: {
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

    readonly property color _badgeFg: {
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

    parent: T.Overlay.overlay
    edge: Qt.RightEdge
    modal: true
    dragMargin: 0
    interactive: control.swipeToClose && !resizeArea.containsMouse && !resizeArea._resizing
    closePolicy: control.dismissOnOutsideClick
        ? (T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside)
        : T.Popup.CloseOnEscape
    implicitWidth: control._horizontalEdge ? (control.parent ? control.parent.width : 800) : 340
    implicitHeight: control._horizontalEdge ? 320 : (control.parent ? control.parent.height : 600)
    height: control._horizontalEdge ? control.implicitHeight : (control.parent ? control.parent.height : 600)
    padding: control._floatInset

    AU.SpringBehavior {
        id: iconPopSpring
        preset: "custom"
        stiffness: 620
        dampingRatio: 0.56
        targetValue: 1.0
    }

    onAboutToShow: {
        if (AU.Theme.reduceMotion) {
            iconPopSpring.snapTo(1.0)
        } else {
            iconPopSpring.snapTo(0.60)
            iconPopSpring.solver.target = 1.0
        }
    }

    T.Overlay.modal: Rectangle {
        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.scrim, control.AU.ThemeScope.effectiveDark ? 0.46 : 0.32)
        opacity: control.position
    }

    enter: Transition {
        NumberAnimation {
            duration: AU.Theme.reduceMotion ? 0 : 280
            easing.type: Easing.OutQuint
        }
    }

    exit: Transition {
        NumberAnimation {
            duration: AU.Theme.reduceMotion ? 0 : 185
            easing.type: Easing.InCubic
        }
    }

    background: Item {
        id: bgRoot

        AU.ElevationShadow {
            anchors.fill: bgRect
            elevation: 2
            radius: -1
            topLeftRadius: control._tlR
            topRightRadius: control._trR
            bottomLeftRadius: control._blR
            bottomRightRadius: control._brR
            offsetX: control.floating ? 0 : (control.edge === Qt.RightEdge ? -6 : (control.edge === Qt.LeftEdge ? 6 : 0))
            offsetY: control.floating ? -1 : (control.edge === Qt.BottomEdge ? -6 : (control.edge === Qt.TopEdge ? 6 : 0))
        }

        Rectangle {
            id: bgRect
            anchors.fill: bgRoot
            anchors.leftMargin: (!control.floating && control.edge === Qt.LeftEdge) ? -AU.Theme.hairline : control._floatInset
            anchors.rightMargin: (!control.floating && control.edge === Qt.RightEdge) ? -AU.Theme.hairline : control._floatInset
            anchors.topMargin: (!control.floating && control.edge === Qt.TopEdge) ? -AU.Theme.hairline : control._floatInset
            anchors.bottomMargin: (!control.floating && control.edge === Qt.BottomEdge) ? -AU.Theme.hairline : control._floatInset
            topLeftRadius: control._tlR
            topRightRadius: control._trR
            bottomLeftRadius: control._blR
            bottomRightRadius: control._brR
            color: control.AU.ThemeScope.colors.surfaceContainerLow
            border.width: (resizeArea._resizing || AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
            border.color: resizeArea._resizing
                ? control._accentColor
                : control.AU.ThemeScope.colors.outlineVariant
        }
    }

    contentItem: Item {
        id: contentRoot

        ColumnLayout {
            id: contentCol
            anchors.fill: contentRoot
            spacing: 0

            ColumnLayout {
                id: headerCol
                Layout.fillWidth: true
                spacing: 0
                visible: control.title.length > 0
                    || control.subtitle.length > 0
                    || control.iconName !== AU.IconName.None
                    || control.showCloseButton
                    || headerExtraSlot.children.length > 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.topMargin: 14
                    Layout.bottomMargin: 14
                    spacing: 12

                    Rectangle {
                        id: iconBadge
                        visible: control.iconName !== AU.IconName.None
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: 10
                        color: control._badgeBg
                        scale: iconPopSpring.value

                        AU.Icon {
                            anchors.centerIn: iconBadge
                            name: control.iconName
                            size: 19
                            color: control._badgeFg
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 2

                        AU.Text {
                            visible: control.title.length > 0
                            Layout.fillWidth: true
                            text: control.title
                            typescale: "titleLarge"
                            color: control.AU.ThemeScope.colors.onSurface
                            elide: Text.ElideRight
                        }

                        AU.Text {
                            visible: control.subtitle.length > 0
                            Layout.fillWidth: true
                            text: control.subtitle
                            typescale: "bodySmall"
                            color: control.AU.ThemeScope.colors.onSurfaceVariant
                            wrapMode: Text.WordWrap
                        }
                    }

                    Item {
                        id: headerExtraSlot
                        Layout.alignment: Qt.AlignVCenter
                        visible: headerExtraSlot.children.length > 0
                        readonly property real _singleW: headerExtraSlot.children.length === 1
                            ? headerExtraSlot.children[0].implicitWidth
                            : 0
                        readonly property real _singleH: headerExtraSlot.children.length === 1
                            ? headerExtraSlot.children[0].implicitHeight
                            : 0
                        implicitWidth: Math.max(headerExtraSlot.childrenRect.width, headerExtraSlot._singleW)
                        implicitHeight: Math.max(headerExtraSlot.childrenRect.height, headerExtraSlot._singleH)
                    }

                    AU.IconButton {
                        id: closeBtn
                        objectName: "drawerCloseButton"
                        visible: control.showCloseButton
                        Layout.alignment: Qt.AlignVCenter
                        iconName: AU.IconName.Close
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Text
                        onClicked: control.close()
                    }
                }

                AU.Divider {
                    Layout.fillWidth: true
                    color: control.AU.ThemeScope.colors.outlineVariant
                }
            }

            Item {
                id: bodyWrap
                Layout.fillWidth: true
                Layout.fillHeight: true
                opacity: AU.Theme.reduceMotion ? 1.0 : Math.min(1.0, Math.max(0.0, (control.position - 0.15) / 0.85))

                Item {
                    id: bodySlot
                    anchors.fill: bodyWrap
                    anchors.topMargin: 16
                    anchors.bottomMargin: 16
                    anchors.leftMargin: (control.resizable && control.edge === Qt.RightEdge) ? 20 : 16
                    anchors.rightMargin: (control.resizable && control.edge === Qt.LeftEdge) ? 20 : 16
                }
            }

            Item {
                id: footerWrap
                Layout.fillWidth: true
                visible: footerSlot.children.length > 0
                implicitHeight: footerCol.implicitHeight

                Rectangle {
                    anchors.fill: footerWrap
                    anchors.margins: AU.Theme.hairline
                    anchors.topMargin: 0
                    color: control.AU.ThemeScope.effectiveDark
                        ? Qt.rgba(1, 1, 1, 0.03)
                        : control.AU.ThemeScope.colors.surfaceContainerLow
                    topLeftRadius: 0
                    topRightRadius: 0
                    bottomLeftRadius: Math.max(0, control._blR - 1)
                    bottomRightRadius: Math.max(0, control._brR - 1)
                }

                ColumnLayout {
                    id: footerCol
                    anchors.fill: footerWrap
                    spacing: 0

                    AU.Divider {
                        Layout.fillWidth: true
                        color: control.AU.ThemeScope.colors.outlineVariant
                    }

                    Item {
                        id: footerSlot
                        Layout.fillWidth: true
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        Layout.topMargin: 12
                        Layout.bottomMargin: 12
                        readonly property real _singleChildH: footerSlot.children.length === 1
                            ? footerSlot.children[0].implicitHeight
                            : 0
                        implicitHeight: Math.max(footerSlot.childrenRect.height, footerSlot._singleChildH)
                    }
                }
            }
        }

        Item {
            id: resizeStrip
            objectName: "drawerResizeHandle"
            visible: control.resizable
            z: 20
            x: control._horizontalEdge ? 0 : (control.edge === Qt.LeftEdge ? contentRoot.width - 10 : 0)
            y: !control._horizontalEdge ? 0 : (control.edge === Qt.TopEdge ? contentRoot.height - 10 : 0)
            width: control._horizontalEdge ? contentRoot.width : 10
            height: control._horizontalEdge ? 10 : contentRoot.height

            Rectangle {
                visible: resizeArea._resizing
                x: control._horizontalEdge ? 0 : (control.edge === Qt.LeftEdge ? resizeStrip.width - 2 : 0)
                y: !control._horizontalEdge ? 0 : (control.edge === Qt.TopEdge ? resizeStrip.height - 2 : 0)
                width: control._horizontalEdge ? resizeStrip.width : 2
                height: control._horizontalEdge ? 2 : resizeStrip.height
                radius: 1
                color: control._accentColor
                opacity: 0.75
            }

            Rectangle {
                id: resizePill
                anchors.centerIn: resizeStrip
                width: control._horizontalEdge
                    ? (resizeArea._resizing ? 56 : (resizeArea.containsMouse ? 44 : 36))
                    : 4
                height: control._horizontalEdge
                    ? 4
                    : (resizeArea._resizing ? 56 : (resizeArea.containsMouse ? 44 : 36))
                radius: 2
                color: (resizeArea._resizing || resizeArea.containsMouse)
                    ? control._accentColor
                    : control.AU.ThemeScope.colors.outlineVariant
                opacity: resizeArea._resizing ? 0.95 : (resizeArea.containsMouse ? 0.85 : 0.55)

                Behavior on width {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                Behavior on height {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 140 }
                }
            }

            MouseArea {
                id: resizeArea
                anchors.fill: resizeStrip
                hoverEnabled: true
                preventStealing: true
                cursorShape: control._horizontalEdge ? Qt.SizeVerCursor : Qt.SizeHorCursor

                property bool _resizing: false
                property real _pressX: 0
                property real _pressY: 0

                onPressed: (mouse) => {
                    resizeArea._resizing = true
                    resizeArea._pressX = mouse.x
                    resizeArea._pressY = mouse.y
                    mouse.accepted = true
                }

                onPositionChanged: (mouse) => {
                    if (!resizeArea._resizing)
                        return
                    if (control._horizontalEdge) {
                        const deltaY = control.edge === Qt.BottomEdge
                            ? (resizeArea._pressY - mouse.y)
                            : (mouse.y - resizeArea._pressY)
                        const maxH = control.parent
                            ? Math.min(control.maxDrawerHeight, Math.max(control.minDrawerHeight, control.parent.height - 64))
                            : control.maxDrawerHeight
                        control.height = Math.round(Math.max(control.minDrawerHeight, Math.min(maxH, control.height + deltaY)))
                    } else {
                        const deltaX = control.edge === Qt.RightEdge
                            ? (resizeArea._pressX - mouse.x)
                            : (mouse.x - resizeArea._pressX)
                        const maxW = control.parent
                            ? Math.min(control.maxDrawerWidth, Math.max(control.minDrawerWidth, control.parent.width - 64))
                            : control.maxDrawerWidth
                        control.width = Math.round(Math.max(control.minDrawerWidth, Math.min(maxW, control.width + deltaX)))
                    }
                }

                onReleased: resizeArea._resizing = false
                onCanceled: resizeArea._resizing = false
            }
        }
    }
}
