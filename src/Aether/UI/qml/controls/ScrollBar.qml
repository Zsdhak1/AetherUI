pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.ScrollBar {
    id: control

    property bool alwaysVisible: false
    property bool showTrackOnHover: true
    property int tone: AU.Tone.Primary

    readonly property bool _vertical: control.orientation === Qt.Vertical
    readonly property bool _scrollable: control.size < 1.0 && control.enabled
    readonly property bool _shouldShow: control._scrollable
        && (control.alwaysVisible
            || control.policy === T.ScrollBar.AlwaysOn
            || control.active
            || control.hovered
            || control.pressed)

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

    policy: T.ScrollBar.AsNeeded
    visible: control.policy !== T.ScrollBar.AlwaysOff
    interactive: true
    hoverEnabled: true
    padding: 2
    minimumSize: 0.12
    implicitWidth: control._vertical ? 12 : 120
    implicitHeight: control._vertical ? 120 : 12

    HoverHandler {
        cursorShape: control._scrollable ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    background: Rectangle {
        id: trackBg
        radius: 4
        color: control.AU.ThemeScope.colors.onSurface
        opacity: (control.showTrackOnHover && control._scrollable && (control.hovered || control.pressed))
            ? (control.AU.ThemeScope.effectiveDark ? 0.10 : 0.07)
            : 0.0

        Behavior on opacity {
            enabled: !AU.Theme.reduceMotion
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }
        }
    }

    contentItem: Item {
        id: thumbRoot
        implicitWidth: control._vertical ? 8 : 24
        implicitHeight: control._vertical ? 24 : 8
        visible: control._scrollable

        Rectangle {
            id: thumbPill
            objectName: "scrollBarThumb"
            x: control._vertical ? (thumbRoot.width - thumbPill.width) : 0
            y: control._vertical ? 0 : (thumbRoot.height - thumbPill.height)
            width: control._vertical
                ? (control.pressed ? 8 : (control.hovered ? 7 : 5))
                : thumbRoot.width
            height: control._vertical
                ? thumbRoot.height
                : (control.pressed ? 8 : (control.hovered ? 7 : 5))
            radius: Math.min(thumbPill.width, thumbPill.height) * 0.5
            color: control.pressed
                ? control._accentColor
                : (control.hovered
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline)
            opacity: control._shouldShow
                ? (control.pressed ? 0.92 : (control.hovered ? 0.72 : 0.46))
                : 0.0

            Behavior on width {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on height {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
