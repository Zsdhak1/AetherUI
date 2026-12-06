pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property int badgeCount: 4
    property real progressVal: 0.68
    property bool showStopDot: true
    property bool busyRunning: true
    property bool infoVisible: true
    property bool successVisible: true
    property bool warningVisible: true
    property bool dangerVisible: true
    property bool alertCollapsibleOpen: true
    property string lastPopconfirmOutcome: "Ready"
    property bool pinTooltips: false
    property bool _scrollBottomForTooltips: false
    property bool skeletonActive: true
    property string lastEmptyAction: "Ready"
    property AU.ToastManager externalToastManager: null
    readonly property AU.ToastManager activeToastManager: page.externalToastManager ? page.externalToastManager : localToastManager
    readonly property bool springRunning: bannerInfo.springRunning
        || bannerSuccess.springRunning
        || bannerWarning.springRunning
        || bannerDanger.springRunning
        || alertInfo.springRunning
        || alertSuccess.springRunning
        || alertWarning.springRunning
        || alertDanger.springRunning
        || alertCollapsible.springRunning
        || demoPopconfirm.springRunning
        || localToastManager.springRunning
        || openPopconfirmDeferred.running
        || scrollFeedbackDeferred.running
        || emptyStateMain.springRunning
        || emptyStateCompact.springRunning

    Component.onDestruction: {
        if (page.externalToastManager)
            page.externalToastManager.clearAll()
    }

    function spawnToast(toneVal: int, titleText: string, msgText: string, actionLabel: string, tsText: string, durMs: int): void {
        void tsText
        page.activeToastManager.show(titleText, msgText, toneVal, durMs, actionLabel, "")
    }

    Timer {
        id: pinTooltipTimer
        interval: 60
        repeat: false
        onTriggered: {
            scaffold.snapTo(secTooltip, 0)
            page.pinTooltips = true
        }
    }

    Timer {
        id: openPopconfirmDeferred
        interval: 240
        repeat: false
        onTriggered: demoPopconfirm.openFor(popconfirmAnchorBtn)
    }

    Timer {
        id: scrollFeedbackDeferred
        interval: 60
        repeat: false
        onTriggered: scaffold.snapTo(secEmptyState, 0)
    }

    function setPageOverlay(mode: int): void {
        openPopconfirmDeferred.stop()
        scrollFeedbackDeferred.stop()
        demoPopconfirm.close()
        if (mode === 1) {
            pinTooltipTimer.stop()
            page._scrollBottomForTooltips = false
            page.pinTooltips = false
            scaffold.snapTo(secBanner, 0)
            page.infoVisible = true
            page.successVisible = true
            page.warningVisible = true
            page.dangerVisible = true
            page.activeToastManager.clearAll()
            page.activeToastManager.show("Export Completed", "Your files have been saved to the output folder.", AU.Tone.Success, 9000, "Open", "")
            page.activeToastManager.show("Storage Almost Full", "Hover to pause countdown or swipe right to dismiss.", AU.Tone.Warning, 9000, "Manage", "")
        } else if (mode === 2) {
            page.pinTooltips = false
            page._scrollBottomForTooltips = true
            page.activeToastManager.clearAll()
            scaffold.snapTo(secTooltip, 0)
            pinTooltipTimer.restart()
        } else if (mode === 6) {
            pinTooltipTimer.stop()
            page._scrollBottomForTooltips = false
            page.pinTooltips = false
            page.alertCollapsibleOpen = true
            scaffold.snapTo(secInlineAlert, 0)
            page.activeToastManager.clearAll()
            page.activeToastManager.show("HCT Contrast Verified", "All semantic alert tokens satisfy WCAG AA.", AU.Tone.Info, 12000, "", "")
            page.activeToastManager.show("Sync Delayed", "Background upload is taking longer than expected.", AU.Tone.Warning, 12000, "Details", "sync-delay")
            page.activeToastManager.show("Sync Delayed", "Background upload is taking longer than expected.", AU.Tone.Warning, 12000, "Details", "sync-delay")
            openPopconfirmDeferred.restart()
        } else if (mode === 7) {
            pinTooltipTimer.stop()
            page._scrollBottomForTooltips = false
            page.pinTooltips = false
            page.activeToastManager.clearAll()
            scaffold.snapTo(secEmptyState, 0)
            scrollFeedbackDeferred.restart()
        } else if (mode === 0) {
            pinTooltipTimer.stop()
            page._scrollBottomForTooltips = false
            page.pinTooltips = false
            page.activeToastManager.clearAll()
            scaffold.snapTo(null, 0)
        }
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "Badges", target: secBadge },
            { label: "Progress", target: secProgress },
            { label: "Loading", target: secBusy },
            { label: "Alerts", target: secInlineAlert },
            { label: "Toast Queue", target: secToastManager },
            { label: "Toast Banners", target: secBanner },
            { label: "Empty State", target: secEmptyState },
            { label: "Skeleton", target: secSkeleton },
            { label: "Tooltips", target: secTooltip }
        ]

        Connections {
            target: scaffold.flickable
            function onContentHeightChanged(): void {
                if (page._scrollBottomForTooltips)
                    scaffold.snapTo(secTooltip, 0)
            }
        }

        AU.ResponsiveGrid {
            id: commGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            // 1. Badges
            Gallery.GallerySection {
                id: secBadge
                Layout.columnSpan: commGrid.effectiveColumns
                Layout.fillWidth: true
                title: "Badges"

                    headerExtra: RowLayout {
                        spacing: 6
                        AU.Button { text: "-1"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined; enabled: page.badgeCount > 0; onClicked: page.badgeCount = Math.max(0, page.badgeCount - 1) }
                        AU.Button { text: "+1"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Tonal; onClicked: page.badgeCount++ }
                        AU.Button { text: "Reset"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined; onClicked: page.badgeCount = 0 }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 18

                        AU.IconButton {
                            iconName: AU.IconName.Notifications
                            variant: AU.ButtonVariant.Tonal
                            badgeData: AU.Badge {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.topMargin: -5
                                anchors.rightMargin: -5
                                count: page.badgeCount
                                tone: AU.Tone.Danger
                            }
                        }

                        AU.IconButton {
                            iconName: AU.IconName.Sensors
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Info
                            badgeData: AU.Badge {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.topMargin: -5
                                anchors.rightMargin: -7
                                count: 142
                                maxCount: 99
                                tone: AU.Tone.Primary
                            }
                        }

                        AU.IconButton {
                            iconName: AU.IconName.Sync
                            variant: AU.ButtonVariant.Outlined
                            badgeData: AU.Badge {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.topMargin: -2
                                anchors.rightMargin: -2
                                dot: true
                                pulse: true
                                tone: AU.Tone.Success
                            }
                        }

                        AU.Button {
                            text: "Inbox"
                            iconName: AU.IconName.Notifications
                            variant: AU.ButtonVariant.Tonal
                            onClicked: page.badgeCount++
                            badgeData: AU.Badge {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.topMargin: -6
                                anchors.rightMargin: -6
                                count: page.badgeCount
                                tone: AU.Tone.Danger
                            }
                        }

                        AU.Divider { orientation: Qt.Vertical; Layout.preferredHeight: 26 }

                        AU.Badge { text: "NEW"; tone: AU.Tone.Primary; bordered: false }
                        AU.Badge { text: "BETA"; tone: AU.Tone.Warning; bordered: false }
                        AU.Badge { text: "LIVE"; tone: AU.Tone.Success; bordered: false }
                        AU.Badge { text: "ERROR"; tone: AU.Tone.Danger; bordered: false }

                        Item { Layout.fillWidth: true }
                    }
                }

                // 2. ProgressBar
                Gallery.GallerySection {
                    id: secProgress
                    Layout.columnSpan: commGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Progress Bars"

                    headerExtra: RowLayout {
                        spacing: 8
                        AU.Text {
                            text: Math.round(page.progressVal * 100) + "%"
                            typescale: "labelMedium"
                            tabularNumbers: true
                            color: AU.ThemeScope.colors.primary
                        }
                        AU.Button { text: "0%"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined; onClicked: page.progressVal = 0.0 }
                        AU.Button { text: "35%"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined; onClicked: page.progressVal = 0.35 }
                        AU.Button { text: "70%"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined; onClicked: page.progressVal = 0.70 }
                        AU.Button { text: "100%"; controlSize: AU.ControlSize.Small; variant: AU.ButtonVariant.Outlined; onClicked: page.progressVal = 1.0 }
                        AU.Switch {
                            text: "Stop Dot"
                            checked: page.showStopDot
                            onToggled: page.showStopDot = checked
                        }
                    }

                    AU.Slider {
                        Layout.fillWidth: true
                        from: 0
                        to: 1
                        value: page.progressVal
                        valueDecimals: 2
                        onMoved: page.progressVal = value
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 18
                        rowSpacing: 14

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text { text: "MD3 Flat · Standard (4px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.ProgressBar { Layout.fillWidth: true; tone: AU.Tone.Primary; trackHeight: 4; showStopIndicator: page.showStopDot; value: page.progressVal }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text { text: "MD3 Expressive Wavy · Standard (4px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.ProgressBar { Layout.fillWidth: true; tone: AU.Tone.Primary; trackHeight: 4; wavy: true; showStopIndicator: page.showStopDot; value: page.progressVal }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text { text: "MD3 Flat · Thick (8px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.ProgressBar { Layout.fillWidth: true; tone: AU.Tone.Success; trackHeight: 8; showStopIndicator: page.showStopDot; value: page.progressVal }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text { text: "MD3 Expressive Wavy · Thick (8px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.ProgressBar { Layout.fillWidth: true; tone: AU.Tone.Warning; trackHeight: 8; wavy: true; waveAmplitude: 3.5; waveLength: 38; showStopIndicator: page.showStopDot; value: page.progressVal }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text { text: "MD3 Indeterminate · Two-Bar Flat"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.ProgressBar { Layout.fillWidth: true; tone: AU.Tone.Info; trackHeight: 4; indeterminate: true }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text { text: "MD3 Expressive Indeterminate · Two-Bar Wavy"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.ProgressBar { Layout.fillWidth: true; tone: AU.Tone.Danger; trackHeight: 6; indeterminate: true; wavy: true; waveAmplitude: 3; waveLength: 34 }
                        }
                    }
                }

                // 3. BusyIndicator
                Gallery.GallerySection {
                    id: secBusy
                    Layout.columnSpan: commGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Loading & Circular Progress"

                    headerExtra: AU.Switch {
                        text: "Running"
                        checked: page.busyRunning
                        onToggled: page.busyRunning = checked
                    }

                    AU.Text {
                        text: "Indeterminate · Variable-Sweep, Wavy & Expressive Morphing"
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 24

                        ColumnLayout {
                            spacing: 6
                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                spacing: 10
                                AU.BusyIndicator { running: page.busyRunning; indicatorSize: 16; tone: AU.Tone.Neutral }
                                AU.BusyIndicator { running: page.busyRunning; indicatorSize: 24; tone: AU.Tone.Primary }
                            }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "16 / 24px Compact"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: page.busyRunning; indicatorSize: 32; tone: AU.Tone.Info }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Variable-Sweep"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: page.busyRunning; indicatorSize: 36; showTrack: true; tone: AU.Tone.Primary }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Track + 4px Gap"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: page.busyRunning; indicatorSize: 40; wavy: true; showTrack: true; tone: AU.Tone.Success }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Expressive Wavy"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: page.busyRunning; indicatorSize: 38; morphing: true; tone: AU.Tone.Warning }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Morphing Shape"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: page.busyRunning; indicatorSize: 42; morphing: true; contained: true; tone: AU.Tone.Primary }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Contained Morph"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        Item { Layout.fillWidth: true }
                    }

                    AU.Divider { Layout.fillWidth: true }

                    AU.Text {
                        text: "Determinate Circular · Linked to Progress Slider Above"
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.onSurfaceVariant
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 28

                        ColumnLayout {
                            spacing: 6
                            Item {
                                Layout.alignment: Qt.AlignHCenter
                                implicitWidth: detFlatRing.implicitWidth
                                implicitHeight: detFlatRing.implicitHeight

                                AU.BusyIndicator {
                                    id: detFlatRing
                                    indeterminate: false
                                    indicatorSize: 38
                                    tone: AU.Tone.Primary
                                    value: page.progressVal
                                }
                                AU.Text {
                                    anchors.centerIn: detFlatRing
                                    text: Math.round(page.progressVal * 100)
                                    typescale: "labelSmall"
                                    tabularNumbers: true
                                    color: AU.ThemeScope.colors.onSurface
                                }
                            }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "MD3 Flat (38px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; indeterminate: false; indicatorSize: 40; strokeWidth: 5; tone: AU.Tone.Success; value: page.progressVal }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "MD3 Thick (5px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; indeterminate: false; indicatorSize: 42; wavy: true; waveAmplitude: 2.2; tone: AU.Tone.Warning; value: page.progressVal }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Expressive Wavy"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        ColumnLayout {
                            spacing: 6
                            AU.BusyIndicator { Layout.alignment: Qt.AlignHCenter; indeterminate: false; indicatorSize: 44; wavy: true; strokeWidth: 4.5; waveAmplitude: 2.2; tone: AU.Tone.Danger; value: page.progressVal }
                            AU.Text { Layout.alignment: Qt.AlignHCenter; text: "Wavy Thick (44px)"; typescale: "labelSmall"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }

                // 4. InlineAlert & Popconfirm
                Gallery.GallerySection {
                    id: secInlineAlert
                    Layout.columnSpan: commGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Inline Alerts & Popconfirm"

                    headerExtra: RowLayout {
                        spacing: 8
                        AU.Text {
                            text: page.lastPopconfirmOutcome
                            typescale: "labelSmall"
                            color: AU.ThemeScope.colors.primary
                        }
                        AU.Button {
                            visible: !page.alertCollapsibleOpen
                            text: "Restore Alert"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: page.alertCollapsibleOpen = true
                        }
                        AU.Button {
                            id: popconfirmAnchorBtn
                            text: "Reset Preferences..."
                            iconName: AU.IconName.RestartAlt
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Danger
                            onClicked: demoPopconfirm.toggleFor(popconfirmAnchorBtn)
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10

                        AU.InlineAlert {
                            id: alertInfo
                            Layout.fillWidth: true
                            tone: AU.Tone.Info
                            title: "Share Link Ready"
                            message: "Select or copy the example link below."
                            actionText: "Open"
                            onActionTriggered: page.lastPopconfirmOutcome = "Opened link"

                            AU.Text {
                                width: parent ? parent.width : 260
                                text: "https://example.com/workspace/demo"
                                typescale: "monoBody"
                                selectable: true
                                copyable: true
                                onCopied: page.lastPopconfirmOutcome = "Copied share link"
                            }
                        }

                        AU.InlineAlert {
                            id: alertSuccess
                            Layout.fillWidth: true
                            tone: AU.Tone.Success
                            title: "HCT Palette Synchronized"
                            message: "All theme tokens passed contrast verification."
                        }

                        AU.InlineAlert {
                            id: alertWarning
                            Layout.fillWidth: true
                            tone: AU.Tone.Warning
                            title: "Unsaved Draft Changes"
                            message: "You have local edits that have not been published yet."
                            actionText: "Review"
                            onActionTriggered: page.lastPopconfirmOutcome = "Reviewed draft"
                        }

                        AU.InlineAlert {
                            id: alertDanger
                            Layout.fillWidth: true
                            tone: AU.Tone.Danger
                            title: "Connection Interrupted"
                            message: "Unable to reach the remote server. Retrying in background."
                        }
                    }

                    AU.InlineAlert {
                        id: alertCollapsible
                        Layout.fillWidth: true
                        open: page.alertCollapsibleOpen
                        closable: true
                        compact: true
                        tone: AU.Tone.Primary
                        title: "Collapsible Inline Notice"
                        message: "Dismissing collapses height to zero and disables focus tabbing."
                        onClosed: page.alertCollapsibleOpen = false
                    }
                }

                // 5. ToastManager
                Gallery.GallerySection {
                    id: secToastManager
                    Layout.columnSpan: commGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Toast Queue"

                    headerExtra: AU.Tag {
                        text: "Active Stack: " + page.activeToastManager.count
                        tone: AU.Tone.Primary
                        tabularNumbers: true
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 10

                        AU.Button {
                            text: "Show Info"
                            iconName: AU.IconName.Info
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Info
                            onClicked: page.activeToastManager.info("Sync Complete", "Your workspace preferences are up to date.", 5000)
                        }
                        AU.Button {
                            text: "Show Warning"
                            iconName: AU.IconName.Warning
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Warning
                            onClicked: page.activeToastManager.warning("Slow Connection", "Background upload is taking longer than expected.", 6000)
                        }
                        AU.Button {
                            text: "Push Duplicate Key"
                            iconName: AU.IconName.Cached
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Filled
                            tone: AU.Tone.Primary
                            onClicked: page.activeToastManager.show("Sync Delayed", "Repeated with dedupeKey='sync-delay' to coalesce.", AU.Tone.Warning, 6000, "Details", "sync-delay")
                        }
                        AU.Button {
                            text: "Clear All"
                            iconName: AU.IconName.ClearAll
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: page.activeToastManager.clearAll()
                        }
                    }
                }

                // 6. ToastBanner
                Gallery.GallerySection {
                    id: secBanner
                    Layout.columnSpan: commGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Toast Banners"

                    headerExtra: AU.Button {
                        text: "Restore All"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: {
                            page.infoVisible = true
                            page.successVisible = true
                            page.warningVisible = true
                            page.dangerVisible = true
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8

                        AU.Button {
                            text: "Spawn Info (4.5s)"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Info
                            onClicked: page.spawnToast(AU.Tone.Info, "Sync Queued", "Updating theme tokens in the background.", "Details", "Just now", 4500)
                        }
                        AU.Button {
                            text: "Spawn Success (4.5s)"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Success
                            onClicked: page.spawnToast(AU.Tone.Success, "Export Completed", "Your files were saved cleanly.", "Open", "Just now", 4500)
                        }
                        AU.Button {
                            text: "Spawn Warning (5.5s)"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Warning
                            onClicked: page.spawnToast(AU.Tone.Warning, "Storage Almost Full", "Hover to pause countdown or swipe right to dismiss.", "Manage", "Just now", 5500)
                        }
                        AU.Button {
                            text: "Spawn Danger (6s)"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Danger
                            onClicked: page.spawnToast(AU.Tone.Danger, "Connection Lost", "Unable to reach the sync service. Retrying shortly.", "Retry", "Just now", 6000)
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        AU.ToastBanner {
                            id: bannerInfo
                            Layout.fillWidth: true
                            open: page.infoVisible
                            tone: AU.Tone.Info
                            timestamp: "Just now"
                            title: "Update Available"
                            message: "A newer version of the preset pack is ready to apply."
                            actionText: "Review"
                            onClosed: page.infoVisible = false
                        }
                        AU.ToastBanner {
                            id: bannerSuccess
                            Layout.fillWidth: true
                            open: page.successVisible
                            tone: AU.Tone.Success
                            timestamp: "Synced"
                            title: "Settings Saved"
                            message: "All appearance and layout preferences were saved cleanly."
                            onClosed: page.successVisible = false
                        }
                        AU.ToastBanner {
                            id: bannerWarning
                            Layout.fillWidth: true
                            open: page.warningVisible
                            tone: AU.Tone.Warning
                            elevated: true
                            timestamp: "Storage"
                            title: "Elevated Warning Banner"
                            message: "Local cache usage is approaching the configured 85% limit."
                            actionText: "Clean Up"
                            onClosed: page.warningVisible = false
                        }
                        AU.ToastBanner {
                            id: bannerDanger
                            Layout.fillWidth: true
                            open: page.dangerVisible
                            tone: AU.Tone.Danger
                            timestamp: "Offline"
                            title: "Sync Connection Lost"
                            message: "Unable to reach remote storage; working from local cache."
                            actionText: "Reconnect"
                            onClosed: page.dangerVisible = false
                        }
                    }
                }

                // 7. EmptyState & Skeleton side-by-side
                Gallery.GallerySection {
                    id: secEmptyState
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Empty State"

                    headerExtra: AU.Text {
                        text: page.lastEmptyAction
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }

                    AU.ResponsiveGrid {
                        Layout.fillWidth: true
                        minItemWidth: 260
                        compactColumns: 1
                        mediumColumns: 1
                        expandedColumns: 2
                        largeColumns: 2
                        extraLargeColumns: 2
                        columnSpacing: 14
                        rowSpacing: 14

                        AU.Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Outlined
                            clipContent: true
                            padding: 8

                            AU.EmptyState {
                                id: emptyStateMain
                                width: parent.width
                                iconName: AU.IconName.Search
                                tone: AU.Tone.Primary
                                title: "No Items Found"
                                description: "Create a new document or import an existing file to get started."
                                actionText: "New Item"
                                secondaryActionText: "Import File"
                                onActionTriggered: page.lastEmptyAction = "Action: New Item"
                                onSecondaryActionTriggered: page.lastEmptyAction = "Secondary: Import File"
                            }
                        }

                        AU.Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Outlined
                            clipContent: true
                            padding: 8

                            AU.EmptyState {
                                id: emptyStateCompact
                                width: parent.width
                                compact: true
                                tone: AU.Tone.Warning
                                iconName: AU.IconName.CloudOff
                                title: "Offline Mode"
                                description: "Local presets remain available offline."
                                actionText: "Reconnect"
                                onActionTriggered: page.lastEmptyAction = "Action: Reconnect"
                            }
                        }
                    }
                }

                // 8. Skeleton
                Gallery.GallerySection {
                    id: secSkeleton
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Skeleton"

                    headerExtra: AU.Switch {
                        text: "Shimmer Active"
                        controlSize: AU.ControlSize.Small
                        checked: page.skeletonActive
                        onToggled: page.skeletonActive = checked
                    }

                    AU.Card {
                        Layout.fillWidth: true
                        variant: AU.CardVariant.Outlined
                        padding: 16

                        ColumnLayout {
                            width: parent.width
                            spacing: 12

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                AU.Skeleton {
                                    variant: AU.SkeletonVariant.Circle
                                    circleSize: 44
                                    active: page.skeletonActive
                                }

                                AU.Skeleton {
                                    Layout.fillWidth: true
                                    variant: AU.SkeletonVariant.Text
                                    lines: 2
                                    active: page.skeletonActive
                                }
                            }

                            AU.Skeleton {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 68
                                variant: AU.SkeletonVariant.Rect
                                active: page.skeletonActive
                            }

                            AU.Skeleton {
                                Layout.fillWidth: true
                                variant: AU.SkeletonVariant.Text
                                lines: 3
                                active: page.skeletonActive
                            }
                        }
                    }
                }

                // 9. Tooltip
                Gallery.GallerySection {
                    id: secTooltip
                    Layout.columnSpan: commGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Tooltips"

                    headerExtra: AU.Switch {
                        text: "Pin Preview"
                        checked: page.pinTooltips
                        onToggled: page.pinTooltips = checked
                    }

                    Item { Layout.preferredHeight: 36 }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 28

                        AU.Button {
                            id: ttPlain
                            text: "Hover: Plain Tooltip"
                            variant: AU.ButtonVariant.Outlined
                            AU.Tooltip {
                                visible: page.pinTooltips || ttPlain.hovered
                                delay: page.pinTooltips ? 0 : 280
                                text: "Save current workspace"
                            }
                        }

                        AU.Button {
                            id: ttShortcut
                            text: "Hover: Shortcut Ctrl+K"
                            iconName: AU.IconName.Key
                            variant: AU.ButtonVariant.Tonal
                            AU.Tooltip {
                                visible: page.pinTooltips || ttShortcut.hovered
                                delay: page.pinTooltips ? 0 : 280
                                placement: Qt.AlignBottom
                                text: "Command Palette"
                                shortcut: "Ctrl+K"
                            }
                        }

                        AU.IconButton {
                            id: ttIcon
                            iconName: AU.IconName.Save
                            variant: AU.ButtonVariant.Filled
                            tone: AU.Tone.Primary
                            AU.Tooltip {
                                visible: page.pinTooltips || ttIcon.hovered
                                delay: page.pinTooltips ? 0 : 280
                                placement: Qt.AlignTop
                                text: "Save Layout"
                                shortcut: "Ctrl+S"
                            }
                        }

                        AU.Button {
                            id: ttRich
                            text: "Hover: Rich Tooltip"
                            iconName: AU.IconName.Info
                            variant: AU.ButtonVariant.Tonal
                            tone: AU.Tone.Info
                            AU.Tooltip {
                                visible: page.pinTooltips || ttRich.hovered
                                delay: page.pinTooltips ? 0 : 280
                                placement: Qt.AlignBottom
                                iconName: AU.IconName.Palette
                                title: "HCT Dynamic Contrast"
                                text: "Enforces WCAG AA/AAA luminance across all 21 seed themes."
                                shortcut: "F1"
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }

                    Item { Layout.preferredHeight: 88 }
                }
        }
    }

    AU.Popconfirm {
        id: demoPopconfirm
        target: popconfirmAnchorBtn
        preferredEdge: AU.PopoverEdge.Bottom
        title: "Reset all preferences?"
        description: "Restores appearance and layout settings to defaults."
        destructive: true
        confirmText: "Reset"
        cancelText: "Keep"
        onConfirmed: page.lastPopconfirmOutcome = "Confirmed: Preferences reset"
        onCancelled: page.lastPopconfirmOutcome = "Cancelled reset"
    }

    AU.ToastManager {
        id: localToastManager
        visible: page.externalToastManager === null
        alignTop: false
        alignRight: true
        maxVisible: 4
        widthLimit: 390
        margin: 18
    }
}
