pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: control

    property real minScale: 1.0
    property real maxScale: 4.0
    property real zoomScale: 1.0
    property real doubleTapScale: 2.0
    property bool showControls: true
    property bool wheelZoomEnabled: true
    property bool wheelRequiresModifier: false
    property bool hapticEnabled: true
    property real radius: control.AU.ThemeScope.metrics.radiusMd
    default property alias contentData: zoomContent.data

    property real _panX: 0.0
    property real _panY: 0.0
    property bool _gestureActive: false
    property real _pinchBaseScale: 1.0
    property real _dragBaseX: 0.0
    property real _dragBaseY: 0.0

    readonly property bool zoomed: control.zoomScale > control.minScale + 0.01
    readonly property bool springRunning: scaleSpring.running || panXSpring.running || panYSpring.running

    function _clampScale(s: real): real {
        return Math.max(control.minScale, Math.min(control.maxScale, s))
    }

    function _maxPanX(s: real): real {
        return Math.max(0.0, control.width * (s - 1.0) * 0.5)
    }

    function _maxPanY(s: real): real {
        return Math.max(0.0, control.height * (s - 1.0) * 0.5)
    }

    function _clampPan(px: real, py: real, s: real): void {
        const mx = control._maxPanX(s)
        const my = control._maxPanY(s)
        control._panX = Math.max(-mx, Math.min(mx, px))
        control._panY = Math.max(-my, Math.min(my, py))
    }

    function _applySprings(): void {
        if (AU.Theme.reduceMotion) {
            scaleSpring.snapTo(control.zoomScale)
            panXSpring.snapTo(control._panX)
            panYSpring.snapTo(control._panY)
        } else {
            scaleSpring.solver.target = control.zoomScale
            panXSpring.solver.target = control._panX
            panYSpring.solver.target = control._panY
        }
    }

    function setZoom(targetScale: real): void {
        const nextScale = control._clampScale(targetScale)
        control.zoomScale = nextScale
        if (nextScale <= control.minScale + 0.01) {
            control._panX = 0.0
            control._panY = 0.0
        } else {
            control._clampPan(control._panX, control._panY, nextScale)
        }
        control._applySprings()
    }

    function zoomIn(): void {
        control.setZoom(control.zoomScale * 1.35)
    }

    function zoomOut(): void {
        control.setZoom(control.zoomScale / 1.35)
    }

    function resetZoom(): void {
        control._panX = 0.0
        control._panY = 0.0
        control.setZoom(control.minScale)
    }

    clip: true
    implicitWidth: 300
    implicitHeight: 210

    AU.SpringBehavior {
        id: scaleSpring
        preset: "sheetSmooth"
        targetValue: 1.0
    }

    AU.SpringBehavior {
        id: panXSpring
        preset: "sheetSmooth"
        targetValue: 0.0
    }

    AU.SpringBehavior {
        id: panYSpring
        preset: "sheetSmooth"
        targetValue: 0.0
    }

    Rectangle {
        anchors.fill: control
        radius: control.radius
        color: control.AU.ThemeScope.effectiveDark
            ? control.AU.ThemeScope.colors.surfaceContainerHigh
            : control.AU.ThemeScope.colors.surfaceContainerLowest
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: control.AU.ThemeScope.colors.outlineVariant
    }

    Item {
        id: zoomContent
        anchors.fill: control
        z: 0

        transform: [
            Translate {
                x: Math.round(control._gestureActive ? control._panX : panXSpring.value)
                y: Math.round(control._gestureActive ? control._panY : panYSpring.value)
            },
            Scale {
                origin.x: zoomContent.width * 0.5
                origin.y: zoomContent.height * 0.5
                xScale: control._gestureActive ? control.zoomScale : scaleSpring.value
                yScale: control._gestureActive ? control.zoomScale : scaleSpring.value
            }
        ]
    }

    Item {
        id: gestureSurface
        anchors.fill: control
        z: 1

        PinchHandler {
            id: pinchHandler
            target: null
            grabPermissions: PointerHandler.CanTakeOverFromItems
                | PointerHandler.CanTakeOverFromHandlersOfDifferentType
                | PointerHandler.ApprovesTakeOverByHandlersOfSameType

            onActiveChanged: {
                if (pinchHandler.active) {
                    control._gestureActive = true
                    control._pinchBaseScale = control.zoomScale
                } else {
                    control._gestureActive = false
                    scaleSpring.snapTo(control.zoomScale)
                    panXSpring.snapTo(control._panX)
                    panYSpring.snapTo(control._panY)
                    control.setZoom(control.zoomScale)
                }
            }

            onActiveScaleChanged: {
                if (!pinchHandler.active)
                    return
                const nextScale = control._clampScale(control._pinchBaseScale * pinchHandler.activeScale)
                control.zoomScale = nextScale
                control._clampPan(control._panX, control._panY, nextScale)
            }
        }

        DragHandler {
            id: panHandler
            target: null
            enabled: control.zoomed
            grabPermissions: PointerHandler.CanTakeOverFromItems
                | PointerHandler.CanTakeOverFromHandlersOfDifferentType
                | PointerHandler.ApprovesTakeOverByHandlersOfSameType

            onActiveChanged: {
                if (panHandler.active) {
                    control._gestureActive = true
                    control._dragBaseX = control._panX
                    control._dragBaseY = control._panY
                } else {
                    control._gestureActive = false
                    panXSpring.snapTo(control._panX)
                    panYSpring.snapTo(control._panY)
                    control._applySprings()
                }
            }

            onTranslationChanged: {
                if (!panHandler.active)
                    return
                control._clampPan(
                    control._dragBaseX + panHandler.translation.x,
                    control._dragBaseY + panHandler.translation.y,
                    control.zoomScale
                )
            }
        }

        TapHandler {
            onDoubleTapped: {
                if (control.hapticEnabled)
                    AU.Haptics.trigger(AU.HapticStyle.Selection)
                if (control.zoomed)
                    control.resetZoom()
                else
                    control.setZoom(control.doubleTapScale)
            }
        }

        WheelHandler {
            enabled: control.wheelZoomEnabled
            onWheel: (ev) => {
                const modOk = !control.wheelRequiresModifier || ((ev.modifiers & Qt.ControlModifier) !== 0)
                if (!modOk) {
                    ev.accepted = false
                    return
                }
                if (ev.angleDelta.y > 0)
                    control.setZoom(control.zoomScale * 1.15)
                else if (ev.angleDelta.y < 0)
                    control.setZoom(control.zoomScale / 1.15)
                ev.accepted = true
            }
        }
    }

    // Crisp top rounded frame outline above zoomed content
    Rectangle {
        z: 5
        anchors.fill: control
        radius: control.radius
        color: "transparent"
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: control.AU.ThemeScope.colors.outlineVariant
    }

    // Floating zoom control pill (isolated from canvas double-tap)
    Item {
        visible: control.showControls
        z: 10
        anchors.right: control.right
        anchors.bottom: control.bottom
        anchors.margins: 10
        width: zoomToolbarRow.implicitWidth + 12
        height: 36

        AU.ElevationShadow {
            anchors.fill: zoomToolbarBg
            elevation: 2
            radius: 18
        }

        Rectangle {
            id: zoomToolbarBg
            anchors.fill: parent
            radius: 18
            color: AU.Theme.withAlpha(
                control.AU.ThemeScope.effectiveDark
                    ? control.AU.ThemeScope.colors.surfaceContainerHighest
                    : control.AU.ThemeScope.colors.surfaceContainerLow,
                AU.Theme.reduceTransparency ? 1.0 : 0.94
            )
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control.AU.ThemeScope.colors.outlineVariant

            MouseArea {
                anchors.fill: zoomToolbarBg
                hoverEnabled: true
                acceptedButtons: Qt.AllButtons
                onPressed: (mouse) => { mouse.accepted = true }
            }

            RowLayout {
                id: zoomToolbarRow
                anchors.centerIn: zoomToolbarBg
                spacing: 2

                AU.IconButton {
                    objectName: "pinchZoomOutBtn"
                    iconName: AU.IconName.ZoomOut
                    controlSize: AU.ControlSize.Small
                    enabled: control.zoomScale > control.minScale + 0.01
                    onClicked: control.zoomOut()
                }

                AU.Text {
                    text: Math.round(control.zoomScale * 100) + "%"
                    typescale: "labelSmall"
                    tabularNumbers: true
                    color: control.AU.ThemeScope.colors.onSurface
                    Layout.leftMargin: 2
                    Layout.rightMargin: 2
                }

                AU.IconButton {
                    objectName: "pinchZoomInBtn"
                    iconName: AU.IconName.ZoomIn
                    controlSize: AU.ControlSize.Small
                    enabled: control.zoomScale < control.maxScale - 0.01
                    onClicked: control.zoomIn()
                }

                AU.IconButton {
                    objectName: "pinchZoomResetBtn"
                    visible: control.zoomed
                    iconName: AU.IconName.RestartAlt
                    controlSize: AU.ControlSize.Small
                    onClicked: control.resetZoom()
                }
            }
        }
    }
}
