pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property int springIndex: 0
    property string springPreset: "microSnappy"
    property int focusToneIndex: 0
    property int previewBreakpointIdx: 0
    property bool simSafeArea: true
    property bool simKeyboard: true
    property bool showHitBounds: true
    property int hitTapCount: 0
    readonly property var previewWidths: [390, 720, 1024, 1320, 1680]
    readonly property var previewHeights: [844, 960, 768, 840, 1050]
    readonly property bool springRunning: springPos.running

    function setPageOverlay(mode: int): void {
        if (mode === 1) {
            Qt.callLater(() => scaffold.snapTo(secResponsive, 0))
        } else if (mode === 0) {
            scaffold.snapTo(null, 0)
        }
    }

    AU.SpringBehavior {
        id: springPos
        preset: page.springPreset
        targetValue: page.springIndex
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "Colors", target: secColor },
            { label: "ThemeScope", target: secScope },
            { label: "ElevationShadow", target: secShadow },
            { label: "SpringBehavior", target: secSpring },
            { label: "State & Focus", target: secInteraction },
            { label: "Icons & Text", target: secTypo },
            { label: "Responsive", target: secResponsive }
        ]

        AU.ResponsiveGrid {
            id: foundGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            // 1. Color System
            Gallery.GallerySection {
                id: secColor
                Layout.columnSpan: foundGrid.effectiveColumns
                Layout.fillWidth: true
                title: "Color System"

                headerExtra: AU.Text {
                    text: "onSurface " + AU.Theme.contrastRatio(AU.Theme.colors.onSurface, AU.Theme.colors.surface).toFixed(2) + ":1"
                    typescale: "labelMedium"
                    tabularNumbers: true
                    color: AU.ThemeScope.colors.primary
                }

                AU.ResponsiveGrid {
                    Layout.fillWidth: true
                    compactColumns: 2
                    mediumColumns: 3
                    expandedColumns: 5
                    largeColumns: 5
                    extraLargeColumns: 5
                    columnSpacing: 10
                    rowSpacing: 10

                    Repeater {
                        model: [
                            { title: "Lowest", tone: "T100 / T4", bg: AU.Theme.colors.surfaceContainerLowest },
                            { title: "Low", tone: "T96 / T10", bg: AU.Theme.colors.surfaceContainerLow },
                            { title: "Container", tone: "T94 / T12", bg: AU.Theme.colors.surfaceContainer },
                            { title: "High", tone: "T92 / T17", bg: AU.Theme.colors.surfaceContainerHigh },
                            { title: "Highest", tone: "T90 / T22", bg: AU.Theme.colors.surfaceContainerHighest }
                        ]

                        Rectangle {
                            id: surfCard
                            required property var modelData
                            Layout.fillWidth: true
                            height: 68
                            radius: AU.Theme.metrics.radiusMd
                            color: modelData.bg
                            border.width: AU.Theme.hairline
                            border.color: AU.Theme.effectiveDark ? "#1FFFFFFF" : AU.Theme.colors.outlineVariant

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 2
                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Text { text: surfCard.modelData.title; typescale: "titleSmall" }
                                    Item { Layout.fillWidth: true }
                                    AU.Text {
                                        text: AU.Theme.contrastRatio(AU.Theme.colors.onSurface, surfCard.modelData.bg).toFixed(1) + ":1"
                                        typescale: "labelSmall"
                                        tabularNumbers: true
                                        color: AU.Theme.colors.onSurfaceVariant
                                    }
                                }
                                AU.Text {
                                    text: surfCard.modelData.tone + " · " + surfCard.modelData.bg.toString().toUpperCase()
                                    typescale: "bodySmall"
                                    tabularNumbers: true
                                    color: AU.Theme.colors.onSurfaceVariant
                                }
                            }
                        }
                    }
                }

                AU.ResponsiveGrid {
                    Layout.fillWidth: true
                    compactColumns: 2
                    mediumColumns: 2
                    expandedColumns: 4
                    largeColumns: 4
                    extraLargeColumns: 4
                    columnSpacing: 10
                    rowSpacing: 10

                        Repeater {
                            model: [
                                { title: "Info", icon: AU.IconName.Info, fg: AU.Theme.colors.onInfoContainer, bg: AU.Theme.colors.infoContainer, base: AU.Theme.colors.info },
                                { title: "Success", icon: AU.IconName.CheckCircle, fg: AU.Theme.colors.onSuccessContainer, bg: AU.Theme.colors.successContainer, base: AU.Theme.colors.success },
                                { title: "Warning", icon: AU.IconName.Warning, fg: AU.Theme.colors.onWarningContainer, bg: AU.Theme.colors.warningContainer, base: AU.Theme.colors.warning },
                                { title: "Danger", icon: AU.IconName.Error, fg: AU.Theme.colors.onDangerContainer, bg: AU.Theme.colors.dangerContainer, base: AU.Theme.colors.danger }
                            ]

                            Rectangle {
                                id: semCard
                                required property var modelData
                                Layout.fillWidth: true
                                height: 58
                                radius: AU.Theme.metrics.radiusMd
                                color: modelData.bg
                                border.width: AU.Theme.hairline
                                border.color: Qt.rgba(modelData.base.r, modelData.base.g, modelData.base.b, 0.45)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8
                                    AU.Icon { name: semCard.modelData.icon; filled: true; size: 18; color: semCard.modelData.fg }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        AU.Text { text: semCard.modelData.title; typescale: "titleSmall"; color: semCard.modelData.fg }
                                        AU.Text {
                                            readonly property real cr: AU.Theme.contrastRatio(semCard.modelData.fg, semCard.modelData.bg)
                                            text: cr.toFixed(1) + ":1 (" + (cr >= 7.0 ? "AAA" : "AA") + ")"
                                            typescale: "labelSmall"
                                            tabularNumbers: true
                                            color: semCard.modelData.fg
                                            opacity: 0.88
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 2. ThemeScope
                Gallery.GallerySection {
                    id: secScope
                    Layout.columnSpan: foundGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "ThemeScope"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Card {
                            id: islandA
                            AU.ThemeScope.colorMode: AU.Theme.effectiveDark ? AU.ThemeMode.Light : AU.ThemeMode.Dark
                            Layout.fillWidth: true
                            variant: AU.CardVariant.Outlined
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8
                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Icon {
                                        name: islandA.AU.ThemeScope.effectiveDark ? AU.IconName.DarkMode : AU.IconName.LightMode
                                        filled: true
                                        size: 18
                                        color: islandA.AU.ThemeScope.colors.primary
                                    }
                                    AU.Text {
                                        text: islandA.AU.ThemeScope.effectiveDark ? "Scoped Dark Island" : "Scoped Light Island"
                                        typescale: "titleSmall"
                                    }
                                    Item { Layout.fillWidth: true }
                                    AU.Switch { checked: true }
                                }
                                AU.Text {
                                    Layout.fillWidth: true
                                    text: "Local polarity override isolated from sibling nodes."
                                    typescale: "bodySmall"
                                    color: islandA.AU.ThemeScope.colors.onSurfaceVariant
                                }
                                RowLayout {
                                    spacing: 8
                                    AU.Button { text: "Scoped Action"; variant: AU.ButtonVariant.Filled; controlSize: AU.ControlSize.Small }
                                    AU.Tag { text: "Inherited"; tone: AU.Tone.Primary }
                                }
                            }
                        }

                        AU.Card {
                            id: islandB
                            AU.ThemeScope.accentSeed: "#0F766E"
                            AU.ThemeScope.density: AU.Density.Compact
                            Layout.fillWidth: true
                            variant: AU.CardVariant.Outlined
                            padding: 12

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 8
                                RowLayout {
                                    Layout.fillWidth: true
                                    AU.Icon { name: AU.IconName.Tune; filled: true; size: 18; color: islandB.AU.ThemeScope.colors.primary }
                                    AU.Text {
                                        text: "Scoped Teal + Compact (" + islandB.AU.ThemeScope.metrics.controlHeight + " px)"
                                        typescale: "titleSmall"
                                        tabularNumbers: true
                                    }
                                    Item { Layout.fillWidth: true }
                                    AU.Tag { text: "28px"; tone: AU.Tone.Primary }
                                }
                                AU.TextField {
                                    Layout.fillWidth: true
                                    leadingIcon: AU.IconName.Sensors
                                    text: "Compact row height " + islandB.AU.ThemeScope.metrics.rowHeight + " px"
                                }
                                RowLayout {
                                    spacing: 8
                                    AU.Button { text: "Teal Tonal"; variant: AU.ButtonVariant.Tonal; iconName: AU.IconName.Check }
                                    AU.CheckBox { text: "Compact Check"; checked: true }
                                }
                            }
                        }
                    }
                }

                // 3. ElevationShadow
                Gallery.GallerySection {
                    id: secShadow
                    Layout.columnSpan: foundGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "ElevationShadow (Levels 0–4)"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        Repeater {
                            model: [0, 1, 2, 3, 4]

                            Item {
                                id: elevSlot
                                required property int modelData
                                Layout.fillWidth: true
                                height: 102

                                AU.ElevationShadow {
                                    anchors.fill: elevBox
                                    elevation: elevSlot.modelData + (elevHover.hovered ? 1 : 0)
                                    radius: AU.Theme.metrics.radiusMd
                                }

                                Rectangle {
                                    id: elevBox
                                    anchors.fill: parent
                                    radius: AU.Theme.metrics.radiusMd
                                    color: AU.Theme.effectiveDark
                                        ? (elevSlot.modelData >= 3 ? AU.Theme.colors.surfaceContainerHigh : AU.Theme.colors.surfaceContainer)
                                        : AU.Theme.colors.surfaceContainerLowest
                                    border.width: AU.Theme.hairline
                                    border.color: AU.Theme.effectiveDark ? "#24FFFFFF" : "#18000000"
                                    scale: elevTap.pressed ? 0.98 : 1.0

                                    Behavior on scale {
                                        enabled: !AU.Theme.reduceMotion
                                        NumberAnimation { duration: 70; easing.type: Easing.OutCubic }
                                    }

                                    AU.StateLayer { hovered: elevHover.hovered; pressed: elevTap.pressed; radius: elevBox.radius }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 4
                                        AU.Text { text: "Elevation " + elevSlot.modelData; typescale: "titleSmall"; tabularNumbers: true }
                                        AU.Text {
                                            text: elevSlot.modelData === 0 ? "Flat Base"
                                                : (elevSlot.modelData === 1 ? "Card · Blur 8"
                                                : (elevSlot.modelData === 2 ? "Raised · Blur 14"
                                                : (elevSlot.modelData === 3 ? "Popover · Blur 22" : "Modal · Blur 36")))
                                            typescale: "bodySmall"
                                            color: AU.Theme.colors.onSurfaceVariant
                                        }
                                        Item { Layout.fillHeight: true }
                                        AU.Text { text: elevHover.hovered ? "Hover +1" : "Hover / Click"; typescale: "labelSmall"; color: AU.Theme.colors.primary }
                                    }

                                    HoverHandler { id: elevHover }
                                    TapHandler { id: elevTap; onTapped: page.springIndex = elevSlot.modelData % 4 }
                                }
                            }
                        }
                    }
                }

                // 4. SpringBehavior (2-col with StateLayer)
                Gallery.GallerySection {
                    id: secSpring
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "SpringBehavior"

                    headerExtra: AU.Text {
                        typescale: "monoBody"
                        tabularNumbers: true
                        color: AU.ThemeScope.colors.primary
                        text: "x=" + springPos.value.toFixed(3) + "  v=" + springPos.velocity.toFixed(2)
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8
                        AU.Text { text: "Preset:"; typescale: "labelMedium"; color: AU.ThemeScope.colors.onSurfaceVariant }
                        Repeater {
                            model: ["microSnappy", "popoverSnappy", "sheetSmooth", "dialogEnter"]
                            AU.Tag {
                                required property string modelData
                                text: modelData
                                checkable: true
                                checked: page.springPreset === modelData
                                tone: page.springPreset === modelData ? AU.Tone.Primary : AU.Tone.Neutral
                                onClicked: page.springPreset = modelData
                            }
                        }
                    }

                    Rectangle {
                        id: springTrack
                        Layout.fillWidth: true
                        height: 44
                        radius: AU.Theme.metrics.radiusMd
                        color: AU.Theme.colors.surfaceContainerHighest
                        border.width: AU.Theme.hairline
                        border.color: AU.Theme.colors.outlineVariant

                        readonly property real segWidth: (springTrack.width - 8) / 4.0

                        Rectangle {
                            x: 4 + springPos.value * springTrack.segWidth
                            y: 4
                            width: springTrack.segWidth
                            height: springTrack.height - 8
                            radius: AU.Theme.metrics.radiusSm
                            color: AU.Theme.colors.primary
                        }

                        Row {
                            anchors.fill: parent
                            anchors.margins: 4
                            Repeater {
                                model: ["0 · Start", "1 · Quarter", "2 · Half", "3 · End"]
                                Item {
                                    id: segStop
                                    required property string modelData
                                    required property int index
                                    width: springTrack.segWidth
                                    height: springTrack.height - 8
                                    AU.Text {
                                        anchors.centerIn: parent
                                        text: segStop.modelData
                                        typescale: "labelMedium"
                                        tabularNumbers: true
                                        color: page.springIndex === segStop.index
                                            ? AU.Theme.colors.onPrimary
                                            : AU.Theme.colors.onSurface
                                    }
                                    TapHandler { onTapped: page.springIndex = segStop.index }
                                }
                            }
                        }
                    }
                }

                // 5. StateLayer & FocusRing (2-col with SpringBehavior)
                Gallery.GallerySection {
                    id: secInteraction
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "StateLayer & FocusRing"

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Repeater {
                            model: [
                                { title: "Primary Ring", tone: AU.Tone.Primary },
                                { title: "Info Ring", tone: AU.Tone.Info },
                                { title: "Danger Ring", tone: AU.Tone.Danger }
                            ]

                            Rectangle {
                                id: stateBox
                                required property var modelData
                                required property int index
                                Layout.fillWidth: true
                                height: 74
                                radius: AU.Theme.metrics.radiusMd
                                color: AU.ThemeScope.colors.surfaceContainerLowest
                                border.width: AU.Theme.hairline
                                border.color: AU.ThemeScope.colors.outlineVariant
                                activeFocusOnTab: true

                                AU.StateLayer {
                                    hovered: stHover.hovered
                                    pressed: stTap.pressed
                                    selected: page.focusToneIndex === stateBox.index
                                    radius: stateBox.radius
                                    stateColor: AU.ThemeScope.colors.primary
                                }

                                AU.FocusRing {
                                    active: stateBox.visualFocus || page.focusToneIndex === stateBox.index
                                    tone: stateBox.modelData.tone
                                    targetRadius: stateBox.radius
                                }

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    AU.Text { Layout.alignment: Qt.AlignHCenter; text: stateBox.modelData.title; typescale: "titleSmall" }
                                    AU.Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: stTap.pressed ? "Pressed" : (stHover.hovered ? "Hovered" : "Click / Tab")
                                        typescale: "labelSmall"
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }
                                }

                                HoverHandler { id: stHover }
                                TapHandler { id: stTap; onTapped: page.focusToneIndex = stateBox.index }
                            }
                        }
                    }
                }

                // 6. Icons & Typography
                Gallery.GallerySection {
                    id: secTypo
                    Layout.columnSpan: foundGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Icons & Typography"

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 42
                        radius: AU.Theme.metrics.radiusSm
                        color: AU.Theme.colors.surfaceContainerLowest
                        border.width: AU.Theme.hairline
                        border.color: AU.Theme.colors.outlineVariant

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10
                            AU.Icon { name: AU.IconName.Sensors; filled: true; size: 18; color: AU.Theme.colors.primary }
                            AU.Text {
                                Layout.fillWidth: true
                                text: "桌面渲染耗时 12.40 ms · 帧率 144.0 Hz · 状态 正常 Ready"
                                typescale: "bodyMedium"
                                tabularNumbers: true
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 10

                        Repeater {
                            model: [
                                AU.IconName.Home, AU.IconName.Dashboard, AU.IconName.Tune, AU.IconName.Shield,
                                AU.IconName.Wifi, AU.IconName.Bolt, AU.IconName.Terminal, AU.IconName.Star,
                                AU.IconName.Favorite, AU.IconName.Notifications, AU.IconName.Settings, AU.IconName.Layers,
                                AU.IconName.CheckCircle, AU.IconName.Warning, AU.IconName.Error
                            ]

                            Rectangle {
                                id: iconTile
                                required property int modelData
                                width: 58
                                height: 36
                                radius: AU.Theme.metrics.radiusSm
                                color: AU.Theme.colors.surfaceContainerLowest
                                border.width: AU.Theme.hairline
                                border.color: AU.Theme.colors.outlineVariant

                                Row {
                                    anchors.centerIn: parent
                                    spacing: 6
                                    AU.Icon { name: iconTile.modelData; filled: false; size: 18; color: AU.Theme.colors.onSurfaceVariant }
                                    AU.Icon { name: iconTile.modelData; filled: true; size: 18; color: AU.Theme.colors.primary }
                                }
                            }
                        }
                    }
                }

                // 7. LayoutMetrics & Input
                Gallery.GallerySection {
                    id: secResponsive
                    Layout.columnSpan: foundGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "LayoutMetrics & Input"

                    AU.LayoutMetrics {
                        id: previewMetrics
                        viewportWidth: Number(page.previewWidths[page.previewBreakpointIdx])
                        viewportHeight: Number(page.previewHeights[page.previewBreakpointIdx])
                        safeAreaTop: page.simSafeArea ? 28 : 0
                        safeAreaBottom: page.simSafeArea ? 20 : 0
                        keyboardHeight: page.simKeyboard ? 260 : 0
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        // Left: Breakpoints + SafeArea / Keyboard Inset Simulator
                        AU.Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Outlined
                            padding: 14

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 10

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    AU.Icon { name: AU.IconName.Devices; filled: true; size: 18; color: AU.ThemeScope.colors.primary }
                                    AU.Text { text: "WindowSizeClass & SafeArea"; typescale: "titleSmall" }
                                    Item { Layout.fillWidth: true }
                                    AU.Tag {
                                        text: previewMetrics.sizeClassName() + " · " + previewMetrics.gridColumns + " cols"
                                        tone: AU.Tone.Primary
                                        tabularNumbers: true
                                    }
                                }

                                AU.SegmentedControl {
                                    Layout.fillWidth: true
                                    controlSize: AU.ControlSize.Small
                                    fillWidth: true
                                    currentIndex: page.previewBreakpointIdx
                                    model: ["Compact 390", "Medium 720", "Expanded 1024", "Large 1320", "XL 1680"]
                                    onActivated: (idx) => { page.previewBreakpointIdx = idx }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 14
                                    AU.Switch {
                                        text: "SafeArea (28 / 20 px)"
                                        checked: page.simSafeArea
                                        onToggled: page.simSafeArea = checked
                                    }
                                    AU.Switch {
                                        text: "Soft Keyboard (260 px)"
                                        checked: page.simKeyboard
                                        onToggled: page.simKeyboard = checked
                                    }
                                    Item { Layout.fillWidth: true }
                                    AU.Text {
                                        text: "Margin " + previewMetrics.pageMargin
                                            + " · Gutter " + previewMetrics.gutter
                                            + (previewMetrics.maxContentWidth > 0 ? (" · Max " + previewMetrics.maxContentWidth) : "")
                                            + " px"
                                        typescale: "labelSmall"
                                        tabularNumbers: true
                                        color: AU.ThemeScope.colors.onSurfaceVariant
                                    }
                                }

                                // Visual Viewport Preview Frame
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 158
                                    radius: AU.Theme.metrics.radiusMd
                                    color: AU.ThemeScope.colors.surfaceContainerLowest
                                    border.width: AU.Theme.hairline
                                    border.color: AU.ThemeScope.colors.outlineVariant

                                    readonly property real frameWidthRatio: Math.max(0.32, Math.min(1.0, previewMetrics.viewportWidth / 1680.0))

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        anchors.margins: 8
                                        width: Math.round((parent.width - 16) * parent.frameWidthRatio)
                                        radius: AU.Theme.metrics.radiusSm
                                        color: AU.ThemeScope.colors.surfaceContainer
                                        border.width: AU.Theme.hairline
                                        border.color: AU.ThemeScope.colors.outline
                                        clip: true

                                        Behavior on width {
                                            enabled: !AU.Theme.reduceMotion
                                            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                        }

                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 0

                                            // Top SafeArea Strip
                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: previewMetrics.safeAreaTop > 0 ? 18 : 0
                                                visible: previewMetrics.safeAreaTop > 0
                                                color: AU.Theme.withAlpha(AU.ThemeScope.colors.info, 0.22)
                                                AU.Text {
                                                    anchors.centerIn: parent
                                                    text: "safeAreaTop: " + Math.round(previewMetrics.safeAreaTop) + " px"
                                                    typescale: "labelSmall"
                                                    tabularNumbers: true
                                                    color: AU.ThemeScope.colors.onInfoContainer
                                                }
                                            }

                                            // Grid Columns Band
                                            RowLayout {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                Layout.margins: 8
                                                spacing: 4

                                                Repeater {
                                                    model: previewMetrics.gridColumns
                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 3
                                                        color: AU.Theme.withAlpha(AU.ThemeScope.colors.primary, 0.14)
                                                        border.width: AU.Theme.hairline
                                                        border.color: AU.Theme.withAlpha(AU.ThemeScope.colors.primary, 0.35)
                                                    }
                                                }
                                            }

                                            // Effective Bottom Inset (SafeAreaBottom / Keyboard)
                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: previewMetrics.effectiveBottomInset > 0
                                                    ? (previewMetrics.keyboardVisible ? 38 : 18)
                                                    : 0
                                                visible: previewMetrics.effectiveBottomInset > 0
                                                color: previewMetrics.keyboardVisible
                                                    ? AU.Theme.withAlpha(AU.ThemeScope.colors.warning, 0.24)
                                                    : AU.Theme.withAlpha(AU.ThemeScope.colors.info, 0.22)

                                                RowLayout {
                                                    anchors.centerIn: parent
                                                    spacing: 6
                                                    AU.Icon {
                                                        name: previewMetrics.keyboardVisible ? AU.IconName.Keyboard : AU.IconName.Devices
                                                        size: 14
                                                        color: previewMetrics.keyboardVisible
                                                            ? AU.ThemeScope.colors.onWarningContainer
                                                            : AU.ThemeScope.colors.onInfoContainer
                                                    }
                                                    AU.Text {
                                                        text: (previewMetrics.keyboardVisible ? "KeyboardInset " : "safeAreaBottom ")
                                                            + Math.round(previewMetrics.effectiveBottomInset) + " px"
                                                        typescale: "labelSmall"
                                                        tabularNumbers: true
                                                        color: previewMetrics.keyboardVisible
                                                            ? AU.ThemeScope.colors.onWarningContainer
                                                            : AU.ThemeScope.colors.onInfoContainer
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Right: Hybrid Input Modality + TouchHitArea (44x44) + Haptics
                        AU.Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Outlined
                            padding: 14

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 10

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    AU.Icon {
                                        name: AU.Theme.touchActive ? AU.IconName.TouchApp : AU.IconName.Mouse
                                        filled: true
                                        size: 18
                                        color: AU.ThemeScope.colors.primary
                                    }
                                    AU.Text { text: "Hybrid Input, TouchHitArea & Haptics"; typescale: "titleSmall" }
                                    Item { Layout.fillWidth: true }
                                    AU.Tag {
                                        text: "targetMin " + AU.Theme.metrics.touchTargetMin + " px"
                                        tone: AU.Theme.touchActive ? AU.Tone.Success : AU.Tone.Neutral
                                        tabularNumbers: true
                                    }
                                }

                                AU.SegmentedControl {
                                    Layout.fillWidth: true
                                    controlSize: AU.ControlSize.Small
                                    fillWidth: true
                                    currentIndex: AU.Theme.inputModality
                                    model: ["Mouse", "Touch", "Pen"]
                                    onActivated: (idx) => { AU.Theme.inputModality = idx }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    AU.Switch {
                                        text: "Auto Touch Density"
                                        checked: AU.Theme.autoDensityOnTouch
                                        onToggled: AU.Theme.autoDensityOnTouch = checked
                                    }
                                    Item { Layout.fillWidth: true }
                                    AU.Tag {
                                        text: AU.Theme.hoverSuppressed ? "hoverSuppressed: true" : "hoverSuppressed: false"
                                        tone: AU.Theme.hoverSuppressed ? AU.Tone.Warning : AU.Tone.Info
                                    }
                                    AU.Tag {
                                        text: "drag " + AU.Theme.dragThreshold + " px"
                                        tone: AU.Tone.Neutral
                                        tabularNumbers: true
                                    }
                                }

                                AU.Divider { Layout.fillWidth: true }

                                // TouchHitArea 44x44 Expansion Demo
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 12

                                    ColumnLayout {
                                        spacing: 2
                                        AU.Text { text: "AU.TouchHitArea (22px icon → 44×44 hit)"; typescale: "labelMedium" }
                                        AU.Text {
                                            text: "Taps: " + page.hitTapCount + " · Last Haptic: " + AU.Haptics.lastStyleName + " (#" + AU.Haptics.triggerCount + ")"
                                            typescale: "labelSmall"
                                            tabularNumbers: true
                                            color: AU.ThemeScope.colors.onSurfaceVariant
                                        }
                                    }

                                    Item { Layout.fillWidth: true }

                                    AU.Switch {
                                        text: "Hit Bounds"
                                        checked: page.showHitBounds
                                        onToggled: page.showHitBounds = checked
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    // 3 Compact 22x22 visuals wrapped in 44x44 TouchHitArea (spaced so 44x44 bounds never collide)
                                    Row {
                                        spacing: 26
                                        padding: 12

                                        Repeater {
                                            model: [
                                                { icon: AU.IconName.Close, haptic: AU.HapticStyle.Light, label: "Light" },
                                                { icon: AU.IconName.Star, haptic: AU.HapticStyle.Selection, label: "Select" },
                                                { icon: AU.IconName.Add, haptic: AU.HapticStyle.Success, label: "Success" }
                                            ]

                                            Rectangle {
                                                id: miniIconWrap
                                                required property var modelData
                                                width: 22
                                                height: 22
                                                radius: 6
                                                color: miniHit.pressed
                                                    ? AU.ThemeScope.colors.primaryContainer
                                                    : AU.ThemeScope.colors.surfaceContainerHigh
                                                border.width: AU.Theme.hairline
                                                border.color: AU.ThemeScope.colors.outlineVariant

                                                AU.Icon {
                                                    anchors.centerIn: parent
                                                    name: miniIconWrap.modelData.icon
                                                    size: 14
                                                    color: AU.ThemeScope.colors.onSurface
                                                }

                                                AU.TouchHitArea {
                                                    id: miniHit
                                                    anchors.fill: parent
                                                    minTouchSize: 44
                                                    debugOutline: page.showHitBounds
                                                    hapticStyle: miniIconWrap.modelData.haptic
                                                    onClicked: page.hitTapCount += 1
                                                }
                                            }
                                        }
                                    }

                                    Item { Layout.fillWidth: true }

                                    AU.Button {
                                        text: "Test Haptic"
                                        iconName: AU.IconName.TouchApp
                                        variant: AU.ButtonVariant.Tonal
                                        controlSize: AU.ControlSize.Small
                                        onClicked: AU.Haptics.trigger(AU.HapticStyle.Impact)
                                    }

                                    AU.IconButton {
                                        iconName: AU.IconName.CheckCircle
                                        variant: AU.ButtonVariant.Filled
                                        tone: AU.Tone.Success
                                        controlSize: AU.ControlSize.Small
                                        onClicked: AU.Haptics.trigger(AU.HapticStyle.Success)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
}
