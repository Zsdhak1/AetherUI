pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 1120
    height: 800

    AU.Button {
        id: focusSink
        x: 16
        y: 740
        text: "Focus Sink"
    }

    // 1. Kbd & CommandPalette
    AU.Kbd {
        id: kbdCtrl
        x: 16
        y: 16
        text: "Ctrl+Shift+P"
        split: true
    }

    AU.Kbd {
        id: kbdCompact
        x: 180
        y: 16
        text: "Esc"
        compact: true
        active: true
    }

    AU.CommandPalette {
        id: paletteCtrl
        enableShortcut: false
    }

    // 2. TreeView
    AU.StandardTreeModel {
        id: treeModel
    }

    AU.TreeView {
        id: treeCtrl
        x: 16
        y: 56
        width: 280
        height: 200
        model: treeModel
    }

    // 3. BreadcrumbBar
    AU.BreadcrumbBar {
        id: breadcrumbCtrl
        x: 320
        y: 16
        maxVisibleItems: 4
        items: [
            { label: "Workspace", icon: AU.IconName.Home },
            { label: "Cluster", icon: AU.IconName.Hub },
            { label: "Bus", icon: AU.IconName.Lan },
            { label: "Chassis", icon: AU.IconName.Memory },
            { label: "Sensors", icon: AU.IconName.Sensors },
            { label: "IMU", icon: AU.IconName.Speed }
        ]
    }

    // 4. RangeSlider
    AU.RangeSlider {
        id: rangeCtrl
        x: 320
        y: 80
        width: 240
        from: 0
        to: 100
        first.value: 20
        second.value: 70
        minSpan: 10
        alwaysShowBubble: false
    }

    // 5. ColorPicker & ColorWell (inside Light+Compact ThemeScope)
    AU.ColorPicker {
        id: pickerCtrl
        x: 600
        y: 16
        selectedColor: "#2563EB"
    }

    Item {
        id: lightColorScope
        x: 320
        y: 140
        width: 220
        height: 44
        AU.ThemeScope.colorMode: AU.ThemeMode.Light
        AU.ThemeScope.density: AU.Density.Compact

        AU.ColorWell {
            id: colorWellCtrl
            color: "#0F766E"
        }
    }

    // 6. KeySequenceInput
    AU.KeySequenceInput {
        id: keySeqCtrl
        x: 320
        y: 200
        width: 240
        sequence: "Ctrl+S"
    }

    // 7. EmptyState & Skeleton
    AU.EmptyState {
        id: emptyStateCtrl
        x: 16
        y: 280
        width: 280
        height: 210
        iconName: AU.IconName.Search
        title: "No Results"
        description: "Try a different filter."
        actionText: "Reset"
        secondaryActionText: "Help"
    }

    AU.Skeleton {
        id: skeletonTextCtrl
        x: 320
        y: 280
        width: 220
        variant: AU.SkeletonVariant.Text
        lines: 3
    }

    AU.Skeleton {
        id: skeletonRectCtrl
        x: 320
        y: 360
        width: 140
        height: 50
        variant: AU.SkeletonVariant.Rect
    }

    AU.Skeleton {
        id: skeletonCircleCtrl
        x: 480
        y: 360
        variant: AU.SkeletonVariant.Circle
        circleSize: 40
    }

    // 8. SplitButton & ToolBar
    AU.SplitButton {
        id: splitBtnCtrl
        x: 16
        y: 520
        text: "Deploy"
        iconName: AU.IconName.Bolt

        AU.MenuItem {
            id: splitMenuItemA
            objectName: "splitMenuItemA"
            text: "Staging"
        }
        AU.MenuItem {
            text: "Production"
        }
    }

    AU.ToolBar {
        id: toolBarCtrl
        x: 200
        y: 520
        width: 150

        AU.Button {
            id: tbBtn1
            text: "Alpha Action"
        }
        AU.Button {
            id: tbBtn2
            text: "Beta Action"
        }
        AU.Divider {
            orientation: Qt.Vertical
            Layout.preferredHeight: 20
        }
        AU.Button {
            id: tbBtn3
            text: "Gamma Action"
        }
    }

    // 9. SettingGroup & SettingRow
    AU.SettingGroup {
        id: settingGroupCtrl
        x: 600
        y: 440
        width: 340
        title: "Preferences"

        AU.SettingRow {
            id: settingRow1
            iconName: AU.IconName.Sensors
            title: "Hardware Sync"
            description: "250 Hz"
            clickable: true
        }
        AU.SettingRow {
            id: settingRow2
            iconName: AU.IconName.Tune
            title: "Calibration"
            clickable: true
        }
        AU.SettingRow {
            id: settingRow3
            iconName: AU.IconName.Save
            title: "Auto Export"
            clickable: true
        }
    }

    // 10. DropZone
    AU.DropZone {
        id: dropZoneCtrl
        x: 16
        y: 580
        width: 300
        height: 145
        multiple: false
        allowedExtensions: ["json", "yaml"]
    }

    SignalSpy { id: paletteExecutedSpy; target: paletteCtrl; signalName: "executed" }
    SignalSpy { id: breadcrumbActivatedSpy; target: breadcrumbCtrl; signalName: "itemActivated" }
    SignalSpy { id: keySeqEditedSpy; target: keySeqCtrl; signalName: "sequenceEdited" }
    SignalSpy { id: keySeqCancelledSpy; target: keySeqCtrl; signalName: "recordingCancelled" }
    SignalSpy { id: emptyPrimarySpy; target: emptyStateCtrl; signalName: "actionTriggered" }
    SignalSpy { id: emptySecondarySpy; target: emptyStateCtrl; signalName: "secondaryActionTriggered" }
    SignalSpy { id: splitClickedSpy; target: splitBtnCtrl; signalName: "clicked" }
    SignalSpy { id: splitMenuSpy; target: splitBtnCtrl; signalName: "menuOpened" }
    SignalSpy { id: tbBtn3ClickedSpy; target: tbBtn3; signalName: "clicked" }
    SignalSpy { id: settingRow1ClickedSpy; target: settingRow1; signalName: "clicked" }
    SignalSpy { id: dropFilesSpy; target: dropZoneCtrl; signalName: "filesSelected" }
    SignalSpy { id: dropInvalidSpy; target: dropZoneCtrl; signalName: "invalidDrop" }

    TestCase {
        id: tc
        name: "P1ControlsTests"
        when: windowShown

        function initTestCase() {
            AU.Theme.reduceMotion = true
            AU.Theme.colorMode = AU.ThemeMode.Dark
            AU.Theme.density = AU.Density.Standard

            treeModel.loadFromVariantList([
                {
                    id: "root0",
                    title: "Cluster Root",
                    iconName: "hub",
                    badgeText: "2",
                    children: [
                        { id: "child0", title: "Node Alpha", iconName: "sensors" },
                        { id: "child1", title: "Node Beta", iconName: "memory" }
                    ]
                },
                {
                    id: "root1",
                    title: "Profiles",
                    iconName: "folder"
                }
            ])

            paletteCtrl.loadCommands([
                { id: "cmd_sync", title: "Sync Nodes", group: "Telemetry", iconName: "sync", shortcut: "Ctrl+R" },
                { id: "cmd_diag", title: "Run Diagnostics", group: "Telemetry", iconName: "terminal", shortcut: "Ctrl+D" },
                { id: "cmd_theme", title: "Toggle Theme", group: "Appearance", iconName: "palette", shortcut: "Ctrl+T" }
            ])
        }

        function test_01_kbd_and_command_palette() {
            // Kbd token split & keycap count
            tc.compare(kbdCtrl._tokens.length, 3)
            tc.compare(kbdCtrl._tokens[0], "Ctrl")
            tc.compare(kbdCtrl._tokens[1], "Shift")
            tc.compare(kbdCtrl._tokens[2], "P")
            tc.compare(kbdCompact._tokens.length, 1)

            // Focus restoration & section header skip & fuzzy search
            focusSink.forceActiveFocus()
            tc.tryVerify(function() { return focusSink.activeFocus })

            paletteExecutedSpy.clear()
            try {
                AU.Theme.reduceMotion = false
                paletteCtrl.openPalette("")
                tc.tryCompare(paletteCtrl, "opened", true)
                tc.tryCompare(paletteCtrl, "springRunning", false)

                const searchInput = tc.findChild(paletteCtrl.contentItem, "commandPaletteSearchInput")
                tc.verify(searchInput !== null)
                tc.tryVerify(function() { return searchInput.activeFocus })

                // Initial highlighted row skips group header at index 0
                tc.verify(paletteCtrl._highlightedRow >= 0)
                tc.verify(!paletteCtrl._isHeaderRow(paletteCtrl._highlightedRow))

                // Navigate down skips any group header rows
                const firstRow = paletteCtrl._highlightedRow
                tc.keyClick(Qt.Key_Down)
                tc.verify(paletteCtrl._highlightedRow > firstRow)
                tc.verify(!paletteCtrl._isHeaderRow(paletteCtrl._highlightedRow))
                tc.keyClick(Qt.Key_Down)
                tc.verify(!paletteCtrl._isHeaderRow(paletteCtrl._highlightedRow))

                // Fuzzy filter narrows to Toggle Theme
                searchInput.text = "tglthm"
                tc.verify(paletteCtrl._rowCount > 0)
                tc.verify(!paletteCtrl._isHeaderRow(paletteCtrl._highlightedRow))

                // Execute restores focus to focusSink
                tc.keyClick(Qt.Key_Return)
                tc.compare(paletteExecutedSpy.count, 1)
                tc.compare(paletteExecutedSpy.signalArguments[0][0], "cmd_theme")
            } finally {
                AU.Theme.reduceMotion = true
                paletteCtrl.close()
            }
            tc.tryCompare(paletteCtrl, "opened", false)
            tc.tryCompare(paletteCtrl, "springRunning", false)
            tc.tryVerify(function() { return focusSink.activeFocus })

            // Esc closes and restores focus without executing
            paletteExecutedSpy.clear()
            focusSink.forceActiveFocus()
            tc.tryVerify(function() { return focusSink.activeFocus })
            paletteCtrl.openPalette("")
            tc.tryCompare(paletteCtrl, "opened", true)
            tc.keyClick(Qt.Key_Escape)
            tc.tryCompare(paletteCtrl, "opened", false)
            tc.compare(paletteExecutedSpy.count, 0)
            tc.tryVerify(function() { return focusSink.activeFocus })
        }

        function test_02_treeview_expand_collapse_chevron_and_focus() {
            const bg = tc.findChild(treeCtrl, "treeViewBackground")
            const inner = tc.findChild(treeCtrl, "treeViewInner")
            tc.verify(bg !== null && inner !== null)
            tc.compare(bg.border.width, 0)

            // Initially collapsed -> 2 root rows
            tc.compare(inner.rows, 2)
            const del0 = tc.findChild(inner, "treeViewDelegate_0")
            tc.verify(del0 !== null)
            const chev0 = tc.findChild(del0, "treeDelegateChevron")
            tc.verify(chev0 !== null)
            tc.compare(chev0.rotation, 0.0)

            // Expand row 0 -> 4 rows and chevron rotates to 90 deg
            try {
                AU.Theme.reduceMotion = false
                treeCtrl.expandRow(0)
                tc.tryCompare(inner, "rows", 4)
                tc.tryVerify(function() {
                    const d = tc.findChild(inner, "treeViewDelegate_0")
                    if (!d)
                        return false
                    const c = tc.findChild(d, "treeDelegateChevron")
                    return c !== null && !d.springRunning && Math.abs(c.rotation - 90.0) < 0.5
                })

                // Focus halo expands outward by +2px per side (+4px width)
                focusSink.forceActiveFocus()
                tc.tryCompare(treeCtrl, "springRunning", false)
                treeCtrl.forceActiveFocus()
                tc.tryCompare(treeCtrl, "springRunning", false)
                tc.verify(bg.width >= treeCtrl.width + 3.5)

                treeCtrl.collapseRow(0)
                tc.tryCompare(inner, "rows", 2)
                tc.tryVerify(function() {
                    const d = tc.findChild(inner, "treeViewDelegate_0")
                    if (!d)
                        return false
                    const c = tc.findChild(d, "treeDelegateChevron")
                    return c !== null && !d.springRunning && Math.abs(c.rotation) < 0.5
                })
            } finally {
                AU.Theme.reduceMotion = true
                focusSink.forceActiveFocus()
            }
            tc.tryCompare(treeCtrl, "springRunning", false)
            tc.verify(Math.abs(bg.width - treeCtrl.width) < 0.2)
        }

        function test_03_breadcrumb_overflow_and_activation() {
            tc.compare(breadcrumbCtrl._segmentCount, 4)
            tc.compare(breadcrumbCtrl._collapsedCount, 3)

            const firstBtn = tc.findChild(breadcrumbCtrl, "breadcrumbButton_0")
            const ellipsisBtn = tc.findChild(breadcrumbCtrl, "breadcrumbEllipsisButton")
            const lastBtn = tc.findChild(breadcrumbCtrl, "breadcrumbButton_5")
            tc.verify(firstBtn !== null && ellipsisBtn !== null && lastBtn !== null)

            breadcrumbActivatedSpy.clear()
            tc.mouseClick(firstBtn)
            tc.compare(breadcrumbActivatedSpy.count, 1)
            tc.compare(breadcrumbActivatedSpy.signalArguments[0][0], 0)

            // Last item is non-interactive
            tc.mouseClick(lastBtn)
            tc.compare(breadcrumbActivatedSpy.count, 1)

            // Open overflow menu and click collapsed entry
            const collapsedMenu = tc.findChild(breadcrumbCtrl, "breadcrumbCollapsedMenu")
            tc.verify(collapsedMenu !== null)
            tc.mouseClick(ellipsisBtn)
            tc.tryCompare(collapsedMenu, "opened", true)
            tc.tryCompare(collapsedMenu, "springRunning", false)
            const firstMenuItem = collapsedMenu.itemAt(0)
            tc.verify(firstMenuItem !== null)
            tc.tryVerify(function() { return firstMenuItem.visible && firstMenuItem.width > 10 && firstMenuItem.height > 10 })
            tc.mouseClick(firstMenuItem)
            tc.tryCompare(collapsedMenu, "opened", false)
            tc.compare(breadcrumbActivatedSpy.count, 2)
            tc.compare(breadcrumbActivatedSpy.signalArguments[1][0], 1)
        }

        function test_04_rangeslider_minspan_merged_bubble_and_drag() {
            rangeCtrl.first.value = 20
            rangeCtrl.second.value = 70
            rangeCtrl.minSpan = 10
            tc.tryCompare(rangeCtrl, "springRunning", false)

            // Attempt to violate minSpan by pushing second.value too close to first.value
            rangeCtrl.second.value = 24
            tc.verify(rangeCtrl.second.value - rangeCtrl.first.value >= 10 - 1e-5)

            // Close handles (<44px) trigger merged bubble when alwaysShowBubble is enabled
            rangeCtrl.alwaysShowBubble = true
            rangeCtrl.second.value = 55
            rangeCtrl.first.value = 45
            tc.tryCompare(rangeCtrl, "springRunning", false)
            tc.verify(rangeCtrl._bubblesClose)
            tc.verify(rangeCtrl._mergedBubbleActive)
            const mergedBubble = tc.findChild(rangeCtrl, "rangeSliderMergedBubble")
            tc.verify(mergedBubble !== null && mergedBubble.visible)

            // Press and drag first handle leftward
            const firstHandle = tc.findChild(rangeCtrl, "rangeSliderFirstHandle")
            tc.verify(firstHandle !== null)
            const beforeFirst = rangeCtrl.first.value
            const pt = firstHandle.mapToItem(rangeCtrl, firstHandle.width * 0.5, firstHandle.height * 0.5)
            tc.mousePress(rangeCtrl, pt.x, pt.y, Qt.LeftButton)
            tc.mouseMove(rangeCtrl, Math.max(4, pt.x - 60), pt.y)
            tc.mouseRelease(rangeCtrl, Math.max(4, pt.x - 60), pt.y, Qt.LeftButton)
            tc.tryCompare(rangeCtrl, "springRunning", false)
            tc.verify(rangeCtrl.first.value < beforeFirst)
            rangeCtrl.alwaysShowBubble = false
            tc.tryCompare(rangeCtrl, "springRunning", false)
        }

        function test_05_colorpicker_and_colorwell_themescope_and_morph() {
            // ColorPicker HSV -> HCT -> Hex + WCAG
            const hexInput = tc.findChild(pickerCtrl, "colorPickerHexInput")
            const wcagBadge = tc.findChild(pickerCtrl, "colorPickerWcagBadge")
            tc.verify(hexInput !== null && wcagBadge !== null)
            tc.verify(wcagBadge.visible)

            pickerCtrl.colorSpace = AU.ColorSpace.HCT
            tc.compare(pickerCtrl.colorSpace, AU.ColorSpace.HCT)

            hexInput.forceActiveFocus()
            hexInput.text = "#16A34A"
            hexInput.textEdited()
            tc.compare(pickerCtrl._hexInvalid, false)
            tc.compare(pickerCtrl._formattedHex.toUpperCase(), "#16A34A")
            focusSink.forceActiveFocus()

            // ColorWell lazy ColorPicker instantiation, ThemeScope sync & non-uniform popover morph
            const popover = tc.findChild(colorWellCtrl, "colorWellPopover")
            tc.verify(popover !== null)
            tc.verify(tc.findChild(colorWellCtrl, "colorWellPicker") === null)
            try {
                AU.Theme.reduceMotion = false
                colorWellCtrl.open()
                tc.tryCompare(popover, "opened", true)
                const wellPicker = tc.findChild(colorWellCtrl, "colorWellPicker")
                tc.verify(wellPicker !== null)
                tc.compare(popover.AU.ThemeScope.effectiveDark, false)
                tc.compare(popover.AU.ThemeScope.density, AU.Density.Compact)
                tc.compare(wellPicker.AU.ThemeScope.effectiveDark, false)
                tc.wait(30)
                tc.verify(popover._wP >= popover._hP)
                tc.tryCompare(colorWellCtrl, "springRunning", false)
            } finally {
                AU.Theme.reduceMotion = true
                colorWellCtrl.close()
                focusSink.forceActiveFocus()
            }
            tc.tryCompare(popover, "opened", false)
            tc.tryCompare(colorWellCtrl, "springRunning", false)
        }

        function test_06_key_sequence_input_recording_cancel_clear() {
            keySeqCtrl.sequence = "Ctrl+S"
            keySeqEditedSpy.clear()
            keySeqCancelledSpy.clear()

            keySeqCtrl.startRecording()
            tc.verify(keySeqCtrl.recording)

            // Esc cancels recording and keeps previous sequence
            tc.keyClick(Qt.Key_Escape)
            tc.verify(!keySeqCtrl.recording)
            tc.compare(keySeqCancelledSpy.count, 1)
            tc.compare(keySeqCtrl.sequence, "Ctrl+S")

            // Record Ctrl+K
            keySeqCtrl.startRecording()
            tc.verify(keySeqCtrl.recording)
            tc.keyClick(Qt.Key_K, Qt.ControlModifier)
            tc.verify(!keySeqCtrl.recording)
            tc.compare(keySeqCtrl.sequence, "Ctrl+K")
            tc.compare(keySeqEditedSpy.count, 1)

            // Clear button resets sequence
            const clearBtn = tc.findChild(keySeqCtrl, "keySequenceClearButton")
            tc.verify(clearBtn !== null && clearBtn.visible)
            tc.mouseClick(clearBtn)
            tc.compare(keySeqCtrl.sequence, "")
            tc.compare(keySeqEditedSpy.count, 2)
        }

        function test_07_emptystate_and_skeleton() {
            const pBtn = tc.findChild(emptyStateCtrl, "emptyStatePrimaryAction")
            const sBtn = tc.findChild(emptyStateCtrl, "emptyStateSecondaryAction")
            tc.verify(pBtn !== null && sBtn !== null)

            emptyPrimarySpy.clear()
            emptySecondarySpy.clear()
            tc.mouseClick(pBtn)
            tc.mouseClick(sBtn)
            tc.compare(emptyPrimarySpy.count, 1)
            tc.compare(emptySecondarySpy.count, 1)

            // Toggle visibility under reduceMotion snaps entranceSpring cleanly
            emptyStateCtrl.visible = false
            emptyStateCtrl.visible = true
            tc.compare(emptyStateCtrl.springRunning, false)

            // Skeleton variants and reduceMotion guard
            const skText = tc.findChild(skeletonTextCtrl, "skeletonText")
            const skRect = tc.findChild(skeletonRectCtrl, "skeletonRect")
            const skCircle = tc.findChild(skeletonCircleCtrl, "skeletonCircle")
            tc.verify(skText !== null && skText.visible)
            tc.verify(skRect !== null && skRect.visible)
            tc.verify(skCircle !== null && skCircle.visible)
            tc.compare(skeletonTextCtrl._animating, false)
            tc.compare(skeletonTextCtrl._pulse, 0.0)
        }

        function test_08_splitbutton_and_toolbar_overflow() {
            const primary = tc.findChild(splitBtnCtrl, "splitButtonPrimary")
            const dropdown = tc.findChild(splitBtnCtrl, "splitButtonDropdown")
            const menu = tc.findChild(splitBtnCtrl, "splitButtonMenu")
            tc.verify(primary !== null && dropdown !== null && menu !== null)

            splitClickedSpy.clear()
            splitMenuSpy.clear()
            tc.mouseClick(primary)
            tc.compare(splitClickedSpy.count, 1)

            // Loading blocks primary click
            splitBtnCtrl.loading = true
            tc.mouseClick(primary)
            tc.compare(splitClickedSpy.count, 1)
            splitBtnCtrl.loading = false

            // Dropdown opens internal menu
            tc.mouseClick(dropdown)
            tc.compare(splitMenuSpy.count, 1)
            tc.tryCompare(menu, "opened", true)
            menu.close()
            tc.tryCompare(menu, "opened", false)

            // ToolBar constrained width shows overflow button & opens proxy menu
            toolBarCtrl._recomputeOverflow()
            tc.tryCompare(toolBarCtrl, "_hasOverflow", true)
            const ovBtn = tc.findChild(toolBarCtrl, "toolBarOverflowButton")
            const ovMenu = tc.findChild(toolBarCtrl, "toolBarOverflowMenu")
            tc.verify(ovBtn !== null && ovBtn.visible && ovMenu !== null)

            tbBtn3ClickedSpy.clear()
            tc.mouseClick(ovBtn)
            tc.tryCompare(ovMenu, "opened", true)
            tc.tryCompare(ovMenu, "springRunning", false)
            tc.verify(ovMenu.count > 0)
            // Find last proxy item (Gamma Action) and trigger it
            const lastProxy = ovMenu.itemAt(ovMenu.count - 1)
            tc.verify(lastProxy !== null)
            tc.tryVerify(function() { return lastProxy.visible && lastProxy.width > 10 && lastProxy.height > 10 })
            tc.mouseClick(lastProxy)
            tc.tryCompare(ovMenu, "opened", false)
            tc.compare(tbBtn3ClickedSpy.count, 1)
        }

        function test_09_settinggroup_and_settingrow_gliding_pill() {
            settingGroupCtrl._syncRows()
            tc.compare(settingRow1._inGroup, true)
            tc.compare(settingRow3._suppressDivider, true)

            const div1 = tc.findChild(settingRow1, "settingRowDivider")
            const div3 = tc.findChild(settingRow3, "settingRowDivider")
            tc.verify(div1 !== null && div1.visible)
            tc.verify(div3 !== null && !div3.visible)

            const pill = tc.findChild(settingGroupCtrl, "settingGroupHoverPill")
            tc.verify(pill !== null)

            // Hover gliding pill snaps on first entry and glides to subsequent row
            try {
                AU.Theme.reduceMotion = false
                const r1Pt = settingRow1.mapToItem(settingGroupCtrl, settingRow1.width * 0.5, settingRow1.height * 0.5)
                tc.mouseMove(settingGroupCtrl, r1Pt.x, r1Pt.y)
                tc.tryCompare(settingGroupCtrl, "_hoveredRow", settingRow1)
                // Snap on entry: hoverYSpring already at row1's y + 2
                tc.verify(Math.abs(pill.y - (settingRow1.y + 2)) < 1.5)

                const r3Pt = settingRow3.mapToItem(settingGroupCtrl, settingRow3.width * 0.5, settingRow3.height * 0.5)
                tc.mouseMove(settingGroupCtrl, r3Pt.x, r3Pt.y)
                tc.tryCompare(settingGroupCtrl, "_hoveredRow", settingRow3)
                tc.tryCompare(settingGroupCtrl, "springRunning", false)
                tc.verify(Math.abs(pill.y - (settingRow3.y + 2)) < 0.5)

                settingRow1ClickedSpy.clear()
                tc.mouseClick(settingRow1)
                tc.compare(settingRow1ClickedSpy.count, 1)
            } finally {
                AU.Theme.reduceMotion = true
                tc.mouseMove(testRoot, 2, 2)
            }
            tc.tryCompare(settingGroupCtrl, "springRunning", false)
        }

        function test_10_dropzone_filter_and_shake() {
            dropFilesSpy.clear()
            dropInvalidSpy.clear()
            dropZoneCtrl.clear()

            // Valid extension commits
            tc.verify(dropZoneCtrl._validateAndCommit(["file:///C:/data/config.json"]))
            tc.compare(dropFilesSpy.count, 1)
            tc.compare(dropZoneCtrl.selectedFiles.length, 1)
            tc.compare(dropZoneCtrl._dropError, false)

            // Disallowed extension rejects & sets error state
            tc.verify(!dropZoneCtrl._validateAndCommit(["file:///C:/data/malware.exe"]))
            tc.compare(dropInvalidSpy.count, 1)
            tc.compare(dropZoneCtrl._dropError, true)

            // Multiple files rejected when multiple === false
            tc.verify(!dropZoneCtrl._validateAndCommit(["file:///a.json", "file:///b.json"]))
            tc.compare(dropInvalidSpy.count, 2)

            // Shake anim runs cleanly under !reduceMotion and settles
            try {
                AU.Theme.reduceMotion = false
                dropZoneCtrl.shake()
                tc.tryCompare(dropZoneCtrl, "springRunning", false)
            } finally {
                AU.Theme.reduceMotion = true
            }
            tc.compare(dropZoneCtrl._shakeX, 0.0)
            dropZoneCtrl.clear()
            tc.compare(dropZoneCtrl._dropError, false)
            tc.compare(dropZoneCtrl.selectedFiles.length, 0)
        }

        function test_11_wave_v72_emptystate_narrow_containment() {
            const origW = emptyStateCtrl.width
            try {
                emptyStateCtrl.width = 180
                tc.waitForRendering(testRoot)
                tc.compare(emptyStateCtrl.clip, true)
                const primaryBtn = tc.findChild(emptyStateCtrl, "emptyStatePrimaryAction")
                const secondaryBtn = tc.findChild(emptyStateCtrl, "emptyStateSecondaryAction")
                tc.verify(primaryBtn !== null && secondaryBtn !== null)
                const p1 = primaryBtn.mapToItem(emptyStateCtrl, 0, 0)
                const p2 = secondaryBtn.mapToItem(emptyStateCtrl, 0, 0)
                tc.verify(p1.x >= -0.5 && p1.x + primaryBtn.width <= emptyStateCtrl.width + 0.5)
                tc.verify(p2.x >= -0.5 && p2.x + secondaryBtn.width <= emptyStateCtrl.width + 0.5)
            } finally {
                emptyStateCtrl.width = origW
            }
        }
    }
}
