pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.MenuItem {
    id: control

    property int iconName: AU.IconName.None
    property bool iconFilled: false
    property string shortcutText: ""
    property string badgeText: ""
    property bool reserveIconSpace: false
    property int tone: AU.Tone.Neutral

    readonly property color _fgColor: !control.enabled
        ? control.AU.ThemeScope.colors.outline
        : (control.tone === AU.Tone.Danger
            ? control.AU.ThemeScope.colors.danger
            : control.AU.ThemeScope.colors.onSurface)

    AU.SpringBehavior {
        id: checkPopSpring
        preset: "custom"
        stiffness: 1000.0
        dampingRatio: 0.66
        targetValue: (control.checkable && control.checked) ? 1.0 : 0.0
    }

    implicitWidth: Math.max(
        188,
        itemRow.implicitWidth + 28 + (control.subMenu !== null ? 22 : 0)
    )
    implicitHeight: control.AU.ThemeScope.metrics.menuItemHeight
    leftPadding: 12
    rightPadding: control.subMenu !== null ? 30 : 12
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true

    HoverHandler {
        enabled: control.enabled
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    background: Item {
        id: bgRoot

        Rectangle {
            id: pillRect
            anchors.fill: bgRoot
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            radius: control.AU.ThemeScope.metrics.radiusSm
            color: "transparent"

            AU.StateLayer {
                hovered: false
                pressed: control.enabled && control.down
                radius: pillRect.radius
                stateColor: control.tone === AU.Tone.Danger
                    ? control.AU.ThemeScope.colors.danger
                    : control.AU.ThemeScope.colors.onSurface
            }
        }
    }

    contentItem: RowLayout {
        id: itemRow
        spacing: 10
        scale: (control.enabled && control.down) ? 0.985 : 1.0

        Behavior on scale {
            enabled: !AU.Theme.reduceMotion
            NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
        }

        Item {
            id: leadingSlot
            visible: control.checkable
                || control.iconName !== AU.IconName.None
                || control.reserveIconSpace
            implicitWidth: 18
            implicitHeight: 18
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            Layout.alignment: Qt.AlignVCenter

            AU.Icon {
                anchors.centerIn: leadingSlot
                visible: control.checkable
                    ? (checkPopSpring.value > 0.01)
                    : (control.iconName !== AU.IconName.None)
                name: control.checkable ? AU.IconName.Check : control.iconName
                filled: control.checkable ? false : control.iconFilled
                size: 16
                scale: control.checkable ? (0.45 + 0.55 * checkPopSpring.value) : 1.0
                opacity: control.checkable ? Math.max(0.0, Math.min(1.0, checkPopSpring.value)) : 1.0
                color: (control.checkable && control.checked && control.enabled && control.tone !== AU.Tone.Danger)
                    ? control.AU.ThemeScope.colors.primary
                    : control._fgColor
            }
        }

        AU.Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: control.text
            typescale: "bodyMedium"
            color: control._fgColor
            elide: Text.ElideRight
        }

        Rectangle {
            id: badgePill
            visible: control.badgeText.length > 0
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 8
            implicitWidth: Math.max(18, badgeLbl.implicitWidth + 10)
            implicitHeight: 18
            radius: 9
            color: control.tone === AU.Tone.Danger
                ? control.AU.ThemeScope.colors.dangerContainer
                : control.AU.ThemeScope.colors.surfaceContainerHighest

            AU.Text {
                id: badgeLbl
                anchors.centerIn: badgePill
                text: control.badgeText
                typescale: "labelSmall"
                tabularNumbers: true
                color: control.tone === AU.Tone.Danger
                    ? control.AU.ThemeScope.colors.onDangerContainer
                    : control.AU.ThemeScope.colors.onSurfaceVariant
            }
        }

        AU.Text {
            visible: control.shortcutText.length > 0
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: 12
            text: control.shortcutText
            typescale: "labelSmall"
            monospace: true
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline
        }
    }

    arrow: Item {
        id: arrowSlot
        visible: control.subMenu !== null
        x: control.width - arrowSlot.width - 10
        y: Math.round((control.height - arrowSlot.height) * 0.5)
        implicitWidth: 16
        implicitHeight: 16
        width: 16
        height: 16

        AU.Icon {
            anchors.centerIn: arrowSlot
            name: AU.IconName.ChevronRight
            size: 16
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline
        }
    }
}
