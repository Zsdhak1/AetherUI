pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string title: ""
    property string message: ""
    property int tone: AU.Tone.Info
    property int iconName: AU.IconName.None
    property string actionText: ""
    property bool closable: true
    property bool elevated: false

    property bool open: true
    property string timestamp: ""
    property bool compact: false
    property bool showAccentBar: true
    property bool swipeToDismiss: true
    property int duration: 0
    property bool pauseOnHover: true
    property bool showProgressBar: true
    property int enterDirection: -1

    readonly property real remainingFraction: control.duration > 0
        ? Math.max(0.0, Math.min(1.0, 1.0 - control._elapsedMs / control.duration))
        : 1.0
    readonly property bool springRunning: openSpring.running || swipeSpring.running || iconSpring.running

    signal actionTriggered()
    signal closed()
    signal dismissed()

    function restartTimer(): void {
        control._elapsedMs = 0.0
    }

    function dismiss(): void {
        if (control._internallyDismissed)
            return
        control._internallyDismissed = true
        if (!control._closedEmitted) {
            control._closedEmitted = true
            control.closed()
        }
    }

    property bool _internallyDismissed: false
    property bool _closedEmitted: false
    property bool _dismissedEmitted: false
    property bool _dragging: false
    property bool _swipeDismissing: false
    property real _dragRawX: 0.0
    property real _elapsedMs: 0.0

    readonly property bool _effectiveOpen: control.open && !control._internallyDismissed
    readonly property bool _hovered: bannerHover.hovered
    readonly property bool _timerPaused: (control.pauseOnHover && control._hovered) || control._dragging
    readonly property real _dragMappedX: control._dragRawX >= 0.0
        ? control._dragRawX
        : -26.0 * (1.0 - Math.exp(control._dragRawX / 55.0))
    readonly property real _naturalHeight: Math.max(
        control.compact ? 42 : 56,
        control.implicitContentHeight + control.topPadding + control.bottomPadding
    )

    readonly property int _effectiveIcon: {
        if (control.iconName !== AU.IconName.None)
            return control.iconName
        switch (control.tone) {
        case AU.Tone.Info:
            return AU.IconName.Info
        case AU.Tone.Success:
            return AU.IconName.CheckCircle
        case AU.Tone.Warning:
            return AU.IconName.Warning
        case AU.Tone.Danger:
            return AU.IconName.Error
        case AU.Tone.Primary:
        case AU.Tone.Neutral:
        default:
            return AU.IconName.Notifications
        }
    }

    readonly property color _containerBg: {
        switch (control.tone) {
        case AU.Tone.Info:
            return AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Primary:
            return AU.ThemeScope.colors.primaryContainer
        case AU.Tone.Neutral:
        default:
            return AU.ThemeScope.colors.inverseSurface
        }
    }

    readonly property color _containerFg: {
        switch (control.tone) {
        case AU.Tone.Info:
            return AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Primary:
            return AU.ThemeScope.colors.onPrimaryContainer
        case AU.Tone.Neutral:
        default:
            return AU.ThemeScope.colors.inverseOnSurface
        }
    }

    readonly property color _accentColor: {
        switch (control.tone) {
        case AU.Tone.Info:
            return AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return AU.ThemeScope.colors.danger
        case AU.Tone.Primary:
            return AU.ThemeScope.colors.primary
        case AU.Tone.Neutral:
        default:
            return AU.ThemeScope.colors.inversePrimary
        }
    }

    AU.SpringBehavior {
        id: openSpring
        preset: "custom"
        stiffness: control._effectiveOpen ? 520 : 920
        dampingRatio: control._effectiveOpen ? 0.72 : 0.98
        targetValue: control._effectiveOpen ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: iconSpring
        preset: "custom"
        stiffness: 680
        dampingRatio: 0.54
        targetValue: control._effectiveOpen ? 1.0 : 0.55
    }

    AU.SpringBehavior {
        id: swipeSpring
        preset: "custom"
        stiffness: 700
        dampingRatio: 0.68
        targetValue: control._swipeDismissing
            ? Math.max(240, control.width * 0.55)
            : (control._dragging ? control._dragMappedX : 0.0)
    }

    readonly property real _openVal: AU.Theme.reduceMotion
        ? (control._effectiveOpen ? 1.0 : 0.0)
        : openSpring.value
    readonly property real _openClamped: Math.max(0.0, Math.min(1.0, control._openVal))
    readonly property real _swipeX: control._dragging
        ? control._dragMappedX
        : (AU.Theme.reduceMotion ? (control._swipeDismissing ? 120.0 : 0.0) : swipeSpring.value)
    readonly property real _swipeFade: control._swipeX > 0.0
        ? Math.max(0.15, 1.0 - (control._swipeX / Math.max(180.0, control.width * 0.55)) * 0.85)
        : 1.0
    readonly property real _hoverY: (control._hovered && !control._dragging && control._effectiveOpen)
        ? (control.elevated ? -1.5 : -0.5)
        : 0.0
    property real _smoothHoverY: control._hoverY
    Behavior on _smoothHoverY {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    readonly property real _visualY: (1.0 - control._openVal) * (control.enterDirection * 14.0) + control._smoothHoverY
    readonly property real _visualScale: 0.94 + 0.06 * control._openVal
    readonly property real _visualOpacity: (control._effectiveOpen
        ? Math.min(1.0, control._openClamped * 1.25)
        : Math.pow(control._openClamped, 1.6)) * control._swipeFade
    readonly property real _swipeRotation: control._swipeX > 0.0
        ? Math.min(2.6, control._swipeX * 0.011)
        : Math.max(-0.8, control._swipeX * 0.015)

    onOpenChanged: {
        if (control.open) {
            control._internallyDismissed = false
            control._closedEmitted = false
            control._dismissedEmitted = false
            control._swipeDismissing = false
            control._dragging = false
            control._dragRawX = 0.0
            control._elapsedMs = 0.0
            swipeSpring.snapTo(0.0)
            if (!AU.Theme.reduceMotion) {
                iconSpring.snapTo(0.55)
                iconSpring.solver.target = 1.0
            }
        }
    }

    on_EffectiveOpenChanged: {
        if (!control._effectiveOpen && AU.Theme.reduceMotion && !control._dismissedEmitted) {
            control._dismissedEmitted = true
            control.dismissed()
        }
    }

    Connections {
        target: openSpring
        function onValueChanged() {
            if (!control._effectiveOpen && !control._dismissedEmitted && openSpring.value <= 0.008) {
                control._dismissedEmitted = true
                control.dismissed()
            }
        }
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged() {
            if (AU.Theme.reduceMotion) {
                openSpring.snapTo(control._effectiveOpen ? 1.0 : 0.0)
                iconSpring.snapTo(control._effectiveOpen ? 1.0 : 0.55)
                swipeSpring.snapTo(0.0)
            }
        }
    }

    FrameAnimation {
        id: countdownTicker
        running: control.duration > 0 && control._effectiveOpen && control.visible && !control._timerPaused
        onTriggered: {
            control._elapsedMs += frameTime * 1000.0
            if (control._elapsedMs >= control.duration) {
                control._elapsedMs = control.duration
                control.dismiss()
            }
        }
    }

    visible: control._effectiveOpen || control._openClamped > 0.005
    leftPadding: control.showAccentBar ? 16 : 14
    rightPadding: 10
    topPadding: control.compact ? 8 : 11
    bottomPadding: control.compact ? 8 : 11
    implicitWidth: Math.max(260, control.implicitContentWidth + control.leftPadding + control.rightPadding)
    implicitHeight: control._naturalHeight * control._openClamped

    HoverHandler {
        id: bannerHover
    }

    MouseArea {
        id: swipeArea
        anchors.fill: control
        z: 1
        enabled: control.closable && control.swipeToDismiss && control._effectiveOpen
        cursorShape: control._dragging ? Qt.ClosedHandCursor : Qt.ArrowCursor

        property real pressX: 0.0
        property real pressY: 0.0
        property real lastX: 0.0
        property double lastTimeMs: 0.0
        property real velX: 0.0
        property bool lockedHorizontal: false

        onPressed: function(mouse) {
            swipeArea.pressX = mouse.x
            swipeArea.pressY = mouse.y
            swipeArea.lastX = mouse.x
            swipeArea.lastTimeMs = Date.now()
            swipeArea.velX = 0.0
            swipeArea.lockedHorizontal = false
        }

        onPositionChanged: function(mouse) {
            if (!swipeArea.pressed)
                return
            const dx = mouse.x - swipeArea.pressX
            const dy = mouse.y - swipeArea.pressY
            if (!swipeArea.lockedHorizontal) {
                if (Math.abs(dx) > 4 && Math.abs(dx) >= Math.abs(dy) * 0.75) {
                    swipeArea.lockedHorizontal = true
                    swipeArea.preventStealing = true
                    control._dragging = true
                }
            }
            if (swipeArea.lockedHorizontal) {
                const now = Date.now()
                const dt = Math.max(1.0, now - swipeArea.lastTimeMs)
                const instantVx = (mouse.x - swipeArea.lastX) * 1000.0 / dt
                swipeArea.velX = swipeArea.velX * 0.4 + instantVx * 0.6
                swipeArea.lastX = mouse.x
                swipeArea.lastTimeMs = now
                control._dragRawX = dx
                swipeSpring.snapTo(control._dragMappedX)
            }
        }

        onReleased: {
            const wasLocked = swipeArea.lockedHorizontal
            const rawDx = control._dragRawX
            const vx = swipeArea.velX
            swipeArea.lockedHorizontal = false
            swipeArea.preventStealing = false
            control._dragging = false
            const threshold = Math.min(100.0, control.width * 0.28)
            if (wasLocked && (rawDx > threshold || (rawDx > 36.0 && vx > 450.0))) {
                control._swipeDismissing = true
                control.dismiss()
            } else {
                control._dragRawX = 0.0
            }
        }

        onCanceled: {
            swipeArea.lockedHorizontal = false
            swipeArea.preventStealing = false
            control._dragging = false
            control._dragRawX = 0.0
        }
    }

    background: Item {
        id: bgRoot
        z: 0
        opacity: control._visualOpacity
        transform: [
            Scale {
                origin.x: bgRoot.width * 0.5
                origin.y: bgRoot.height * 0.5
                xScale: control._visualScale
                yScale: control._visualScale
            },
            Rotation {
                origin.x: bgRoot.width * 0.5
                origin.y: bgRoot.height * 0.5
                angle: control._swipeRotation
            },
            Translate {
                x: control._swipeX
                y: control._visualY
            }
        ]

        AU.ElevationShadow {
            anchors.fill: bgRect
            elevation: control.elevated ? (control._hovered ? 3 : 2) : (control._hovered ? 1 : 0)
            radius: bgRect.radius
        }

        Rectangle {
            id: bgRect
            anchors.fill: bgRoot
            radius: AU.ThemeScope.metrics.radiusMd
            color: control._containerBg

            Item {
                id: sheenClip
                anchors.fill: bgRect
                clip: true

                Image {
                    id: cursorSheen
                    source: "qrc:/qt/qml/Aether/UI/assets/specular_glow.png"
                    width: Math.max(220, bgRect.width * 0.65)
                    height: cursorSheen.width
                    x: bannerHover.point.position.x - cursorSheen.width * 0.5
                    y: bannerHover.point.position.y - cursorSheen.height * 0.5
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: control._hovered && !AU.Theme.reduceMotion
                        ? (AU.ThemeScope.effectiveDark ? (control.elevated ? 0.14 : 0.09) : (control.elevated ? 0.10 : 0.06))
                        : 0.0

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation {
                            duration: 160
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Rectangle {
                    id: accentBar
                    visible: control.showAccentBar
                    x: 5
                    y: 8
                    width: 3
                    height: Math.max(0, bgRect.height - 16)
                    radius: 1.5
                    color: control._accentColor
                    opacity: control.tone === AU.Tone.Neutral ? 0.55 : 0.92
                }

                Rectangle {
                    id: countdownBar
                    visible: control.duration > 0 && control.showProgressBar
                    anchors.left: sheenClip.left
                    anchors.leftMargin: 8
                    anchors.bottom: sheenClip.bottom
                    anchors.bottomMargin: 2.5
                    width: Math.max(0, (bgRect.width - 16) * control.remainingFraction)
                    height: 2.5
                    radius: 1.25
                    color: control._accentColor
                    opacity: control._timerPaused ? 0.95 : 0.72

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation {
                            duration: 140
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            Rectangle {
                id: borderOverlay
                anchors.fill: bgRect
                radius: bgRect.radius
                color: "transparent"
                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                border.color: control._accentColor
                opacity: control.tone === AU.Tone.Neutral
                    ? (control._hovered ? 1.0 : 0.8)
                    : (control._hovered ? 0.56 : 0.34)

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: 140
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    contentItem: RowLayout {
        id: contentRow
        z: 2
        spacing: 11
        opacity: control._visualOpacity
        transform: [
            Scale {
                origin.x: control.width * 0.5 - contentRow.x
                origin.y: control.height * 0.5 - contentRow.y
                xScale: control._visualScale
                yScale: control._visualScale
            },
            Rotation {
                origin.x: control.width * 0.5 - contentRow.x
                origin.y: control.height * 0.5 - contentRow.y
                angle: control._swipeRotation
            },
            Translate {
                x: control._swipeX
                y: control._visualY
            }
        ]

        Rectangle {
            id: iconWell
            visible: control._effectiveIcon !== AU.IconName.None
            implicitWidth: control.compact ? 26 : 32
            implicitHeight: control.compact ? 26 : 32
            radius: control.compact ? 8 : 10
            color: AU.Theme.withAlpha(control._accentColor, AU.ThemeScope.effectiveDark ? 0.18 : 0.14)
            border.width: 0
            scale: AU.Theme.reduceMotion ? 1.0 : iconSpring.value
            Layout.alignment: (control.title.length > 0 && control.message.length > 0)
                ? Qt.AlignTop
                : Qt.AlignVCenter

            AU.Icon {
                id: leadingIcon
                anchors.centerIn: parent
                name: control._effectiveIcon
                filled: true
                size: control.compact ? 16 : 18
                color: control.tone === AU.Tone.Neutral
                    ? control._containerFg
                    : control._accentColor
            }
        }

        ColumnLayout {
            id: textColumn
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                visible: control.title.length > 0
                Layout.fillWidth: true
                spacing: 8

                AU.Text {
                    id: titleTxt
                    text: control.title
                    typescale: "titleSmall"
                    color: control._containerFg
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                AU.Text {
                    id: timeTxt
                    visible: control.timestamp.length > 0
                    text: control.timestamp
                    typescale: "labelSmall"
                    tabularNumbers: true
                    color: control._containerFg
                    opacity: 0.65
                }
            }

            AU.Text {
                id: messageTxt
                visible: control.message.length > 0
                text: control.message
                typescale: "bodySmall"
                color: control._containerFg
                opacity: control.title.length > 0 ? 0.88 : 1.0
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        AU.Button {
            id: actionBtn
            visible: control.actionText.length > 0
            variant: control.elevated ? AU.ButtonVariant.Outlined : AU.ButtonVariant.Text
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            AU.ThemeScope.colorMode: control.tone === AU.Tone.Neutral
                ? (control.AU.ThemeScope.effectiveDark ? AU.ThemeMode.Light : AU.ThemeMode.Dark)
                : control.AU.ThemeScope.colorMode
            controlSize: AU.ControlSize.Small
            text: control.actionText
            Layout.alignment: Qt.AlignVCenter
            onClicked: control.actionTriggered()
        }

        AU.IconButton {
            id: closeBtn
            visible: control.closable
            iconName: AU.IconName.Close
            controlSize: AU.ControlSize.Small
            variant: AU.ButtonVariant.Text
            tone: control.tone
            AU.ThemeScope.colorMode: control.tone === AU.Tone.Neutral
                ? (control.AU.ThemeScope.effectiveDark ? AU.ThemeMode.Light : AU.ThemeMode.Dark)
                : control.AU.ThemeScope.colorMode
            Layout.alignment: Qt.AlignVCenter
            onClicked: {
                if (!control._closedEmitted) {
                    control._closedEmitted = true
                    control.closed()
                }
            }
        }
    }
}
