pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

// M3 State Layer adapted for Apple-inspired desktop precision:
// disables unbounded touch ripples on mouse clicks; uses crisp color-mixed opacity overlays.
Rectangle {
    id: root

    property bool hovered: false
    property bool pressed: false
    property bool dragged: false
    property bool selected: false
    property bool touchRippleEnabled: false
    property bool suppressHoverOnTouch: true
    property color stateColor: AU.ThemeScope.colors.onSurface

    readonly property bool _effectiveHovered: root.hovered && (!root.suppressHoverOnTouch || !AU.Theme.hoverSuppressed)

    readonly property real targetOpacity: {
        if (root.dragged)
            return 0.16
        if (root.pressed)
            return 0.12
        if (root._effectiveHovered)
            return 0.08
        if (root.selected)
            return 0.08
        return 0.0
    }

    anchors.fill: parent
    color: root.stateColor
    opacity: root.targetOpacity

    Behavior on opacity {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: root.pressed ? 60 : 120
            easing.type: Easing.OutCubic
        }
    }
}
