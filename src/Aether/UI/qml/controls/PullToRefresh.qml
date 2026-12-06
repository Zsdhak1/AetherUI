pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: control

    property Flickable target: null
    property real threshold: 64
    property real maxPull: 112
    property bool refreshing: false
    property bool hapticEnabled: true
    property real topMargin: 10
    default property alias contentData: contentHost.data

    property bool _wasArmed: false
    property bool _armedDuringDrag: false
    property real _manualPull: 0.0
    property bool _manualDragging: false
    property real _dragStartContentY: 0.0
    property bool _scrollModeUp: false

    readonly property real _targetOvershoot: (control.enabled && control.target && control.target.contentY < 0)
        ? Math.min(control.maxPull, -control.target.contentY)
        : 0.0
    readonly property real _rawOvershoot: Math.max(control._manualPull, control._targetOvershoot)
    readonly property real pullProgress: control.threshold > 0
        ? Math.min(1.0, control._rawOvershoot / control.threshold)
        : 0.0
    readonly property bool armed: !control.refreshing && control.pullProgress >= 1.0
    readonly property real _contentShiftTarget: control.refreshing
        ? 48.0
        : (control._rawOvershoot > 0.5 ? Math.min(control.maxPull * 0.55, control._rawOvershoot * 0.55) : 0.0)
    readonly property bool springRunning: pillYSpring.running
        || pillScaleSpring.running
        || contentShiftSpring.running

    signal refreshRequested()

    function triggerRefresh(): void {
        if (control.refreshing)
            return
        control.refreshing = true
        if (control.hapticEnabled)
            AU.Haptics.trigger(AU.HapticStyle.Impact)
        control.refreshRequested()
    }

    function finishRefresh(): void {
        control.refreshing = false
    }

    clip: true
    implicitWidth: 280
    implicitHeight: 220

    onArmedChanged: {
        const isPulling = control._manualDragging || (control.target && control.target.dragging)
        if (control.armed && !control._wasArmed && isPulling) {
            if (control.hapticEnabled)
                AU.Haptics.trigger(AU.HapticStyle.Light)
            control._armedDuringDrag = true
        }
        control._wasArmed = control.armed
    }

    Connections {
        target: control.target
        enabled: control.target !== null

        function onContentYChanged(): void {
            if (!control.target || control.refreshing)
                return
            if (control.target.dragging && !control._manualDragging) {
                if (control._rawOvershoot >= control.threshold)
                    control._armedDuringDrag = true
                else if (control._rawOvershoot < control.threshold * 0.75)
                    control._armedDuringDrag = false
            }
        }

        function onDraggingChanged(): void {
            if (!control.target || control._manualDragging)
                return
            if (!control.target.dragging) {
                if (control._armedDuringDrag && !control.refreshing) {
                    control._armedDuringDrag = false
                    control.triggerRefresh()
                } else {
                    control._armedDuringDrag = false
                }
            }
        }
    }

    AU.SpringBehavior {
        id: pillYSpring
        preset: "custom"
        stiffness: control._manualDragging ? 1400.0 : 520.0
        dampingRatio: control._manualDragging ? 0.90 : 0.78
        targetValue: control.refreshing
            ? (control.topMargin + 4.0)
            : (control._rawOvershoot > 2.0
                ? (control.topMargin + Math.min(control.maxPull * 0.52, control._rawOvershoot * 0.62) - (1.0 - control.pullProgress) * 14.0)
                : -44.0)
    }

    AU.SpringBehavior {
        id: pillScaleSpring
        preset: "popoverSnappy"
        targetValue: (control.refreshing || control._rawOvershoot > 6.0) ? 1.0 : 0.65
    }

    AU.SpringBehavior {
        id: contentShiftSpring
        preset: "sheetSmooth"
        targetValue: control._contentShiftTarget
    }

    // Direct downward pull-to-refresh gesture handler (prevents outer ScrollView from stealing when at top)
    DragHandler {
        id: pullDrag
        objectName: "pullToRefreshDragHandler"
        target: null
        acceptedButtons: Qt.LeftButton
        xAxis.enabled: false
        yAxis.enabled: true
        dragThreshold: 4
        grabPermissions: PointerHandler.CanTakeOverFromItems
            | PointerHandler.CanTakeOverFromHandlersOfDifferentType
            | PointerHandler.ApprovesTakeOverByHandlersOfSameType
        enabled: control.enabled && !control.refreshing
            && (!control.target || control.target.atYBeginning || control.target.contentY <= 1.0)

        onActiveChanged: {
            if (pullDrag.active) {
                control._manualDragging = true
                control._scrollModeUp = false
                control._dragStartContentY = control.target ? Math.max(0.0, control.target.contentY) : 0.0
                control._manualPull = 0.0
            } else {
                const shouldTrigger = control.armed && !control.refreshing && !control._scrollModeUp
                const curShift = control._contentShiftTarget
                control._manualDragging = false
                control._scrollModeUp = false
                control._manualPull = 0.0
                control._armedDuringDrag = false
                if (shouldTrigger) {
                    control.triggerRefresh()
                } else if (!AU.Theme.reduceMotion) {
                    contentShiftSpring.snapTo(curShift)
                    contentShiftSpring.solver.target = 0.0
                }
            }
        }

        onTranslationChanged: {
            if (!pullDrag.active)
                return
            const dy = pullDrag.translation.y
            if (dy > 0.0 && !control._scrollModeUp) {
                control._manualPull = control.maxPull * (1.0 - Math.exp(-dy / 120.0))
            } else if (dy < 0.0) {
                control._scrollModeUp = true
                control._manualPull = 0.0
                if (control.target) {
                    const maxScrollY = Math.max(0.0, control.target.contentHeight - control.target.height)
                    control.target.contentY = Math.max(0.0, Math.min(maxScrollY, control._dragStartContentY - dy))
                }
            } else {
                control._manualPull = 0.0
            }
        }
    }

    Item {
        id: contentHost
        anchors.fill: control

        transform: Translate {
            y: Math.round(control._manualDragging ? control._contentShiftTarget : contentShiftSpring.value)
        }
    }

    Item {
        id: indicatorHost
        objectName: "pullToRefreshIndicator"
        z: 50
        anchors.horizontalCenter: control.horizontalCenter
        y: 0
        width: 38
        height: 38
        opacity: (control.refreshing || control._rawOvershoot > 2.0) ? 1.0 : Math.max(0.0, (pillYSpring.value + 38.0) / 38.0)
        visible: opacity > 0.01

        transform: [
            Translate {
                y: Math.round(pillYSpring.value)
            },
            Scale {
                origin.x: 19
                origin.y: 19
                xScale: pillScaleSpring.value
                yScale: pillScaleSpring.value
            }
        ]

        AU.ElevationShadow {
            anchors.fill: indicatorPill
            elevation: 3
            radius: 19
        }

        Rectangle {
            id: indicatorPill
            anchors.fill: indicatorHost
            radius: 19
            color: control.AU.ThemeScope.colors.surfaceContainerHigh
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control.armed || control.refreshing
                ? control.AU.ThemeScope.colors.primary
                : control.AU.ThemeScope.colors.outlineVariant

            AU.BusyIndicator {
                anchors.centerIn: indicatorPill
                width: 20
                height: 20
                running: control.refreshing
                visible: control.refreshing
            }

            AU.Icon {
                anchors.centerIn: indicatorPill
                visible: !control.refreshing
                name: AU.IconName.Refresh
                size: 19
                rotation: Math.round(control.pullProgress * 300)
                color: control.armed
                    ? control.AU.ThemeScope.colors.primary
                    : control.AU.ThemeScope.colors.onSurfaceVariant
            }
        }
    }
}
