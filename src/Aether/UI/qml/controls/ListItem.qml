pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.ItemDelegate {
    id: control

    property string overline: ""
    property string title: ""
    property string subtitle: ""
    property int leadingIcon: AU.IconName.None
    property bool leadingIconFilled: false
    property bool leadingBadge: false
    property int trailingIcon: AU.IconName.None
    property string trailingText: ""
    property int badgeCount: 0
    property int badgeTone: AU.Tone.Danger
    property bool selected: false
    property bool showSelectedIndicator: false
    property bool showDivider: false
    property bool tabularNumbers: false
    property int tone: AU.Tone.Neutral
    property alias leadingContent: leadingSlot.data
    property alias trailingContent: trailingSlot.data

    readonly property bool springRunning: pressSpring.running || indicatorSpring.running
    readonly property string _displayTitle: control.title.length > 0 ? control.title : control.text
    readonly property bool _hasSub: control.subtitle.length > 0
    readonly property bool _hasOverline: control.overline.length > 0

    readonly property color _toneAccent: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Primary:
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _toneContainer: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Primary:
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.primaryContainer
        }
    }

    readonly property color _toneOnContainer: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Primary:
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        }
    }

    readonly property color _selectedBg: control._toneContainer
    readonly property color _selectedFg: control._toneOnContainer

    readonly property color _titleColor: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        if (control.selected)
            return control._selectedFg
        if (control.tone === AU.Tone.Danger)
            return control.AU.ThemeScope.colors.danger
        if (control.tone === AU.Tone.Primary)
            return control.AU.ThemeScope.colors.primary
        return control.AU.ThemeScope.colors.onSurface
    }

    readonly property color _iconColor: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        if (control.selected)
            return control._selectedFg
        if (control.tone !== AU.Tone.Neutral)
            return control._toneAccent
        return control.AU.ThemeScope.colors.onSurfaceVariant
    }

    readonly property color _secondaryFgColor: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        if (control.selected)
            return control._selectedFg
        return control.AU.ThemeScope.colors.onSurfaceVariant
    }

    readonly property color _badgeBg: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        if (control.selected)
            return AU.Theme.withAlpha(control._selectedFg, 0.14)
        if (control.tone !== AU.Tone.Neutral)
            return control._toneContainer
        return control.AU.ThemeScope.colors.surfaceContainerHighest
    }

    readonly property color _badgeFg: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outline
        if (control.selected)
            return control._selectedFg
        if (control.tone !== AU.Tone.Neutral)
            return control._toneOnContainer
        return control.AU.ThemeScope.colors.onSurfaceVariant
    }

    implicitHeight: (control._hasOverline && control._hasSub)
        ? Math.max(68, control.AU.ThemeScope.metrics.rowHeight + 32)
        : ((control._hasSub || control._hasOverline)
            ? Math.max(54, control.AU.ThemeScope.metrics.rowHeight + 18)
            : (control.leadingBadge
                ? Math.max(42, control.AU.ThemeScope.metrics.rowHeight + 8)
                : control.AU.ThemeScope.metrics.rowHeight))
    implicitWidth: Math.max(180, rowLayout.implicitWidth + control.leftPadding + control.rightPadding)
    padding: 0
    leftPadding: 14
    rightPadding: 14
    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: 680
        dampingRatio: 0.62
        targetValue: (control.enabled && control.down) ? 0.988 : 1.0
    }

    AU.SpringBehavior {
        id: indicatorSpring
        preset: "custom"
        stiffness: 580
        dampingRatio: 0.56
        targetValue: (control.showSelectedIndicator && control.selected) ? 1.0 : 0.0
    }

    HoverHandler {
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    background: Item {
        id: bgRoot

        Rectangle {
            id: pillBg
            anchors.fill: bgRoot
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            anchors.topMargin: 1
            anchors.bottomMargin: 1
            radius: control.AU.ThemeScope.metrics.radiusSm
            scale: pressSpring.value
            transformOrigin: Item.Center
            color: control.selected
                ? control._selectedBg
                : "transparent"

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 140 }
            }

            AU.StateLayer {
                hovered: control.enabled && (control.hovered || control.highlighted)
                pressed: control.enabled && control.down
                selected: control.selected
                radius: pillBg.radius
                stateColor: control.selected
                    ? control._selectedFg
                    : (control.tone === AU.Tone.Neutral
                        ? control.AU.ThemeScope.colors.onSurface
                        : control._toneAccent)
            }

            Rectangle {
                id: selectedIndicator
                objectName: "listItemSelectedIndicator"
                visible: control.showSelectedIndicator && indicatorSpring.value > 0.02
                width: 3
                height: Math.min(20, Math.max(14, pillBg.height * 0.44))
                radius: 1.5
                x: 3
                anchors.verticalCenter: pillBg.verticalCenter
                color: control._toneAccent
                opacity: indicatorSpring.value
                scale: indicatorSpring.value
            }

            AU.FocusRing {
                active: control.visualFocus
                tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
                targetRadius: pillBg.radius
            }
        }

        AU.Divider {
            visible: control.showDivider && !control.selected
            anchors.left: bgRoot.left
            anchors.right: bgRoot.right
            anchors.bottom: bgRoot.bottom
            insetStart: 12
            insetEnd: 12
        }
    }

    contentItem: RowLayout {
        id: rowLayout
        spacing: 10
        scale: pressSpring.value
        transformOrigin: Item.Center

        Item {
            id: leadingSlot
            Layout.alignment: Qt.AlignVCenter
            visible: leadingSlot.children.length > 0
            readonly property real _singleW: leadingSlot.children.length === 1
                ? leadingSlot.children[0].implicitWidth
                : 0
            readonly property real _singleH: leadingSlot.children.length === 1
                ? leadingSlot.children[0].implicitHeight
                : 0
            implicitWidth: Math.max(leadingSlot.childrenRect.width, leadingSlot._singleW)
            implicitHeight: Math.max(leadingSlot.childrenRect.height, leadingSlot._singleH)
        }

        Rectangle {
            id: leadingBadgeRect
            objectName: "listItemLeadingBadge"
            visible: control.leadingIcon !== AU.IconName.None
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: control.leadingBadge
                ? ((control._hasSub || control._hasOverline) ? 34 : 28)
                : control.AU.ThemeScope.metrics.iconSizeButton
            implicitHeight: leadingBadgeRect.implicitWidth
            radius: control.leadingBadge ? 8 : 0
            color: control.leadingBadge ? control._badgeBg : "transparent"

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 140 }
            }

            AU.Icon {
                anchors.centerIn: leadingBadgeRect
                name: control.leadingIcon
                filled: control.leadingIconFilled
                size: control.leadingBadge ? 18 : control.AU.ThemeScope.metrics.iconSizeButton
                color: control.leadingBadge ? control._badgeFg : control._iconColor
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            AU.Text {
                visible: control._hasOverline
                Layout.fillWidth: true
                text: control.overline
                typescale: "labelSmall"
                font.letterSpacing: 0.4
                color: (control.tone !== AU.Tone.Neutral && !control.selected && control.enabled)
                    ? control._toneAccent
                    : control._secondaryFgColor
                elide: Text.ElideRight
            }

            AU.Text {
                visible: control._displayTitle.length > 0
                Layout.fillWidth: true
                text: control._displayTitle
                typescale: "bodyMedium"
                font.weight: control.selected ? Font.DemiBold : Font.Normal
                color: control._titleColor
                elide: Text.ElideRight
            }

            AU.Text {
                visible: control._hasSub
                Layout.fillWidth: true
                text: control.subtitle
                typescale: "bodySmall"
                color: control._secondaryFgColor
                elide: Text.ElideRight
            }
        }

        AU.Text {
            visible: control.trailingText.length > 0
            Layout.alignment: Qt.AlignVCenter
            text: control.trailingText
            typescale: "labelMedium"
            tabularNumbers: control.tabularNumbers
            color: control._secondaryFgColor
        }

        AU.Badge {
            visible: control.badgeCount > 0
            Layout.alignment: Qt.AlignVCenter
            count: control.badgeCount
            tone: control.badgeTone
            bordered: false
        }

        Item {
            id: trailingSlot
            Layout.alignment: Qt.AlignVCenter
            visible: trailingSlot.children.length > 0
            readonly property real _singleW: trailingSlot.children.length === 1
                ? trailingSlot.children[0].implicitWidth
                : 0
            readonly property real _singleH: trailingSlot.children.length === 1
                ? trailingSlot.children[0].implicitHeight
                : 0
            implicitWidth: Math.max(trailingSlot.childrenRect.width, trailingSlot._singleW)
            implicitHeight: Math.max(trailingSlot.childrenRect.height, trailingSlot._singleH)
        }

        AU.Icon {
            visible: control.trailingIcon !== AU.IconName.None
            Layout.alignment: Qt.AlignVCenter
            name: control.trailingIcon
            size: 16
            color: control._secondaryFgColor

            transform: Translate {
                x: (control.enabled && control.hovered && control.trailingIcon === AU.IconName.ChevronRight) ? 2.5 : 0

                Behavior on x {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}
