pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root

    property int count: 0
    property int maxCount: 99
    property string text: ""
    property bool dot: false
    property bool showZero: false
    property int tone: AU.Tone.Danger
    property bool bordered: true
    property bool pulse: false
    property real followOffsetX: 0.0
    property real followOffsetY: 0.0
    property real followScale: 1.0

    property bool _initialized: false
    property int _prevCount: 0
    property string _prevText: ""

    readonly property bool _shouldShow: root.dot || root.text.length > 0 || root.count > 0 || root.showZero

    readonly property string _displayText: root.text.length > 0
        ? root.text
        : (root.count > root.maxCount ? (root.maxCount + "+") : String(root.count))

    readonly property color _bgColor: {
        switch (root.tone) {
        case AU.Tone.Primary:
            return AU.ThemeScope.colors.primary
        case AU.Tone.Info:
            return AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return AU.ThemeScope.colors.warning
        case AU.Tone.Neutral:
            return AU.ThemeScope.colors.inverseSurface
        case AU.Tone.Danger:
        default:
            return AU.ThemeScope.colors.danger
        }
    }

    readonly property color _fgColor: {
        switch (root.tone) {
        case AU.Tone.Primary:
            return AU.ThemeScope.colors.onPrimary
        case AU.Tone.Info:
            return AU.ThemeScope.colors.onInfo
        case AU.Tone.Success:
            return AU.ThemeScope.colors.onSuccess
        case AU.Tone.Warning:
            return AU.ThemeScope.colors.onWarning
        case AU.Tone.Neutral:
            return AU.ThemeScope.colors.inverseOnSurface
        case AU.Tone.Danger:
        default:
            return AU.ThemeScope.colors.onDanger
        }
    }

    // Apple pop-in / pop-out spring (bouncy overshoot on appear, crisp collapse on hide)
    AU.SpringBehavior {
        id: appearSpring
        preset: "custom"
        stiffness: root._shouldShow ? 950.0 : 1800.0
        dampingRatio: root._shouldShow ? 0.56 : 1.0
        targetValue: root._shouldShow ? 1.0 : 0.0
    }

    // Count / text update elastic heartbeat kick
    AU.SpringBehavior {
        id: bumpSpring
        preset: "custom"
        stiffness: 850.0
        dampingRatio: 0.54
        targetValue: 1.0
    }

    Component.onCompleted: {
        root._prevCount = root.count
        root._prevText = root.text
        root._initialized = true
    }

    onCountChanged: {
        if (root._initialized && !AU.Theme.reduceMotion && root._shouldShow && root.count !== root._prevCount) {
            const kick = root.count > root._prevCount ? 1.24 : 1.12
            bumpSpring.snapTo(kick)
            bumpSpring.solver.target = 1.0
        }
        root._prevCount = root.count
    }

    onTextChanged: {
        if (root._initialized && !AU.Theme.reduceMotion && root._shouldShow
                && root.text.length > 0 && root.text !== root._prevText) {
            bumpSpring.snapTo(1.20)
            bumpSpring.solver.target = 1.0
        }
        root._prevText = root.text
    }

    visible: root._shouldShow || (!AU.Theme.reduceMotion && appearSpring.value > 0.02)
    implicitWidth: root.dot ? 6 : Math.max(16, labelTxt.implicitWidth + 8)
    implicitHeight: root.dot ? 6 : 16

    Behavior on implicitWidth {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Behavior on implicitHeight {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    // Live breathing pulse halo for dot status badges
    Rectangle {
        id: pulseHalo
        anchors.centerIn: badgeRect
        width: badgeRect.width
        height: badgeRect.height
        radius: width * 0.5
        color: root._bgColor
        visible: root.dot && root.pulse && root.visible && !AU.Theme.reduceMotion
        opacity: 0.0
        scale: 1.0
        transform: Translate {
            x: root.followOffsetX
            y: root.followOffsetY
        }

        ParallelAnimation {
            running: pulseHalo.visible && root.AU.ViewportActivity.active
            loops: Animation.Infinite

            NumberAnimation {
                target: pulseHalo
                property: "scale"
                from: 1.0
                to: 2.35
                duration: 1500
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: pulseHalo
                property: "opacity"
                from: 0.55
                to: 0.0
                duration: 1500
                easing.type: Easing.OutCubic
            }
        }
    }

    Rectangle {
        id: badgeRect
        anchors.fill: root
        radius: root.dot ? 3 : height * 0.5
        color: root._bgColor
        border.width: root.bordered ? 1.5 : 0
        border.color: root.bordered ? AU.ThemeScope.colors.surface : "transparent"
        scale: Math.max(0.0, appearSpring.value) * bumpSpring.value * root.followScale
        opacity: Math.max(0.0, Math.min(1.0, appearSpring.value * 1.4))
        transform: Translate {
            x: root.followOffsetX
            y: root.followOffsetY
        }

        AU.Text {
            id: labelTxt
            anchors.centerIn: badgeRect
            visible: !root.dot
            text: root._displayText
            typescale: "labelSmall"
            tabularNumbers: true
            color: root._fgColor
        }
    }
}
