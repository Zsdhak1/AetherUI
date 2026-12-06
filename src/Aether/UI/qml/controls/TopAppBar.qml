pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string title: ""
    property string subtitle: ""
    property int variant: AU.TopAppBarVariant.Small
    property int navigationIcon: AU.IconName.None
    property bool showNavigationButton: control.navigationIcon !== AU.IconName.None
    property real scrollProgress: 0.0
    property Flickable scrollTarget: null
    property real safeAreaTop: 0

    property alias leadingContent: leadingSlot.data
    property alias centerContent: centerSlot.data
    property alias trailingContent: trailingSlot.data

    readonly property real _baseBarHeight: Math.max(52, control.AU.ThemeScope.metrics.controlHeight + 18)
    readonly property real _expandedExtra: control.variant === AU.TopAppBarVariant.Large
        ? (control.subtitle.length > 0 ? 74.0 : 62.0)
        : (control.variant === AU.TopAppBarVariant.Medium
            ? (control.subtitle.length > 0 ? 60.0 : 46.0)
            : 0.0)
    readonly property real _effectiveProgress: control.scrollTarget
        ? Math.max(0.0, Math.min(1.0, control.scrollTarget.contentY / Math.max(36.0, control._expandedExtra > 0 ? control._expandedExtra : 48.0)))
        : Math.max(0.0, Math.min(1.0, control.scrollProgress))
    readonly property bool scrolled: control._effectiveProgress > 0.02
    readonly property real _headlineHeight: Math.round(control._expandedExtra * (1.0 - control._effectiveProgress))

    signal navigationClicked()

    padding: 0
    implicitWidth: 360
    implicitHeight: control.safeAreaTop + control._baseBarHeight + control._headlineHeight

    background: Rectangle {
        id: barBg
        color: control.scrolled
            ? control.AU.ThemeScope.colors.surfaceContainer
            : control.AU.ThemeScope.colors.surface

        Behavior on color {
            enabled: !AU.Theme.reduceMotion
            ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
        }

        AU.Divider {
            anchors.left: barBg.left
            anchors.right: barBg.right
            anchors.bottom: barBg.bottom
            opacity: control.scrolled ? 1.0 : 0.0

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
        }
    }

    contentItem: Item {
        id: barRoot
        implicitHeight: control.implicitHeight

        Item {
            id: topRow
            anchors.left: barRoot.left
            anchors.right: barRoot.right
            anchors.top: barRoot.top
            anchors.topMargin: control.safeAreaTop
            height: control._baseBarHeight

            RowLayout {
                anchors.fill: topRow
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                RowLayout {
                    id: leftCluster
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4

                    AU.IconButton {
                        id: navBtn
                        objectName: "topAppBarNavButton"
                        visible: control.showNavigationButton
                        iconName: control.navigationIcon
                        circular: true
                        variant: AU.ButtonVariant.Text
                        controlSize: AU.ControlSize.Standard
                        onClicked: control.navigationClicked()
                    }

                    RowLayout {
                        id: leadingSlot
                        visible: leadingSlot.children.length > 0
                        spacing: 4
                    }
                }

                ColumnLayout {
                    id: inlineTitleCol
                    visible: centerSlot.children.length === 0
                        && control.variant !== AU.TopAppBarVariant.CenterAligned
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    Layout.leftMargin: control.showNavigationButton || leadingSlot.children.length > 0 ? 2 : 8
                    spacing: 0
                    opacity: control._expandedExtra > 0
                        ? Math.max(0.0, Math.min(1.0, (control._effectiveProgress - 0.55) / 0.45))
                        : 1.0

                    AU.Text {
                        visible: control.title.length > 0
                        Layout.fillWidth: true
                        text: control.title
                        typescale: "titleLarge"
                        color: control.AU.ThemeScope.colors.onSurface
                        elide: Text.ElideRight
                    }

                    AU.Text {
                        visible: control.subtitle.length > 0
                        Layout.fillWidth: true
                        text: control.subtitle
                        typescale: "labelSmall"
                        color: control.AU.ThemeScope.colors.onSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                Item {
                    id: centerSlot
                    visible: centerSlot.children.length > 0
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: centerSlot.childrenRect.width
                    implicitHeight: centerSlot.childrenRect.height
                }

                Item {
                    visible: centerSlot.children.length === 0 && control.variant === AU.TopAppBarVariant.CenterAligned
                    Layout.fillWidth: true
                }

                RowLayout {
                    id: trailingSlot
                    visible: trailingSlot.children.length > 0
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 4
                }
            }

            AU.Text {
                id: centeredTitleText
                objectName: "topAppBarCenteredTitle"
                visible: centerSlot.children.length === 0
                    && control.variant === AU.TopAppBarVariant.CenterAligned
                    && control.title.length > 0
                anchors.centerIn: topRow
                width: Math.min(implicitWidth, Math.max(40, topRow.width - (leftCluster.width + trailingSlot.width + 32)))
                horizontalAlignment: Text.AlignHCenter
                text: control.title
                typescale: "titleLarge"
                color: control.AU.ThemeScope.colors.onSurface
                elide: Text.ElideRight
            }
        }

        // Expanded headline container for Medium & Large variants
        Item {
            id: expandedBand
            objectName: "topAppBarExpandedBand"
            visible: control._expandedExtra > 0 && control._headlineHeight > 2
            anchors.left: barRoot.left
            anchors.right: barRoot.right
            anchors.bottom: barRoot.bottom
            height: control._headlineHeight
            clip: true
            opacity: Math.max(0.0, 1.0 - control._effectiveProgress * 1.45)

            ColumnLayout {
                anchors.left: expandedBand.left
                anchors.right: expandedBand.right
                anchors.bottom: expandedBand.bottom
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                anchors.bottomMargin: control.variant === AU.TopAppBarVariant.Large ? 14 : 10
                spacing: 2

                AU.Text {
                    visible: control.title.length > 0
                    Layout.fillWidth: true
                    text: control.title
                    typescale: control.variant === AU.TopAppBarVariant.Large ? "headlineMedium" : "headlineSmall"
                    color: control.AU.ThemeScope.colors.onSurface
                    elide: Text.ElideRight
                }

                AU.Text {
                    visible: control.subtitle.length > 0
                    Layout.fillWidth: true
                    text: control.subtitle
                    typescale: "bodySmall"
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    elide: Text.ElideRight
                }
            }
        }
    }
}
