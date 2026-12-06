pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property int variant: AU.CardVariant.Filled
    property int elevation: -1
    property real cornerRadius: -1
    property bool interactive: false
    property bool selected: false
    property bool magneticHover: true
    property bool showSelectedIndicator: false
    property bool clipContent: false

    default property alias contentData: contentSlot.data
    readonly property bool springRunning: scaleSpring.running
        || magXSpring.running
        || magYSpring.running
        || selectBadgeSpring.running

    signal clicked()

    readonly property bool _isInteractive: control.interactive && control.enabled
    readonly property bool _isHovered: control._isInteractive && (control.hovered || cardHover.hovered)
    readonly property bool _isPressed: control._isInteractive && cardTap.pressed

    readonly property int _baseElev: control.elevation >= 0
        ? control.elevation
        : (control.variant === AU.CardVariant.Elevated ? 1 : 0)

    readonly property int _effElev: !control.enabled
        ? 0
        : (control._isPressed
            ? 0
            : (control._isHovered ? Math.min(4, control._baseElev + 1) : control._baseElev))

    readonly property color _bgColor: {
        switch (control.variant) {
        case AU.CardVariant.Elevated:
            return AU.ThemeScope.colors.surfaceContainerLow
        case AU.CardVariant.Outlined:
            return AU.ThemeScope.colors.surface
        case AU.CardVariant.Filled:
        default:
            return AU.ThemeScope.colors.surfaceContainerHighest
        }
    }

    readonly property real _borderWidth: control.selected
        ? 2
        : (control.variant === AU.CardVariant.Outlined ? AU.Theme.hairline : 0)

    readonly property color _borderColor: {
        if (control.selected)
            return control.enabled ? AU.ThemeScope.colors.primary : AU.ThemeScope.colors.outlineVariant
        if (control.variant === AU.CardVariant.Outlined)
            return control._isHovered ? AU.ThemeScope.colors.outline : AU.ThemeScope.colors.outlineVariant
        return "transparent"
    }

    readonly property bool _magActive: control._isHovered
        && !control._isPressed
        && control.magneticHover
        && !AU.Theme.reduceMotion
        && control.width > 1
        && control.height > 1

    readonly property real _magTargetX: control._magActive
        ? Math.max(-1.0, Math.min(1.0, (cardHover.point.position.x / control.width - 0.5) * 2.0)) * 3.0
        : 0.0
    readonly property real _magTargetY: control._magActive
        ? Math.max(-1.0, Math.min(1.0, (cardHover.point.position.y / control.height - 0.5) * 2.0)) * 2.0
        : 0.0

    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: control._isPressed ? 9500 : (control._isHovered ? 650 : 780)
        dampingRatio: control._isPressed ? 1.0 : (control._isHovered ? 0.72 : 0.64)
        targetValue: control._isPressed ? 0.974 : (control._isHovered ? 1.012 : 1.0)
    }

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: 280
        dampingRatio: 0.80
        targetValue: control._magTargetX
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: 280
        dampingRatio: 0.80
        targetValue: control._magTargetY
    }

    AU.SpringBehavior {
        id: selectBadgeSpring
        preset: "custom"
        stiffness: control.selected ? 750 : 1400
        dampingRatio: control.selected ? 0.56 : 1.0
        targetValue: (control.showSelectedIndicator && control.selected) ? 1.0 : 0.0
    }

    property real _travelY: control._isPressed ? 1.5 : (control._isHovered ? -2.5 : 0.0)
    Behavior on _travelY {
        enabled: !AU.Theme.reduceMotion
        NumberAnimation {
            duration: control._isPressed ? 35 : 180
            easing.type: Easing.OutCubic
        }
    }

    readonly property real _effScale: AU.Theme.reduceMotion
        ? (control._isPressed ? 0.974 : 1.0)
        : scaleSpring.value
    readonly property real _magX: AU.Theme.reduceMotion ? 0.0 : magXSpring.value
    readonly property real _magY: AU.Theme.reduceMotion ? 0.0 : magYSpring.value

    Connections {
        target: AU.Theme
        function onReduceMotionChanged() {
            if (AU.Theme.reduceMotion) {
                scaleSpring.snapTo(1.0)
                magXSpring.snapTo(0.0)
                magYSpring.snapTo(0.0)
                selectBadgeSpring.snapTo((control.showSelectedIndicator && control.selected) ? 1.0 : 0.0)
            }
        }
    }

    hoverEnabled: control.interactive
    activeFocusOnTab: control.interactive
    focusPolicy: control.interactive ? Qt.TabFocus : Qt.NoFocus
    padding: 14

    implicitWidth: Math.max(
        control.leftPadding + control.rightPadding,
        control.implicitContentWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.topPadding + control.bottomPadding,
        control.implicitContentHeight + control.topPadding + control.bottomPadding
    )

    Keys.onSpacePressed: (event) => {
        if (control.interactive && control.enabled) {
            control.clicked()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: (event) => {
        if (control.interactive && control.enabled) {
            control.clicked()
            event.accepted = true
        }
    }

    background: Item {
        id: bgRoot

        HoverHandler {
            id: cardHover
            enabled: control._isInteractive
            cursorShape: control._isInteractive ? Qt.PointingHandCursor : Qt.ArrowCursor
        }

        TapHandler {
            id: cardTap
            enabled: control._isInteractive
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: {
                if (control.interactive)
                    control.clicked()
            }
        }

        AU.ElevationShadow {
            id: cardShadow
            anchors.fill: bgRoot
            elevation: control._effElev
            radius: cardRect.radius
            transform: [
                Scale {
                    origin.x: bgRoot.width * 0.5
                    origin.y: bgRoot.height * 0.5
                    xScale: control._effScale
                    yScale: control._effScale
                },
                Translate {
                    x: control._magX * 0.55
                    y: control._magY * 0.55 + control._travelY
                }
            ]
        }

        Rectangle {
            id: cardRect
            anchors.fill: bgRoot
            radius: control.cornerRadius >= 0 ? control.cornerRadius : AU.ThemeScope.metrics.radiusMd
            color: control._bgColor
            border.width: control._borderWidth
            border.color: control._borderColor
            transform: [
                Scale {
                    origin.x: bgRoot.width * 0.5
                    origin.y: bgRoot.height * 0.5
                    xScale: control._effScale
                    yScale: control._effScale
                },
                Translate {
                    x: control._magX
                    y: control._magY + control._travelY
                }
            ]

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                id: selectionTint
                anchors.fill: cardRect
                radius: cardRect.radius
                color: AU.ThemeScope.colors.primary
                opacity: control.selected
                    ? (AU.ThemeScope.effectiveDark ? 0.09 : 0.06)
                    : 0.0

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Item {
                id: sheenClip
                anchors.fill: cardRect
                anchors.margins: Math.ceil(cardRect.radius * 0.30)
                clip: true

                Image {
                    id: cursorSheen
                    source: "qrc:/qt/qml/Aether/UI/assets/specular_glow.png"
                    width: Math.max(220, cardRect.width * 0.72)
                    height: cursorSheen.width
                    x: (cardHover.point.position.x - sheenClip.x) - cursorSheen.width * 0.5
                    y: (cardHover.point.position.y - sheenClip.y) - cursorSheen.height * 0.5
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    opacity: control._isHovered && !control._isPressed && !AU.Theme.reduceMotion
                        ? (AU.ThemeScope.effectiveDark ? 0.14 : 0.09)
                        : 0.0

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation {
                            duration: 160
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            Rectangle {
                id: pressScrim
                anchors.fill: cardRect
                radius: cardRect.radius
                color: AU.ThemeScope.colors.scrim
                opacity: control._isPressed
                    ? (AU.ThemeScope.effectiveDark ? 0.14 : 0.06)
                    : 0.0

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: 60
                        easing.type: Easing.OutCubic
                    }
                }
            }

            AU.StateLayer {
                visible: control._isInteractive
                hovered: control._isHovered
                pressed: false
                selected: false
                radius: cardRect.radius
                stateColor: AU.ThemeScope.colors.onSurface
            }

            AU.FocusRing {
                active: control.interactive && control.visualFocus
                targetRadius: cardRect.radius
                gap: AU.ThemeScope.metrics.focusRingGap
                ringWidth: AU.ThemeScope.metrics.focusRingWidth
            }

            Rectangle {
                id: selectBadge
                readonly property real _v: AU.Theme.reduceMotion
                    ? ((control.showSelectedIndicator && control.selected) ? 1.0 : 0.0)
                    : Math.max(0.0, selectBadgeSpring.value)

                anchors.top: cardRect.top
                anchors.right: cardRect.right
                anchors.topMargin: 10
                anchors.rightMargin: 10
                width: 20
                height: 20
                radius: 10
                color: AU.ThemeScope.colors.primary
                visible: selectBadge._v > 0.01
                opacity: Math.min(1.0, selectBadge._v * 1.4)
                scale: 0.4 + 0.6 * selectBadge._v

                AU.Icon {
                    anchors.centerIn: selectBadge
                    name: AU.IconName.Check
                    size: 13
                    color: AU.ThemeScope.colors.onPrimary
                }
            }
        }
    }

    contentItem: Item {
        id: contentSlot
        clip: control.clipContent
        readonly property real _singleChildW: contentSlot.children.length === 1
            ? contentSlot.children[0].implicitWidth
            : 0
        readonly property real _singleChildH: contentSlot.children.length === 1
            ? contentSlot.children[0].implicitHeight
            : 0
        implicitWidth: Math.max(contentSlot.childrenRect.width, contentSlot._singleChildW)
        implicitHeight: Math.max(contentSlot.childrenRect.height, contentSlot._singleChildH)

        transform: [
            Scale {
                origin.x: control.width * 0.5 - contentSlot.x
                origin.y: control.height * 0.5 - contentSlot.y
                xScale: control._effScale
                yScale: control._effScale
            },
            Translate {
                x: control._magX * 1.32
                y: control._magY * 1.32 + control._travelY
            }
        ]
    }
}
