pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property int tabIndex: 0
    property int pillTabIndex: 1
    property int railIndex: 0
    property bool railExpanded: true
    property int railTone: AU.Tone.Primary
    property bool inspectorTabVisible: true
    property bool shellInspectorOpen: false
    property int shellNavIndex: 0
    property string lastRowAction: "Click or double-click any row"
    property string lastBreadcrumbText: "Click a path segment or '...' overflow"
    property string lastCommandText: "Press Ctrl+K or click Open Palette"
    property string selectedTreeNode: "Design Workspace"
    property int topBarVariant: AU.TopAppBarVariant.Small
    property bool mobileFloatingBar: true
    property real mobileScrollProgress: 0.0
    property int mobileTabIndex: 0
    property int shellPreviewIdx: 0
    property int adaptiveNavIdx: 0
    readonly property var shellPreviewWidths: [380, 660, 880]
    readonly property bool springRunning: underlineTabBar.springRunning
        || pillTabBar.springRunning
        || previewRail.springRunning
        || shellApp.springRunning
        || tableFilterField.springRunning
        || telemetryTable.springRunning
        || demoBreadcrumb.springRunning
        || demoBreadcrumbAlt.springRunning
        || demoTreeView.springRunning
        || demoCommandPalette.springRunning
        || demoNavBar.springRunning
        || demoPageStack.springRunning
        || adaptiveShell.springRunning
        || openPaletteDeferred.running

    Timer {
        id: openPaletteDeferred
        interval: 240
        repeat: false
        onTriggered: demoCommandPalette.openPalette("")
    }

    AU.StandardTreeModel {
        id: demoTreeModel
    }

    Component.onCompleted: {
        demoTreeModel.loadFromVariantList([
            {
                id: "workspace",
                title: "Design Workspace",
                subtitle: "8 files · Updated just now",
                iconName: "folder",
                badgeText: "8",
                children: [
                    {
                        id: "components",
                        title: "Components",
                        subtitle: "Core interactive QML controls",
                        iconName: "widgets",
                        badgeText: "4",
                        children: [
                            { id: "c1", title: "Button.qml", iconName: "code", badgeText: "AOT" },
                            { id: "c2", title: "Dialog.qml", iconName: "code", badgeText: "AOT" }
                        ]
                    },
                    {
                        id: "assets",
                        title: "Assets",
                        subtitle: "Icons and vector sprites",
                        iconName: "layers",
                        badgeText: "2",
                        children: [
                            { id: "a1", title: "Icons", iconName: "tune", badgeText: "150" }
                        ]
                    },
                    { id: "readme", title: "README.md", subtitle: "Documentation & guide", iconName: "description", badgeText: "OK" }
                ]
            },
            {
                id: "presets",
                title: "Theme Presets",
                subtitle: "HCT color & density snapshots",
                iconName: "palette",
                badgeText: "3",
                children: [
                    { id: "p_std", title: "default_theme.json", iconName: "description" },
                    { id: "p_comp", title: "compact_layout.json", iconName: "description" }
                ]
            }
        ])
        demoTreeView.expandRow(0)

        demoCommandPalette.loadCommands([
            { id: "new_doc", title: "New Document", subtitle: "Create an empty workspace tab", group: "Project", iconName: "add", shortcut: "Ctrl+N", keywords: "create file" },
            { id: "open_dir", title: "Open Workspace Folder", subtitle: "Browse local templates and assets", group: "Project", iconName: "folder", shortcut: "Ctrl+O", keywords: "browse directory" },
            { id: "theme", title: "Toggle Dark / Light Polarity", subtitle: "Switch Material 3 HCT surface polarity", group: "Workspace", iconName: "palette", shortcut: "Ctrl+Shift+T", keywords: "color mode" },
            { id: "density", title: "Cycle Desktop Density", subtitle: "Compact 28px / Standard 34px / Touch 40px", group: "Workspace", iconName: "tune", shortcut: "Ctrl+Shift+D", keywords: "metrics size" },
            { id: "export", title: "Export Theme Preset", subtitle: "Save JSON & YAML tokens to disk", group: "Workspace", iconName: "save", shortcut: "Ctrl+S", keywords: "bundle" }
        ])
    }

    function sortRowsByColumn(colIdx: int, asc: bool): void {
        const keys = ["node", "role", "status", "latencyNum", "rateNum", "tempNum"]
        const key = (colIdx >= 0 && colIdx < keys.length) ? keys[colIdx] : "node"
        const copy = telemetryTable.rows.slice()
        copy.sort(function(a, b) {
            const va = a[key]
            const vb = b[key]
            if (va < vb) return asc ? -1 : 1
            if (va > vb) return asc ? 1 : -1
            return 0
        })
        telemetryTable.rows = copy
        telemetryTable.sortColumn = colIdx
        telemetryTable.sortAscending = asc
    }

    function setPageOverlay(mode: int): void {
        openPaletteDeferred.stop()
        demoCommandPalette.close()
        if (mode === 1)
            scaffold.snapTo(secTab, 0)
        else if (mode === 2)
            scaffold.snapTo(secRail, 0)
        else if (mode === 3) {
            page.shellInspectorOpen = true
            scaffold.snapTo(secShell, 0)
        } else if (mode === 4)
            scaffold.snapTo(secTable, 0)
        else if (mode === 5) {
            scaffold.snapTo(secCommandPalette, 0)
            openPaletteDeferred.restart()
        } else if (mode === 6) {
            scaffold.snapTo(secBreadcrumb, 0)
        } else if (mode === 7) {
            page.shellInspectorOpen = false
            Qt.callLater(() => scaffold.snapTo(secMobileNav, 0))
            return
        } else if (mode === 8) {
            page.shellInspectorOpen = false
            page.topBarVariant = AU.TopAppBarVariant.Medium
            page.mobileScrollProgress = 0.0
            page.mobileFloatingBar = true
            demoPageStack.popToRoot()
            demoPageStack.push(mobileDetailComp)
            Qt.callLater(() => scaffold.snapTo(secMobileNav, 0))
            return
        } else {
            scaffold.snapTo(null, 0)
        }
        if (mode !== 3)
            page.shellInspectorOpen = false
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "TabBar", target: secTab },
            { label: "BreadcrumbBar", target: secBreadcrumb },
            { label: "NavigationRail", target: secRail },
            { label: "AppShell", target: secShell },
            { label: "DataTable", target: secTable },
            { label: "TreeView", target: secTreeView },
            { label: "CommandPalette", target: secCommandPalette },
            { label: "Adaptive Nav", target: secMobileNav }
        ]

        AU.ResponsiveGrid {
            id: navGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            // 1. TabBar & TabButton
            Gallery.GallerySection {
                id: secTab
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "TabBar"

                    headerExtra: AU.Button {
                        visible: !page.inspectorTabVisible
                        text: "Restore Closed Tab"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: page.inspectorTabVisible = true
                    }

                    AU.TabBar {
                        id: underlineTabBar
                        Layout.fillWidth: true
                        currentIndex: page.tabIndex
                        onCurrentIndexChanged: page.tabIndex = underlineTabBar.currentIndex

                        trailingContent: AU.IconButton {
                            iconName: AU.IconName.Add
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Text
                            onClicked: {
                                page.inspectorTabVisible = true
                                underlineTabBar.currentIndex = 2
                            }
                        }

                        AU.TabButton { text: "Documents"; iconName: AU.IconName.Description; badgeCount: 6; badgeTone: AU.Tone.Success }
                        AU.TabButton { text: "Activity"; iconName: AU.IconName.Terminal; badgeDot: true; badgeTone: AU.Tone.Warning }
                        AU.TabButton {
                            visible: page.inspectorTabVisible
                            text: "Inspector"
                            iconName: AU.IconName.Tune
                            closable: true
                            modified: true
                            onCloseRequested: {
                                page.inspectorTabVisible = false
                                if (underlineTabBar.currentIndex === 2)
                                    underlineTabBar.currentIndex = 0
                            }
                        }
                    }

                    AU.TabBar {
                        id: pillTabBar
                        Layout.fillWidth: true
                        pillStyle: true
                        showBottomDivider: false
                        tone: AU.Tone.Primary
                        currentIndex: page.pillTabIndex
                        onCurrentIndexChanged: page.pillTabIndex = pillTabBar.currentIndex

                        AU.TabButton { text: "Overview"; iconName: AU.IconName.Dashboard }
                        AU.TabButton { text: "Real-Time"; iconName: AU.IconName.Bolt }
                        AU.TabButton { text: "Compare"; iconName: AU.IconName.Layers }
                        AU.TabButton { text: "Replay"; iconName: AU.IconName.History }
                    }
                }

            // 2. BreadcrumbBar
            Gallery.GallerySection {
                id: secBreadcrumb
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "BreadcrumbBar"

                headerExtra: AU.Text {
                    text: page.lastBreadcrumbText
                    typescale: "labelSmall"
                    color: AU.ThemeScope.colors.primary
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    AU.BreadcrumbBar {
                        id: demoBreadcrumb
                        Layout.fillWidth: true
                        maxVisibleItems: 4
                        items: [
                            { label: "Home", icon: AU.IconName.Home },
                            { label: "Projects", icon: AU.IconName.Folder },
                            { label: "Design System", icon: AU.IconName.Palette },
                            { label: "Components", icon: AU.IconName.Widgets },
                            { label: "Controls", icon: AU.IconName.Layers },
                            { label: "Button", icon: AU.IconName.Tune }
                        ]
                        onItemActivated: (idx) => { page.lastBreadcrumbText = "Activated segment #" + idx }
                    }

                    AU.BreadcrumbBar {
                        id: demoBreadcrumbAlt
                        Layout.fillWidth: true
                        separatorIcon: AU.IconName.ArrowForward
                        items: [
                            { label: "Root", icon: AU.IconName.Folder },
                            { label: "Themes", icon: AU.IconName.Palette },
                            { label: "default.json", icon: AU.IconName.Description }
                        ]
                        onItemActivated: (idx) => { page.lastBreadcrumbText = "Alt segment #" + idx }
                    }
                }
            }

            // 3. NavigationRail
            Gallery.GallerySection {
                id: secRail
                Layout.columnSpan: navGrid.effectiveColumns
                Layout.fillWidth: true
                title: "NavigationRail"

                    headerExtra: RowLayout {
                        spacing: 12

                        AU.Switch {
                            text: "Accent Bar"
                            checked: previewRail.showActiveAccent
                            onToggled: previewRail.showActiveAccent = checked
                        }

                        AU.Button {
                            text: page.railExpanded ? "Collapse" : "Expand"
                            iconName: AU.IconName.ViewSidebar
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: page.railExpanded = !page.railExpanded
                        }
                    }

                    AU.Card {
                        Layout.fillWidth: true
                        variant: AU.CardVariant.Outlined
                        padding: 0
                        clip: true

                        RowLayout {
                            anchors.fill: parent
                            spacing: 0

                            AU.NavigationRail {
                                id: previewRail
                                Layout.preferredHeight: 344
                                expanded: page.railExpanded
                                tone: page.railTone
                                title: "Aether App"
                                subtitle: "v0.1 · Local"
                                brandIcon: AU.IconName.Hub
                                currentIndex: page.railIndex
                                model: [
                                    { section: "WORKSPACE", label: "Projects", icon: AU.IconName.Folder, badge: 4, badgeTone: AU.Tone.Success, shortcut: "Ctrl+1" },
                                    { label: "Library", icon: AU.IconName.Widgets, badgeDot: true, badgeTone: AU.Tone.Info, shortcut: "Ctrl+2" },
                                    { section: "SYSTEM", label: "Security", icon: AU.IconName.Shield, badge: 1, badgeTone: AU.Tone.Warning, shortcut: "Ctrl+3" },
                                    { label: "Settings", icon: AU.IconName.Settings, shortcut: "Ctrl+4" },
                                    { label: "Archive", icon: AU.IconName.Storage, enabled: false }
                                ]
                                onActivated: (idx) => { page.railIndex = idx }
                                onExpandedChanged: page.railExpanded = previewRail.expanded

                                footerContent: Item {
                                    width: parent ? parent.width : 180
                                    implicitHeight: previewRail.expanded ? 28 : 16
                                    height: implicitHeight

                                    AU.Tag {
                                        visible: previewRail.expanded
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "Status: Ready"
                                        tone: AU.Tone.Success
                                        iconName: AU.IconName.CheckCircle
                                    }

                                    Rectangle {
                                        visible: !previewRail.expanded
                                        anchors.centerIn: parent
                                        width: 8
                                        height: 8
                                        radius: 4
                                        color: AU.ThemeScope.colors.success
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 344

                                AU.Card {
                                    anchors.centerIn: parent
                                    width: Math.min(340, parent.width - 40)
                                    variant: AU.CardVariant.Filled
                                    padding: 16

                                    ColumnLayout {
                                        anchors.fill: parent
                                        spacing: 10

                                        AU.Text {
                                            text: "Active Destination: " + previewRail._labelAt(page.railIndex) + " (#" + page.railIndex + ")"
                                            typescale: "titleSmall"
                                            tabularNumbers: true
                                        }

                                        AU.Text {
                                            text: "Width: " + Math.round(previewRail.width) + " px · " + (page.railExpanded ? "Expanded" : "Collapsed")
                                            typescale: "bodySmall"
                                            tabularNumbers: true
                                            color: AU.ThemeScope.colors.onSurfaceVariant
                                        }

                                        AU.Divider { Layout.fillWidth: true }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 6

                                            AU.Text {
                                                text: "Tone:"
                                                typescale: "labelSmall"
                                                color: AU.ThemeScope.colors.onSurfaceVariant
                                            }

                                            AU.Tag {
                                                text: "Primary"
                                                checkable: true
                                                checked: page.railTone === AU.Tone.Primary
                                                tone: AU.Tone.Primary
                                                onClicked: page.railTone = AU.Tone.Primary
                                            }

                                            AU.Tag {
                                                text: "Info"
                                                checkable: true
                                                checked: page.railTone === AU.Tone.Info
                                                tone: AU.Tone.Info
                                                onClicked: page.railTone = AU.Tone.Info
                                            }

                                            AU.Tag {
                                                text: "Success"
                                                checkable: true
                                                checked: page.railTone === AU.Tone.Success
                                                tone: AU.Tone.Success
                                                onClicked: page.railTone = AU.Tone.Success
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 4. AppShell
                Gallery.GallerySection {
                    id: secShell
                    Layout.columnSpan: navGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "AppShell"

                    headerExtra: AU.Switch {
                        text: "Inspector"
                        checked: page.shellInspectorOpen
                        onToggled: page.shellInspectorOpen = checked
                    }

                    AU.Card {
                        Layout.fillWidth: true
                        variant: AU.CardVariant.Outlined
                        padding: 0
                        clip: true

                        AU.AppShell {
                            id: shellApp
                            width: parent.width
                            implicitHeight: 360
                            height: 360
                            appTitle: "Aether Studio"
                            appSubtitle: "v0.1 · Local"
                            tone: AU.Tone.Primary
                            pageTitle: page.shellNavIndex === 0 ? "Workspace Frame"
                                : (page.shellNavIndex === 1 ? "Library View" : "Preferences")
                            pageSubtitle: "Embedded Live AppShell Workbench"
                            pageBadge: page.shellNavIndex === 1 ? "New" : "Live"
                            pageBadgeTone: page.shellNavIndex === 1 ? AU.Tone.Info : AU.Tone.Success
                            showInspectorToggle: true
                            inspectorTitle: "Item Inspector"
                            inspectorSubtitle: "Properties"
                            inspectorVisible: page.shellInspectorOpen
                            inspectorWidth: 230
                            minInspectorWidth: 190
                            currentNavIndex: page.shellNavIndex
                            navModel: [
                                { section: "WORKBENCH", icon: AU.IconName.Dashboard, label: "Overview", badge: 2 },
                                { icon: AU.IconName.Widgets, label: "Library", badgeDot: true, badgeTone: AU.Tone.Info },
                                { section: "CONFIG", icon: AU.IconName.Tune, label: "Preferences" }
                            ]
                            onNavActivated: (idx) => { page.shellNavIndex = idx }
                            onInspectorVisibleChanged: {
                                if (page.shellInspectorOpen !== shellApp.inspectorVisible)
                                    page.shellInspectorOpen = shellApp.inspectorVisible
                            }

                            toolbarActions: RowLayout {
                                spacing: 8
                                AU.Tag {
                                    text: "D3D11"
                                    tone: AU.Tone.Info
                                }
                            }

                            navFooterContent: AU.Tag {
                                visible: shellApp.navExpanded
                                text: "Ready"
                                tone: AU.Tone.Success
                                iconName: AU.IconName.CheckCircle
                            }

                            inspectorContent: ColumnLayout {
                                anchors.fill: parent
                                spacing: 8
                                AU.Text { text: "Zoom: 100%"; typescale: "bodySmall"; tabularNumbers: true }
                                AU.Text { text: "RHI Backend: Active"; typescale: "bodySmall" }
                                AU.Text { text: "Frame Drop: 0.0%"; typescale: "bodySmall"; tabularNumbers: true }
                                Item { Layout.fillHeight: true }
                            }

                            statusBarContent: RowLayout {
                                anchors.fill: parent
                                spacing: 10
                                AU.Text {
                                    text: "Ready · Nav #" + page.shellNavIndex
                                    typescale: "labelSmall"
                                    tabularNumbers: true
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                                Item { Layout.fillWidth: true }
                                AU.Text {
                                    text: "HCT OK · 60 FPS"
                                    typescale: "labelSmall"
                                    tabularNumbers: true
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 8
                                AU.ToastBanner {
                                    Layout.fillWidth: true
                                    tone: AU.Tone.Success
                                    title: "Workspace Frame (#" + page.shellNavIndex + ")"
                                    message: "Navigation, inspector drawer, and status bar synchronized."
                                    closable: false
                                }
                                Item { Layout.fillHeight: true }
                            }
                        }
                    }
                }

                // 5. DataTable
                Gallery.GallerySection {
                    id: secTable
                    Layout.columnSpan: navGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "DataTable"

                    headerExtra: RowLayout {
                        spacing: 10
                        AU.Text {
                            text: page.lastRowAction
                            typescale: "labelSmall"
                            color: AU.ThemeScope.colors.primary
                        }
                        AU.Tag {
                            text: telemetryTable.selectionMode === AU.TableSelectionMode.MultiRow
                                ? (telemetryTable.selectedRows.length + " selected")
                                : ("Row #" + telemetryTable.currentRow)
                            tone: AU.Tone.Primary
                            tabularNumbers: true
                        }
                        AU.Switch {
                            text: "MultiRow"
                            checked: telemetryTable.selectionMode === AU.TableSelectionMode.MultiRow
                            onToggled: telemetryTable.selectionMode = checked
                                ? AU.TableSelectionMode.MultiRow
                                : AU.TableSelectionMode.SingleRow
                        }
                        AU.Switch {
                            text: "Loading"
                            checked: telemetryTable.loading
                            onToggled: telemetryTable.loading = checked
                        }
                        AU.Switch {
                            text: "Striped"
                            checked: telemetryTable.striped
                            onToggled: telemetryTable.striped = checked
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        AU.TextField {
                            id: tableFilterField
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Small
                            leadingIcon: AU.IconName.Search
                            clearable: true
                            placeholderText: "Filter components, categories, status..."
                        }

                        AU.Button {
                            visible: telemetryTable.selectionMode === AU.TableSelectionMode.MultiRow
                            text: "Select All"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            onClicked: telemetryTable.selectAll()
                        }

                        AU.Button {
                            visible: telemetryTable.selectionMode === AU.TableSelectionMode.MultiRow
                            text: "Clear"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: telemetryTable.clearSelection()
                        }
                    }

                    AU.DataTable {
                        id: telemetryTable
                        Layout.fillWidth: true
                        Layout.preferredHeight: 296
                        filterText: tableFilterField.text
                        currentRow: 1
                        sortColumn: 3
                        sortAscending: true
                        columns: [
                            { key: "node", title: "Component", fill: true, sortable: true },
                            { key: "role", title: "Category", width: 112, sortable: true },
                            { key: "status", title: "Status", width: 96, badge: true, toneKey: "statusTone", sortable: true },
                            { key: "latency", title: "Render", width: 88, align: Text.AlignRight, numeric: true, sortable: true },
                            { key: "rate", title: "Items", width: 86, align: Text.AlignRight, numeric: true, sortable: true },
                            { key: "temp", title: "Memory", width: 78, align: Text.AlignRight, numeric: true, sortable: true }
                        ]
                        rows: [
                            { node: "au-button-core", role: "Actions", status: "Ready", statusTone: AU.Tone.Success, latency: "0.42 ms", latencyNum: 0.42, rate: "24", rateNum: 24, temp: "1.2 MB", tempNum: 1.2 },
                            { node: "au-color-picker", role: "Selection", status: "Active", statusTone: AU.Tone.Info, latency: "1.15 ms", latencyNum: 1.15, rate: "16", rateNum: 16, temp: "2.4 MB", tempNum: 2.4 },
                            { node: "au-data-table", role: "Display", status: "Ready", statusTone: AU.Tone.Success, latency: "1.80 ms", latencyNum: 1.80, rate: "120", rateNum: 120, temp: "4.8 MB", tempNum: 4.8 },
                            { node: "au-popover-morph", role: "Overlays", status: "Draft", statusTone: AU.Tone.Warning, latency: "0.75 ms", latencyNum: 0.75, rate: "12", rateNum: 12, temp: "1.6 MB", tempNum: 1.6 },
                            { node: "au-tree-view", role: "Navigation", status: "Standby", statusTone: AU.Tone.Neutral, latency: "2.10 ms", latencyNum: 2.10, rate: "48", rateNum: 48, temp: "3.1 MB", tempNum: 3.1 },
                            { node: "au-app-shell", role: "Containment", status: "Optimal", statusTone: AU.Tone.Primary, latency: "0.95 ms", latencyNum: 0.95, rate: "18", rateNum: 18, temp: "2.0 MB", tempNum: 2.0 }
                        ]
                        onRowClicked: (r) => { page.lastRowAction = "Clicked row #" + r }
                        onRowDoubleClicked: (r) => { page.lastRowAction = "Double-clicked row #" + r }
                        onSortRequested: (col, asc) => { page.sortRowsByColumn(col, asc) }

                        footerContent: RowLayout {
                            anchors.fill: parent
                            spacing: 12
                            AU.Text {
                                text: telemetryTable.rows.length + " items · " + (telemetryTable.selectionMode === AU.TableSelectionMode.MultiRow
                                    ? (telemetryTable.selectedRows.length + " selected")
                                    : ("Selected #" + telemetryTable.currentRow))
                                typescale: "labelSmall"
                                tabularNumbers: true
                                color: AU.ThemeScope.colors.onSurfaceVariant
                            }
                            Item { Layout.fillWidth: true }
                        }
                    }
                }

                // 6. TreeView
                Gallery.GallerySection {
                    id: secTreeView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "TreeView"

                    headerExtra: RowLayout {
                        spacing: 8
                        AU.Tag {
                            text: page.selectedTreeNode
                            tone: AU.Tone.Primary
                        }
                        AU.Button {
                            text: "Expand All"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: demoTreeView.expandAll()
                        }
                        AU.Button {
                            text: "Collapse All"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: demoTreeView.collapseAll()
                        }
                    }

                    AU.TreeView {
                        id: demoTreeView
                        Layout.fillWidth: true
                        Layout.preferredHeight: 248
                        model: demoTreeModel
                        showGuideLines: true
                        onRowClicked: (r) => { page.selectedTreeNode = "Row #" + r }
                    }
                }

                // 7. CommandPalette & Kbd
                Gallery.GallerySection {
                    id: secCommandPalette
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "CommandPalette & Kbd"

                    headerExtra: AU.Text {
                        text: page.lastCommandText
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Button {
                            id: openPaletteBtn
                            text: "Open Command Palette"
                            iconName: AU.IconName.Search
                            variant: AU.ButtonVariant.Filled
                            onClicked: demoCommandPalette.openPalette("")
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 10
                            AU.Kbd { text: "Ctrl+K"; split: true }
                            AU.Kbd { text: "Ctrl+Shift+P"; split: true }
                            AU.Kbd { text: "Alt+Enter"; split: true; active: true }
                            AU.Kbd { text: "Esc"; compact: true }
                        }
                    }
                }

                // 8. Mobile & Adaptive Navigation
                Gallery.GallerySection {
                    id: secMobileNav
                    Layout.columnSpan: navGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Adaptive Navigation"

                    Component {
                        id: mobileHomeComp
                        Rectangle {
                            readonly property string title: "Home Feed"
                            color: AU.ThemeScope.colors.surfaceContainerLowest

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                anchors.bottomMargin: 82
                                spacing: 10

                                AU.Card {
                                    Layout.fillWidth: true
                                    variant: AU.CardVariant.Filled
                                    padding: 12

                                    ColumnLayout {
                                        anchors.fill: parent
                                        spacing: 6
                                        AU.Text { text: "Library Root"; typescale: "titleSmall" }
                                        AU.Text {
                                            Layout.fillWidth: true
                                            text: "Release v0.1 · Build Artifacts"
                                            typescale: "bodySmall"
                                            wrapMode: Text.Wrap
                                            color: AU.ThemeScope.colors.onSurfaceVariant
                                        }
                                        AU.Button {
                                            text: "Push Detail Page"
                                            iconName: AU.IconName.ArrowForward
                                            variant: AU.ButtonVariant.Filled
                                            controlSize: AU.ControlSize.Small
                                            onClicked: demoPageStack.push(mobileDetailComp)
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    AU.Text {
                                        text: "TopAppBar Scroll Collapse: " + Math.round(page.mobileScrollProgress * 100) + "%"
                                        typescale: "labelSmall"
                                        tabularNumbers: true
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }
                                    AU.Slider {
                                        Layout.fillWidth: true
                                        from: 0.0
                                        to: 1.0
                                        value: page.mobileScrollProgress
                                        onMoved: page.mobileScrollProgress = value
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }

                    Component {
                        id: mobileDetailComp
                        Rectangle {
                            readonly property string title: "Detail View"
                            color: AU.ThemeScope.colors.surfaceContainerLowest

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                anchors.bottomMargin: 82
                                spacing: 10

                                AU.InlineAlert {
                                    Layout.fillWidth: true
                                    tone: AU.Tone.Info
                                    title: "Edge Swipe Enabled"
                                    message: "Drag rightward from the left 28px edge or click Back."
                                }

                                RowLayout {
                                    spacing: 8
                                    AU.Button {
                                        text: "Push Settings"
                                        variant: AU.ButtonVariant.Tonal
                                        controlSize: AU.ControlSize.Small
                                        onClicked: demoPageStack.push(mobileSettingsComp)
                                    }
                                    AU.Button {
                                        text: "Pop Back"
                                        variant: AU.ButtonVariant.Outlined
                                        controlSize: AU.ControlSize.Small
                                        onClicked: demoPageStack.pop()
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }

                    Component {
                        id: mobileSettingsComp
                        Rectangle {
                            readonly property string title: "Preferences"
                            color: AU.ThemeScope.colors.surfaceContainerLowest

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                anchors.bottomMargin: 82
                                spacing: 10

                                AU.Text { text: "Nested View (Depth 3)"; typescale: "titleSmall" }
                                AU.Button {
                                    text: "Pop To Root"
                                    variant: AU.ButtonVariant.Filled
                                    controlSize: AU.ControlSize.Small
                                    onClicked: demoPageStack.popToRoot()
                                }
                                Item { Layout.fillHeight: true }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        // Left: Mobile Shell Frame (TopAppBar + PageStack + NavigationBar)
                        ColumnLayout {
                            Layout.preferredWidth: 384
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                AU.SegmentedControl {
                                    Layout.fillWidth: true
                                    controlSize: AU.ControlSize.Small
                                    fillWidth: true
                                    currentIndex: page.topBarVariant
                                    model: ["Small", "Center", "Medium", "Large"]
                                    onActivated: (idx) => { page.topBarVariant = idx }
                                }
                                AU.Switch {
                                    text: "Floating Dock"
                                    checked: page.mobileFloatingBar
                                    onToggled: page.mobileFloatingBar = checked
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 404
                                radius: 18
                                color: AU.ThemeScope.colors.surfaceContainerLowest
                                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                                border.color: AU.ThemeScope.colors.outline
                                clip: true

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 0

                                    AU.TopAppBar {
                                        id: demoTopAppBar
                                        Layout.fillWidth: true
                                        title: demoPageStack.currentTitle
                                        subtitle: "Depth " + demoPageStack.depth
                                        variant: page.topBarVariant
                                        scrollProgress: page.mobileScrollProgress
                                        navigationIcon: demoPageStack.canGoBack ? AU.IconName.ArrowBack : AU.IconName.Menu
                                        onNavigationClicked: {
                                            if (demoPageStack.canGoBack)
                                                demoPageStack.pop()
                                        }
                                        trailingContent: [
                                            AU.IconButton {
                                                iconName: AU.IconName.Search
                                                controlSize: AU.ControlSize.Small
                                                variant: AU.ButtonVariant.Text
                                            },
                                            AU.IconButton {
                                                iconName: AU.IconName.MoreVert
                                                controlSize: AU.ControlSize.Small
                                                variant: AU.ButtonVariant.Text
                                            }
                                        ]
                                    }

                                    AU.PageStack {
                                        id: demoPageStack
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        initialItem: mobileHomeComp
                                    }
                                }

                                AU.NavigationBar {
                                    id: demoNavBar
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    z: 10
                                    variant: page.mobileFloatingBar
                                        ? AU.NavigationBarVariant.Floating
                                        : AU.NavigationBarVariant.Docked
                                    floatingBottomOffset: 14
                                    floatingHorizontalMargin: 14
                                    safeAreaBottom: 0
                                    currentIndex: page.mobileTabIndex
                                    model: [
                                        { icon: AU.IconName.Home, label: "Home" },
                                        { icon: AU.IconName.Widgets, label: "Explore" },
                                        { icon: AU.IconName.Notifications, label: "Inbox", badge: 3 },
                                        { icon: AU.IconName.Person, label: "Profile", badgeDot: true }
                                    ]
                                    onActivated: (idx) => {
                                        page.mobileTabIndex = idx
                                        if (demoPageStack.canGoBack)
                                            demoPageStack.popToRoot()
                                    }
                                }
                            }
                        }

                        // Right: Responsive AU.AppShell Breakpoint Switcher
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                AU.SegmentedControl {
                                    Layout.fillWidth: true
                                    controlSize: AU.ControlSize.Small
                                    fillWidth: true
                                    currentIndex: page.shellPreviewIdx
                                    model: ["Compact 380px", "Medium 660px", "Expanded 880px"]
                                    onActivated: (idx) => { page.shellPreviewIdx = idx }
                                }
                                AU.Tag {
                                    text: adaptiveShell.layoutMetrics.sizeClassName() + " · " + adaptiveShell.activeNavigationMode
                                    tone: adaptiveShell.isCompactLayout ? AU.Tone.Info : AU.Tone.Primary
                                }
                            }

                            Rectangle {
                                id: shellPreviewStage
                                Layout.fillWidth: true
                                height: 404
                                radius: AU.Theme.metrics.radiusMd
                                color: AU.ThemeScope.colors.surfaceContainerLowest
                                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                                border.color: AU.ThemeScope.colors.outlineVariant
                                clip: true

                                AU.AppShell {
                                    id: adaptiveShell
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.min(parent.width - 16, Number(page.shellPreviewWidths[page.shellPreviewIdx]))
                                    height: parent.height - 16
                                    adaptiveNavigation: true
                                    autoCollapseRailOnMedium: true
                                    appTitle: "Workspace"
                                    pageTitle: adaptiveShell.isCompactLayout ? "Mobile Shell" : "Desktop Shell"
                                    pageSubtitle: "Auto switches NavigationRail ↔ NavigationBar"
                                    pageBadge: adaptiveShell.sizeClass === AU.WindowSizeClass.Compact
                                        ? "Compact"
                                        : (adaptiveShell.sizeClass === AU.WindowSizeClass.Medium
                                            ? "Medium"
                                            : (adaptiveShell.sizeClass === AU.WindowSizeClass.Expanded ? "Expanded" : "Large"))
                                    showInspectorToggle: true
                                    currentNavIndex: page.adaptiveNavIdx
                                    navModel: [
                                        { icon: AU.IconName.Home, label: "Overview" },
                                        { icon: AU.IconName.Folder, label: "Library" },
                                        { icon: AU.IconName.Layers, label: "Presets", badge: 2 },
                                        { icon: AU.IconName.Settings, label: "Settings" }
                                    ]
                                    onNavActivated: (idx) => { page.adaptiveNavIdx = idx }

                                    Behavior on width {
                                        enabled: !AU.Theme.reduceMotion
                                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                                    }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 8

                                        AU.Text {
                                            Layout.fillWidth: true
                                            text: adaptiveShell.isCompactLayout
                                                ? "Compact (<600px): Rail hidden, NavigationBar active."
                                                : "Wide (≥600px): NavigationRail active, NavigationBar hidden."
                                            typescale: "bodySmall"
                                            wrapMode: Text.Wrap
                                            color: AU.ThemeScope.colors.onSurfaceVariant
                                        }
                                        AU.Card {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            variant: AU.CardVariant.Outlined
                                            padding: 10
                                            Item {
                                                anchors.fill: parent
                                                AU.Text {
                                                    anchors.centerIn: parent
                                                    text: "Tab #" + (page.adaptiveNavIdx + 1) + " · Width " + Math.round(adaptiveShell.width) + " px"
                                                    typescale: "labelMedium"
                                                    tabularNumbers: true
                                                }
                                            }
                                        }
                                    }

                                    inspectorContent: AU.Text {
                                        text: "Inspector Panel"
                                        typescale: "bodySmall"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

    AU.CommandPalette {
        id: demoCommandPalette
        enableShortcut: false
        onExecuted: (cmdId) => { page.lastCommandText = "Executed: " + cmdId }
    }
}
