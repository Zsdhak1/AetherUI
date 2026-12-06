pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control
    objectName: "settingRow"

    property int iconName: AU.IconName.None
    property bool iconFilled: false
    property int tone: AU.Tone.Neutral
    property string title: ""
    property string description: ""
    property string badgeText: ""
    property bool clickable: false
    property bool showDivider: true

    property bool _inGroup: false
    property bool _suppressDivider: false

    default property alias controlData: controlSlot.data

    signal clicked()

    readonly property bool _hasIcon: control.iconName !== AU.IconName.None
    readonly property bool _hasDesc: control.description.length > 0

    readonly property color _iconBg: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.primaryContainer
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.surfaceContainerHigh
        }
    }

    readonly property color _iconFg: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.onSurfaceVariant
        }
    }

    readonly property color _badgeBg: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.primaryContainer
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        }
    }

    readonly property color _badgeFg: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.onSurfaceVariant
        }
    }

    hoverEnabled: true
    activeFocusOnTab: control.clickable
    focusPolicy: control.clickable ? Qt.TabFocus : Qt.NoFocus
    leftPadding: 16
    rightPadding: 16
    topPadding: control._hasDesc ? 12 : 10
    bottomPadding: control._hasDesc ? 12 : 10

    implicitWidth: Math.max(240, rowLayout.implicitWidth + control.leftPadding + control.rightPadding)
    implicitHeight: Math.max(
        control._hasDesc ? 60 : 48,
        rowLayout.implicitHeight + control.topPadding + control.bottomPadding
    )

    Keys.onSpacePressed: (event) => {
        if (control.clickable && control.enabled) {
            control.clicked()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: (event) => {
        if (control.clickable && control.enabled) {
            control.clicked()
            event.accepted = true
        }
    }

    background: Item {
        id: bgRoot

        HoverHandler {
            enabled: control.clickable && control.enabled
            cursorShape: (control.clickable && control.enabled) ? Qt.PointingHandCursor : Qt.ArrowCursor
        }

        TapHandler {
            id: rowTap
            enabled: control.clickable && control.enabled
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: control.clicked()
        }

        Rectangle {
            id: standalonePill
            anchors.fill: bgRoot
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            anchors.topMargin: 2
            anchors.bottomMargin: 2
            radius: control.AU.ThemeScope.metrics.radiusSm
            color: "transparent"

            AU.StateLayer {
                visible: !control._inGroup && control.clickable && control.enabled
                hovered: control.hovered
                pressed: rowTap.pressed
                radius: standalonePill.radius
                stateColor: control.AU.ThemeScope.colors.onSurface
            }

            AU.FocusRing {
                active: control.clickable && control.visualFocus
                tone: control.tone === AU.Tone.Danger ? AU.Tone.Danger : AU.Tone.Primary
                targetRadius: standalonePill.radius
            }
        }

        AU.Divider {
            id: rowDivider
            objectName: "settingRowDivider"
            visible: control.showDivider && !control._suppressDivider
            anchors.left: bgRoot.left
            anchors.right: bgRoot.right
            anchors.bottom: bgRoot.bottom
            insetStart: control._hasIcon ? 60 : 16
            insetEnd: 16
        }
    }

    contentItem: RowLayout {
        id: rowLayout
        spacing: 12

        Rectangle {
            id: iconTile
            objectName: "settingRowIconTile"
            visible: control._hasIcon
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
            radius: control.AU.ThemeScope.metrics.radiusSm
            color: control._iconBg
            antialiasing: true

            AU.Icon {
                anchors.centerIn: iconTile
                name: control.iconName
                filled: control.iconFilled
                size: 18
                color: control._iconFg
            }
        }

        ColumnLayout {
            id: textCol
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                AU.Text {
                    id: titleText
                    objectName: "settingRowTitle"
                    visible: control.title.length > 0
                    Layout.fillWidth: control.badgeText.length === 0
                    Layout.alignment: Qt.AlignVCenter
                    text: control.title
                    typescale: "bodyMedium"
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    color: control.enabled
                        ? control.AU.ThemeScope.colors.onSurface
                        : control.AU.ThemeScope.colors.outline
                }

                Rectangle {
                    id: badgePill
                    objectName: "settingRowBadge"
                    visible: control.badgeText.length > 0
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: Math.max(20, badgeLabel.implicitWidth + 12)
                    Layout.preferredHeight: 18
                    radius: 9
                    color: control._badgeBg

                    AU.Text {
                        id: badgeLabel
                        anchors.centerIn: badgePill
                        text: control.badgeText
                        typescale: "labelSmall"
                        color: control._badgeFg
                    }
                }

                Item {
                    visible: control.badgeText.length > 0
                    Layout.fillWidth: true
                }
            }

            AU.Text {
                id: descText
                objectName: "settingRowDescription"
                visible: control._hasDesc
                Layout.fillWidth: true
                text: control.description
                typescale: "bodySmall"
                wrapMode: Text.WordWrap
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline
            }
        }

        RowLayout {
            id: controlSlot
            Layout.alignment: Qt.AlignVCenter
            visible: controlSlot.children.length > 0
            spacing: 8
        }

        AU.Icon {
            visible: control.clickable && controlSlot.children.length === 0
            Layout.alignment: Qt.AlignVCenter
            name: AU.IconName.ChevronRight
            size: 18
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline
        }
    }
}
