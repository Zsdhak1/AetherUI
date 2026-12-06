pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root

    property real minTouchSize: 0
    property bool expandHitTarget: true
    property bool hoverEnabled: true
    property int cursorShape: Qt.PointingHandCursor
    property int hapticStyle: -1
    property bool debugOutline: false

    readonly property real effectiveMinSize: root.minTouchSize > 0
        ? root.minTouchSize
        : root.AU.ThemeScope.metrics.touchTargetMin
    readonly property real hitWidth: root.expandHitTarget
        ? Math.max(root.width, root.effectiveMinSize)
        : root.width
    readonly property real hitHeight: root.expandHitTarget
        ? Math.max(root.height, root.effectiveMinSize)
        : root.height

    readonly property bool hovered: root.enabled && root.hoverEnabled && !AU.Theme.hoverSuppressed && hitHover.hovered
    readonly property bool pressed: root.enabled && hitTap.pressed
    readonly property bool containsPress: root.pressed

    signal clicked()
    signal pressAndHold()

    implicitWidth: root.effectiveMinSize
    implicitHeight: root.effectiveMinSize

    Item {
        id: hitZone
        anchors.centerIn: parent
        width: root.hitWidth
        height: root.hitHeight
        z: 10

        Rectangle {
            anchors.fill: parent
            visible: root.debugOutline
            radius: Math.min(root.AU.ThemeScope.metrics.radiusSm, Math.min(width, height) * 0.5)
            color: AU.Theme.withAlpha(root.AU.ThemeScope.colors.primary, 0.12)
            border.width: AU.Theme.hairline
            border.color: AU.Theme.withAlpha(root.AU.ThemeScope.colors.primary, 0.72)
        }

        HoverHandler {
            id: hitHover
            enabled: root.enabled && root.hoverEnabled
            cursorShape: root.enabled ? root.cursorShape : Qt.ArrowCursor
        }

        TapHandler {
            id: hitTap
            enabled: root.enabled
            onPressedChanged: {
                if (hitTap.pressed && root.hapticStyle >= 0) {
                    AU.Haptics.trigger(root.hapticStyle)
                }
            }
            onTapped: root.clicked()
            onLongPressed: root.pressAndHold()
        }
    }
}
