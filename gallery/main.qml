pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Window {
    id: root

    width: 1320
    height: 840
    minimumWidth: 1080
    minimumHeight: 700
    visible: true
    color: AU.Theme.colors.surface
    title: "AetherUI · Material 3 Component Gallery"

    property int pageIndex: 1
    property bool railExpanded: true
    property int pendingSpringIdx: 0
    property int pendingOverlayMode: 0

    readonly property var categoryMeta: [
        { label: "Foundations", zh: "基础原语与设计系统", icon: AU.IconName.Palette, badge: 7, source: "qrc:/gallery/pages/FoundationsPage.qml" },
        { label: "Actions", zh: "操作与触发类", icon: AU.IconName.TouchApp, badge: 9, source: "qrc:/gallery/pages/ActionsPage.qml" },
        { label: "Communication", zh: "通信与状态反馈", icon: AU.IconName.Notifications, badge: 9, source: "qrc:/gallery/pages/CommunicationPage.qml" },
        { label: "Containment", zh: "容器、列表与浮层", icon: AU.IconName.Layers, badge: 21, source: "qrc:/gallery/pages/ContainmentPage.qml" },
        { label: "Navigation", zh: "导航与工作台", icon: AU.IconName.ViewSidebar, badge: 10, source: "qrc:/gallery/pages/NavigationPage.qml" },
        { label: "Selection", zh: "选择与状态控制", icon: AU.IconName.CheckBox, badge: 9, source: "qrc:/gallery/pages/SelectionPage.qml" },
        { label: "Text inputs", zh: "文本输入与桌面表单", icon: AU.IconName.Edit, badge: 9, source: "qrc:/gallery/pages/TextInputsPage.qml" }
    ]

    readonly property bool springRunning: densitySegmented.springRunning
        || categoryRail.springRunning
        || themeDrawer.springRunning
        || galleryToastManager.springRunning
        || (pageLoader.item && pageLoader.item.springRunning === true)

    function applyPendingToLoadedPage(): void {
        if (!pageLoader.item)
            return
        if (pageLoader.item.externalToastManager !== undefined) {
            pageLoader.item.externalToastManager = galleryToastManager
        } else {
            galleryToastManager.clearAll()
        }
        if (root.pageIndex === 0 && pageLoader.item.springIndex !== undefined) {
            pageLoader.item.springIndex = root.pendingSpringIdx
        } else if (root.pageIndex === 1 && pageLoader.item.segIndex !== undefined) {
            pageLoader.item.segIndex = root.pendingSpringIdx % 4
        }
        if (pageLoader.item.setPageOverlay !== undefined) {
            pageLoader.item.setPageOverlay(root.pendingOverlayMode)
        }
    }

    function setShowcaseState(dark: bool, densityVal: int, contrastVal: double, seedHex: string, simSoftware: bool, springIdx: int, targetPage: int, overlayMode: int): void {
        AU.Theme.colorMode = dark ? AU.ThemeMode.Dark : AU.ThemeMode.Light
        AU.Theme.density = densityVal
        AU.Theme.contrastLevel = contrastVal
        AU.Theme.seedColor = seedHex
        AU.Theme.simulateSoftwareFallback = simSoftware
        root.pendingSpringIdx = springIdx
        root.pendingOverlayMode = overlayMode
        if (overlayMode === 9) {
            themeDrawer.open()
        } else {
            themeDrawer.close()
        }
        root.pageIndex = Math.max(0, Math.min(root.categoryMeta.length - 1, targetPage))
        root.applyPendingToLoadedPage()
    }

    function _syncPageLoader(): void {
        const targetSrc = root.categoryMeta[root.pageIndex].source
        if (pageLoader.source.toString() === targetSrc)
            return
        if (pageLoader.item !== null || pageLoader.source.toString() !== "") {
            pageLoader.source = ""
            AU.Theme.trimMemory(root)
        }
        pageLoader.source = targetSrc
    }

    onPageIndexChanged: root._syncPageLoader()

    Component.onCompleted: {
        AU.Theme.syncWithWindow(root)
        root._syncPageLoader()
    }

    // Reusable hairline chip selector for Theme Studio Drawer
    component OptionChip: Rectangle {
        id: chip
        required property string label
        required property bool selected
        signal triggered()

        implicitHeight: 28
        implicitWidth: Math.ceil(chipLabel.implicitWidth) + 20
        radius: AU.Theme.metrics.radiusSm
        color: chip.selected
            ? chip.AU.ThemeScope.colors.primaryContainer
            : chip.AU.ThemeScope.colors.surfaceContainerHigh
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: chip.selected
            ? chip.AU.ThemeScope.colors.primary
            : chip.AU.ThemeScope.colors.outlineVariant

        Behavior on color {
            enabled: !AU.Theme.reduceMotion
            ColorAnimation { duration: 120 }
        }

        AU.StateLayer {
            hovered: chipHover.hovered
            pressed: chipTap.pressed
            selected: chip.selected
            radius: chip.radius
            stateColor: chip.selected
                ? chip.AU.ThemeScope.colors.onPrimaryContainer
                : chip.AU.ThemeScope.colors.onSurface
        }

        AU.Text {
            id: chipLabel
            anchors.centerIn: parent
            text: chip.label
            typescale: "labelMedium"
            color: chip.selected
                ? chip.AU.ThemeScope.colors.onPrimaryContainer
                : chip.AU.ThemeScope.colors.onSurface
        }

        HoverHandler { id: chipHover }
        TapHandler {
            id: chipTap
            onTapped: chip.triggered()
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // =====================================================================
        // Left M3 Category NavigationRail (7 Official Categories)
        // =====================================================================
        AU.NavigationRail {
            id: categoryRail
            Layout.fillHeight: true
            expanded: root.railExpanded
            title: "AetherUI"
            brandIcon: AU.IconName.AutoAwesome
            currentIndex: root.pageIndex
            model: root.categoryMeta
            onActivated: (idx) => { root.pageIndex = idx }
            onExpandedChanged: root.railExpanded = categoryRail.expanded

            footerContent: ColumnLayout {
                width: parent ? parent.width : 180
                spacing: 8

                AU.Divider { Layout.fillWidth: true }

                AU.Button {
                    Layout.fillWidth: true
                    text: root.railExpanded ? "Theme Studio" : ""
                    iconName: AU.IconName.Tune
                    variant: AU.ButtonVariant.Tonal
                    controlSize: AU.ControlSize.Small
                    onClicked: themeDrawer.open()
                }
            }
        }

        // =====================================================================
        // Right Content Column: Studio Header Bar + Category Page Canvas
        // =====================================================================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // Top Studio Toolbar
            Rectangle {
                Layout.fillWidth: true
                height: 52
                color: AU.Theme.colors.surfaceContainerLow

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 12

                    RowLayout {
                        spacing: 10
                        AU.Text {
                            text: root.categoryMeta[root.pageIndex].label
                            typescale: "titleLarge"
                        }
                        AU.Text {
                            text: root.categoryMeta[root.pageIndex].zh
                            typescale: "bodySmall"
                            color: AU.Theme.colors.onSurfaceVariant
                        }
                    }

                    Item { Layout.fillWidth: true }

                    AU.SegmentedControl {
                        id: densitySegmented
                        Layout.preferredWidth: 232
                        controlSize: AU.ControlSize.Small
                        fillWidth: true
                        currentIndex: AU.Theme.density
                        model: ["Compact", "Standard", "Touch"]
                        onActivated: (idx) => { AU.Theme.density = idx }
                    }

                    AU.IconButton {
                        iconName: AU.Theme.effectiveDark ? AU.IconName.LightMode : AU.IconName.DarkMode
                        variant: AU.ButtonVariant.Outlined
                        controlSize: AU.ControlSize.Small
                        onClicked: AU.Theme.colorMode = AU.Theme.effectiveDark ? AU.ThemeMode.Light : AU.ThemeMode.Dark
                        AU.Tooltip {
                            visible: parent.hovered
                            text: AU.Theme.effectiveDark ? "Switch to Light Mode" : "Switch to Dark Mode"
                        }
                    }

                    AU.Button {
                        text: "Theme Studio"
                        iconName: AU.IconName.Palette
                        variant: AU.ButtonVariant.Filled
                        controlSize: AU.ControlSize.Small
                        onClicked: themeDrawer.open()
                    }
                }
            }

            AU.Divider { Layout.fillWidth: true }

            // Main Category Canvas
            Loader {
                id: pageLoader
                Layout.fillWidth: true
                Layout.fillHeight: true
                onLoaded: root.applyPendingToLoadedPage()
            }
        }
    }

    // =========================================================================
    // Right Theme Studio Drawer
    // =========================================================================
    AU.Drawer {
        id: themeDrawer
        edge: Qt.RightEdge
        width: 348
        resizable: true
        minDrawerWidth: 320
        maxDrawerWidth: 480
        iconName: AU.IconName.Palette
        tone: AU.Tone.Primary
        title: "Theme & Motion Studio"
        subtitle: "Material 3 HCT · Apple HIG Physics"
        headerExtra: AU.Tag { text: "HCT"; tone: AU.Tone.Primary }

        drawerContent: Loader {
            id: themeDrawerContentLoader
            anchors.fill: parent
            active: themeDrawer.visible || themeDrawer.position > 0.001
            sourceComponent: Component {
                AU.ScrollView {
                    contentWidth: availableWidth

                    ColumnLayout {
                width: parent.width
                spacing: 14

                // Color Mode
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text { text: "Appearance 主题极性"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        OptionChip {
                            Layout.fillWidth: true
                            label: "Dark"
                            selected: AU.Theme.effectiveDark
                            onTriggered: AU.Theme.colorMode = AU.ThemeMode.Dark
                        }
                        OptionChip {
                            Layout.fillWidth: true
                            label: "Light"
                            selected: !AU.Theme.effectiveDark
                            onTriggered: AU.Theme.colorMode = AU.ThemeMode.Light
                        }
                    }
                }

                // Brand Seed Color
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text { text: "Brand Seed 品牌种子色"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Repeater {
                            model: ["#2563EB", "#0F766E", "#7C3AED", "#DC2626", "#D97706"]
                            Rectangle {
                                id: seedDot
                                required property string modelData
                                readonly property bool activeSeed: AU.Theme.seedColor.toString().toLowerCase() === modelData.toLowerCase()
                                width: 32
                                height: 32
                                radius: 16
                                color: modelData
                                border.width: activeSeed ? 2 : AU.Theme.hairline
                                border.color: activeSeed ? AU.Theme.colors.onSurface : AU.Theme.colors.outline
                                AU.Icon {
                                    anchors.centerIn: parent
                                    visible: seedDot.activeSeed
                                    name: AU.IconName.Check
                                    size: 16
                                    color: "#FFFFFF"
                                }
                                TapHandler { onTapped: AU.Theme.seedColor = seedDot.modelData }
                            }
                        }
                    }
                }

                // Scheme Variant
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text { text: "Scheme Variant 色板算法"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { label: "TonalSpot", val: AU.SchemeVariant.TonalSpot },
                                { label: "Fidelity", val: AU.SchemeVariant.Fidelity },
                                { label: "Vibrant", val: AU.SchemeVariant.Vibrant },
                                { label: "Neutral", val: AU.SchemeVariant.Neutral },
                                { label: "Mono", val: AU.SchemeVariant.Monochrome }
                            ]
                            OptionChip {
                                required property var modelData
                                label: modelData.label
                                selected: AU.Theme.schemeVariant === modelData.val
                                onTriggered: AU.Theme.schemeVariant = modelData.val
                            }
                        }
                    }
                }

                // Contrast Level
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text { text: "Contrast 对比度等级"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { label: "0.0 Std", val: 0.0 },
                                { label: "0.5 Med", val: 0.5 },
                                { label: "1.0 High", val: 1.0 }
                            ]
                            OptionChip {
                                required property var modelData
                                Layout.fillWidth: true
                                label: modelData.label
                                selected: Math.abs(AU.Theme.contrastLevel - modelData.val) < 0.05
                                onTriggered: AU.Theme.contrastLevel = modelData.val
                            }
                        }
                    }
                }

                // Density Level
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text {
                        text: "Density 桌面密度 (" + AU.Theme.metrics.controlHeight + " px)"
                        typescale: "labelMedium"
                        tabularNumbers: true
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { label: "Compact", val: AU.Density.Compact },
                                { label: "Standard", val: AU.Density.Standard },
                                { label: "Touch", val: AU.Density.Touch }
                            ]
                            OptionChip {
                                required property var modelData
                                Layout.fillWidth: true
                                label: modelData.label
                                selected: AU.Theme.density === modelData.val
                                onTriggered: AU.Theme.density = modelData.val
                            }
                        }
                    }
                }

                // Responsive & Input Simulation
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text {
                        text: "Responsive & Input Simulation 视口与输入模拟"
                        typescale: "labelMedium"
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { label: "Auto", w: -1 },
                                { label: "Phone (390)", w: 390 },
                                { label: "Tablet (768)", w: 768 },
                                { label: "Desktop (1280)", w: 1280 }
                            ]
                            OptionChip {
                                required property var modelData
                                label: modelData.label
                                selected: Math.round(AU.Theme.simulatedWidth) === modelData.w
                                onTriggered: AU.Theme.simulatedWidth = modelData.w
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: [
                                { label: "Mouse", val: AU.InputModality.Mouse },
                                { label: "Touch", val: AU.InputModality.Touch },
                                { label: "Pen", val: AU.InputModality.Pen }
                            ]
                            OptionChip {
                                required property var modelData
                                Layout.fillWidth: true
                                label: modelData.label
                                selected: AU.Theme.inputModality === modelData.val
                                onTriggered: AU.Theme.inputModality = modelData.val
                            }
                        }
                    }
                }

                // Renderer & Accessibility
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    AU.Text { text: "Renderer & Accessibility"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }
                    OptionChip {
                        Layout.fillWidth: true
                        label: AU.Theme.simulateSoftwareFallback
                            ? "Renderer: Software Fallback (ON)"
                            : "Renderer: Analytical .qsb SDF"
                        selected: AU.Theme.simulateSoftwareFallback
                        onTriggered: AU.Theme.simulateSoftwareFallback = !AU.Theme.simulateSoftwareFallback
                    }
                    OptionChip {
                        Layout.fillWidth: true
                        label: AU.Theme.reduceMotion ? "Reduce Motion: ON" : "Reduce Motion: OFF"
                        selected: AU.Theme.reduceMotion
                        onTriggered: AU.Theme.reduceMotion = !AU.Theme.reduceMotion
                    }
                }

                AU.Divider { Layout.fillWidth: true }

                AU.Text {
                    Layout.fillWidth: true
                    typescale: "bodySmall"
                    tabularNumbers: true
                    color: AU.ThemeScope.colors.onSurfaceVariant
                    wrapMode: Text.WordWrap
                    text: "UI Font: " + AU.Theme.uiFontFamily
                          + "\nMono Font: " + AU.Theme.monoFontFamily
                          + "\nRebuild: " + AU.Theme.lastPaletteRebuildMs.toFixed(2) + " ms · DPR " + AU.Theme.devicePixelRatio.toFixed(2) + "×"
                }
            }
        }
            }
        }

        footerContent: RowLayout {
            width: parent ? parent.width : 300
            Item { Layout.fillWidth: true }
            AU.Button {
                text: "Close"
                variant: AU.ButtonVariant.Tonal
                onClicked: themeDrawer.close()
            }
        }
    }

    AU.ToastManager {
        id: galleryToastManager
        alignTop: false
        alignRight: true
        maxVisible: 4
        widthLimit: 390
        margin: 18
    }
}
