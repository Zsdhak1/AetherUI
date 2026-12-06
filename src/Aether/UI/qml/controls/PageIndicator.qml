pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: control

    property int count: 0
    property int currentIndex: 0
    property bool interactive: true
    property bool showBackgroundPill: false
    property real dotSize: 7
    property real activeDotWidth: 22
    property real spacing: 6

    readonly property bool springRunning: false

    signal pageSelected(int index)

    implicitWidth: Math.max(24, dotsRow.implicitWidth + (control.showBackgroundPill ? 16 : 0))
    implicitHeight: 24

    Rectangle {
        visible: control.showBackgroundPill && control.count > 0
        anchors.fill: control
        radius: height * 0.5
        color: AU.Theme.withAlpha(
            control.AU.ThemeScope.colors.surfaceContainerHigh,
            AU.Theme.reduceTransparency ? 1.0 : 0.88
        )
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: control.AU.ThemeScope.colors.outlineVariant
    }

    Row {
        id: dotsRow
        anchors.centerIn: control
        spacing: control.spacing

        Repeater {
            model: Math.max(0, control.count)

            Item {
                id: dotWrap
                required property int index
                readonly property bool active: dotWrap.index === control.currentIndex

                objectName: "pageIndicatorDot_" + dotWrap.index
                width: Math.max(16, dotPill.width + 4)
                height: 22

                AU.StateLayer {
                    hovered: dotMouse.containsMouse && control.interactive
                    pressed: dotMouse.pressed && control.interactive
                    radius: dotWrap.height * 0.5
                    stateColor: control.AU.ThemeScope.colors.primary
                }

                Rectangle {
                    id: dotPill
                    anchors.centerIn: dotWrap
                    width: dotWrap.active ? control.activeDotWidth : control.dotSize
                    height: control.dotSize
                    radius: control.dotSize * 0.5
                    color: dotWrap.active
                        ? control.AU.ThemeScope.colors.primary
                        : control.AU.ThemeScope.colors.outlineVariant

                    Behavior on width {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }

                    Behavior on color {
                        enabled: !AU.Theme.reduceMotion
                        ColorAnimation { duration: 160 }
                    }
                }

                MouseArea {
                    id: dotMouse
                    anchors.fill: dotWrap
                    enabled: control.interactive
                    hoverEnabled: true
                    cursorShape: control.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        control.currentIndex = dotWrap.index
                        control.pageSelected(dotWrap.index)
                    }
                }
            }
        }
    }
}
