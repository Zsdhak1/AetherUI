pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.SplitView {
    id: control

    property real handleSize: 10
    property real touchHandleSize: 28
    property bool showGripPill: true
    property bool showHairline: true
    property int tone: AU.Tone.Primary

    signal handleDoubleClicked()

    readonly property bool _horizontal: control.orientation === Qt.Horizontal
    readonly property real _effectiveHandleSize: (AU.Theme.touchActive || control.AU.ThemeScope.density === AU.Density.Touch)
        ? Math.max(control.handleSize, control.touchHandleSize)
        : control.handleSize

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

    handle: Item {
        id: splitHandle
        objectName: "splitHandle"

        readonly property bool _hovered: T.SplitHandle.hovered
        readonly property bool _pressed: T.SplitHandle.pressed
        readonly property bool _active: splitHandle._hovered || splitHandle._pressed

        implicitWidth: control._horizontal ? control._effectiveHandleSize : 24
        implicitHeight: control._horizontal ? 24 : control._effectiveHandleSize

        TapHandler {
            acceptedButtons: Qt.LeftButton
            gesturePolicy: TapHandler.DragThreshold
            onDoubleTapped: control.handleDoubleClicked()
        }

        // Layer 1: Full-length hairline rail
        Rectangle {
            id: railLine
            anchors.centerIn: splitHandle
            visible: control.showHairline || splitHandle._active
            width: control._horizontal
                ? (splitHandle._active ? 2 : AU.Theme.hairline)
                : splitHandle.width
            height: control._horizontal
                ? splitHandle.height
                : (splitHandle._active ? 2 : AU.Theme.hairline)
            radius: 1
            color: splitHandle._active
                ? control._accentColor
                : control.AU.ThemeScope.colors.outlineVariant
            opacity: splitHandle._pressed ? 0.92 : (splitHandle._hovered ? 0.50 : 0.80)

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
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
        }

        // Layer 2: Soft hover/drag halo behind grip pill
        Rectangle {
            id: haloPill
            anchors.centerIn: splitHandle
            visible: control.showGripPill && (control._horizontal ? splitHandle.height >= 40 : splitHandle.width >= 40)
            width: control._horizontal ? Math.max(8, control.handleSize - 2) : 48
            height: control._horizontal ? 48 : Math.max(8, control.handleSize - 2)
            radius: 4
            color: control._accentColor
            opacity: splitHandle._pressed ? 0.22 : (splitHandle._hovered ? 0.12 : 0.0)

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
        }

        // Layer 3: Centered MD3 grip pill
        Rectangle {
            id: gripPill
            objectName: "splitHandlePill"
            anchors.centerIn: splitHandle
            visible: control.showGripPill && (control._horizontal ? splitHandle.height >= 36 : splitHandle.width >= 36)
            width: control._horizontal
                ? (splitHandle._pressed ? 5 : 4)
                : (splitHandle._pressed ? 52 : (splitHandle._hovered ? 40 : 28))
            height: control._horizontal
                ? (splitHandle._pressed ? 52 : (splitHandle._hovered ? 40 : 28))
                : (splitHandle._pressed ? 5 : 4)
            radius: 2.5
            color: splitHandle._active
                ? control._accentColor
                : control.AU.ThemeScope.colors.outline
            opacity: splitHandle._pressed ? 1.0 : (splitHandle._hovered ? 0.95 : 0.70)

            Behavior on width {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            Behavior on height {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
        }
    }
}
