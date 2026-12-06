pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.TreeViewDelegate {
    id: control

    // treeView, isTreeNode, expanded, hasChildren, depth, current, selected, editing
    // are inherited as REQUIRED FINAL properties from T.TreeViewDelegate in Qt 6.8.
    required property int row
    required property int column
    required property var model

    property bool showGuideLines: true
    property bool expandOnDoubleClick: true
    readonly property bool springRunning: chevronSpring.running

    readonly property bool _isSelected: control.selected || control.current
    readonly property real _contentIndent: !control.isTreeNode
        ? 0
        : (control.depth * control.indentation) + (control.indicator ? control.indicator.width + control.spacing : 0)

    readonly property string _titleText: {
        const m = control.model
        if (!m)
            return ""
        if (m.title !== undefined && m.title !== null && String(m.title).length > 0)
            return String(m.title)
        if (m.display !== undefined && m.display !== null)
            return String(m.display)
        return ""
    }

    readonly property string _subtitleText: {
        const m = control.model
        if (!m || m.subtitle === undefined || m.subtitle === null)
            return ""
        return String(m.subtitle)
    }

    readonly property string _badgeText: {
        const m = control.model
        if (!m || m.badgeText === undefined || m.badgeText === null)
            return ""
        return String(m.badgeText)
    }

    readonly property string _iconGlyph: {
        const m = control.model
        if (!m || m.iconName === undefined || m.iconName === null)
            return ""
        if (typeof m.iconName === "number")
            return AU.Theme.iconGlyph(m.iconName)
        const s = String(m.iconName)
        return s.length > 0 ? AU.Theme.iconGlyphByName(s) : ""
    }

    readonly property color _fgColor: !control.enabled
        ? control.AU.ThemeScope.colors.outline
        : (control._isSelected
            ? control.AU.ThemeScope.colors.onPrimaryContainer
            : control.AU.ThemeScope.colors.onSurface)

    readonly property color _secondaryFgColor: !control.enabled
        ? control.AU.ThemeScope.colors.outline
        : (control._isSelected
            ? control.AU.ThemeScope.colors.onPrimaryContainer
            : control.AU.ThemeScope.colors.onSurfaceVariant)

    AU.SpringBehavior {
        id: chevronSpring
        preset: "custom"
        stiffness: 620.0
        dampingRatio: 0.68
        targetValue: control.expanded ? 90.0 : 0.0
    }

    objectName: "treeViewDelegate_" + control.row
    indentation: 18
    leftMargin: 8
    rightMargin: 10
    spacing: 4
    hoverEnabled: true

    implicitWidth: Math.max(
        180,
        control.leftMargin + control._contentIndent + contentRow.implicitWidth + control.rightMargin
    )
    implicitHeight: control._subtitleText.length > 0
        ? Math.max(46, control.AU.ThemeScope.metrics.rowHeight + 10)
        : Math.max(32, control.AU.ThemeScope.metrics.rowHeight - 2)

    topPadding: 0
    bottomPadding: 0
    leftPadding: !control.mirrored
        ? (control.leftMargin + control._contentIndent)
        : control.rightMargin
    rightPadding: !control.mirrored
        ? control.rightMargin
        : (control.leftMargin + control._contentIndent)

    highlighted: control._isSelected

    onDoubleClicked: {
        if (control.expandOnDoubleClick && control.isTreeNode && control.hasChildren && control.treeView)
            control.treeView.toggleExpanded(control.row)
    }

    HoverHandler {
        id: rowHover
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    indicator: Item {
        id: indicatorSlot
        objectName: "treeDelegateIndicator"
        readonly property real _indentX: control.leftMargin + (control.depth * control.indentation)
        x: !control.mirrored
            ? indicatorSlot._indentX
            : (control.width - indicatorSlot._indentX - indicatorSlot.width)
        y: Math.round((control.height - indicatorSlot.height) * 0.5)
        implicitWidth: 20
        implicitHeight: 24
        width: 20
        height: 24

        AU.Icon {
            id: chevronIcon
            objectName: "treeDelegateChevron"
            visible: control.isTreeNode && control.hasChildren
            anchors.centerIn: indicatorSlot
            name: AU.IconName.ChevronRight
            size: 16
            color: control._secondaryFgColor
            rotation: control.mirrored
                ? (180.0 - chevronSpring.value)
                : chevronSpring.value
        }
    }

    background: Item {
        id: bgRoot

        Repeater {
            model: (control.showGuideLines && control.isTreeNode && control.depth > 0)
                ? control.depth
                : 0

            delegate: Rectangle {
                id: guideLine
                required property int index

                readonly property real _guideCenter: control.leftMargin + (guideLine.index * control.indentation) + 10

                x: !control.mirrored
                    ? Math.round(guideLine._guideCenter)
                    : Math.round(bgRoot.width - guideLine._guideCenter)
                y: 0
                width: AU.Theme.hairline
                height: bgRoot.height
                color: control.AU.ThemeScope.colors.outlineVariant
                opacity: control.AU.ThemeScope.effectiveDark ? 0.55 : 0.72
            }
        }

        Rectangle {
            id: pillBg
            objectName: "treeDelegatePill"
            anchors.fill: bgRoot
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            anchors.topMargin: 1
            anchors.bottomMargin: 1
            radius: control.AU.ThemeScope.metrics.radiusSm
            antialiasing: true
            color: control._isSelected
                ? control.AU.ThemeScope.colors.primaryContainer
                : "transparent"

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 110; easing.type: Easing.OutCubic }
            }

            AU.StateLayer {
                hovered: control.enabled && (control.hovered || rowHover.hovered)
                pressed: control.enabled && control.down
                selected: control._isSelected
                radius: pillBg.radius
                stateColor: control._isSelected
                    ? control.AU.ThemeScope.colors.onPrimaryContainer
                    : control.AU.ThemeScope.colors.onSurface
            }

            Rectangle {
                id: selectedAccent
                visible: control._isSelected && control.enabled
                x: control.mirrored ? (pillBg.width - 6) : 3
                y: Math.round(pillBg.height * 0.22)
                width: 3
                height: Math.max(10, Math.round(pillBg.height * 0.56))
                radius: 1.5
                color: control.AU.ThemeScope.colors.primary
            }
        }
    }

    contentItem: RowLayout {
        id: contentRow
        spacing: 8
        visible: !control.editing

        Text {
            visible: control._iconGlyph.length > 0
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 16
            text: control._iconGlyph
            font.family: AU.Theme.iconOutlineFamily
            font.pixelSize: 16
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.CurveRendering
            color: control._secondaryFgColor
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            AU.Text {
                Layout.fillWidth: true
                text: control._titleText
                typescale: "bodyMedium"
                font.weight: control._isSelected ? Font.DemiBold : Font.Normal
                color: control._fgColor
                elide: Text.ElideRight
            }

            AU.Text {
                visible: control._subtitleText.length > 0
                Layout.fillWidth: true
                text: control._subtitleText
                typescale: "bodySmall"
                color: control._secondaryFgColor
                opacity: control._isSelected ? 0.85 : 1.0
                elide: Text.ElideRight
            }
        }

        Rectangle {
            id: badgePill
            objectName: "treeDelegateBadge"
            visible: control._badgeText.length > 0
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: Math.max(18, badgeLbl.implicitWidth + 10)
            implicitHeight: 18
            Layout.preferredWidth: implicitWidth
            Layout.preferredHeight: 18
            radius: 9
            color: control._isSelected
                ? AU.Theme.withAlpha(control._fgColor, 0.14)
                : control.AU.ThemeScope.colors.surfaceContainerHighest

            AU.Text {
                id: badgeLbl
                anchors.centerIn: badgePill
                text: control._badgeText
                typescale: "labelSmall"
                tabularNumbers: true
                color: control._secondaryFgColor
            }
        }
    }
}
