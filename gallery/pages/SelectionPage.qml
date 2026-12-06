pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property bool childA: true
    property bool childB: false
    property string selectedRadio: "High Precision"
    property bool tag1Visible: true
    property bool tag2Visible: true
    property string lastMenuAction: "None triggered yet"
    property bool pinSliderBubble: false
    property color pickedAccent: "#2563EB"
    property bool pinRangeBubble: true
    readonly property bool springRunning: parentTriCheck.springRunning
        || radioSync.springRunning
        || safetyAckCheck.springRunning
        || iconSwitchSample.springRunning
        || descSwitchSample.springRunning
        || gainSl.springRunning
        || stepSl.springRunning
        || bipolarSl.springRunning
        || filterTagA.springRunning
        || filterTagB.springRunning
        || filterTagC.springRunning
        || searchableComboSample.springRunning
        || multiSelectComboSample.springRunning
        || demoMenu.springRunning
        || compactMenu.springRunning
        || openMenuDeferred.running
        || rangeCont.springRunning
        || rangeMerged.springRunning
        || rangeStep.springRunning
        || demoColorPicker.springRunning
        || demoColorWell.springRunning
        || openColorWellDeferred.running
        || wheelHour.springRunning
        || wheelMinute.springRunning
        || wheelPreset.springRunning

    Timer {
        id: openColorWellDeferred
        interval: 240
        repeat: false
        onTriggered: {
            scaffold.snapTo(secRangeSlider, 0)
            demoColorWell.open()
        }
    }

    function setPageOverlay(mode: int): void {
        openMenuDeferred.stop()
        openColorWellDeferred.stop()
        demoMenu.close()
        compactMenu.close()
        demoColorWell.close()
        if (mode === 2 || mode === 6) {
            scaffold.snapTo(secMenu, 0)
            openMenuDeferred.restart()
            return
        }
        if (mode === 7) {
            scaffold.snapTo(secRangeSlider, 0)
            openColorWellDeferred.restart()
            return
        }
        if (mode === 1)
            scaffold.snapTo(null, 0)
        else if (mode === 3)
            scaffold.snapTo(secSwitch, 0)
        else if (mode === 4)
            scaffold.snapTo(secSlider, 0)
        else if (mode === 5)
            scaffold.snapTo(secTag, 0)
        else if (mode === 8)
            scaffold.snapTo(secWheelPicker, 0)
        else
            scaffold.snapTo(null, 0)
    }

    Timer {
        id: openMenuDeferred
        interval: 240
        repeat: false
        onTriggered: {
            scaffold.snapTo(secMenu, 0)
            demoMenu.popupFrom(menuBtn)
        }
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "CheckBox", target: secCheck },
            { label: "RadioButton", target: secRadio },
            { label: "Switch", target: secSwitch },
            { label: "Tags & Chips", target: secTag },
            { label: "Slider", target: secSlider },
            { label: "RangeSlider", target: secRangeSlider },
            { label: "Menu & Combo", target: secMenu },
            { label: "WheelPicker", target: secWheelPicker },
            { label: "ColorPicker", target: secColor }
        ]

        AU.ResponsiveGrid {
            id: selGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            Gallery.GallerySection {
                id: secCheck
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "CheckBox"

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.CheckBox {
                                id: parentTriCheck
                                Layout.fillWidth: true
                                text: "All Notifications (Parent Tristate)"
                                description: "Toggle all notification categories at once."
                                tristate: true
                                checkState: (page.childA && page.childB)
                                    ? Qt.Checked
                                    : ((page.childA || page.childB) ? Qt.PartiallyChecked : Qt.Unchecked)
                                onClicked: {
                                    const next = !(page.childA && page.childB)
                                    page.childA = next
                                    page.childB = next
                                }
                            }
                            RowLayout {
                                Layout.leftMargin: 22
                                spacing: 14
                                AU.CheckBox { text: "Email Alerts"; checked: page.childA; onToggled: page.childA = checked }
                                AU.CheckBox { text: "Desktop Badges"; checked: page.childB; tone: AU.Tone.Success; onToggled: page.childB = checked }
                            }
                            AU.CheckBox {
                                id: safetyAckCheck
                                Layout.fillWidth: true
                                text: "Accept Terms"
                                description: checked ? "Confirmed and ready to continue." : "Please confirm before continuing."
                                invalid: !checked
                            }
                            Flow {
                                Layout.fillWidth: true
                                spacing: 12
                                AU.CheckBox { text: "Warning"; tone: AU.Tone.Warning; checked: true; controlSize: AU.ControlSize.Small }
                                AU.CheckBox { text: "Danger"; tone: AU.Tone.Danger; checked: true }
                                AU.CheckBox { text: "Disabled"; enabled: false; checked: true }
                            }
                        }
                    }

                    Gallery.GallerySection {
                        id: secRadio
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        title: "RadioButton"

                        headerExtra: AU.Text {
                            text: page.selectedRadio
                            typescale: "labelSmall"
                            color: AU.ThemeScope.colors.primary
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.RadioButton {
                                id: radioSync
                                Layout.fillWidth: true
                                text: "High Precision"
                                description: "Maximum detail for editing and previews."
                                checked: true
                                onClicked: page.selectedRadio = text
                            }
                            AU.RadioButton { text: "Balanced"; tone: AU.Tone.Info; onClicked: page.selectedRadio = text }
                            AU.RadioButton { text: "Power Saver"; tone: AU.Tone.Success; controlSize: AU.ControlSize.Small; onClicked: page.selectedRadio = text }
                            AU.RadioButton { text: "Disabled Option"; enabled: false }
                        }
                    }
                // Switch
                Gallery.GallerySection {
                    id: secSwitch
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Switch"

                    headerExtra: RowLayout {
                        spacing: 12
                        AU.Switch {
                            text: "Loading"
                            controlSize: AU.ControlSize.Small
                            checked: syncLoadSwitch.loading
                            onToggled: syncLoadSwitch.loading = checked
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 18
                        AU.Switch { id: iconSwitchSample; text: "Auto-Save"; showIcons: true; checked: true }
                        AU.Switch { text: "Cloud Sync"; tone: AU.Tone.Success; showIcons: true; checked: true }
                        AU.Switch { text: "Compact Alerts"; tone: AU.Tone.Warning; checked: true }
                        AU.Switch { text: "Quiet Hours"; tone: AU.Tone.Danger; checked: false }
                        AU.Switch { id: syncLoadSwitch; text: "Syncing State"; tone: AU.Tone.Info; checked: true; loading: true }
                        AU.Switch { text: "Small Switch"; controlSize: AU.ControlSize.Small; checked: true }
                        AU.Switch { text: "Disabled On"; enabled: false; checked: true }
                        AU.Switch { text: "Disabled Off"; enabled: false; checked: false }
                    }

                    AU.Switch {
                        id: descSwitchSample
                        Layout.fillWidth: true
                        controlSize: AU.ControlSize.Large
                        showIcons: true
                        checked: true
                        text: "Smooth Motion"
                        description: "Enable physical spring transitions across interactive components."
                    }
                }

                // Slider
                Gallery.GallerySection {
                    id: secSlider
                    Layout.columnSpan: selGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Slider"

                    headerExtra: AU.Switch {
                        text: "Pin Bubble"
                        controlSize: AU.ControlSize.Small
                        checked: page.pinSliderBubble
                        onToggled: page.pinSliderBubble = checked
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 18
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            AU.Text { text: "Continuous Gain: " + gainSl.value.toFixed(0) + "%"; typescale: "labelMedium"; tabularNumbers: true }
                            AU.Slider {
                                id: gainSl
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                value: 68
                                valueSuffix: "%"
                                resetOnDoubleClick: true
                                defaultValue: 50
                                alwaysShowBubble: page.pinSliderBubble
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            AU.Text { text: "Discrete Steps: " + Math.round(stepSl.value) + " / 4"; typescale: "labelMedium"; tabularNumbers: true }
                            AU.Slider {
                                id: stepSl
                                Layout.fillWidth: true
                                from: 0
                                to: 4
                                stepSize: 1
                                value: 3
                                showTicks: true
                                tone: AU.Tone.Success
                                valueSuffix: "x"
                                alwaysShowBubble: page.pinSliderBubble
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 18
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            AU.Text { text: "Bipolar Balance: " + bipolarSl.value.toFixed(0) + "°"; typescale: "labelMedium"; tabularNumbers: true }
                            AU.Slider {
                                id: bipolarSl
                                Layout.fillWidth: true
                                from: -100
                                to: 100
                                value: -35
                                centered: true
                                tone: AU.Tone.Info
                                valueSuffix: "°"
                                resetOnDoubleClick: true
                                defaultValue: 0
                                alwaysShowBubble: page.pinSliderBubble
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            AU.Text { text: "Disabled Compact: 45%"; typescale: "labelMedium"; tabularNumbers: true; color: AU.ThemeScope.colors.onSurfaceVariant }
                            AU.Slider {
                                Layout.fillWidth: true
                                enabled: false
                                value: 45
                                from: 0
                                to: 100
                                controlSize: AU.ControlSize.Small
                            }
                        }
                    }
                }

                // Tag
                Gallery.GallerySection {
                    id: secTag
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "Tags & Chips"

                    headerExtra: AU.Button {
                        visible: !page.tag1Visible || !page.tag2Visible
                        text: "Restore Dismissed"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: { page.tag1Visible = true; page.tag2Visible = true }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8
                        AU.Tag { text: "Online"; tone: AU.Tone.Info; dot: true; pill: true; tabularNumbers: true }
                        AU.Tag { text: "Verified"; tone: AU.Tone.Success; iconName: AU.IconName.CheckCircle; pill: true }
                        AU.Tag { text: "Draft"; tone: AU.Tone.Warning; iconName: AU.IconName.Warning; outlined: true }
                        AU.Tag { text: "v2.4.0"; tone: AU.Tone.Neutral; controlSize: AU.ControlSize.Small; tabularNumbers: true }
                        AU.Tag { text: "Urgent"; tone: AU.Tone.Danger; controlSize: AU.ControlSize.Large; iconName: AU.IconName.Error }
                        AU.Tag { text: "Disabled"; outlined: true; enabled: false }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8
                        AU.Tag {
                            visible: page.tag1Visible
                            text: "Filter: Errors"
                            tone: AU.Tone.Danger
                            iconName: AU.IconName.Error
                            closable: true
                            onClosed: page.tag1Visible = false
                        }
                        AU.Tag {
                            visible: page.tag2Visible
                            text: "Group: #04"
                            tone: AU.Tone.Primary
                            pill: true
                            closable: true
                            tabularNumbers: true
                            onClosed: page.tag2Visible = false
                        }
                        AU.Tag { text: "Pinned"; tone: AU.Tone.Neutral; checkable: true; checked: true; iconName: AU.IconName.PushPin }
                        AU.Tag { id: filterTagA; text: "Featured"; tone: AU.Tone.Primary; checkable: true; checked: true }
                        AU.Tag { id: filterTagB; text: "Updates"; tone: AU.Tone.Success; checkable: true; checked: false }
                        AU.Tag { id: filterTagC; text: "Outlined Chip"; tone: AU.Tone.Info; outlined: true; pill: true; checkable: true; checked: false }
                    }
                }

                // Menu & MenuItem
                Gallery.GallerySection {
                    id: secMenu
                    Layout.columnSpan: selGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "Menu & Search ComboBox"

                    headerExtra: AU.Text {
                        text: "Last: " + page.lastMenuAction
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.Button {
                            id: menuBtn
                            text: "Open Context Menu"
                            iconName: AU.IconName.Menu
                            variant: AU.ButtonVariant.Filled
                            onClicked: demoMenu.popupFrom(menuBtn)
                        }

                        AU.IconButton {
                            id: moreBtn
                            iconName: AU.IconName.MoreHoriz
                            variant: AU.ButtonVariant.Outlined
                            onClicked: compactMenu.popupFrom(moreBtn)
                        }

                        Rectangle {
                            id: rClickZone
                            implicitWidth: rClickTxt.implicitWidth + 24
                            implicitHeight: menuBtn.implicitHeight
                            radius: AU.ThemeScope.metrics.radiusMd
                            color: AU.ThemeScope.colors.surfaceContainerHigh
                            border.width: AU.Theme.hairline
                            border.color: AU.ThemeScope.colors.outlineVariant

                            AU.Text {
                                id: rClickTxt
                                anchors.centerIn: rClickZone
                                text: "Right-Click Surface"
                                typescale: "labelMedium"
                                color: AU.ThemeScope.colors.onSurfaceVariant
                            }

                            TapHandler {
                                acceptedButtons: Qt.RightButton
                                onTapped: demoMenu.popup()
                            }
                        }

                        AU.ComboBox {
                            id: searchableComboSample
                            Layout.preferredWidth: 210
                            searchable: true
                            searchPlaceholder: "Search backends..."
                            leadingIcon: AU.IconName.Search
                            model: ["D3D11 Hardware", "Vulkan Compute", "OpenGL Core", "Metal RHI", "Software Rasterizer"]
                            currentIndex: 0
                        }

                        AU.ComboBox {
                            id: multiSelectComboSample
                            Layout.preferredWidth: 230
                            searchable: true
                            multiSelect: true
                            clearable: true
                            leadingIcon: AU.IconName.FilterList
                            placeholderText: "Select categories..."
                            model: ["Buttons", "Inputs", "Navigation", "Overlays", "Data Display"]
                            selectedIndices: [0, 2]
                        }
                    }
                }

                // RangeSlider
                Gallery.GallerySection {
                    id: secRangeSlider
                    Layout.columnSpan: selGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "RangeSlider"

                    headerExtra: AU.Switch {
                        text: "Pin Bubbles"
                        controlSize: AU.ControlSize.Small
                        checked: page.pinRangeBubble
                        onToggled: page.pinRangeBubble = checked
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 18

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text {
                                text: "Price Range: $" + Math.round(rangeCont.first.value) + " – $" + Math.round(rangeCont.second.value)
                                typescale: "labelMedium"
                                tabularNumbers: true
                            }
                            AU.RangeSlider {
                                id: rangeCont
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                first.value: 20
                                second.value: 76
                                minSpan: 10
                                valueSuffix: "%"
                                alwaysShowBubble: page.pinRangeBubble
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text {
                                text: "Merged Bubble (<44px): " + Math.round(rangeMerged.first.value) + " – " + Math.round(rangeMerged.second.value) + " px"
                                typescale: "labelMedium"
                                tabularNumbers: true
                            }
                            AU.RangeSlider {
                                id: rangeMerged
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                first.value: 44
                                second.value: 52
                                minSpan: 5
                                tone: AU.Tone.Info
                                valueSuffix: "px"
                                alwaysShowBubble: page.pinRangeBubble
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AU.Text {
                                text: "Stepped Ticks: " + Math.round(rangeStep.first.value) + " – " + Math.round(rangeStep.second.value)
                                typescale: "labelMedium"
                                tabularNumbers: true
                            }
                            AU.RangeSlider {
                                id: rangeStep
                                Layout.fillWidth: true
                                from: 0
                                to: 8
                                stepSize: 1
                                showTicks: true
                                first.value: 2
                                second.value: 6
                                tone: AU.Tone.Success
                            }
                        }
                    }
                }

                // ColorPicker & ColorWell
                Gallery.GallerySection {
                    id: secColor
                    Layout.columnSpan: selGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "ColorPicker & ColorWell"

                    headerExtra: AU.Tag {
                        text: demoColorWell._hexLabel
                        tone: AU.Tone.Primary
                        tabularNumbers: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16
                        Layout.alignment: Qt.AlignTop

                        AU.ColorPicker {
                            id: demoColorPicker
                            Layout.preferredWidth: 276
                            selectedColor: page.pickedAccent
                            onColorModified: (val) => { page.pickedAccent = val }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            spacing: 12

                            AU.Text {
                                text: "AU.ColorWell Triggers & Live ThemeScope Preview"
                                typescale: "labelMedium"
                                color: AU.ThemeScope.colors.onSurfaceVariant
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 10

                                AU.ColorWell {
                                    id: demoColorWell
                                    color: page.pickedAccent
                                    onColorModified: (val) => { page.pickedAccent = val }
                                }
                                AU.ColorWell {
                                    controlSize: AU.ControlSize.Small
                                    color: "#0F766E"
                                }
                                AU.ColorWell {
                                    controlSize: AU.ControlSize.Large
                                    color: "#7C3AED"
                                }
                                AU.ColorWell {
                                    invalid: true
                                    color: "#DC2626"
                                }
                            }

                            AU.Card {
                                Layout.fillWidth: true
                                variant: AU.CardVariant.Outlined
                                padding: 14
                                AU.ThemeScope.accentSeed: page.pickedAccent

                                RowLayout {
                                    width: parent.width
                                    spacing: 12

                                    AU.Button {
                                        text: "Scoped Accent"
                                        iconName: AU.IconName.Palette
                                        variant: AU.ButtonVariant.Filled
                                    }
                                    AU.Tag {
                                        text: "Dynamic HCT"
                                        tone: AU.Tone.Primary
                                    }
                                    Item { Layout.fillWidth: true }
                                }
                            }
                        }
                    }
                }

                // WheelPicker
                Gallery.GallerySection {
                    id: secWheelPicker
                    Layout.columnSpan: selGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "WheelPicker"

                    headerExtra: AU.Tag {
                        text: wheelHour.currentText + ":" + wheelMinute.currentText + " · " + wheelPreset.currentText
                        tone: AU.Tone.Primary
                        tabularNumbers: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 14

                        AU.WheelPicker {
                            id: wheelHour
                            Layout.preferredWidth: 108
                            label: "Hour"
                            model: ["06", "07", "08", "09", "10", "11", "12", "13", "14", "15", "16", "17", "18"]
                            currentIndex: 3
                        }

                        AU.WheelPicker {
                            id: wheelMinute
                            Layout.preferredWidth: 108
                            label: "Minute"
                            model: ["00", "05", "10", "15", "20", "25", "30", "35", "40", "45", "50", "55"]
                            currentIndex: 6
                        }

                        AU.WheelPicker {
                            id: wheelPreset
                            Layout.preferredWidth: 148
                            label: "Schedule Profile"
                            model: ["Standard", "Focus", "Balanced", "Quiet", "Custom"]
                            currentIndex: 2
                        }

                        AU.Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            variant: AU.CardVariant.Elevated
                            elevation: 0
                            padding: 14

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 10

                                AU.Text {
                                    text: "Live Selection Readout"
                                    typescale: "titleSmall"
                                }

                                AU.Text {
                                    Layout.fillWidth: true
                                    text: "Active slot: " + wheelHour.currentText + ":" + wheelMinute.currentText
                                          + " (" + wheelPreset.currentText + ")"
                                    typescale: "bodyMedium"
                                    tabularNumbers: true
                                    color: AU.ThemeScope.colors.onSurfaceVariant
                                }

                                Item { Layout.fillHeight: true }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    AU.Button {
                                        text: "Reset Default"
                                        iconName: AU.IconName.RestartAlt
                                        variant: AU.ButtonVariant.Tonal
                                        controlSize: AU.ControlSize.Small
                                        onClicked: {
                                            wheelHour.selectIndex(3)
                                            wheelMinute.selectIndex(6)
                                            wheelPreset.selectIndex(2)
                                        }
                                    }

                                    Item { Layout.fillWidth: true }
                                }
                            }
                        }
                    }
                }
        }
    }

    AU.Menu {
        id: demoMenu
        AU.MenuSectionHeader { text: "Document Actions" }
        AU.MenuItem { text: "Save Preset"; iconName: AU.IconName.Save; shortcutText: "Ctrl+S"; onTriggered: page.lastMenuAction = "Save Preset" }
        AU.MenuItem { text: "Auto-Save"; iconName: AU.IconName.Sync; checkable: true; checked: true; shortcutText: "Ctrl+R"; onTriggered: page.lastMenuAction = "Toggle Auto-Save" }
        AU.MenuItem { text: "Notifications"; iconName: AU.IconName.Warning; badgeText: "4"; onTriggered: page.lastMenuAction = "Notifications" }
        AU.MenuSeparator {}
        AU.MenuSectionHeader { text: "Export & Reset" }
        AU.Menu {
            title: "Export Files"
            AU.MenuItem { text: "Export CSV"; iconName: AU.IconName.Download; shortcutText: "Ctrl+E"; onTriggered: page.lastMenuAction = "Export CSV" }
            AU.MenuItem { text: "Export JSON"; iconName: AU.IconName.Tune; onTriggered: page.lastMenuAction = "Export JSON" }
        }
        AU.MenuSeparator {}
        AU.MenuItem { text: "Reset Preferences"; iconName: AU.IconName.Delete; tone: AU.Tone.Danger; shortcutText: "Del"; onTriggered: page.lastMenuAction = "Reset Preferences" }
    }

    AU.Menu {
        id: compactMenu
        AU.MenuSectionHeader { text: "Quick Actions" }
        AU.MenuItem { text: "Refresh View"; iconName: AU.IconName.Refresh; shortcutText: "F5"; onTriggered: page.lastMenuAction = "Refresh" }
        AU.MenuItem { text: "Workspace Settings"; iconName: AU.IconName.Settings; onTriggered: page.lastMenuAction = "Workspace Settings" }
        AU.MenuSeparator {}
        AU.MenuItem { text: "Clear History"; iconName: AU.IconName.Delete; tone: AU.Tone.Danger; onTriggered: page.lastMenuAction = "Clear History" }
    }
}
