pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property int selectedCard: 0
    property int selectedListRow: 0
    property int leftSheetNavIndex: 0
    property string lastDialogOutcome: "Ready"
    property string lastPopoverOutcome: "Closed"
    property string lastSheetOutcome: "Ready"
    property bool prefTelemetry: true
    property bool prefAutoSave: false
    property int prefSampleRateIdx: 1
    property string lastSettingClick: "Ready"
    property int ptrRefreshCount: 0
    property string lastSwipeOutcome: "Swipe row or tap reveal"
    property int listDetailIndex: 0
    property int listDetailPreviewMode: 0
    readonly property var layoutChannelsModel: [
        { title: "Theme & Color Tokens", subtitle: "HCT seed palette & surface roles", tag: "Tokens", latency: "0.2 ms", status: "Active", role: "Style" },
        { title: "Motion Physics Engine", subtitle: "Under-damped spring transitions", tag: "Spring", latency: "0.4 ms", status: "Synced", role: "Motion" },
        { title: "SDF Shadow Pipeline", subtitle: "Analytical D3D11 corner elevation", tag: "Shader", latency: "0.6 ms", status: "GPU", role: "Render" },
        { title: "Adaptive Navigation", subtitle: "Compact to ExtraLarge breakpoints", tag: "Layout", latency: "0.3 ms", status: "Ready", role: "Shell" }
    ]
    readonly property bool springRunning: cardElevated.springRunning
        || cardFilled.springRunning
        || cardOutlined.springRunning
        || demoDialog.springRunning
        || destructiveDialog.springRunning
        || rightDrawer.springRunning
        || leftDrawer.springRunning
        || demoPopover.springRunning
        || demoBottomSheet.springRunning
        || demoActionSheet.springRunning
        || demoPullToRefresh.springRunning
        || swipeRow0.springRunning
        || swipeRow1.springRunning
        || swipeRow2.springRunning
        || demoCarousel.springRunning
        || demoPinchZoom.springRunning
        || standaloneExpander.springRunning
        || accExp1.springRunning
        || accExp2.springRunning
        || accExp3.springRunning
        || previewTitleBar.springRunning
        || listItem0.springRunning
        || listItem1.springRunning
        || listItem2.springRunning
        || listItem3.springRunning
        || demoSettingGroup.springRunning
        || demoListDetailPane.springRunning
        || openPopoverDeferred.running

    Timer {
        id: openPopoverDeferred
        interval: 240
        repeat: false
        onTriggered: demoPopover.openFor(popoverAnchorBtn)
    }

    function setPageOverlay(mode: int): void {
        openPopoverDeferred.stop()
        demoPopover.close()
        demoDialog.close()
        destructiveDialog.close()
        rightDrawer.close()
        leftDrawer.close()
        if (mode !== 12)
            demoBottomSheet.close()
        if (mode !== 13)
            demoActionSheet.close()

        if (mode === 1) {
            demoDialog.open()
        } else if (mode === 2) {
            rightDrawer.open()
        } else if (mode === 3) {
            destructiveDialog.open()
        } else if (mode === 4) {
            leftDrawer.open()
        } else if (mode === 5) {
            scaffold.snapTo(secDivider, 0)
        } else if (mode === 6) {
            scaffold.snapTo(secList, 0)
        } else if (mode === 7) {
            scaffold.snapTo(secSplit, 0)
        } else if (mode === 8) {
            scaffold.snapTo(secScroll, 0)
            const fl = alwaysVisibleScroll.contentItem as Flickable
            if (fl) {
                const maxInnerY = Math.max(0, fl.contentHeight - alwaysVisibleScroll.availableHeight)
                fl.contentY = Math.round(maxInnerY * 0.42)
            }
        } else if (mode === 10) {
            standaloneExpander.expanded = true
            accExp1.expanded = true
            scaffold.snapTo(secPopover, 0)
            openPopoverDeferred.restart()
        } else if (mode === 11) {
            scaffold.snapTo(secSettingGroup, 0)
        } else if (mode === 12) {
            demoActionSheet.close()
            demoBottomSheet.detent = AU.BottomSheetDetent.Half
            Qt.callLater(() => {
                scaffold.snapTo(secSheets, 0)
                demoBottomSheet.open()
            })
        } else if (mode === 13) {
            demoBottomSheet.close()
            Qt.callLater(() => {
                scaffold.snapTo(secSheets, 0)
                demoActionSheet.open()
            })
        } else if (mode === 14) {
            scaffold.snapTo(secMobileGestures, 0)
        } else if (mode === 15) {
            scaffold.snapTo(secMobileMedia, 0)
        } else if (mode === 16) {
            page.listDetailPreviewMode = 0
            Qt.callLater(() => scaffold.snapTo(secLayout, 0))
        } else {
            scaffold.snapTo(null, 0)
        }
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "Card", target: secCard },
            { label: "Dialog", target: secDialog },
            { label: "Drawer", target: secDrawer },
            { label: "Popover", target: secPopover },
            { label: "Sheets", target: secSheets },
            { label: "Layout Panes", target: secLayout },
            { label: "Expander", target: secExpander },
            { label: "TitleBar", target: secTitleBar },
            { label: "Divider", target: secDivider },
            { label: "ListItem", target: secList },
            { label: "SplitView", target: secSplit },
            { label: "SettingGroup", target: secSettingGroup },
            { label: "ScrollView", target: secScroll },
            { label: "Touch Gestures", target: secMobileGestures },
            { label: "Media & Zoom", target: secMobileMedia }
        ]

        AU.ResponsiveGrid {
            id: containGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            // 1. Card
            Gallery.GallerySection {
                id: secCard
                Layout.columnSpan: containGrid.effectiveColumns
                Layout.fillWidth: true
                title: "Card"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Card {
                            id: cardElevated
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Elevated
                            interactive: true
                            showSelectedIndicator: true
                            selected: page.selectedCard === 0
                            onClicked: page.selectedCard = 0

                            ColumnLayout {
                                width: parent.width
                                spacing: 8
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.rightMargin: 24
                                    spacing: 8
                                    Rectangle {
                                        width: 30
                                        height: 30
                                        radius: 8
                                        color: AU.ThemeScope.colors.primaryContainer
                                        AU.Icon { anchors.centerIn: parent; name: AU.IconName.Layers; size: 17; color: AU.ThemeScope.colors.onPrimaryContainer }
                                    }
                                    AU.Text { text: "Elevated Card"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                }
                                AU.Text {
                                    Layout.fillWidth: true
                                    text: "Primary elevated workspace card surface."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                                AU.Text {
                                    text: page.selectedCard === 0 ? "Selected · Elevated" : "Elevated"
                                    typescale: "labelSmall"
                                    color: page.selectedCard === 0 ? AU.ThemeScope.colors.primary : AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }
                        }

                        AU.Card {
                            id: cardFilled
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Filled
                            interactive: true
                            showSelectedIndicator: true
                            selected: page.selectedCard === 1
                            onClicked: page.selectedCard = 1

                            ColumnLayout {
                                width: parent.width
                                spacing: 8
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.rightMargin: 24
                                    spacing: 8
                                    Rectangle {
                                        width: 30
                                        height: 30
                                        radius: 8
                                        color: AU.ThemeScope.colors.secondaryContainer
                                        AU.Icon { anchors.centerIn: parent; name: AU.IconName.Palette; size: 17; color: AU.ThemeScope.colors.onSecondaryContainer }
                                    }
                                    AU.Text { text: "Filled Card"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                }
                                AU.Text {
                                    Layout.fillWidth: true
                                    text: "Tonal container surface for grouped content."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                                AU.Text {
                                    text: page.selectedCard === 1 ? "Selected · Tonal" : "Tonal Container"
                                    typescale: "labelSmall"
                                    color: page.selectedCard === 1 ? AU.ThemeScope.colors.primary : AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }
                        }

                        AU.Card {
                            id: cardOutlined
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Outlined
                            interactive: true
                            showSelectedIndicator: true
                            selected: page.selectedCard === 2
                            onClicked: page.selectedCard = 2

                            ColumnLayout {
                                width: parent.width
                                spacing: 8
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.rightMargin: 24
                                    spacing: 8
                                    Rectangle {
                                        width: 30
                                        height: 30
                                        radius: 8
                                        color: AU.ThemeScope.colors.infoContainer
                                        AU.Icon { anchors.centerIn: parent; name: AU.IconName.Tune; size: 17; color: AU.ThemeScope.colors.onInfoContainer }
                                    }
                                    AU.Text { text: "Outlined Card"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                }
                                AU.Text {
                                    Layout.fillWidth: true
                                    text: "Subtle hairline border for secondary panels."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                                AU.Text {
                                    text: page.selectedCard === 2 ? "Selected · Outlined" : "Outlined"
                                    typescale: "labelSmall"
                                    color: page.selectedCard === 2 ? AU.ThemeScope.colors.primary : AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }
                        }
                    }
                }

            // 2 & 3 side-by-side: Dialog & Drawer
            Gallery.GallerySection {
                id: secDialog
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "Dialog"

                headerExtra: AU.Text {
                    text: page.lastDialogOutcome
                    typescale: "labelSmall"
                    color: AU.ThemeScope.colors.primary
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 10
                    AU.Button {
                        text: "Open Standard Dialog"
                        iconName: AU.IconName.OpenInNew
                        variant: AU.ButtonVariant.Filled
                        onClicked: demoDialog.open()
                    }
                    AU.Button {
                        text: "Destructive Confirm"
                        iconName: AU.IconName.Delete
                        variant: AU.ButtonVariant.Tonal
                        tone: AU.Tone.Danger
                        onClicked: destructiveDialog.open()
                    }
                }
            }

            Gallery.GallerySection {
                id: secDrawer
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "Drawer"

                Flow {
                    Layout.fillWidth: true
                    spacing: 10
                    AU.Button {
                        text: "Open Right Inspector"
                        iconName: AU.IconName.DockToRight
                        variant: AU.ButtonVariant.Filled
                        onClicked: rightDrawer.open()
                    }
                    AU.Button {
                        text: "Open Floating Sheet"
                        iconName: AU.IconName.DockToLeft
                        variant: AU.ButtonVariant.Outlined
                        onClicked: leftDrawer.open()
                    }
                }
            }

            // 4 & 5 side-by-side: Popover & Mobile Sheets
            Gallery.GallerySection {
                id: secPopover
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "Popover"

                headerExtra: AU.Text {
                    text: page.lastPopoverOutcome
                    typescale: "labelSmall"
                    color: AU.ThemeScope.colors.primary
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 12

                    AU.Button {
                        id: popoverAnchorBtn
                        text: "Open Rich Popover"
                        iconName: AU.IconName.Tune
                        variant: AU.ButtonVariant.Filled
                        onClicked: demoPopover.toggleFor(popoverAnchorBtn)
                    }

                    AU.ComboBox {
                        width: 256
                        searchable: true
                        multiSelect: true
                        clearable: true
                        placeholderText: "Multi-Select Tags..."
                        model: ["Design", "Components", "Motion", "Typography", "Layout"]
                        selectedIndices: [0, 2]
                    }
                }
            }

            Gallery.GallerySection {
                id: secSheets
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "BottomSheet & ActionSheet"

                headerExtra: AU.Text {
                    text: page.lastSheetOutcome
                    typescale: "labelSmall"
                    color: AU.ThemeScope.colors.primary
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 10

                    AU.Button {
                        text: "BottomSheet (Half)"
                        iconName: AU.IconName.Layers
                        variant: AU.ButtonVariant.Filled
                        onClicked: {
                            demoBottomSheet.detent = AU.BottomSheetDetent.Half
                            demoBottomSheet.open()
                        }
                    }

                    AU.Button {
                        text: "BottomSheet (Peek)"
                        variant: AU.ButtonVariant.Tonal
                        onClicked: {
                            demoBottomSheet.detent = AU.BottomSheetDetent.Peek
                            demoBottomSheet.open()
                        }
                    }

                    AU.Button {
                        text: "ActionSheet"
                        iconName: AU.IconName.Menu
                        variant: AU.ButtonVariant.Outlined
                        onClicked: demoActionSheet.open()
                    }
                }
            }

            // 6. Responsive Layout (ListDetailPane & ResponsiveGrid)
            Gallery.GallerySection {
                id: secLayout
                Layout.columnSpan: containGrid.effectiveColumns
                Layout.fillWidth: true
                title: "ListDetailPane & ResponsiveGrid"

                headerExtra: RowLayout {
                    spacing: 10
                    AU.Tag {
                        text: demoListDetailPane.isDualPane ? "Dual Pane" : "Compact Slide"
                        tone: AU.Tone.Primary
                    }
                    AU.SegmentedControl {
                        controlSize: AU.ControlSize.Small
                        currentIndex: page.listDetailPreviewMode
                        model: ["Dual-Pane", "Compact"]
                        onActivated: (idx) => { page.listDetailPreviewMode = idx }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 336
                    radius: AU.Theme.metrics.radiusMd
                    color: AU.ThemeScope.colors.surfaceContainerLowest
                    border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                    border.color: AU.ThemeScope.colors.outlineVariant
                    clip: true

                    AU.ListDetailPane {
                        id: demoListDetailPane
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 16, page.listDetailPreviewMode === 1 ? 390 : 960)
                        height: parent.height - 16
                        listWidth: 270
                        minListWidth: 220
                        maxListWidth: 360
                        compactBreakpoint: 600
                        detailTitle: page.layoutChannelsModel[page.listDetailIndex].title
                        detailActive: page.listDetailPreviewMode === 1

                        Behavior on width {
                            enabled: !AU.Theme.reduceMotion
                            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                        }

                        onBackRequested: {
                            demoListDetailPane.detailActive = false
                        }

                        listContent: AU.Card {
                            anchors.fill: parent
                            variant: AU.CardVariant.Filled
                            clipContent: true
                            padding: 6

                            AU.ScrollView {
                                anchors.fill: parent
                                contentWidth: availableWidth

                                ColumnLayout {
                                    width: parent.width
                                    spacing: 2

                                    Repeater {
                                        model: page.layoutChannelsModel
                                        AU.ListItem {
                                            required property int index
                                            required property var modelData
                                            Layout.fillWidth: true
                                            title: modelData.title
                                            subtitle: modelData.subtitle
                                            trailingText: modelData.tag
                                            selected: page.listDetailIndex === index
                                            showSelectedIndicator: true
                                            showDivider: index < 3
                                            onClicked: {
                                                page.listDetailIndex = index
                                                if (!demoListDetailPane.isDualPane)
                                                    demoListDetailPane.detailActive = true
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        detailContent: AU.Card {
                            anchors.fill: parent
                            variant: AU.CardVariant.Elevated
                            elevation: 0
                            clipContent: true
                            padding: 16

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 14

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: page.layoutChannelsModel[page.listDetailIndex].title
                                        typescale: "titleMedium"
                                        elide: Text.ElideRight
                                    }
                                    AU.Tag {
                                        text: page.layoutChannelsModel[page.listDetailIndex].status
                                        tone: AU.Tone.Success
                                    }
                                }

                                AU.Text {
                                    Layout.fillWidth: true
                                    text: page.layoutChannelsModel[page.listDetailIndex].subtitle
                                    typescale: "bodyMedium"
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                    wrapMode: Text.WordWrap
                                }

                                AU.ResponsiveGrid {
                                    Layout.fillWidth: true
                                    compactColumns: 1
                                    mediumColumns: 3
                                    expandedColumns: 3
                                    largeColumns: 3
                                    extraLargeColumns: 3

                                    AU.Card {
                                        Layout.fillWidth: true
                                        variant: AU.CardVariant.Filled
                                        padding: 10
                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 2
                                            AU.Text { text: "Category"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                                            AU.Text { text: page.layoutChannelsModel[page.listDetailIndex].role; typescale: "titleSmall" }
                                        }
                                    }

                                    AU.Card {
                                        Layout.fillWidth: true
                                        variant: AU.CardVariant.Filled
                                        padding: 10
                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 2
                                            AU.Text { text: "Latency"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                                            AU.Text { text: page.layoutChannelsModel[page.listDetailIndex].latency; typescale: "titleSmall"; tabularNumbers: true }
                                        }
                                    }

                                    AU.Card {
                                        Layout.fillWidth: true
                                        variant: AU.CardVariant.Filled
                                        padding: 10
                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 2
                                            AU.Text { text: "Preset"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                                            AU.Text { text: page.layoutChannelsModel[page.listDetailIndex].tag; typescale: "titleSmall" }
                                        }
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }
                }
            }

            // 7. Expander & Accordion
            Gallery.GallerySection {
                id: secExpander
                Layout.columnSpan: containGrid.effectiveColumns
                Layout.fillWidth: true
                title: "Expander & Accordion"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14
                        Layout.alignment: Qt.AlignTop

                        AU.Expander {
                            id: standaloneExpander
                            Layout.fillWidth: true
                            Layout.preferredWidth: 50
                            Layout.alignment: Qt.AlignTop
                            expanded: true
                            iconName: AU.IconName.Tune
                            title: "Standalone Expander"
                            subtitle: "Independent collapsible section"
                            headerTrailing: AU.Tag { text: "Active"; tone: AU.Tone.Success }

                            ColumnLayout {
                                width: parent ? parent.width : 300
                                spacing: 6
                                AU.Text {
                                    Layout.fillWidth: true
                                    text: "Spring-driven clip viewport reveals body content without stretching."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                                AU.Switch { text: "Auto-Save Drafts"; checked: true }
                            }
                        }

                        AU.Accordion {
                            id: demoAccordion
                            Layout.fillWidth: true
                            Layout.preferredWidth: 50
                            Layout.alignment: Qt.AlignTop
                            exclusive: true
                            spacing: 6

                            AU.Expander {
                                id: accExp1
                                expanded: true
                                iconName: AU.IconName.Tune
                                title: "Accordion #1 · General"
                                subtitle: "Exclusive mode collapses siblings"

                                AU.Text {
                                    width: parent ? parent.width : 280
                                    text: "Configure workspace defaults and startup behavior."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }

                            AU.Expander {
                                id: accExp2
                                expanded: false
                                iconName: AU.IconName.Notifications
                                title: "Accordion #2 · Notifications"
                                subtitle: "Click to expand and collapse #1"

                                AU.Text {
                                    width: parent ? parent.width : 280
                                    text: "Manage toast alerts, sounds, and reminder thresholds."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }

                            AU.Expander {
                                id: accExp3
                                expanded: false
                                iconName: AU.IconName.Memory
                                title: "Accordion #3 · RHI Shader Cache"
                                subtitle: "Analytical SDF shadow pipeline"

                                AU.Text {
                                    width: parent ? parent.width : 280
                                    text: "Pre-baked .qsb fragment shaders loaded at startup."
                                    typescale: "bodySmall"
                                    wrapMode: Text.WordWrap
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }
                        }
                    }
                }

                // 8. TitleBar & Window
                Gallery.GallerySection {
                    id: secTitleBar
                    Layout.columnSpan: containGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "TitleBar & Window"

                    AU.Card {
                        Layout.fillWidth: true
                        variant: AU.CardVariant.Outlined
                        padding: 0
                        clip: true

                        AU.TitleBar {
                            id: previewTitleBar
                            width: parent.width
                            title: "Aether Studio · Workspace"
                            iconName: AU.IconName.AutoAwesome
                            macOsTrafficLightInset: false
                            showSystemButtons: true

                            leadingContent: AU.Tag {
                                text: "v0.1"
                                tone: AU.Tone.Primary
                                controlSize: AU.ControlSize.Small
                            }

                            centerContent: Item {
                                implicitHeight: barQuickSearch.implicitHeight
                                implicitWidth: 260
                                AU.TextField {
                                    id: barQuickSearch
                                    anchors.centerIn: parent
                                    width: Math.min(240, parent.width)
                                    controlSize: AU.ControlSize.Small
                                    pill: true
                                    leadingIcon: AU.IconName.Search
                                    placeholderText: "Search commands (Ctrl+K)..."
                                }
                            }

                            trailingContent: AU.Tag {
                                text: "OverlayHost Ready"
                                tone: AU.Tone.Success
                                iconName: AU.IconName.CheckCircle
                                controlSize: AU.ControlSize.Small
                            }
                        }
                    }
                }

                // 9. Divider (2-col with ListItem)
                Gallery.GallerySection {
                    id: secDivider
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Divider"

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Text { text: "Full Width & Inset Hairlines:"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        AU.Divider { Layout.fillWidth: true }
                        AU.Divider { Layout.fillWidth: true; insetStart: 24; insetEnd: 24 }

                        AU.Text { text: "Strong, Edge-Fade & Dashed Variants:"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        AU.Divider { Layout.fillWidth: true; strong: true }
                        AU.Divider { Layout.fillWidth: true; fadeEdges: true; strong: true }
                        AU.Divider { Layout.fillWidth: true; dashed: true; dashLength: 6; dashGap: 4 }

                        AU.Text { text: "Inline Labeled & Tonal Section Dividers:"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        AU.Divider {
                            Layout.fillWidth: true
                            label: "GENERAL OPTIONS"
                            iconName: AU.IconName.Bolt
                            tone: AU.Tone.Primary
                            fadeEdges: true
                        }
                        AU.Divider {
                            Layout.fillWidth: true
                            label: "Layout Section"
                            labelAlignment: Qt.AlignLeft
                            strong: true
                        }
                        AU.Divider {
                            Layout.fillWidth: true
                            label: "Right Aligned"
                            labelAlignment: Qt.AlignRight
                            dashed: true
                            tone: AU.Tone.Info
                        }

                        AU.Text { text: "Vertical Inline Separators:"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        RowLayout {
                            spacing: 14
                            AU.Text { text: "Left Block"; typescale: "bodySmall" }
                            AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 20 }
                            AU.Text { text: "Strong"; typescale: "bodySmall" }
                            AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 20; strong: true }
                            AU.Text { text: "Edge Fade"; typescale: "bodySmall" }
                            AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 22; fadeEdges: true; tone: AU.Tone.Primary }
                            AU.Text { text: "Dashed"; typescale: "bodySmall" }
                            AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 22; dashed: true; dashLength: 4; dashGap: 3 }
                            AU.Text { text: "Right Block"; typescale: "bodySmall" }
                        }
                    }
                }

                // 10. ListItem (2-col with Divider)
                Gallery.GallerySection {
                    id: secList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "ListItem"

                    AU.Card {
                        Layout.fillWidth: true
                        variant: AU.CardVariant.Outlined
                        padding: 6

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 0

                            AU.ListItem {
                                id: listItem0
                                Layout.fillWidth: true
                                leadingIcon: AU.IconName.CheckCircle
                                leadingIconFilled: true
                                leadingBadge: true
                                tone: AU.Tone.Success
                                overline: "CLOUD SYNC"
                                title: "Workspace Synced"
                                subtitle: "All local drafts and preferences are up to date"
                                trailingText: "Just now"
                                tabularNumbers: true
                                badgeCount: 2
                                badgeTone: AU.Tone.Success
                                showSelectedIndicator: true
                                showDivider: true
                                selected: page.selectedListRow === 0
                                onClicked: page.selectedListRow = 0
                            }
                            AU.ListItem {
                                id: listItem1
                                Layout.fillWidth: true
                                leadingIcon: AU.IconName.Memory
                                leadingBadge: true
                                tone: AU.Tone.Info
                                title: "D3D11 RHI Shader Pipeline"
                                subtitle: "Zero offscreen FBO passes for rounded elevation"
                                trailingText: "5.66 KB"
                                tabularNumbers: true
                                trailingIcon: AU.IconName.ChevronRight
                                showSelectedIndicator: true
                                showDivider: true
                                selected: page.selectedListRow === 1
                                onClicked: page.selectedListRow = 1
                            }
                            AU.ListItem {
                                id: listItem2
                                Layout.fillWidth: true
                                leadingIcon: AU.IconName.Warning
                                leadingBadge: true
                                tone: AU.Tone.Warning
                                title: "Storage Usage Warning"
                                subtitle: "Notification triggers when cache approaches limit"
                                trailingContent: AU.Tag {
                                    text: "85%"
                                    tone: AU.Tone.Warning
                                    tabularNumbers: true
                                }
                                trailingIcon: AU.IconName.ChevronRight
                                showSelectedIndicator: true
                                showDivider: true
                                selected: page.selectedListRow === 2
                                onClicked: page.selectedListRow = 2
                            }
                            AU.ListItem {
                                id: listItem3
                                Layout.fillWidth: true
                                leadingIcon: AU.IconName.Tune
                                leadingBadge: true
                                tone: AU.Tone.Primary
                                title: "Automatic Background Sync"
                                subtitle: "Sync theme changes quietly across open windows"
                                trailingContent: AU.Switch {
                                    checked: true
                                    tone: AU.Tone.Primary
                                }
                                showSelectedIndicator: true
                                selected: page.selectedListRow === 3
                                onClicked: page.selectedListRow = 3
                            }
                        }
                    }
                }

                // 11. SplitView
                Gallery.GallerySection {
                    id: secSplit
                    Layout.columnSpan: containGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "SplitView"

                    headerExtra: AU.Button {
                        text: "Reset Layout"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: {
                            splitLeftPane.T.SplitView.preferredWidth = 260
                            splitBottomPane.T.SplitView.preferredHeight = 92
                        }
                    }

                    AU.SplitView {
                        id: demoHSplit
                        Layout.fillWidth: true
                        Layout.preferredHeight: 234
                        orientation: Qt.Horizontal
                        tone: AU.Tone.Primary
                        onHandleDoubleClicked: splitLeftPane.T.SplitView.preferredWidth = 260

                        AU.Card {
                            id: splitLeftPane
                            T.SplitView.preferredWidth: 260
                            T.SplitView.minimumWidth: 170
                            T.SplitView.maximumWidth: 420
                            variant: AU.CardVariant.Outlined
                            clipContent: true
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Text { text: "Project Explorer"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                    AU.Tag {
                                        text: Math.round(splitLeftPane.width) + " px"
                                        tone: AU.Tone.Primary
                                        tabularNumbers: true
                                    }
                                }

                                AU.ListItem {
                                    Layout.fillWidth: true
                                    leadingIcon: AU.IconName.Folder
                                    title: "Workspace Folder"
                                    trailingText: "8 files"
                                    tabularNumbers: true
                                    selected: true
                                }

                                AU.ListItem {
                                    Layout.fillWidth: true
                                    leadingIcon: AU.IconName.Palette
                                    title: "Design Tokens"
                                    trailingText: "12 items"
                                    tabularNumbers: true
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        AU.SplitView {
                            id: demoVSplit
                            orientation: Qt.Vertical
                            tone: AU.Tone.Info
                            T.SplitView.fillWidth: true
                            T.SplitView.minimumWidth: 280
                            onHandleDoubleClicked: splitBottomPane.T.SplitView.preferredHeight = 92

                            AU.Card {
                                id: splitTopPane
                                T.SplitView.fillHeight: true
                                T.SplitView.minimumHeight: 84
                                variant: AU.CardVariant.Outlined
                                clipContent: true
                                padding: 12

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        AU.Text { text: "Main Canvas"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                        AU.Tag {
                                            text: Math.round(splitTopPane.width) + " × " + Math.round(splitTopPane.height) + " px"
                                            tone: AU.Tone.Info
                                            tabularNumbers: true
                                        }
                                    }

                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: "Drag vertical or horizontal pill handles; double-click to reset."
                                        typescale: "bodySmall"
                                        wrapMode: Text.WordWrap
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }

                                    Item { Layout.fillHeight: true }
                                }
                            }

                            AU.Card {
                                id: splitBottomPane
                                T.SplitView.preferredHeight: 92
                                T.SplitView.minimumHeight: 76
                                T.SplitView.maximumHeight: 140
                                variant: AU.CardVariant.Outlined
                                clipContent: true
                                padding: 10

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 4

                                    RowLayout {
                                        Layout.fillWidth: true
                                        AU.Text { text: "Output Console"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                        AU.Tag {
                                            text: Math.round(splitBottomPane.height) + " px"
                                            tone: AU.Tone.Neutral
                                            tabularNumbers: true
                                        }
                                    }

                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: "[D3D11 RHI] analytical_sdf=ok · aot=98.02% · split_handle=10px"
                                        typescale: "bodySmall"
                                        tabularNumbers: true
                                        elide: Text.ElideRight
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }
                                }
                            }
                        }
                    }
                }

                // 12. SettingGroup & SettingRow
                Gallery.GallerySection {
                    id: secSettingGroup
                    Layout.columnSpan: containGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "SettingGroup & SettingRow"

                    headerExtra: AU.Text {
                        text: page.lastSettingClick
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }

                    AU.SettingGroup {
                        id: demoSettingGroup
                        Layout.fillWidth: true
                        title: "General & Workspace Preferences"
                        subtitle: "Grouped desktop settings with unified gliding hover tracking"

                        AU.SettingRow {
                            iconName: AU.IconName.Tune
                            iconFilled: true
                            tone: AU.Tone.Primary
                            title: "Hardware Acceleration"
                            description: "Render shadow shaders and transitions on GPU."
                            badgeText: "Enabled"
                            AU.Switch {
                                checked: page.prefTelemetry
                                onToggled: page.prefTelemetry = checked
                            }
                        }

                        AU.SettingRow {
                            iconName: AU.IconName.History
                            tone: AU.Tone.Info
                            title: "Auto-Save Interval"
                            description: "Periodic snapshot frequency for open documents."
                            AU.ComboBox {
                                Layout.preferredWidth: 148
                                controlSize: AU.ControlSize.Small
                                model: ["Every 1 min", "Every 5 min", "Every 15 min"]
                                currentIndex: page.prefSampleRateIdx
                                onActivated: (idx) => { page.prefSampleRateIdx = idx }
                            }
                        }

                        AU.SettingRow {
                            iconName: AU.IconName.Save
                            tone: AU.Tone.Success
                            title: "Auto-Backup Projects"
                            description: "Persist theme presets and workspace layout on exit."
                            AU.Switch {
                                checked: page.prefAutoSave
                                tone: AU.Tone.Success
                                onToggled: page.prefAutoSave = checked
                            }
                        }

                        AU.SettingRow {
                            iconName: AU.IconName.Shield
                            tone: AU.Tone.Warning
                            title: "Privacy & Security"
                            description: "Manage permissions, backups, and confirmation prompts."
                            badgeText: "Standard"
                            clickable: true
                            onClicked: page.lastSettingClick = "Clicked: Privacy & Security"
                        }
                    }

                    AU.Card {
                        Layout.fillWidth: true
                        variant: AU.CardVariant.Outlined
                        padding: 2

                        AU.SettingRow {
                            width: parent.width
                            iconName: AU.IconName.Terminal
                            tone: AU.Tone.Neutral
                            title: "Standalone SettingRow"
                            description: "CLI integration and script shortcuts."
                            showDivider: false
                            clickable: true
                            onClicked: page.lastSettingClick = "Clicked: Standalone Row"
                        }
                    }
                }

                // 13. ScrollView & ScrollBar
                Gallery.GallerySection {
                    id: secScroll
                    Layout.columnSpan: containGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "ScrollView & ScrollBar"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Card {
                            Layout.fillWidth: true
                            variant: AU.CardVariant.Outlined
                            padding: 10

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Text { text: "Auto-Fade Overlay"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                    AU.Tag { text: "Hover Widen"; tone: AU.Tone.Neutral }
                                }

                                AU.ScrollView {
                                    id: autoFadeScroll
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 168
                                    contentWidth: availableWidth
                                    horizontalPolicy: T.ScrollBar.AlwaysOff
                                    showEdgeFades: true
                                    edgeFadeColor: AU.ThemeScope.colors.surfaceContainerLowest

                                    Column {
                                        width: autoFadeScroll.availableWidth
                                        spacing: 4
                                        Repeater {
                                            model: 12
                                            AU.ListItem {
                                                required property int index
                                                width: parent.width - 14
                                                title: "Auto-Fade Item #" + (index + 1)
                                                trailingText: ((index + 1) * 1.25).toFixed(2) + " ms"
                                                tabularNumbers: true
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        AU.Card {
                            Layout.fillWidth: true
                            variant: AU.CardVariant.Outlined
                            padding: 10

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Text { text: "Always-Visible · Right Docked"; typescale: "titleSmall"; Layout.fillWidth: true; elide: Text.ElideRight }
                                    AU.Tag {
                                        readonly property var _vBar: alwaysVisibleScroll.T.ScrollBar.vertical
                                        text: (_vBar && _vBar.size < 1.0)
                                            ? Math.round((_vBar.position / Math.max(0.001, 1.0 - _vBar.size)) * 100) + "%"
                                            : "0%"
                                        tone: AU.Tone.Primary
                                        tabularNumbers: true
                                    }
                                }

                                AU.ScrollView {
                                    id: alwaysVisibleScroll
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 168
                                    contentWidth: availableWidth
                                    alwaysVisible: true
                                    verticalPolicy: T.ScrollBar.AlwaysOn
                                    horizontalPolicy: T.ScrollBar.AlwaysOff
                                    showEdgeFades: true
                                    scrollBarTone: AU.Tone.Primary
                                    edgeFadeColor: AU.ThemeScope.colors.surfaceContainerLowest

                                    Column {
                                        width: alwaysVisibleScroll.availableWidth
                                        spacing: 4
                                        Repeater {
                                            model: 12
                                            AU.ListItem {
                                                required property int index
                                                width: parent.width - 14
                                                title: "Always-Visible Item #" + (index + 1)
                                                trailingText: ((index + 1) * 8).toString() + " items"
                                                tabularNumbers: true
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 14-15. PullToRefresh & SwipeListItem
                Gallery.GallerySection {
                    id: secMobileGestures
                    Layout.columnSpan: containGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "PullToRefresh & SwipeListItem"

                    Timer {
                        id: refreshFinishTimer
                        interval: 750
                        repeat: false
                        onTriggered: demoPullToRefresh.finishRefresh()
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        // PullToRefresh card
                        AU.Card {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 50
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Elevated
                            elevation: 0
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: "AU.PullToRefresh"
                                        typescale: "titleSmall"
                                    }

                                    AU.Tag {
                                        text: demoPullToRefresh.refreshing
                                            ? "Refreshing..."
                                            : (page.ptrRefreshCount > 0 ? ("Updated · " + page.ptrRefreshCount) : "Ready")
                                        tone: demoPullToRefresh.refreshing ? AU.Tone.Info : AU.Tone.Success
                                        tabularNumbers: true
                                    }

                                    AU.Button {
                                        text: "Simulate Refresh"
                                        iconName: AU.IconName.Refresh
                                        controlSize: AU.ControlSize.Small
                                        variant: AU.ButtonVariant.Tonal
                                        enabled: !demoPullToRefresh.refreshing
                                        onClicked: demoPullToRefresh.triggerRefresh()
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 196
                                    radius: AU.ThemeScope.metrics.radiusMd
                                    color: AU.ThemeScope.colors.surfaceContainerLowest
                                    border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                                    border.color: AU.ThemeScope.colors.outlineVariant
                                    clip: true

                                    AU.PullToRefresh {
                                        id: demoPullToRefresh
                                        anchors.fill: parent
                                        target: ptrListView
                                        onRefreshRequested: {
                                            page.ptrRefreshCount += 1
                                            refreshFinishTimer.restart()
                                        }

                                        ListView {
                                            id: ptrListView
                                            anchors.fill: parent
                                            boundsBehavior: Flickable.DragAndOvershootBounds
                                            spacing: 2
                                            model: [
                                                "Overview Digest #1",
                                                "Component Metrics #2",
                                                "Motion Curve Notes #3",
                                                "Layout Tokens #4",
                                                "Accessibility Audit #5",
                                                "Sample Bundle #6"
                                            ]

                                            delegate: Item {
                                                id: ptrRow
                                                required property int index
                                                required property string modelData
                                                width: ptrListView.width
                                                height: 38

                                                RowLayout {
                                                    anchors.fill: ptrRow
                                                    anchors.leftMargin: 12
                                                    anchors.rightMargin: 12
                                                    spacing: 10

                                                    AU.Icon {
                                                        name: AU.IconName.Article
                                                        size: 16
                                                        color: AU.ThemeScope.colors.primary
                                                    }

                                                    AU.Text {
                                                        Layout.fillWidth: true
                                                        text: ptrRow.modelData
                                                        typescale: "bodySmall"
                                                        elide: Text.ElideRight
                                                    }

                                                    AU.Text {
                                                        text: "v" + (page.ptrRefreshCount + 1) + "." + ptrRow.index
                                                        typescale: "labelSmall"
                                                        tabularNumbers: true
                                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // SwipeListItem card
                        AU.Card {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 50
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Elevated
                            elevation: 0
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: "AU.SwipeListItem"
                                        typescale: "titleSmall"
                                    }

                                    AU.Button {
                                        text: "Left"
                                        controlSize: AU.ControlSize.Small
                                        variant: AU.ButtonVariant.Outlined
                                        onClicked: swipeRow0.openLeading ? swipeRow0.closeActions() : swipeRow0.openLeadingActions()
                                    }

                                    AU.Button {
                                        text: "Right"
                                        controlSize: AU.ControlSize.Small
                                        variant: AU.ButtonVariant.Outlined
                                        onClicked: swipeRow1.openTrailing ? swipeRow1.closeActions() : swipeRow1.openTrailingActions()
                                    }

                                    AU.Tag {
                                        text: page.lastSwipeOutcome
                                        tone: AU.Tone.Primary
                                    }
                                }

                                AU.SwipeListItem {
                                    id: swipeRow0
                                    Layout.fillWidth: true
                                    leadingIcon: AU.IconName.Article
                                    title: "Design Review Notes"
                                    subtitle: "Swipe right to pin · Swipe left for actions"
                                    trailingText: "Today"
                                    leadingActions: [
                                        { id: "pin", label: "Pin", icon: AU.IconName.PushPin, tone: AU.Tone.Primary }
                                    ]
                                    trailingActions: [
                                        { id: "save", label: "Save", icon: AU.IconName.Bookmark, tone: AU.Tone.Info },
                                        { id: "delete", label: "Delete", icon: AU.IconName.Delete, tone: AU.Tone.Danger }
                                    ]
                                    onClicked: page.lastSwipeOutcome = "Tapped Item #1"
                                    onActionTriggered: (aid, side) => {
                                        page.lastSwipeOutcome = aid + (side < 0 ? " (Left)" : " (Right)")
                                    }
                                }

                                AU.SwipeListItem {
                                    id: swipeRow1
                                    Layout.fillWidth: true
                                    leadingIcon: AU.IconName.Folder
                                    title: "Release Checklist"
                                    subtitle: "Full-swipe trailing triggers last action"
                                    badgeCount: 3
                                    leadingActions: [
                                        { id: "done", label: "Done", icon: AU.IconName.Check, tone: AU.Tone.Success }
                                    ]
                                    trailingActions: [
                                        { id: "archive", label: "Archive", icon: AU.IconName.FolderOpen, tone: AU.Tone.Warning },
                                        { id: "delete", label: "Delete", icon: AU.IconName.Delete, tone: AU.Tone.Danger }
                                    ]
                                    onClicked: page.lastSwipeOutcome = "Tapped Item #2"
                                    onActionTriggered: (aid, side) => {
                                        page.lastSwipeOutcome = aid + (side < 0 ? " (Left)" : " (Right)")
                                    }
                                }

                                AU.SwipeListItem {
                                    id: swipeRow2
                                    Layout.fillWidth: true
                                    leadingIcon: AU.IconName.Tune
                                    title: "Workspace Drafts"
                                    subtitle: "Drag or use Left / Right buttons above"
                                    trailingText: "Draft"
                                    leadingActions: [
                                        { id: "pin", label: "Pin", icon: AU.IconName.PushPin, tone: AU.Tone.Primary }
                                    ]
                                    trailingActions: [
                                        { id: "remove", label: "Remove", icon: AU.IconName.Delete, tone: AU.Tone.Danger }
                                    ]
                                    onClicked: page.lastSwipeOutcome = "Tapped Item #3"
                                    onActionTriggered: (aid, side) => {
                                        page.lastSwipeOutcome = aid + (side < 0 ? " (Left)" : " (Right)")
                                    }
                                }
                            }
                        }
                    }
                }

                // 16-19. Carousel, PageIndicator & PinchZoomView
                Gallery.GallerySection {
                    id: secMobileMedia
                    Layout.columnSpan: containGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Carousel, PageIndicator & PinchZoomView"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        AU.Card {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 50
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Elevated
                            elevation: 0
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: "AU.Carousel & AU.PageIndicator"
                                        typescale: "titleSmall"
                                    }
                                    AU.Tag {
                                        text: "Slide " + (demoCarousel.currentIndex + 1) + " / " + demoCarousel.count
                                        tone: AU.Tone.Primary
                                        tabularNumbers: true
                                    }
                                }

                                AU.Carousel {
                                    id: demoCarousel
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 204
                                    model: [
                                        { title: "Adaptive Motion", subtitle: "Spring physics and velocity-preserving transitions.", tag: "Card 1", icon: AU.IconName.AutoAwesome },
                                        { title: "Surface Hierarchy", subtitle: "Layered elevation containers with subtle rims.", tag: "Card 2", icon: AU.IconName.Layers },
                                        { title: "Touch Ergonomics", subtitle: "Comfortable swipe targets and edge feedback.", tag: "Card 3", icon: AU.IconName.TouchApp },
                                        { title: "Dynamic Color", subtitle: "Tonal palettes generated cleanly from any seed.", tag: "Card 4", icon: AU.IconName.Palette }
                                    ]
                                }
                            }
                        }

                        AU.Card {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 50
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Elevated
                            elevation: 0
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Text {
                                        Layout.fillWidth: true
                                        text: "AU.PinchZoomView"
                                        typescale: "titleSmall"
                                    }
                                    AU.Tag {
                                        text: Math.round(demoPinchZoom.zoomScale * 100) + "%"
                                        tone: demoPinchZoom.zoomed ? AU.Tone.Info : AU.Tone.Neutral
                                        tabularNumbers: true
                                    }
                                }

                                AU.PinchZoomView {
                                    id: demoPinchZoom
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 204
                                    wheelRequiresModifier: true

                                    // Vector geometric canvas inside PinchZoomView
                                    Item {
                                        anchors.fill: parent
                                        anchors.margins: 14

                                        ColumnLayout {
                                            anchors.centerIn: parent
                                            spacing: 10

                                            Row {
                                                Layout.alignment: Qt.AlignHCenter
                                                spacing: 10

                                                Repeater {
                                                    model: [
                                                        { c: AU.ThemeScope.colors.primary, ic: AU.IconName.Palette },
                                                        { c: AU.ThemeScope.colors.tertiary, ic: AU.IconName.AutoAwesome },
                                                        { c: AU.ThemeScope.colors.success, ic: AU.IconName.CheckCircle },
                                                        { c: AU.ThemeScope.colors.info, ic: AU.IconName.Layers }
                                                    ]

                                                    Rectangle {
                                                        required property var modelData
                                                        width: 44
                                                        height: 44
                                                        radius: 12
                                                        color: AU.Theme.withAlpha(modelData.c, 0.22)
                                                        border.width: AU.Theme.hairline
                                                        border.color: modelData.c

                                                        AU.Icon {
                                                            anchors.centerIn: parent
                                                            name: modelData.ic
                                                            size: 20
                                                            color: modelData.c
                                                        }
                                                    }
                                                }
                                            }

                                            AU.Text {
                                                Layout.alignment: Qt.AlignHCenter
                                                text: "Vector Surface Canvas"
                                                typescale: "titleSmall"
                                                color: AU.ThemeScope.colors.onSurface
                                            }

                                            AU.Text {
                                                Layout.alignment: Qt.AlignHCenter
                                                text: "Zoom 100% – 400%"
                                                typescale: "bodySmall"
                                                color: AU.ThemeScope.colors.onSurfaceVariant
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

    // Dialogs & Drawers
    AU.Dialog {
        id: demoDialog
        width: 440
        title: "Publish Theme Preset"
        subtitle: "Apply selected color seed and density tokens across the workspace."
        iconName: AU.IconName.Bolt
        tone: AU.Tone.Primary
        acceptText: "Publish"
        rejectText: "Cancel"
        onAccepted: page.lastDialogOutcome = "Accepted: Published"
        onRejected: page.lastDialogOutcome = "Cancelled"

        ColumnLayout {
            width: parent ? parent.width : 380
            spacing: 10
            AU.FormField {
                Layout.fillWidth: true
                label: "Target Profile"
                requiredField: true
                AU.ComboBox { width: parent.width; model: ["Default Workspace", "Compact Studio"]; currentIndex: 0 }
            }
            AU.ToastBanner {
                Layout.fillWidth: true
                tone: AU.Tone.Info
                title: "Live Theme Preview"
                message: "Open windows update immediately without restart."
                closable: false
            }
        }
    }

    AU.Dialog {
        id: destructiveDialog
        width: 430
        title: "Reset All Preferences?"
        subtitle: "This clears saved theme presets and restores default layout."
        iconName: AU.IconName.Warning
        destructive: true
        acceptText: "Reset All"
        rejectText: "Keep"
        onAccepted: page.lastDialogOutcome = "Destructive Reset Confirmed"
        onRejected: page.lastDialogOutcome = "Reset Aborted"

        ColumnLayout {
            width: parent ? parent.width : 390
            spacing: 10
            AU.ToastBanner {
                Layout.fillWidth: true
                tone: AU.Tone.Warning
                title: "Confirmation Required"
                message: "Resetting preferences restores default workspace tokens and layout."
                closable: false
            }
            RowLayout {
                Layout.fillWidth: true
                AU.Button {
                    text: "Trigger Attention Shake"
                    iconName: AU.IconName.Shield
                    controlSize: AU.ControlSize.Small
                    variant: AU.ButtonVariant.Outlined
                    tone: AU.Tone.Danger
                    onClicked: destructiveDialog.shake()
                }
                Item { Layout.fillWidth: true }
            }
        }
    }

    AU.Drawer {
        id: rightDrawer
        edge: Qt.RightEdge
        width: 340
        resizable: true
        minDrawerWidth: 280
        maxDrawerWidth: 500
        iconName: AU.IconName.Tune
        tone: AU.Tone.Primary
        title: "Right Inspector Drawer"
        subtitle: "Inspector Panel · Live"
        headerExtra: AU.Tag {
            text: "LIVE"
            tone: AU.Tone.Success
        }
        drawerContent: ColumnLayout {
            anchors.fill: parent
            spacing: 10
            AU.ListItem { Layout.fillWidth: true; leadingIcon: AU.IconName.Speed; title: "Frame Time"; trailingText: "6.94 ms"; tabularNumbers: true; showDivider: true }
            AU.ListItem { Layout.fillWidth: true; leadingIcon: AU.IconName.Memory; title: "AOT Binding Ratio"; trailingText: "98.10%"; tabularNumbers: true; showDivider: true }
            AU.ListItem { Layout.fillWidth: true; leadingIcon: AU.IconName.Tune; title: "Inspector Width"; trailingText: Math.round(rightDrawer.width) + " px"; tabularNumbers: true }
            AU.Switch { id: watchdogSwitch; text: "Snap to Grid"; tone: AU.Tone.Success; checked: true }
            AU.ToastBanner {
                Layout.fillWidth: true
                tone: AU.Tone.Info
                title: "Resizable Docked Edge"
                message: "Drag the left grabber pill to resize between 280 px and 500 px."
                closable: false
            }
            Item { Layout.fillHeight: true }
        }
        footerContent: RowLayout {
            width: parent ? parent.width : 300
            spacing: 8
            AU.Button {
                text: "Reset"
                variant: AU.ButtonVariant.Outlined
                controlSize: AU.ControlSize.Small
                onClicked: {
                    rightDrawer.width = 340
                    watchdogSwitch.checked = true
                }
            }
            Item { Layout.fillWidth: true }
            AU.Button { text: "Done"; variant: AU.ButtonVariant.Filled; onClicked: rightDrawer.close() }
        }
    }

    AU.Drawer {
        id: leftDrawer
        floating: true
        edge: Qt.LeftEdge
        width: 304
        iconName: AU.IconName.Layers
        tone: AU.Tone.Info
        title: "Floating Navigation Sheet"
        subtitle: "Detached 12px inset · Radius 16px"
        drawerContent: ColumnLayout {
            anchors.fill: parent
            spacing: 4
            AU.ListItem {
                Layout.fillWidth: true
                leadingIcon: AU.IconName.Home
                title: "Overview"
                subtitle: "Recent project files"
                selected: page.leftSheetNavIndex === 0
                onClicked: page.leftSheetNavIndex = 0
            }
            AU.ListItem {
                Layout.fillWidth: true
                leadingIcon: AU.IconName.Folder
                title: "Project Library"
                subtitle: "8 saved items"
                selected: page.leftSheetNavIndex === 1
                onClicked: page.leftSheetNavIndex = 1
            }
            AU.ListItem {
                Layout.fillWidth: true
                leadingIcon: AU.IconName.Settings
                title: "Preferences"
                subtitle: "Theme & appearance"
                selected: page.leftSheetNavIndex === 2
                onClicked: page.leftSheetNavIndex = 2
            }
            Item { Layout.fillHeight: true }
        }
        footerContent: RowLayout {
            width: parent ? parent.width : 250
            Item { Layout.fillWidth: true }
            AU.Button {
                text: "Close Sheet"
                variant: AU.ButtonVariant.Tonal
                onClicked: leftDrawer.close()
            }
        }
    }

    AU.Popover {
        id: demoPopover
        target: popoverAnchorBtn
        preferredEdge: AU.PopoverEdge.Bottom
        width: 296
        onOpened: page.lastPopoverOutcome = "Popover Open"
        onClosed: page.lastPopoverOutcome = "Closed"

        ColumnLayout {
            width: 272
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                AU.Icon {
                    name: AU.IconName.Tune
                    size: 18
                    color: demoPopover.AU.ThemeScope.colors.primary
                }
                AU.Text {
                    Layout.fillWidth: true
                    text: "Quick Display Options"
                    typescale: "titleSmall"
                }
                AU.Tag { text: "Live"; tone: AU.Tone.Success }
            }

            AU.Text {
                Layout.fillWidth: true
                text: "Configure workspace appearance and motion settings."
                typescale: "bodySmall"
                wrapMode: Text.WordWrap
                color: demoPopover.AU.ThemeScope.colors.onSurfaceVariant
            }

            AU.Switch {
                text: "Smooth Transitions"
                checked: true
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                AU.Button {
                    text: "Apply"
                    controlSize: AU.ControlSize.Small
                    variant: AU.ButtonVariant.Filled
                    onClicked: {
                        page.lastPopoverOutcome = "Applied"
                        demoPopover.close()
                    }
                }
            }
        }
    }

    AU.BottomSheet {
        id: demoBottomSheet
        title: "Details & Options"
        subtitle: "Workspace display and surface configuration"
        showCloseButton: true
        detent: AU.BottomSheetDetent.Half
        onDetentChangedByUser: (d) => {
            page.lastSheetOutcome = "Detent: " + (d === AU.BottomSheetDetent.Full ? "Full" : (d === AU.BottomSheetDetent.Peek ? "Peek" : "Half"))
        }
        onClosed: page.lastSheetOutcome = "BottomSheet Closed"

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            AU.SegmentedControl {
                Layout.fillWidth: true
                controlSize: AU.ControlSize.Small
                fillWidth: true
                currentIndex: demoBottomSheet.detent
                model: ["Peek (32%)", "Half (56%)", "Full (90%)"]
                onActivated: (idx) => { demoBottomSheet.detent = idx }
            }

            AU.ListItem {
                Layout.fillWidth: true
                leadingIcon: AU.IconName.Tune
                title: "Display Preferences"
                subtitle: "Adaptive spacing and density"
            }

            AU.ListItem {
                Layout.fillWidth: true
                leadingIcon: AU.IconName.Layers
                title: "Surface Elevation"
                subtitle: "Shadow level 4 modal sheet"
            }

            Item { Layout.fillHeight: true }
        }

        footerContent: RowLayout {
            width: parent ? parent.width : 400
            Item { Layout.fillWidth: true }
            AU.Button {
                text: "Done"
                variant: AU.ButtonVariant.Filled
                onClicked: {
                    page.lastSheetOutcome = "BottomSheet Confirmed"
                    demoBottomSheet.close()
                }
            }
        }
    }

    AU.ActionSheet {
        id: demoActionSheet
        title: "Item Actions"
        message: "Choose an operation for the selected item."
        actions: [
            { id: "duplicate", label: "Duplicate Item", subtitle: "Create an editable copy", icon: AU.IconName.ContentCopy },
            { id: "export", label: "Export Copy", subtitle: "Save as portable bundle", icon: AU.IconName.Download },
            { id: "delete", label: "Delete Item", subtitle: "Permanently remove item", icon: AU.IconName.Delete, destructive: true }
        ]
        onActionTriggered: (idx, aid) => {
            page.lastSheetOutcome = "ActionSheet: " + aid + " (#" + idx + ")"
        }
        onCanceled: page.lastSheetOutcome = "ActionSheet Cancelled"
    }
}
