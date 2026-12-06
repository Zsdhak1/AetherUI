pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property var navModel: []
    property int currentNavIndex: 0
    property bool navExpanded: true
    property string appTitle: ""
    property string appSubtitle: ""
    property int brandIcon: AU.IconName.AutoAwesome
    property int tone: AU.Tone.Primary
    property bool navCollapsible: true
    property bool navDragToSwitch: true
    property bool navShowActiveAccent: true

    property string pageTitle: ""
    property string pageSubtitle: ""
    property string pageBadge: ""
    property int pageBadgeTone: AU.Tone.Primary

    property bool inspectorVisible: false
    property real inspectorWidth: 260
    property real minInspectorWidth: 180
    property real maxInspectorWidth: 420
    property string inspectorTitle: ""
    property string inspectorSubtitle: ""
    property bool inspectorClosable: true
    property bool showInspectorToggle: false
    property bool showStatusBar: false

    property bool adaptiveNavigation: true
    property bool autoCollapseRailOnMedium: false
    property int navBarVariant: AU.NavigationBarVariant.Docked
    property int navBarLabelBehavior: AU.NavigationBarLabelBehavior.AlwaysShow
    property bool navBarFloating: false

    property alias navHeaderContent: shellRail.headerContent
    property alias navFooterContent: shellRail.footerContent
    property alias toolbarLeading: toolbarLeadingSlot.data
    property alias toolbarCenter: toolbarCenterSlot.data
    property alias toolbarActions: toolbarActionsSlot.data
    default property alias contentData: mainContentSlot.data
    property alias inspectorContent: inspectorSlot.data
    property alias statusBarContent: statusBarSlot.data

    readonly property AU.LayoutMetrics layoutMetrics: shellMetrics
    readonly property int sizeClass: shellMetrics.sizeClass
    readonly property bool isCompactLayout: control.adaptiveNavigation && shellMetrics.isCompact
    readonly property string activeNavigationMode: control.isCompactLayout
        ? "bar"
        : (shellRail.expanded ? "rail-expanded" : "rail-collapsed")
    readonly property bool springRunning: shellRail.springRunning || shellNavBar.springRunning

    signal navActivated(int index)

    AU.LayoutMetrics {
        id: shellMetrics
        viewportWidth: control.width
        viewportHeight: control.height
        onSizeClassChanged: {
            if (control.adaptiveNavigation && control.autoCollapseRailOnMedium
                    && shellMetrics.isMedium && control.navExpanded) {
                control.navExpanded = false
            }
        }
    }

    padding: 0
    implicitWidth: 840
    implicitHeight: 560

    Connections {
        target: control
        function onNavExpandedChanged(): void {
            if (shellRail.expanded !== control.navExpanded)
                shellRail.expanded = control.navExpanded
        }
    }

    background: Rectangle {
        color: control.AU.ThemeScope.colors.surface
    }

    contentItem: RowLayout {
        id: shellRow
        spacing: 0

        AU.NavigationRail {
            id: shellRail
            objectName: "appShellNavRail"
            visible: !control.isCompactLayout
            Layout.fillHeight: true
            model: control.navModel
            currentIndex: control.currentNavIndex
            expanded: control.navExpanded
            collapsible: control.navCollapsible
            dragToSwitch: control.navDragToSwitch
            showActiveAccent: control.navShowActiveAccent
            title: control.appTitle
            subtitle: control.appSubtitle
            brandIcon: control.brandIcon
            tone: control.tone

            onActivated: (idx) => {
                control.currentNavIndex = idx
                control.navActivated(idx)
            }

            onExpandedChanged: {
                if (control.navExpanded !== shellRail.expanded)
                    control.navExpanded = shellRail.expanded
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                id: topToolbar
                objectName: "appShellToolbar"
                Layout.fillWidth: true
                implicitHeight: control.AU.ThemeScope.metrics.toolbarHeight
                color: control.AU.ThemeScope.colors.surfaceContainerLow

                RowLayout {
                    anchors.fill: topToolbar
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    RowLayout {
                        id: toolbarLeadingSlot
                        visible: toolbarLeadingSlot.children.length > 0
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 8
                    }

                    ColumnLayout {
                        Layout.fillWidth: toolbarCenterSlot.children.length === 0
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 0

                        RowLayout {
                            Layout.fillWidth: toolbarCenterSlot.children.length === 0
                            spacing: 8

                            AU.Text {
                                visible: control.pageTitle.length > 0
                                Layout.maximumWidth: Math.max(80, topToolbar.width * 0.5)
                                Layout.alignment: Qt.AlignVCenter
                                text: control.pageTitle
                                typescale: "titleMedium"
                                color: control.AU.ThemeScope.colors.onSurface
                                elide: Text.ElideRight
                            }

                            AU.Tag {
                                id: pageBadgeTag
                                objectName: "appShellPageBadge"
                                visible: control.pageBadge.length > 0
                                Layout.alignment: Qt.AlignVCenter
                                text: control.pageBadge
                                tone: control.pageBadgeTone
                            }

                            Item {
                                Layout.fillWidth: toolbarCenterSlot.children.length === 0
                            }
                        }

                        AU.Text {
                            visible: control.pageSubtitle.length > 0
                            Layout.fillWidth: toolbarCenterSlot.children.length === 0
                            text: control.pageSubtitle
                            typescale: "bodySmall"
                            color: control.AU.ThemeScope.colors.onSurfaceVariant
                            elide: Text.ElideRight
                        }
                    }

                    Item {
                        id: toolbarCenterSlot
                        visible: toolbarCenterSlot.children.length > 0
                        Layout.fillWidth: toolbarCenterSlot.children.length > 0
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: toolbarCenterSlot.childrenRect.width
                        implicitHeight: toolbarCenterSlot.childrenRect.height
                    }

                    RowLayout {
                        id: toolbarActionsSlot
                        visible: toolbarActionsSlot.children.length > 0
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 8
                    }

                    AU.IconButton {
                        id: inspectorToggleBtn
                        objectName: "appShellInspectorToggle"
                        visible: control.showInspectorToggle
                        Layout.alignment: Qt.AlignVCenter
                        iconName: AU.IconName.ViewSidebar
                        controlSize: AU.ControlSize.Small
                        variant: control.inspectorVisible ? AU.ButtonVariant.Tonal : AU.ButtonVariant.Text
                        onClicked: control.inspectorVisible = !control.inspectorVisible

                        AU.Tooltip {
                            placement: Qt.AlignBottom
                            offset: 8
                            text: control.inspectorVisible ? "Hide inspector" : "Show inspector"
                            visible: inspectorToggleBtn.hovered
                        }
                    }
                }

                AU.Divider {
                    anchors.left: topToolbar.left
                    anchors.right: topToolbar.right
                    anchors.bottom: topToolbar.bottom
                }
            }

            AU.SplitView {
                id: bodySplit
                Layout.fillWidth: true
                Layout.fillHeight: true
                orientation: Qt.Horizontal
                tone: control.tone

                Item {
                    id: mainContentSlot
                    clip: true
                    T.SplitView.fillWidth: true
                    T.SplitView.minimumWidth: control.isCompactLayout ? 0 : 240

                    Rectangle {
                        id: compactInspectorScrim
                        anchors.fill: mainContentSlot
                        z: 50
                        visible: control.isCompactLayout && control.inspectorVisible
                        color: AU.Theme.withAlpha(AU.ThemeScope.colors.scrim, AU.ThemeScope.effectiveDark ? 0.46 : 0.32)

                        TapHandler {
                            onTapped: control.inspectorVisible = false
                        }
                    }
                }

                Rectangle {
                    id: inspectorPane
                    objectName: "appShellInspector"
                    visible: control.inspectorVisible
                    clip: true
                    T.SplitView.preferredWidth: control.isCompactLayout
                        ? Math.max(200, Math.round(control.width * 0.85))
                        : control.inspectorWidth
                    T.SplitView.minimumWidth: control.isCompactLayout
                        ? Math.min(200, Math.max(120, control.width - 48))
                        : control.minInspectorWidth
                    T.SplitView.maximumWidth: control.maxInspectorWidth
                    color: control.AU.ThemeScope.colors.surfaceContainerLow

                    ColumnLayout {
                        anchors.fill: inspectorPane
                        spacing: 0

                        Item {
                            id: inspectorHeader
                            objectName: "appShellInspectorHeader"
                            visible: control.inspectorTitle.length > 0 || control.inspectorSubtitle.length > 0
                            Layout.fillWidth: true
                            implicitHeight: Math.max(40, inspTitleCol.implicitHeight + 14)

                            RowLayout {
                                anchors.fill: inspectorHeader
                                anchors.leftMargin: 12
                                anchors.rightMargin: 8
                                spacing: 8

                                ColumnLayout {
                                    id: inspTitleCol
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: 0

                                    AU.Text {
                                        visible: control.inspectorTitle.length > 0
                                        Layout.fillWidth: true
                                        text: control.inspectorTitle
                                        typescale: "titleSmall"
                                        color: control.AU.ThemeScope.colors.onSurface
                                        elide: Text.ElideRight
                                    }

                                    AU.Text {
                                        visible: control.inspectorSubtitle.length > 0
                                        Layout.fillWidth: true
                                        text: control.inspectorSubtitle
                                        typescale: "labelSmall"
                                        color: control.AU.ThemeScope.colors.onSurfaceVariant
                                        elide: Text.ElideRight
                                    }
                                }

                                AU.IconButton {
                                    id: inspectorCloseBtn
                                    objectName: "appShellInspectorClose"
                                    visible: control.inspectorClosable
                                    Layout.alignment: Qt.AlignVCenter
                                    iconName: AU.IconName.Close
                                    controlSize: AU.ControlSize.Small
                                    variant: AU.ButtonVariant.Text
                                    onClicked: control.inspectorVisible = false
                                }
                            }
                        }

                        AU.Divider {
                            visible: inspectorHeader.visible
                            Layout.fillWidth: true
                        }

                        Item {
                            id: inspectorSlot
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.margins: 12
                        }
                    }
                }
            }

            Rectangle {
                id: statusBar
                objectName: "appShellStatusBar"
                visible: control.showStatusBar || statusBarSlot.children.length > 0
                Layout.fillWidth: true
                implicitHeight: 26
                color: control.AU.ThemeScope.colors.surfaceContainerLow

                AU.Divider {
                    anchors.left: statusBar.left
                    anchors.right: statusBar.right
                    anchors.top: statusBar.top
                }

                Item {
                    id: statusBarSlot
                    anchors.fill: statusBar
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                }
            }

            AU.NavigationBar {
                id: shellNavBar
                objectName: "appShellNavBar"
                Layout.fillWidth: true
                visible: control.isCompactLayout && control.navModel !== null && control.navModel !== undefined
                model: control.navModel
                currentIndex: control.currentNavIndex
                tone: control.tone
                variant: control.navBarVariant
                labelBehavior: control.navBarLabelBehavior
                floating: control.navBarFloating
                safeAreaBottom: 0
                onActivated: (idx) => {
                    control.currentNavIndex = idx
                    control.navActivated(idx)
                }
            }
        }
    }
}
