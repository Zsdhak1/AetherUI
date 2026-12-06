pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root
    objectName: "emptyState"
    clip: true

    property int iconName: AU.IconName.Search
    property string title: "Nothing here yet"
    property string description: ""
    property string actionText: ""
    property string secondaryActionText: ""
    property int tone: AU.Tone.Primary
    property bool compact: false
    property Component actionContent: null

    readonly property bool springRunning: entranceSpring.running

    signal actionTriggered()
    signal secondaryActionTriggered()

    readonly property real _pad: root.compact ? 16 : 28
    readonly property real _badgeSize: root.compact ? 44 : 56
    readonly property real _iconSize: root.compact ? 22 : 28

    readonly property color _accentColor: {
        switch (root.tone) {
        case AU.Tone.Info:
            return root.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return root.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return root.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return root.AU.ThemeScope.colors.danger
        case AU.Tone.Neutral:
            return root.AU.ThemeScope.colors.onSurfaceVariant
        case AU.Tone.Primary:
        default:
            return root.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _badgeBg: {
        switch (root.tone) {
        case AU.Tone.Info:
            return root.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return root.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return root.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return root.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Neutral:
            return root.AU.ThemeScope.colors.surfaceContainerHigh
        case AU.Tone.Primary:
        default:
            return root.AU.ThemeScope.colors.primaryContainer
        }
    }

    readonly property color _badgeFg: {
        switch (root.tone) {
        case AU.Tone.Info:
            return root.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return root.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return root.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return root.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Neutral:
            return root.AU.ThemeScope.colors.onSurfaceVariant
        case AU.Tone.Primary:
        default:
            return root.AU.ThemeScope.colors.onPrimaryContainer
        }
    }

    readonly property real _entranceValue: AU.Theme.reduceMotion
        ? (root.visible ? 1.0 : 0.0)
        : entranceSpring.value

    AU.SpringBehavior {
        id: entranceSpring
        preset: "custom"
        stiffness: 520.0
        dampingRatio: 0.72
        targetValue: root.visible ? 1.0 : 0.0
    }

    onVisibleChanged: {
        if (root.visible) {
            if (AU.Theme.reduceMotion) {
                entranceSpring.snapTo(1.0)
            } else {
                entranceSpring.snapTo(0.0)
                entranceSpring.solver.target = 1.0
            }
        } else {
            entranceSpring.snapTo(0.0)
        }
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged() {
            if (AU.Theme.reduceMotion)
                entranceSpring.snapTo(root.visible ? 1.0 : 0.0)
        }
    }

    implicitWidth: Math.min(420, Math.max(200, contentCol.implicitWidth)) + root._pad * 2
    implicitHeight: contentCol.implicitHeight + root._pad * 2

    Item {
        id: entranceHost
        anchors.centerIn: root
        width: root.width > 0
            ? Math.max(0, Math.min(root.width - root._pad * 2, 420))
            : Math.min(Math.max(200, contentCol.implicitWidth), 420)
        height: contentCol.implicitHeight
        opacity: Math.max(0.0, Math.min(1.0, root._entranceValue))
        scale: 0.94 + 0.06 * Math.max(0.0, Math.min(1.05, root._entranceValue))
        transform: Translate {
            y: (1.0 - Math.max(0.0, Math.min(1.05, root._entranceValue))) * 10.0
        }

        ColumnLayout {
            id: contentCol
            anchors.left: entranceHost.left
            anchors.right: entranceHost.right
            spacing: root.compact ? 8 : 10

            Rectangle {
                id: iconBadge
                objectName: "emptyStateBadge"
                visible: root.iconName !== AU.IconName.None
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: root.compact ? 0 : 2
                Layout.preferredWidth: root._badgeSize
                Layout.preferredHeight: root._badgeSize
                radius: root._badgeSize * 0.5
                color: root._badgeBg
                border.width: 0
                border.color: AU.Theme.withAlpha(root._accentColor, 0.18)

                AU.Icon {
                    anchors.centerIn: iconBadge
                    name: root.iconName
                    size: root._iconSize
                    color: root._badgeFg
                }
            }

            AU.Text {
                id: titleText
                objectName: "emptyStateTitle"
                visible: root.title.length > 0
                Layout.fillWidth: true
                text: root.title
                typescale: root.compact ? "titleSmall" : "titleMedium"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: root.AU.ThemeScope.colors.onSurface
            }

            AU.Text {
                id: descText
                objectName: "emptyStateDescription"
                visible: root.description.length > 0
                Layout.fillWidth: true
                text: root.description
                typescale: "bodySmall"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: root.AU.ThemeScope.colors.onSurfaceVariant
            }

            Flow {
                id: actionsRow
                readonly property real _naturalW: (primaryBtn.visible ? primaryBtn.implicitWidth : 0)
                    + (secondaryBtn.visible ? secondaryBtn.implicitWidth : 0)
                    + (customActionLoader.visible ? customActionLoader.implicitWidth : 0)
                    + Math.max(0, (primaryBtn.visible ? 1 : 0)
                        + (secondaryBtn.visible ? 1 : 0)
                        + (customActionLoader.visible ? 1 : 0) - 1) * actionsRow.spacing
                visible: root.actionText.length > 0
                    || root.secondaryActionText.length > 0
                    || root.actionContent !== null
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Math.min(actionsRow._naturalW, entranceHost.width)
                Layout.maximumWidth: entranceHost.width
                Layout.topMargin: root.compact ? 4 : 6
                spacing: 8

                AU.Button {
                    id: primaryBtn
                    objectName: "emptyStatePrimaryAction"
                    visible: root.actionText.length > 0
                    text: root.actionText
                    variant: AU.ButtonVariant.Filled
                    tone: root.tone
                    controlSize: root.compact ? AU.ControlSize.Small : AU.ControlSize.Standard
                    onClicked: root.actionTriggered()
                }

                AU.Button {
                    id: secondaryBtn
                    objectName: "emptyStateSecondaryAction"
                    visible: root.secondaryActionText.length > 0
                    text: root.secondaryActionText
                    variant: AU.ButtonVariant.Outlined
                    tone: AU.Tone.Neutral
                    controlSize: root.compact ? AU.ControlSize.Small : AU.ControlSize.Standard
                    onClicked: root.secondaryActionTriggered()
                }

                Loader {
                    id: customActionLoader
                    active: root.actionContent !== null
                    visible: root.actionContent !== null
                    sourceComponent: root.actionContent
                }
            }
        }
    }
}
