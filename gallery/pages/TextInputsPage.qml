pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU
import "../" as Gallery

Item {
    id: page

    property string nodeAlias: "workspace-demo"
    property int rateValue: 600
    property int backendIdx: 0
    property string telemetryPort: "8080"
    property string shortcutPrimary: "Ctrl+K"
    property string shortcutChord: "Ctrl+K, Ctrl+S"
    property string dropStatus: "Drop .json / .yaml / .csv files or click to browse"
    readonly property bool springRunning: searchFieldSample.springRunning
        || invalidFieldSample.springRunning
        || textAreaPrimarySample.springRunning
        || textAreaAutoSample.springRunning
        || textAreaInvalidSample.springRunning
        || spinPrimarySample.springRunning
        || invalidSpinSample.springRunning
        || doubleSpinPrimarySample.springRunning
        || doubleSpinExprSample.springRunning
        || doubleSpinInvalidSample.springRunning
        || primaryComboSample.springRunning
        || invalidComboSample.springRunning
        || primaryDateTimeSample.springRunning
        || invalidDateTimeSample.springRunning
        || nodeAliasForm.springRunning
        || watchdogForm.springRunning
        || horizontalPortForm.springRunning
        || keySeqPrimary.springRunning
        || keySeqChord.springRunning
        || keySeqInvalid.springRunning
        || demoDropZone.springRunning
        || demoDropZoneInvalid.springRunning
        || openComboDeferred.running
        || openDateTimeDeferred.running
        || scrollErgonomicsDeferred.running

    function setPageOverlay(mode: int): void {
        openComboDeferred.stop()
        openDateTimeDeferred.stop()
        scrollErgonomicsDeferred.stop()
        primaryComboSample.popup.close()
        primaryDateTimeSample.closePopup()
        if (mode === 1) {
            scaffold.snapTo(null, 0)
            searchFieldSample.forceActiveFocus()
        } else if (mode === 2) {
            scaffold.snapTo(secSpin, 0)
            spinPrimarySample.forceActiveFocus()
        } else if (mode === 3) {
            scaffold.snapTo(secCombo, 0)
            openComboDeferred.restart()
        } else if (mode === 4) {
            scaffold.snapTo(secForm, 0)
        } else if (mode === 5) {
            scaffold.snapTo(secDateTime, 0)
            openDateTimeDeferred.restart()
        } else if (mode === 6) {
            scaffold.snapTo(secTextArea, 0)
            doubleSpinPrimarySample.forceActiveFocus()
        } else if (mode === 7) {
            scaffold.snapTo(secKeySequence, 0)
            keySeqPrimary.forceActiveFocus()
            scrollErgonomicsDeferred.restart()
        } else {
            scaffold.snapTo(null, 0)
        }
    }

    Timer {
        id: openComboDeferred
        interval: 220
        repeat: false
        onTriggered: primaryComboSample.popup.open()
    }

    Timer {
        id: openDateTimeDeferred
        interval: 230
        repeat: false
        onTriggered: primaryDateTimeSample.openPopup()
    }

    Timer {
        id: scrollErgonomicsDeferred
        interval: 60
        repeat: false
        onTriggered: scaffold.snapTo(secKeySequence, 0)
    }

    Gallery.GalleryPageScaffold {
        id: scaffold
        anchors.fill: parent
        anchorsModel: [
            { label: "TextField", target: secTextField },
            { label: "TextArea", target: secTextArea },
            { label: "SpinBox", target: secSpin },
            { label: "DoubleSpinBox", target: secDoubleSpin },
            { label: "ComboBox", target: secCombo },
            { label: "DateTimePicker", target: secDateTime },
            { label: "FormField", target: secForm },
            { label: "KeySequenceInput", target: secKeySequence },
            { label: "DropZone", target: secDropZone }
        ]

        AU.ResponsiveGrid {
            id: inputsGrid
            Layout.fillWidth: true
            compactColumns: 1
            mediumColumns: 1
            expandedColumns: 2
            largeColumns: 2
            extraLargeColumns: 2

            // 1. TextField
            Gallery.GallerySection {
                id: secTextField
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "TextField"

                headerExtra: AU.Button {
                    text: "Test Shake"
                    controlSize: AU.ControlSize.Small
                    variant: AU.ButtonVariant.Outlined
                    onClicked: invalidFieldSample.shake()
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 12
                    rowSpacing: 10

                    AU.TextField {
                        id: searchFieldSample
                        Layout.fillWidth: true
                        leadingIcon: AU.IconName.Search
                        pill: true
                        clearable: true
                        text: "搜索组件示例..."
                        placeholderText: "Search items..."
                    }
                    AU.TextField {
                        Layout.fillWidth: true
                        leadingIcon: AU.IconName.Lock
                        clearable: true
                        passwordToggle: true
                        text: "aether-secret-key"
                        placeholderText: "Passkey"
                    }
                    AU.TextField {
                        Layout.fillWidth: true
                        leadingIcon: AU.IconName.Terminal
                        prefixText: "https://"
                        suffixText: "/v1"
                        monospace: true
                        tabularNumbers: true
                        text: "api.dev"
                        placeholderText: "Host"
                    }
                    AU.TextField {
                        id: invalidFieldSample
                        Layout.fillWidth: true
                        trailingIcon: AU.IconName.Error
                        invalid: true
                        maximumLength: 32
                        showCounter: true
                        text: "Invalid port > 65535"
                        placeholderText: "Port"
                    }
                    AU.TextField { Layout.fillWidth: true; controlSize: AU.ControlSize.Small; text: "Small Input"; leadingIcon: AU.IconName.Edit }
                    AU.TextField { Layout.fillWidth: true; controlSize: AU.ControlSize.Standard; text: "Counter Tag"; maximumLength: 24; showCounter: true; leadingIcon: AU.IconName.Edit }
                    AU.TextField { Layout.fillWidth: true; controlSize: AU.ControlSize.Large; text: "Large Input"; leadingIcon: AU.IconName.Edit }
                    AU.TextField { Layout.fillWidth: true; readOnly: true; leadingIcon: AU.IconName.Lock; monospace: true; text: "RO-8F2A" }
                }
            }

            // 2. TextArea
            Gallery.GallerySection {
                id: secTextArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "TextArea"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: textAreaInvalidSample.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10

                        AU.TextArea {
                            id: textAreaPrimarySample
                            Layout.fillWidth: true
                            minLines: 3
                            maxLines: 5
                            maximumLength: 240
                            showCounter: true
                            text: "Multi-line notes support auto-resize, character counter, focus bloom, and context menu actions."
                            placeholderText: "Enter notes..."
                        }

                        AU.TextArea {
                            id: textAreaAutoSample
                            Layout.fillWidth: true
                            autoResize: true
                            minLines: 2
                            maxLines: 5
                            monospace: true
                            text: "{\n  \"name\": \"aether-demo\",\n  \"theme\": \"dark\",\n  \"density\": \"standard\"\n}"
                            placeholderText: "JSON payload..."
                        }

                        AU.TextArea {
                            id: textAreaInvalidSample
                            Layout.fillWidth: true
                            minLines: 2
                            maxLines: 4
                            invalid: true
                            maximumLength: 80
                            showCounter: true
                            text: "Invalid JSON syntax at line 3: unexpected trailing comma."
                            placeholderText: "Validation error..."
                        }

                        AU.TextArea {
                            Layout.fillWidth: true
                            minLines: 2
                            maxLines: 4
                            readOnly: true
                            monospace: true
                            text: "[RO] Build: v0.1.0\nRHI: D3D11 Hardware"
                        }
                    }
                }

                // 3. SpinBox
                Gallery.GallerySection {
                    id: secSpin
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "SpinBox"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: invalidSpinSample.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10
                        AU.SpinBox { id: spinPrimarySample; Layout.fillWidth: true; from: 10; to: 1000; stepSize: 50; value: 250; editable: true; suffix: "Hz" }
                        AU.SpinBox { id: invalidSpinSample; Layout.fillWidth: true; from: 1; to: 200; value: 80; invalid: true; suffix: "ms" }
                        AU.SpinBox { Layout.fillWidth: true; controlSize: AU.ControlSize.Small; from: 0; to: 100; value: 75; suffix: "%" }
                        AU.SpinBox { Layout.fillWidth: true; controlSize: AU.ControlSize.Large; from: 0; to: 500; value: 144; suffix: "fps" }
                        AU.SpinBox { Layout.fillWidth: true; from: -24; to: 24; stepSize: 2; value: 0; editable: true; prefix: "±"; suffix: "dB"; pill: true; monospace: true }
                        AU.SpinBox { Layout.fillWidth: true; wrap: true; from: 0; to: 355; stepSize: 15; value: 345; suffix: "°" }
                        AU.SpinBox { Layout.fillWidth: true; enabled: false; from: 0; to: 120; value: 60; suffix: "s" }
                    }
                }

                // 4. DoubleSpinBox
                Gallery.GallerySection {
                    id: secDoubleSpin
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "DoubleSpinBox"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: doubleSpinInvalidSample.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10

                        AU.DoubleSpinBox {
                            id: doubleSpinPrimarySample
                            Layout.fillWidth: true
                            from: -24.0
                            to: 24.0
                            stepSize: 0.25
                            decimals: 2
                            value: -3.50
                            prefix: "Gain"
                            suffix: "dB"
                            monospace: true
                        }

                        AU.DoubleSpinBox {
                            id: doubleSpinExprSample
                            Layout.fillWidth: true
                            from: 64.0
                            to: 3840.0
                            stepSize: 1.0
                            decimals: 1
                            value: 960.0
                            allowExpressions: true
                            prefix: "W"
                            suffix: "px"
                        }

                        AU.DoubleSpinBox {
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Small
                            from: 0.0
                            to: 1.0
                            stepSize: 0.05
                            decimals: 3
                            value: 0.300
                            suffix: "s"
                        }

                        AU.DoubleSpinBox {
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Large
                            pill: true
                            from: 0.0
                            to: 240.0
                            stepSize: 1.5
                            decimals: 1
                            value: 144.0
                            suffix: "Hz"
                        }

                        AU.DoubleSpinBox {
                            id: doubleSpinInvalidSample
                            Layout.fillWidth: true
                            from: 0.0
                            to: 12.0
                            stepSize: 0.1
                            decimals: 2
                            value: 11.40
                            invalid: true
                            suffix: "V"
                        }
                    }
                }

                // 5. ComboBox
                Gallery.GallerySection {
                    id: secCombo
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "ComboBox"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: invalidComboSample.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10
                        AU.ComboBox {
                            id: primaryComboSample
                            Layout.fillWidth: true
                            leadingIcon: AU.IconName.Layers
                            model: ["D3D11 Hardware RHI", "Vulkan RHI", "OpenGL Compatibility", "Software Rasterizer"]
                            currentIndex: 0
                        }
                        AU.ComboBox {
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Small
                            leadingIcon: AU.IconName.Tune
                            model: ["Compact 28px", "Standard 34px", "Touch 40px"]
                            currentIndex: 1
                        }
                        AU.ComboBox {
                            id: invalidComboSample
                            Layout.fillWidth: true
                            invalid: true
                            placeholderText: "Select valid port..."
                            model: ["COM1 (Offline)", "COM3 (Conflict)"]
                            currentIndex: -1
                        }
                        AU.ComboBox {
                            Layout.fillWidth: true
                            pill: true
                            clearable: true
                            leadingIcon: AU.IconName.FilterList
                            placeholderText: "Filter items..."
                            model: ["All Categories", "Pinned Only", "Recently Updated"]
                            currentIndex: 1
                        }
                        AU.ComboBox {
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Large
                            leadingIcon: AU.IconName.Speed
                            model: ["Low Quality", "Balanced", "High Quality"]
                            currentIndex: 2
                        }
                        AU.ComboBox {
                            Layout.fillWidth: true
                            enabled: false
                            leadingIcon: AU.IconName.Lock
                            model: ["Read-Only Channel"]
                            currentIndex: 0
                        }
                    }
                }

                // 6. DateTimePicker
                Gallery.GallerySection {
                    id: secDateTime
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "DateTimePicker"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: invalidDateTimeSample.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10

                        AU.DateTimePicker {
                            id: primaryDateTimeSample
                            Layout.fillWidth: true
                            mode: AU.PickerMode.DateTime
                            year: 2026
                            month: 12
                            day: 4
                            hour: 14
                            minute: 30
                            clearable: true
                        }
                        AU.DateTimePicker {
                            Layout.fillWidth: true
                            mode: AU.PickerMode.Date
                            pill: true
                            clearable: true
                            year: 2026
                            month: 12
                            day: 18
                        }
                        AU.DateTimePicker {
                            Layout.fillWidth: true
                            mode: AU.PickerMode.Time
                            showSeconds: true
                            minuteStep: 5
                            hour: 9
                            minute: 45
                            second: 30
                        }
                        AU.DateTimePicker {
                            Layout.fillWidth: true
                            mode: AU.PickerMode.Time
                            controlSize: AU.ControlSize.Small
                            use24Hour: false
                            hour: 15
                            minute: 15
                        }
                        AU.DateTimePicker {
                            id: invalidDateTimeSample
                            Layout.fillWidth: true
                            mode: AU.PickerMode.DateTime
                            invalid: true
                            hasValue: false
                            placeholderText: "Schedule deadline required..."
                        }
                        AU.DateTimePicker {
                            Layout.fillWidth: true
                            mode: AU.PickerMode.Date
                            enabled: false
                            year: 2026
                            month: 1
                            day: 1
                        }
                    }
                }

                // 7. FormField
                Gallery.GallerySection {
                    id: secForm
                    Layout.columnSpan: inputsGrid.effectiveColumns
                    Layout.fillWidth: true
                    title: "FormField"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: horizontalPortForm.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 14
                        rowSpacing: 12

                        AU.FormField {
                            id: nodeAliasForm
                            Layout.fillWidth: true
                            label: "Workspace Name (Clear to test validation)"
                            labelIcon: AU.IconName.Dns
                            requiredField: true
                            trailingMeta: "UTF-8"
                            reserveFooterSpace: true
                            helperText: "Display name used in window title and exports."
                            successText: page.nodeAlias.trim().length > 0 ? "Workspace name is valid." : ""
                            errorText: page.nodeAlias.trim().length === 0 ? "Workspace name cannot be empty" : ""

                            AU.TextField {
                                width: parent.width
                                leadingIcon: AU.IconName.Dns
                                clearable: true
                                invalid: nodeAliasForm.hasError
                                text: page.nodeAlias
                                onTextChanged: page.nodeAlias = text
                            }
                        }

                        AU.FormField {
                            id: watchdogForm
                            Layout.fillWidth: true
                            label: "Max Cache Size (Recommended <= 500 MB)"
                            labelIcon: AU.IconName.Speed
                            trailingMeta: "10–1000"
                            reserveFooterSpace: true
                            helperText: "Recommended limit <= 500 MB."
                            warningText: (page.rateValue > 500 && page.rateValue <= 800) ? "Above 500 MB recommended limit" : ""
                            errorText: page.rateValue > 800 ? "Exceeds 800 MB hard quota" : ""

                            AU.SpinBox {
                                width: parent.width
                                from: 10
                                to: 1000
                                stepSize: 50
                                value: page.rateValue
                                editable: true
                                invalid: watchdogForm.hasError
                                suffix: "MB"
                                onValueModified: page.rateValue = value
                            }
                        }

                        AU.FormField {
                            Layout.fillWidth: true
                            label: "Render Backend"
                            labelIcon: AU.IconName.Layers
                            optionalField: true
                            helperText: "Applies on next window surface sync."

                            AU.ComboBox {
                                width: parent.width
                                leadingIcon: AU.IconName.Layers
                                model: ["D3D11 Hardware RHI", "Vulkan RHI", "Software Rasterizer"]
                                currentIndex: page.backendIdx
                                onActivated: (idx) => { page.backendIdx = idx }
                            }
                        }

                        AU.FormField {
                            Layout.fillWidth: true
                            label: "Scoped Teal + Compact Preview"
                            labelIcon: AU.IconName.Tune
                            trailingMeta: "28 px"
                            successText: "Inherited AU.ThemeScope compact density."
                            AU.ThemeScope.accentSeed: "#0F766E"
                            AU.ThemeScope.density: AU.Density.Compact

                            AU.TextField {
                                width: parent.width
                                leadingIcon: AU.IconName.CheckCircle
                                text: "Scoped Subtree Ready"
                            }
                        }

                        AU.FormField {
                            id: horizontalPortForm
                            Layout.fillWidth: true
                            Layout.columnSpan: 2
                            orientation: Qt.Horizontal
                            labelWidth: 168
                            label: "Local Preview Port"
                            labelIcon: AU.IconName.Terminal
                            requiredField: true
                            reserveFooterSpace: true
                            helperText: "Enter custom HTTP preview port."
                            successText: (page.telemetryPort.trim().length > 0 && page.telemetryPort.trim() !== "8080")
                                ? "Port available for binding"
                                : ""
                            errorText: page.telemetryPort.trim() === "8080"
                                ? "Port 8080 conflict detected (change to resolve)"
                                : ""

                            AU.TextField {
                                width: parent.width
                                monospace: true
                                tabularNumbers: true
                                clearable: true
                                invalid: horizontalPortForm.hasError
                                text: page.telemetryPort
                                onTextChanged: page.telemetryPort = text
                            }
                        }
                    }
                }

                // 8. KeySequenceInput
                Gallery.GallerySection {
                    id: secKeySequence
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "KeySequenceInput"

                    headerExtra: AU.Button {
                        text: "Test Shake"
                        controlSize: AU.ControlSize.Small
                        variant: AU.ButtonVariant.Outlined
                        onClicked: keySeqInvalid.shake()
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 10

                        AU.KeySequenceInput {
                            id: keySeqPrimary
                            Layout.fillWidth: true
                            sequence: page.shortcutPrimary
                            onSequenceEdited: (seq) => { page.shortcutPrimary = seq }
                        }

                        AU.KeySequenceInput {
                            id: keySeqChord
                            Layout.fillWidth: true
                            maxChordLength: 2
                            sequence: page.shortcutChord
                            onSequenceEdited: (seq) => { page.shortcutChord = seq }
                        }

                        AU.KeySequenceInput {
                            Layout.fillWidth: true
                            controlSize: AU.ControlSize.Small
                            sequence: "Alt+Shift+R"
                        }

                        AU.KeySequenceInput {
                            id: keySeqInvalid
                            Layout.fillWidth: true
                            invalid: true
                            sequence: "Ctrl+Alt+Del"
                        }
                    }
                }

                // 9. DropZone
                Gallery.GallerySection {
                    id: secDropZone
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    title: "DropZone"

                    headerExtra: RowLayout {
                        spacing: 8
                        AU.Button {
                            text: "Simulate Drop"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Tonal
                            onClicked: demoDropZone._validateAndCommit(["file:///C:/demo/theme.json", "file:///C:/demo/layout.yaml"])
                        }
                        AU.Button {
                            text: "Test Shake"
                            controlSize: AU.ControlSize.Small
                            variant: AU.ButtonVariant.Outlined
                            onClicked: demoDropZoneInvalid.shake()
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        AU.DropZone {
                            id: demoDropZone
                            Layout.fillWidth: true
                            multiple: true
                            allowedExtensions: ["json", "yaml", "csv"]
                            nameFilters: ["Config files (*.json *.yaml *.csv)"]
                            title: "Drop Config Files"
                            subtitle: ".json · .yaml · .csv"
                            onFilesSelected: (files) => { page.dropStatus = "Selected " + files.length + " file(s)" }
                            onInvalidDrop: (reason) => { page.dropStatus = "Rejected: " + reason }
                        }

                        AU.DropZone {
                            id: demoDropZoneInvalid
                            Layout.fillWidth: true
                            allowedExtensions: ["zip"]
                            invalid: true
                            title: "Archive (.zip)"
                            subtitle: "Unsupported format"
                        }
                    }

                    AU.Text {
                        visible: page.dropStatus.length > 0 && page.dropStatus !== "Drop .json / .yaml / .csv files or click to browse"
                        text: page.dropStatus
                        typescale: "labelSmall"
                        color: AU.ThemeScope.colors.primary
                    }
                }
            }
        }
}
