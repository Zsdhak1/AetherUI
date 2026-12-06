pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property int segIndex: 0
    property int segSmallIndex: 1
    property int clickCount: 0
    property bool loadingDemo: false
    property string lastSplitAction: "Ready"
    property bool splitLoading: false
    property string lastToolAction: "Toolbar ready"
    property bool expressiveActive: true
    property bool expressiveSpinEnabled: true
    property bool expressiveGlowEnabled: true
    property bool extFabExpanded: true
    property string lastFabAction: "FAB Ready"
    readonly property bool springRunning: segMain.springRunning
        || segText.springRunning
        || splitPrimary.springRunning
        || splitTonal.springRunning
        || splitOutlined.springRunning
        || splitElevated.springRunning
        || demoToolBar.springRunning
        || overflowToolBar.springRunning
        || expressiveHero.springRunning
        || demoExtFab.springRunning
        || demoFabMenu.springRunning

    function setPageOverlay(mode: int): void {
        if (mode === 4) {
            demoFabMenu.expanded = true
            Qt.callLater(function() { scaffold.snapTo(secFab, 0) })
        } else {
            demoFabMenu.expanded = false
            if (mode === 3) {
                scaffold.snapTo(secExpressive, 0)
            } else if (mode === 2) {
                scaffold.snapTo(secSplitBtn, 0)
            } else if (mode === 0) {
                scaffold.snapTo(null, 0)
            }
        }
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "Buttons", target: secBtn },
            { label: "IconButton", target: secIconBtn },
            { label: "Expressive", target: secExpressive },
            { label: "Segmented", target: secSeg },
            { label: "SplitButton", target: secSplitBtn },
            { label: "ToolBar", target: secToolBar },
            { label: "FAB & Menu", target: secFab }
        ]

        AU.ResponsiveGrid {
            id: actionGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            // 1. AU.Button
            Gallery.GallerySection {
                id: secBtn
                Layout.columnSpan: actionGrid.effectiveColumns
                Layout.fillWidth: true
                title: "Buttons"

                    headerExtra: AU.Text {
                        text: "Clicks: " + page.clickCount
                        typescale: "labelMedium"
                        tabularNumbers: true
                        color: AU.ThemeScope.colors.primary
                    }

                    AU.Text {
                        text: "Variants"
                        typescale: "labelMedium"
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 10
                        AU.Button { text: "Filled Primary"; iconName: AU.IconName.Bolt; iconFilled: true; variant: AU.ButtonVariant.Filled; onClicked: page.clickCount++ }
                        AU.Button { text: "Tonal"; iconName: AU.IconName.Tune; variant: AU.ButtonVariant.Tonal; onClicked: page.clickCount++ }
                        AU.Button { text: "Outlined"; iconName: AU.IconName.Download; variant: AU.ButtonVariant.Outlined; onClicked: page.clickCount++ }
                        AU.Button { text: "Elevated"; iconName: AU.IconName.Layers; variant: AU.ButtonVariant.Elevated; onClicked: page.clickCount++ }
                        AU.Button { text: "Pill Morph"; iconName: AU.IconName.AutoAwesome; iconFilled: true; pill: true; variant: AU.ButtonVariant.Filled; onClicked: page.clickCount++ }
                        AU.Button { text: "Narrow Elided CTA Action"; width: 118; variant: AU.ButtonVariant.Tonal; onClicked: page.clickCount++ }
                        AU.Button { text: "Text Action"; variant: AU.ButtonVariant.Text; onClicked: page.clickCount++ }
                    }

                    AU.Text {
                        text: "Tones"
                        typescale: "labelMedium"
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 10
                        AU.Button { text: "Neutral"; tone: AU.Tone.Neutral; variant: AU.ButtonVariant.Tonal; onClicked: page.clickCount++ }
                        AU.Button { text: "Info"; iconName: AU.IconName.Info; tone: AU.Tone.Info; variant: AU.ButtonVariant.Filled; onClicked: page.clickCount++ }
                        AU.Button { text: "Saved"; iconName: AU.IconName.CheckCircle; tone: AU.Tone.Success; variant: AU.ButtonVariant.Filled; onClicked: page.clickCount++ }
                        AU.Button { text: "Caution"; iconName: AU.IconName.Warning; tone: AU.Tone.Warning; variant: AU.ButtonVariant.Tonal; onClicked: page.clickCount++ }
                        AU.Button { text: "Delete"; iconName: AU.IconName.Error; tone: AU.Tone.Danger; variant: AU.ButtonVariant.Filled; onClicked: page.clickCount++ }
                        AU.Button { text: "Disabled"; variant: AU.ButtonVariant.Outlined; enabled: false }
                    }

                    AU.Text {
                        text: "Sizes & Loading"
                        typescale: "labelMedium"
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        AU.Button { text: "Small"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Tonal; onClicked: page.clickCount++ }
                        AU.Button { text: "Standard"; controlSize: AU.ControlSize.Standard; variant: AU.ButtonVariant.Filled; onClicked: page.clickCount++ }
                        AU.Button { text: "Large CTA"; controlSize: AU.ControlSize.Large; variant: AU.ButtonVariant.Filled; trailingIconName: AU.IconName.ArrowForward; onClicked: page.clickCount++ }
                        Item { Layout.fillWidth: true }
                        AU.Button {
                            text: page.loadingDemo ? "Syncing..." : "Sync Now"
                            variant: AU.ButtonVariant.Filled
                            loading: page.loadingDemo
                            onClicked: page.clickCount++
                        }
                        AU.Switch {
                            text: "Loading"
                            checked: page.loadingDemo
                            onToggled: page.loadingDemo = checked
                        }
                    }
                }

                // 2. IconButton
                Gallery.GallerySection {
                    id: secIconBtn
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Icon Buttons"

                    Flow {
                        Layout.fillWidth: true
                        spacing: 10

                        AU.IconButton { iconName: AU.IconName.Star; checkable: true; checked: true; variant: AU.ButtonVariant.Tonal; tone: AU.Tone.Primary }
                        AU.IconButton { iconName: AU.IconName.Favorite; checkable: true; checked: true; variant: AU.ButtonVariant.Filled; tone: AU.Tone.Danger; circular: true }
                        AU.IconButton { iconName: AU.IconName.Bookmark; checkable: true; checked: false; variant: AU.ButtonVariant.Outlined; tone: AU.Tone.Info }
                        AU.IconButton { iconName: AU.IconName.Refresh; variant: AU.ButtonVariant.Elevated; tone: AU.Tone.Neutral }
                        AU.IconButton { iconName: AU.IconName.Settings; variant: AU.ButtonVariant.Text; tone: AU.Tone.Neutral }
                        AU.IconButton { iconName: AU.IconName.Delete; variant: AU.ButtonVariant.Tonal; tone: AU.Tone.Danger }
                        AU.IconButton { iconName: AU.IconName.ZoomIn; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined }
                        AU.IconButton { iconName: AU.IconName.ZoomOut; controlSize: AU.ControlSize.Standard; variant: AU.ButtonVariant.Outlined }
                        AU.IconButton { iconName: AU.IconName.Fullscreen; controlSize: AU.ControlSize.Large; variant: AU.ButtonVariant.Tonal; circular: true }
                        AU.IconButton { iconName: AU.IconName.Bolt; width: 44; height: 44; variant: AU.ButtonVariant.Filled; tone: AU.Tone.Primary; circular: true }
                        AU.IconButton { iconName: AU.IconName.Block; enabled: false; variant: AU.ButtonVariant.Outlined }
                    }
                }

                // 3. SegmentedControl
                Gallery.GallerySection {
                    id: secSeg
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Segmented Control"

                    headerExtra: AU.Text {
                        text: "#" + page.segIndex
                        typescale: "labelMedium"
                        tabularNumbers: true
                        color: AU.ThemeScope.colors.primary
                    }

                    AU.SegmentedControl {
                        id: segMain
                        Layout.fillWidth: true
                        currentIndex: page.segIndex
                        model: [
                            { label: "Overview", icon: AU.IconName.Dashboard },
                            { label: "Editor", icon: AU.IconName.Tune },
                            { label: "Preview", icon: AU.IconName.Terminal },
                            { label: "History", icon: AU.IconName.Article }
                        ]
                        onActivated: (idx) => { page.segIndex = idx }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.SegmentedControl {
                            id: segText
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Small
                            currentIndex: page.segSmallIndex
                            model: ["Compact", "Balanced", "Fast"]
                            onActivated: (idx) => { page.segSmallIndex = idx }
                        }

                        AU.SegmentedControl {
                            fillWidth: false
                            controlSize: AU.ControlSize.Standard
                            model: ["D", "W", "M"]
                            currentIndex: 1
                        }
                    }
                }

                // 4. Expressive Hero & Shapes
                Gallery.GallerySection {
                    id: secExpressive
                    Layout.columnSpan: actionGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Expressive Shapes"

                    headerExtra: RowLayout {
                        spacing: 12
                        AU.Switch {
                            text: "Running"
                            controlSize: AU.ControlSize.Small
                            checked: page.expressiveActive
                            onToggled: page.expressiveActive = checked
                        }
                        AU.Switch {
                            text: "Spin"
                            controlSize: AU.ControlSize.Small
                            checked: page.expressiveSpinEnabled
                            onToggled: page.expressiveSpinEnabled = checked
                        }
                        AU.Switch {
                            text: "Glow"
                            controlSize: AU.ControlSize.Small
                            checked: page.expressiveGlowEnabled
                            onToggled: page.expressiveGlowEnabled = checked
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        // Generic Expressive Shape & Dynamic Hero Button Card
                        Rectangle {
                            id: heroCard
                            Layout.preferredWidth: 440
                            Layout.preferredHeight: 196
                            radius: 22
                            clip: true
                            color: AU.ThemeScope.colors.surfaceContainerHigh

                            // Decorative organic wave backdrop on the right edge
                            AU.ExpressiveShape {
                                x: heroCard.width - 178
                                y: -44
                                width: 280
                                height: 280
                                shape: page.expressiveActive ? AU.ExpressiveShapeType.Cookie9 : AU.ExpressiveShapeType.Squircle
                                fillColor: AU.Theme.withAlpha(AU.ThemeScope.colors.primary, AU.ThemeScope.effectiveDark ? 0.14 : 0.10)
                                spinning: page.expressiveActive && page.expressiveSpinEnabled
                                spinDegreesPerSecond: 6.0
                                glowEnabled: false
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 18
                                spacing: 10
                                z: 1

                                RowLayout {
                                    spacing: 8
                                    AU.Icon {
                                        name: AU.IconName.AutoAwesome
                                        size: 16
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }
                                    AU.Text {
                                        text: "Expressive Hero"
                                        typescale: "labelMedium"
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }
                                    Rectangle {
                                        implicitWidth: Math.ceil(statusRow.implicitWidth) + 14
                                        implicitHeight: 22
                                        radius: 11
                                        color: page.expressiveActive
                                            ? AU.ThemeScope.colors.successContainer
                                            : AU.ThemeScope.colors.surfaceContainerHighest

                                        RowLayout {
                                            id: statusRow
                                            anchors.centerIn: parent
                                            spacing: 5
                                            Rectangle {
                                                width: 6
                                                height: 6
                                                radius: 3
                                                color: page.expressiveActive
                                                    ? AU.ThemeScope.colors.success
                                                    : AU.ThemeScope.colors.onSurfaceVariant
                                            }
                                            AU.Text {
                                                text: page.expressiveActive ? "Active" : "Idle"
                                                typescale: "labelSmall"
                                                color: page.expressiveActive
                                                    ? AU.ThemeScope.colors.onSuccessContainer
                                                    : AU.ThemeScope.colors.onSurfaceVariant
                                            }
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 14

                                    AU.ExpressiveShape {
                                        Layout.preferredWidth: 54
                                        Layout.preferredHeight: 54
                                        shape: AU.ExpressiveShapeType.Cookie4
                                        fillColor: AU.ThemeScope.effectiveDark
                                            ? AU.ThemeScope.colors.surfaceContainerHighest
                                            : AU.ThemeScope.colors.surfaceContainerHigh
                                        spinning: page.expressiveActive && page.expressiveSpinEnabled
                                        spinDegreesPerSecond: -10.0

                                        AU.Text {
                                            anchors.centerIn: parent
                                            text: "C4"
                                            typescale: "titleSmall"
                                            color: AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    ColumnLayout {
                                        spacing: 6
                                        AU.Text {
                                            text: page.expressiveActive ? "Cookie9 · Active" : "Circle · Idle"
                                            typescale: "titleLarge"
                                            tabularNumbers: true
                                            color: AU.ThemeScope.colors.onSurface
                                        }
                                        RowLayout {
                                            spacing: 6
                                            AU.Tag { text: "Morph"; tone: AU.Tone.Neutral }
                                            AU.Tag { text: page.expressiveSpinEnabled ? "Spin 18°/s" : "Static"; tone: AU.Tone.Neutral }
                                        }
                                    }

                                    Item { Layout.fillWidth: true }

                                    AU.ExpressiveButton {
                                        id: expressiveHero
                                        heroSize: 82
                                        running: page.expressiveActive
                                        shape: AU.ExpressiveShapeType.Circle
                                        activeShape: AU.ExpressiveShapeType.Cookie9
                                        iconName: AU.IconName.PlayArrow
                                        activeIconName: AU.IconName.Pause
                                        spinWhenActive: page.expressiveSpinEnabled
                                        spinDegreesPerSecond: 18.0
                                        pulseWhenActive: true
                                        glowEnabled: page.expressiveGlowEnabled
                                        variant: AU.ButtonVariant.Filled
                                        tone: page.expressiveActive ? AU.Tone.Primary : AU.Tone.Neutral
                                        Accessible.name: page.expressiveActive ? "Pause shape preview" : "Start shape preview"
                                        onClicked: page.expressiveActive = !page.expressiveActive
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 24
                                    ColumnLayout {
                                        spacing: 2
                                        AU.Text { text: "Hero Size"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                                        AU.Text { text: "82 × 82 px"; typescale: "titleSmall"; tabularNumbers: true; color: AU.ThemeScope.colors.onSurface }
                                    }
                                    ColumnLayout {
                                        spacing: 2
                                        AU.Text { text: "Glow"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                                        AU.Text { text: page.expressiveGlowEnabled ? "Ambient Bloom" : "Off"; typescale: "titleSmall"; color: AU.ThemeScope.colors.onSurface }
                                    }
                                    Item { Layout.fillWidth: true }
                                }
                            }
                        }

                        // Shape, Size & Style Matrix
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 12

                            AU.Text {
                                text: "Shape Matrix"
                                typescale: "labelMedium"
                                color: AU.ThemeScope.colors.onSurfaceVariant
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 14

                                AU.ExpressiveButton {
                                    heroSize: 44
                                    shape: AU.ExpressiveShapeType.Squircle
                                    activeShape: AU.ExpressiveShapeType.Cookie4
                                    running: page.expressiveActive
                                    spinWhenActive: false
                                    glowEnabled: page.expressiveGlowEnabled
                                    variant: AU.ButtonVariant.Tonal
                                    tone: AU.Tone.Primary
                                    iconName: AU.IconName.Bolt
                                    activeIconName: AU.IconName.Bolt
                                }
                                AU.ExpressiveButton {
                                    heroSize: 56
                                    shape: AU.ExpressiveShapeType.Circle
                                    activeShape: AU.ExpressiveShapeType.Cookie7
                                    running: page.expressiveActive
                                    spinWhenActive: page.expressiveSpinEnabled
                                    spinDegreesPerSecond: 22.0
                                    glowEnabled: page.expressiveGlowEnabled
                                    variant: AU.ButtonVariant.Filled
                                    tone: AU.Tone.Success
                                    iconName: AU.IconName.Sync
                                    activeIconName: AU.IconName.Sync
                                }
                                AU.ExpressiveButton {
                                    heroSize: 64
                                    shape: AU.ExpressiveShapeType.Squircle
                                    activeShape: AU.ExpressiveShapeType.Clover
                                    running: page.expressiveActive
                                    spinWhenActive: page.expressiveSpinEnabled
                                    spinDegreesPerSecond: -16.0
                                    glowEnabled: page.expressiveGlowEnabled
                                    variant: AU.ButtonVariant.Outlined
                                    tone: AU.Tone.Warning
                                    iconName: AU.IconName.Tune
                                    activeIconName: AU.IconName.Tune
                                }
                                AU.ExpressiveButton {
                                    heroSize: 72
                                    shape: AU.ExpressiveShapeType.Circle
                                    activeShape: AU.ExpressiveShapeType.SoftBurst
                                    running: page.expressiveActive
                                    spinWhenActive: page.expressiveSpinEnabled
                                    spinDegreesPerSecond: 28.0
                                    glowEnabled: page.expressiveGlowEnabled
                                    variant: AU.ButtonVariant.Filled
                                    tone: AU.Tone.Danger
                                    iconName: AU.IconName.PowerSettingsNew
                                    activeIconName: AU.IconName.Stop
                                }
                                AU.ExpressiveButton {
                                    heroSize: 56
                                    shape: AU.ExpressiveShapeType.Cookie12
                                    activeShape: AU.ExpressiveShapeType.Cookie12
                                    running: false
                                    glowEnabled: page.expressiveGlowEnabled
                                    variant: AU.ButtonVariant.Elevated
                                    tone: AU.Tone.Info
                                    iconName: AU.IconName.AutoAwesome
                                }
                            }
                        }
                    }
                }

                // 5. SplitButton & ToolBar side-by-side
                Gallery.GallerySection {
                    id: secSplitBtn
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Split Button"

                    headerExtra: RowLayout {
                        spacing: 10
                        AU.Text {
                            text: page.lastSplitAction
                            typescale: "labelSmall"
                            color: AU.ThemeScope.colors.primary
                        }
                        AU.Switch {
                            text: "Loading"
                            controlSize: AU.ControlSize.Small
                            checked: page.splitLoading
                            onToggled: page.splitLoading = checked
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.SplitButton {
                            id: splitPrimary
                            text: "Save Document"
                            iconName: AU.IconName.Save
                            variant: AU.ButtonVariant.Filled
                            tone: AU.Tone.Primary
                            loading: page.splitLoading
                            onClicked: page.lastSplitAction = "Primary: Save Document"
                            AU.MenuItem { text: "Save Draft"; iconName: AU.IconName.CloudUpload; onTriggered: page.lastSplitAction = "Menu: Save Draft" }
                            AU.MenuItem { text: "Publish Release"; iconName: AU.IconName.CheckCircle; onTriggered: page.lastSplitAction = "Menu: Publish Release" }
                            AU.MenuSeparator {}
                            AU.MenuItem { text: "Preview Changes"; iconName: AU.IconName.BugReport; onTriggered: page.lastSplitAction = "Menu: Preview" }
                        }

                        AU.SplitButton {
                            id: splitTonal
                            text: "Sync Workspace"
                            iconName: AU.IconName.Sync
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Success
                            onClicked: page.lastSplitAction = "Primary: Sync Workspace"
                            AU.MenuItem { text: "Import Settings"; iconName: AU.IconName.CloudDownload; onTriggered: page.lastSplitAction = "Menu: Import" }
                            AU.MenuItem { text: "Export Settings"; iconName: AU.IconName.CloudUpload; onTriggered: page.lastSplitAction = "Menu: Export" }
                        }

                        AU.SplitButton {
                            id: splitOutlined
                            text: "Export CSV"
                            iconName: AU.IconName.Download
                            variant: AU.ButtonVariant.Outlined
                            tone: AU.Tone.Neutral
                            controlSize: AU.ControlSize.Small
                            onClicked: page.lastSplitAction = "Primary: Export CSV"
                            AU.MenuItem { text: "Export JSON"; onTriggered: page.lastSplitAction = "Menu: JSON" }
                            AU.MenuItem { text: "Export Binary"; onTriggered: page.lastSplitAction = "Menu: Binary" }
                        }

                        AU.SplitButton {
                            id: splitElevated
                            text: "Archive Project"
                            iconName: AU.IconName.Stop
                            variant: AU.ButtonVariant.Elevated
                            tone: AU.Tone.Danger
                            controlSize: AU.ControlSize.Large
                            onClicked: page.lastSplitAction = "Primary: Archive Project"
                            AU.MenuItem { text: "Move to Archive"; onTriggered: page.lastSplitAction = "Menu: Archive" }
                            AU.MenuItem { text: "Delete Permanently"; tone: AU.Tone.Danger; onTriggered: page.lastSplitAction = "Menu: Delete" }
                        }
                    }
                }

                // 6. ToolBar
                Gallery.GallerySection {
                    id: secToolBar
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "ToolBar"

                    headerExtra: AU.Text {
                        text: page.lastToolAction
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }

                    AU.ToolBar {
                        id: demoToolBar
                        Layout.fillWidth: true

                        AU.IconButton { iconName: AU.IconName.Undo; variant: AU.ButtonVariant.Text; controlSize: AU.ControlSize.Small; Accessible.name: "Undo"; onClicked: page.lastToolAction = "Undo" }
                        AU.IconButton { iconName: AU.IconName.Redo; variant: AU.ButtonVariant.Text; controlSize: AU.ControlSize.Small; Accessible.name: "Redo"; onClicked: page.lastToolAction = "Redo" }
                        AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 20 }
                        AU.IconButton { iconName: AU.IconName.Save; variant: AU.ButtonVariant.Text; controlSize: AU.ControlSize.Small; Accessible.name: "Save"; onClicked: page.lastToolAction = "Save" }
                        AU.IconButton { iconName: AU.IconName.Refresh; variant: AU.ButtonVariant.Text; controlSize: AU.ControlSize.Small; Accessible.name: "Refresh"; onClicked: page.lastToolAction = "Refresh" }
                        AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 20 }
                        AU.Button { text: "Preview"; iconName: AU.IconName.Terminal; variant: AU.ButtonVariant.Tonal; controlSize: AU.ControlSize.Small; onClicked: page.lastToolAction = "Preview" }
                        AU.Button { text: "Customize"; iconName: AU.IconName.Tune; variant: AU.ButtonVariant.Outlined; controlSize: AU.ControlSize.Small; onClicked: page.lastToolAction = "Customize" }
                        Item { Layout.fillWidth: true }
                        AU.Tag { text: "Ready"; tone: AU.Tone.Success; tabularNumbers: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Text {
                            text: "Constrained Width (Overflow):"
                            typescale: "labelSmall"
                            color: AU.ThemeScope.colors.onSurfaceVariant
                        }

                        AU.ToolBar {
                            id: overflowToolBar
                            Layout.preferredWidth: 260
                            Layout.maximumWidth: 260

                            AU.Button { text: "Format"; iconName: AU.IconName.Edit; variant: AU.ButtonVariant.Tonal; controlSize: AU.ControlSize.Small; onClicked: page.lastToolAction = "Overflow: Format" }
                            AU.Button { text: "Share"; iconName: AU.IconName.OpenInNew; variant: AU.ButtonVariant.Outlined; controlSize: AU.ControlSize.Small; onClicked: page.lastToolAction = "Overflow: Share" }
                            AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 20 }
                            AU.Button { text: "View History"; iconName: AU.IconName.Article; variant: AU.ButtonVariant.Text; controlSize: AU.ControlSize.Small; onClicked: page.lastToolAction = "Overflow: History" }
                            AU.Button { text: "Reset Layout"; iconName: AU.IconName.RestartAlt; variant: AU.ButtonVariant.Text; controlSize: AU.ControlSize.Small; onClicked: page.lastToolAction = "Overflow: Reset" }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }

                // 7. FAB Family
                Gallery.GallerySection {
                    id: secFab
                    Layout.columnSpan: actionGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "FAB & Menu"

                    headerExtra: AU.Text {
                        text: page.lastFabAction
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        // Left Card: Fab Sizes/Variants & ExtendedFab
                        AU.Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Filled
                            padding: 14

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 14

                                AU.Text { text: "Sizes & Tones"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 14
                                    AU.Fab { fabSize: AU.FabSize.Small; iconName: AU.IconName.Edit; variant: AU.ButtonVariant.Tonal; onClicked: page.lastFabAction = "Small Tonal FAB" }
                                    AU.Fab { fabSize: AU.FabSize.Standard; iconName: AU.IconName.Add; variant: AU.ButtonVariant.Filled; onClicked: page.lastFabAction = "Standard Filled FAB" }
                                    AU.Fab { fabSize: AU.FabSize.Standard; iconName: AU.IconName.Star; iconFilled: true; variant: AU.ButtonVariant.Elevated; onClicked: page.lastFabAction = "Standard Elevated FAB" }
                                    AU.Fab { fabSize: AU.FabSize.Large; iconName: AU.IconName.Layers; variant: AU.ButtonVariant.Tonal; tone: AU.Tone.Success; onClicked: page.lastFabAction = "Large FAB" }
                                    Item { Layout.fillWidth: true }
                                }

                                AU.Divider { Layout.fillWidth: true }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 12

                                    AU.ExtendedFab {
                                        id: demoExtFab
                                        iconName: AU.IconName.Edit
                                        text: "Compose Item"
                                        expanded: page.extFabExpanded
                                        onClicked: page.lastFabAction = "ExtendedFab Clicked"
                                    }

                                    AU.ExtendedFab {
                                        iconName: AU.IconName.Add
                                        text: "Pill Action"
                                        pill: true
                                        variant: AU.ButtonVariant.Tonal
                                        expanded: page.extFabExpanded
                                        onClicked: page.lastFabAction = "Pill ExtendedFab"
                                    }

                                    Item { Layout.fillWidth: true }

                                    AU.Switch {
                                        text: "Expanded"
                                        checked: page.extFabExpanded
                                        onToggled: page.extFabExpanded = checked
                                    }
                                }
                            }
                        }

                        // Right Stage: Bottom-right anchored FabMenu preview stage
                        Rectangle {
                            Layout.preferredWidth: 340
                            Layout.fillHeight: true
                            implicitHeight: 248
                            radius: AU.Theme.metrics.radiusMd
                            color: AU.ThemeScope.colors.surfaceContainer

                            ColumnLayout {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.margins: 14
                                spacing: 4
                                AU.Text { text: "Quick Actions"; typescale: "titleSmall" }
                                AU.Text {
                                    text: "Select action from menu"
                                    Layout.maximumWidth: 145
                                    wrapMode: Text.WordWrap
                                    typescale: "bodySmall"
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }
                            }

                            AU.FabMenu {
                                id: demoFabMenu
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 16
                                actions: [
                                    { id: "note", label: "New Note", icon: AU.IconName.Edit },
                                    { id: "upload", label: "Upload File", icon: AU.IconName.Upload },
                                    { id: "share", label: "Share Link", icon: AU.IconName.OpenInNew }
                                ]
                                onActionTriggered: (idx, aid) => {
                                    page.lastFabAction = "FabMenu: " + aid + " (#" + idx + ")"
                                }
                            }
                        }
                    }
                }
        }
    }
}
