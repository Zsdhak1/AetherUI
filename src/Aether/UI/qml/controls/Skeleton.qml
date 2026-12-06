pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root
    objectName: "skeleton"

    property int variant: AU.SkeletonVariant.Text
    property int lines: 3
    property bool active: true
    property real lineHeight: 14
    property real lineSpacing: 10
    property real circleSize: 40
    property real cornerRadius: root.AU.ThemeScope.metrics.radiusSm

    property real _pulse: 0.0

    readonly property bool _animating: root.active
        && root.visible
        && !AU.Theme.reduceMotion
        && !AU.Theme.simulateSoftwareFallback
        && root.AU.ViewportActivity.active

    readonly property real _effPulse: root._animating ? root._pulse : 0.0

    readonly property color _baseColor: root.AU.ThemeScope.effectiveDark
        ? root.AU.ThemeScope.colors.surfaceContainerHigh
        : root.AU.ThemeScope.colors.surfaceContainerHighest

    readonly property color _highlightColor: root.AU.ThemeScope.effectiveDark
        ? root.AU.ThemeScope.colors.surfaceContainerHighest
        : root.AU.ThemeScope.colors.surfaceContainerLow

    readonly property int _lineCount: Math.max(1, root.lines)

    SequentialAnimation {
        id: pulseAnim
        running: root._animating
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "_pulse"
            from: 0.0
            to: 1.0
            duration: 720
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            target: root
            property: "_pulse"
            from: 1.0
            to: 0.0
            duration: 720
            easing.type: Easing.InOutSine
        }
    }

    on_AnimatingChanged: {
        if (!root._animating)
            root._pulse = 0.0
    }

    implicitWidth: {
        if (root.variant === AU.SkeletonVariant.Circle)
            return root.circleSize
        if (root.variant === AU.SkeletonVariant.Rect)
            return 160
        return 220
    }

    implicitHeight: {
        if (root.variant === AU.SkeletonVariant.Circle)
            return root.circleSize
        if (root.variant === AU.SkeletonVariant.Rect)
            return 96
        return root._lineCount * root.lineHeight + Math.max(0, root._lineCount - 1) * root.lineSpacing
    }

    Rectangle {
        id: circleShape
        objectName: "skeletonCircle"
        visible: root.variant === AU.SkeletonVariant.Circle
        width: root.circleSize
        height: root.circleSize
        anchors.centerIn: root
        radius: root.circleSize * 0.5
        color: root._baseColor
        antialiasing: true

        Rectangle {
            anchors.fill: circleShape
            radius: circleShape.radius
            color: root._highlightColor
            opacity: root._effPulse
            visible: opacity > 0.005
            antialiasing: true
        }
    }

    Rectangle {
        id: rectShape
        objectName: "skeletonRect"
        visible: root.variant === AU.SkeletonVariant.Rect
        anchors.fill: root
        radius: root.cornerRadius
        color: root._baseColor
        antialiasing: true

        Rectangle {
            anchors.fill: rectShape
            radius: rectShape.radius
            color: root._highlightColor
            opacity: root._effPulse
            visible: opacity > 0.005
            antialiasing: true
        }
    }

    Column {
        id: textColumn
        objectName: "skeletonText"
        visible: root.variant === AU.SkeletonVariant.Text
        anchors.left: root.left
        anchors.right: root.right
        anchors.verticalCenter: root.verticalCenter
        spacing: root.lineSpacing

        Repeater {
            model: root.variant === AU.SkeletonVariant.Text ? root._lineCount : 0

            Rectangle {
                id: lineBar
                required property int index
                readonly property bool _isTrailingShort: root._lineCount > 1 && index === (root._lineCount - 1)
                width: _isTrailingShort ? Math.round(textColumn.width * 0.68) : textColumn.width
                height: root.lineHeight
                radius: Math.min(root.cornerRadius, root.lineHeight * 0.5)
                color: root._baseColor
                antialiasing: true

                Rectangle {
                    anchors.fill: lineBar
                    radius: lineBar.radius
                    color: root._highlightColor
                    opacity: root._effPulse
                    visible: opacity > 0.005
                    antialiasing: true
                }
            }
        }
    }
}
