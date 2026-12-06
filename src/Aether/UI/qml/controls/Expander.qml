pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string title: ""
    property string subtitle: ""
    property int iconName: AU.IconName.None
    property bool expanded: false
    property bool lazy: false
    property Component headerTrailing: null
    property Component contentComponent: null
    property int paddingSize: 12
    default property alias contentData: directContentHost.data

    readonly property bool springRunning: expandSpring.running || chevronSpring.running

    signal toggled(bool expanded)

    readonly property real _openFraction: Math.max(0.0, Math.min(1.0, expandSpring.value))
    readonly property real _directContentH: directContentHost.children.length > 0
        ? Math.max(
            directContentHost.childrenRect.height,
            directContentHost.children.length === 1 ? directContentHost.children[0].implicitHeight : 0.0
        )
        : 0.0
    readonly property Item _lazyItem: lazyLoader.item as Item
    readonly property real _lazyContentH: control._lazyItem
        ? Math.max(control._lazyItem.implicitHeight, control._lazyItem.height)
        : 0.0
    readonly property real _innerContentH: Math.max(control._directContentH, control._lazyContentH)
    readonly property real _bodyTargetH: control._innerContentH > 0.0
        ? (control._innerContentH + control.paddingSize * 2.0)
        : 0.0
    readonly property real _cardRadius: control.AU.ThemeScope.metrics.radiusMd
    readonly property real _bottomHeaderRadius: control._openFraction < 0.05 ? control._cardRadius : 0.0

    function toggle(): void {
        if (!control.enabled)
            return
        control.expanded = !control.expanded
        control.toggled(control.expanded)
    }

    AU.SpringBehavior {
        id: expandSpring
        preset: "custom"
        stiffness: 460.0
        dampingRatio: 0.78
        targetValue: control.expanded ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: chevronSpring
        preset: "custom"
        stiffness: 560.0
        dampingRatio: 0.60
        targetValue: control.expanded ? 0.0 : -90.0
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged(): void {
            if (AU.Theme.reduceMotion) {
                expandSpring.snapTo(control.expanded ? 1.0 : 0.0)
                chevronSpring.snapTo(control.expanded ? 0.0 : -90.0)
            }
        }
    }

    padding: AU.Theme.hairline
    hoverEnabled: false
    focusPolicy: Qt.NoFocus

    implicitWidth: Math.max(
        240,
        mainCol.implicitWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: mainCol.implicitHeight + control.topPadding + control.bottomPadding

    background: Rectangle {
        id: bgRect
        objectName: "expanderBackground"
        radius: control._cardRadius
        antialiasing: true
        color: control.AU.ThemeScope.effectiveDark
            ? control.AU.ThemeScope.colors.surfaceContainerHigh
            : control.AU.ThemeScope.colors.surfaceContainerLowest
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: control.enabled
            ? (headerBtn.hovered
                ? control.AU.ThemeScope.colors.outline
                : control.AU.ThemeScope.colors.outlineVariant)
            : control.AU.ThemeScope.colors.outlineVariant

        Behavior on border.color {
            enabled: !AU.Theme.reduceMotion
            ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
        }
    }

    contentItem: ColumnLayout {
        id: mainCol
        spacing: 0

        T.AbstractButton {
            id: headerBtn
            objectName: "expanderHeader"
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(
                control.AU.ThemeScope.metrics.controlHeight + 6,
                headerRow.implicitHeight + 14
            )
            enabled: control.enabled
            hoverEnabled: true
            activeFocusOnTab: true
            focusPolicy: Qt.TabFocus
            padding: 0
            leftPadding: control.paddingSize
            rightPadding: control.paddingSize

            Accessible.role: Accessible.Button
            Accessible.name: control.title

            onClicked: {
                control.expanded = !control.expanded
                control.toggled(control.expanded)
            }

            HoverHandler {
                enabled: control.enabled
                cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            }

            background: Rectangle {
                id: headerBg
                topLeftRadius: control._cardRadius
                topRightRadius: control._cardRadius
                bottomLeftRadius: control._bottomHeaderRadius
                bottomRightRadius: control._bottomHeaderRadius
                antialiasing: true
                color: control.expanded
                    ? (control.AU.ThemeScope.effectiveDark
                        ? control.AU.ThemeScope.colors.surfaceContainer
                        : control.AU.ThemeScope.colors.surfaceContainerLow)
                    : "transparent"

                Behavior on color {
                    enabled: !AU.Theme.reduceMotion
                    ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                }

                AU.StateLayer {
                    hovered: control.enabled && headerBtn.hovered
                    pressed: control.enabled && headerBtn.down
                    radius: control._bottomHeaderRadius > 0.5 ? control._cardRadius : 0
                    topLeftRadius: headerBg.topLeftRadius
                    topRightRadius: headerBg.topRightRadius
                    bottomLeftRadius: headerBg.bottomLeftRadius
                    bottomRightRadius: headerBg.bottomRightRadius
                    stateColor: control.AU.ThemeScope.colors.onSurface
                }

                AU.FocusRing {
                    active: headerBtn.visualFocus
                    targetRadius: control._cardRadius
                    gap: control.AU.ThemeScope.metrics.focusRingGap
                    ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
                }
            }

            contentItem: RowLayout {
                id: headerRow
                spacing: 10

                AU.Icon {
                    id: chevronIcon
                    objectName: "expanderChevron"
                    Layout.alignment: Qt.AlignVCenter
                    name: AU.IconName.ExpandMore
                    size: 18
                    rotation: chevronSpring.value
                    transformOrigin: Item.Center
                    color: control.enabled
                        ? control.AU.ThemeScope.colors.onSurfaceVariant
                        : control.AU.ThemeScope.colors.outline
                }

                AU.Icon {
                    visible: control.iconName !== AU.IconName.None
                    Layout.alignment: Qt.AlignVCenter
                    name: control.iconName
                    size: control.AU.ThemeScope.metrics.iconSizeButton
                    color: control.enabled
                        ? (control.expanded
                            ? control.AU.ThemeScope.colors.primary
                            : control.AU.ThemeScope.colors.onSurfaceVariant)
                        : control.AU.ThemeScope.colors.outline

                    Behavior on color {
                        enabled: !AU.Theme.reduceMotion
                        ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 1

                    AU.Text {
                        visible: control.title.length > 0
                        Layout.fillWidth: true
                        text: control.title
                        typescale: "titleSmall"
                        color: control.enabled
                            ? control.AU.ThemeScope.colors.onSurface
                            : control.AU.ThemeScope.colors.onSurfaceVariant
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

                Loader {
                    id: trailingLoader
                    active: control.headerTrailing !== null
                    visible: trailingLoader.active
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: control.headerTrailing
                }
            }
        }

        AU.Divider {
            id: headerDivider
            Layout.fillWidth: true
            visible: clipBox.visible
            opacity: Math.max(0.0, Math.min(1.0, control._openFraction * 2.0))
            color: control.AU.ThemeScope.colors.outlineVariant
        }

        Item {
            id: clipBox
            objectName: "expanderBody"
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(0.0, expandSpring.value) * control._bodyTargetH
            visible: clipBox.Layout.preferredHeight > 0.5
            clip: true

            Item {
                id: contentHost
                x: 0
                y: 0
                width: clipBox.width
                height: control._bodyTargetH
                implicitHeight: control._bodyTargetH
                opacity: Math.max(0.0, Math.min(1.0, control._openFraction * 1.35))

                Item {
                    id: directContentHost
                    anchors.left: contentHost.left
                    anchors.right: contentHost.right
                    anchors.top: contentHost.top
                    anchors.margins: control.paddingSize
                    implicitHeight: control._directContentH
                    height: control._directContentH
                    visible: !control.lazy || control.expanded || clipBox.visible
                }

                Loader {
                    id: lazyLoader
                    anchors.left: contentHost.left
                    anchors.right: contentHost.right
                    anchors.top: contentHost.top
                    anchors.margins: control.paddingSize
                    active: control.contentComponent !== null
                        && (!control.lazy || control.expanded || clipBox.visible)
                    sourceComponent: control.contentComponent
                }
            }
        }
    }
}
