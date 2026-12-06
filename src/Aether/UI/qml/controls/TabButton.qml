pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.TabButton {
    id: control

    property int iconName: AU.IconName.None
    property bool iconFilled: false
    property int badgeCount: 0
    property int badgeTone: AU.Tone.Primary
    property bool badgeDot: false
    property bool closable: false
    property bool modified: false
    property int tone: AU.Tone.Primary

    signal closeRequested()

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

    property color _fgColor: !control.enabled
        ? control.AU.ThemeScope.colors.outline
        : (control.checked
            ? control._accentColor
            : (tabHover.hovered
                ? control.AU.ThemeScope.colors.onSurface
                : control.AU.ThemeScope.colors.onSurfaceVariant))

    readonly property bool _showCloseIcon: control.closable
        && (!control.modified || tabHover.hovered || closeHover.hovered)

    Behavior on _fgColor {
        enabled: !AU.Theme.reduceMotion
        ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
    }

    implicitHeight: Math.max(34, control.AU.ThemeScope.metrics.controlHeight + 2)
    implicitWidth: Math.max(64, innerRow.implicitWidth + control.leftPadding + control.rightPadding)
    padding: 0
    leftPadding: 12
    rightPadding: 12
    hoverEnabled: true
    activeFocusOnTab: true

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: 700
        dampingRatio: 0.64
        targetValue: control.enabled
            ? (control.down ? (control.checked ? 1.045 : 0.955) : 1.0)
            : 1.0
    }

    HoverHandler {
        id: tabHover
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        acceptedButtons: Qt.MiddleButton
        enabled: control.enabled && control.closable
        onTapped: control.closeRequested()
    }

    readonly property T.TabBar _ownerBar: control.T.TabBar.tabBar

    background: Item {
        id: bgRoot

        AU.StateLayer {
            hovered: control.enabled && control._ownerBar === null && tabHover.hovered
            pressed: control.enabled && control.down && !control.checked && control._ownerBar === null
            selected: false
            radius: control.AU.ThemeScope.metrics.radiusSm
            stateColor: control.checked
                ? control._accentColor
                : control.AU.ThemeScope.colors.onSurface
        }

        AU.FocusRing {
            active: control.visualFocus
            tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
            targetRadius: control.AU.ThemeScope.metrics.radiusSm
            gap: 1
        }
    }

    contentItem: Item {
        id: contentWrap
        implicitWidth: innerRow.implicitWidth
        implicitHeight: innerRow.implicitHeight

        RowLayout {
            id: innerRow
            anchors.centerIn: contentWrap
            width: Math.min(innerRow.implicitWidth, contentWrap.width)
            height: contentWrap.height
            spacing: 6
            scale: pressSpring.value
            opacity: (!control.checked && control.down && control.enabled) ? 0.80 : 1.0
            transformOrigin: Item.Center

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: control.down ? 45 : 120; easing.type: Easing.OutCubic }
            }

            AU.Icon {
                visible: control.iconName !== AU.IconName.None
                Layout.alignment: Qt.AlignVCenter
                name: control.iconName
                size: 16
                filled: control.iconFilled || control.checked
                color: control._fgColor
            }

            AU.Text {
                visible: control.text.length > 0
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
                text: control.text
                typescale: "labelLarge"
                font.weight: control.checked ? Font.DemiBold : Font.Medium
                color: control._fgColor
                elide: Text.ElideRight
            }

            AU.Badge {
                visible: control.badgeCount > 0 || control.badgeDot
                Layout.alignment: Qt.AlignVCenter
                count: control.badgeCount
                dot: control.badgeDot && control.badgeCount <= 0
                tone: control.badgeTone
                bordered: false
            }

            Item {
                id: closeArea
                objectName: "tabCloseButton"
                visible: control.closable || control.modified
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                implicitWidth: 18
                implicitHeight: 18

                Rectangle {
                    id: closeBg
                    anchors.fill: closeArea
                    radius: control.AU.ThemeScope.metrics.radiusXs
                    color: "transparent"

                    Rectangle {
                        anchors.fill: closeBg
                        radius: closeBg.radius
                        color: control.AU.ThemeScope.colors.danger
                        opacity: (control.closable && closeHover.hovered && control.enabled) ? 0.14 : 0.0
                    }

                    AU.StateLayer {
                        hovered: control.enabled && closeHover.hovered
                        pressed: control.enabled && closeTap.pressed
                        radius: closeBg.radius
                        stateColor: control.AU.ThemeScope.colors.danger
                    }
                }

                Rectangle {
                    id: modifiedDot
                    objectName: "tabModifiedDot"
                    visible: control.modified && !control._showCloseIcon
                    anchors.centerIn: closeArea
                    width: 6
                    height: 6
                    radius: 3
                    color: control._accentColor
                }

                AU.Icon {
                    visible: control._showCloseIcon
                    anchors.centerIn: closeArea
                    name: AU.IconName.Close
                    size: 14
                    color: !control.enabled
                        ? control.AU.ThemeScope.colors.outline
                        : (closeHover.hovered
                            ? control.AU.ThemeScope.colors.danger
                            : control.AU.ThemeScope.colors.onSurfaceVariant)
                }

                HoverHandler {
                    id: closeHover
                    enabled: control.enabled && control.closable
                }

                TapHandler {
                    id: closeTap
                    acceptedButtons: Qt.LeftButton
                    enabled: control.enabled && control.closable
                    gesturePolicy: TapHandler.WithinBounds
                    onTapped: control.closeRequested()
                }
            }
        }
    }
}
