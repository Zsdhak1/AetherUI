pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

// Apple HIG keyboard-only outer focus ring (strictly bound to visualFocus / active).
Rectangle {
    id: root

    property bool active: false
    property int tone: AU.Tone.Primary
    property real gap: AU.Theme.metrics.focusRingGap
    property real ringWidth: AU.Theme.metrics.focusRingWidth
    property real targetRadius: AU.Theme.metrics.radiusSm

    anchors.fill: parent
    anchors.margins: -(root.gap + root.ringWidth)
    color: "transparent"
    radius: root.targetRadius + root.gap + root.ringWidth
    border.width: root.ringWidth
    border.color: root.tone === AU.Tone.Danger
        ? AU.ThemeScope.colors.danger
        : AU.ThemeScope.colors.primary
    opacity: root.active ? 1.0 : 0.0
    visible: opacity > 0.001
    z: 100

    Behavior on opacity {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: 120
            easing.type: Easing.OutCubic
        }
    }
}
