pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 1100
    height: 760

    AU.Button {
        id: focusSink
        x: 16
        y: 680
        text: "Focus Sink"
    }

    AU.TextArea {
        id: textAreaCtrl
        x: 16
        y: 16
        width: 260
        autoResize: true
        minLines: 2
        maxLines: 5
        maximumLength: 10
        showCounter: true
        placeholderText: "Notes..."
    }

    AU.DoubleSpinBox {
        id: dspinCtrl
        x: 300
        y: 16
        width: 190
        from: 0.0
        to: 1000.0
        stepSize: 0.1
        decimals: 2
        value: 0.1
        prefix: "X"
        suffix: "u"
        allowExpressions: true
        scrubbable: true
    }

    Item {
        id: lightCompactScope
        x: 16
        y: 220
        width: 220
        height: 48
        AU.ThemeScope.colorMode: AU.ThemeMode.Light
        AU.ThemeScope.density: AU.Density.Compact

        AU.Button {
            id: scopedPopoverAnchor
            text: "Anchor"
        }

        AU.Popover {
            id: testPopover
            target: scopedPopoverAnchor
            width: 200

            AU.Text {
                text: "Popover Body"
            }
        }

        AU.Popconfirm {
            id: testPopconfirm
            target: scopedPopoverAnchor
            title: "Confirm Action?"
            description: "Proceed safely."
        }
    }

    AU.InlineAlert {
        id: alertCtrl
        x: 16
        y: 290
        width: 340
        tone: AU.Tone.Warning
        title: "Notice"
        message: "Details"
        actionText: "Fix"
        closable: true
    }

    AU.Expander {
        id: standaloneExp
        x: 380
        y: 220
        width: 260
        title: "Standalone"
        subtitle: "Details"

        AU.Text {
            width: 220
            text: "Body line 1\nBody line 2"
        }
    }

    AU.Accordion {
        id: accCtrl
        x: 660
        y: 220
        width: 260
        exclusive: true

        AU.Expander {
            id: accA
            expanded: true
            title: "Panel A"
            AU.Text { text: "Content A" }
        }

        AU.Expander {
            id: accB
            expanded: false
            title: "Panel B"
            AU.Text { text: "Content B" }
        }
    }

    AU.TitleBar {
        id: titleBarCtrl
        x: 16
        y: 440
        width: 440
        title: "Studio"
        macOsTrafficLightInset: false
        leadingContent: Component {
            AU.Tag {
                objectName: "tbLeadTag"
                text: "L"
            }
        }
        centerContent: Component {
            AU.TextField {
                objectName: "tbCenterField"
                width: 140
            }
        }
        trailingContent: Component {
            AU.Button {
                objectName: "tbTrailBtn"
                text: "R"
                controlSize: AU.ControlSize.Small
            }
        }
    }

    AU.Window {
        id: testWin
        visible: false
        frameless: true
        showTitleBar: true
        title: "Virtual Window"
        overlayHostComponent: Component {
            AU.OverlayHost {}
        }
    }

    AU.Menu {
        id: enhMenu
        AU.MenuSectionHeader {
            id: enhMenuHeader
            text: "Group"
        }
        AU.MenuItem {
            text: "First"
        }
        AU.MenuSeparator {
            id: enhMenuSep
        }
        AU.MenuItem {
            text: "Second"
        }
    }

    AU.Text {
        id: copyTextCtrl
        x: 16
        y: 500
        width: 180
        text: "192.168.1.1"
        selectable: true
        copyable: true
    }

    AU.ComboBox {
        id: comboEnhCtrl
        x: 220
        y: 500
        width: 200
        searchable: true
        multiSelect: true
        model: ["Alpha", "Beta", "Gamma"]
    }

    AU.DataTable {
        id: tableEnhCtrl
        x: 480
        y: 440
        width: 460
        height: 200
        selectionMode: AU.TableSelectionMode.MultiRow
        columns: [
            { key: "name", title: "Name", fill: true },
            { key: "role", title: "Role", width: 120 }
        ]
        rows: [
            { name: "node-alpha", role: "Driver" },
            { name: "node-beta", role: "Sensor" },
            { name: "node-gamma", role: "Bridge" }
        ]
    }

    AU.ToastManager {
        id: toastMgr
        anchors.fill: parent
        maxVisible: 4
    }

    SignalSpy { id: textEditedSpy; target: textAreaCtrl; signalName: "textEdited" }
    SignalSpy { id: dspinModifiedSpy; target: dspinCtrl; signalName: "valueModified" }
    SignalSpy { id: popConfirmedSpy; target: testPopconfirm; signalName: "confirmed" }
    SignalSpy { id: popCancelledSpy; target: testPopconfirm; signalName: "cancelled" }
    SignalSpy { id: toastDismissedSpy; target: toastMgr; signalName: "toastDismissed" }
    SignalSpy { id: alertActionSpy; target: alertCtrl; signalName: "actionTriggered" }
    SignalSpy { id: textCopiedSpy; target: copyTextCtrl; signalName: "copied" }
    SignalSpy { id: comboSelectionSpy; target: comboEnhCtrl; signalName: "selectionChanged" }

    TestCase {
        id: tc
        name: "P0ControlsTests"
        when: windowShown

        function initTestCase() {
            AU.Theme.reduceMotion = true
            AU.Theme.colorMode = AU.ThemeMode.Dark
            AU.Theme.density = AU.Density.Standard
        }

        function test_textarea_editing_autoresize_ime_and_shake() {
            const bg = tc.findChild(textAreaCtrl, "textAreaBackground")
            const edit = tc.findChild(textAreaCtrl, "textAreaEdit")
            tc.verify(bg !== null && edit !== null)
            tc.compare(bg.border.width, AU.Theme.hairline)

            textEditedSpy.clear()
            textAreaCtrl.text = "ab"
            tc.compare(textEditedSpy.count, 0)
            tc.compare(textAreaCtrl.text, "ab")

            edit.forceActiveFocus()
            edit.cursorPosition = edit.length
            tc.keyClick(Qt.Key_C)
            tc.compare(textAreaCtrl.text, "abc")
            tc.compare(textEditedSpy.count, 1)

            // maximumLength: 10 enforced when !inputMethodComposing
            tc.verify(!edit.inputMethodComposing)
            for (let i = 0; i < 10; ++i)
                tc.keyClick(Qt.Key_1)
            tc.compare(textAreaCtrl.length, 10)
            tc.compare(textAreaCtrl.text.length, 10)

            // autoResize grows height with additional lines
            textAreaCtrl.maximumLength = -1
            textAreaCtrl.text = "L1"
            tc.tryCompare(textAreaCtrl, "springRunning", false)
            const compactH = textAreaCtrl.height
            textAreaCtrl.text = "L1\nL2\nL3\nL4"
            tc.tryCompare(textAreaCtrl, "springRunning", false)
            tc.verify(textAreaCtrl.height > compactH)

            try {
                AU.Theme.reduceMotion = false
                focusSink.forceActiveFocus()
                tc.tryCompare(textAreaCtrl, "springRunning", false)
                edit.forceActiveFocus()
                tc.tryCompare(textAreaCtrl, "springRunning", false)
                tc.verify(bg.width >= textAreaCtrl.width + 3.5)
                textAreaCtrl.shake()
                tc.tryCompare(textAreaCtrl, "springRunning", false)
            } finally {
                AU.Theme.reduceMotion = true
                focusSink.forceActiveFocus()
            }
            tc.tryCompare(textAreaCtrl, "springRunning", false)
            tc.verify(Math.abs(bg.width - textAreaCtrl.width) < 0.2)
        }

        function test_doublespinbox_precision_expressions_scrub_and_focus() {
            const bg = tc.findChild(dspinCtrl, "doubleSpinBoxBackground")
            const input = tc.findChild(dspinCtrl, "doubleSpinBoxInput")
            const prefixScrub = tc.findChild(dspinCtrl, "doubleSpinBoxPrefixScrubArea")
            tc.verify(bg !== null && input !== null && prefixScrub !== null)
            tc.compare(bg.border.width, AU.Theme.hairline)

            dspinCtrl.value = 0.1
            dspinCtrl.increase()
            dspinCtrl.increase()
            tc.verify(Math.abs(dspinCtrl.value - 0.3) < 1e-9)
            tc.compare(dspinCtrl.displayText, "0.30")

            // Expression evaluation: 1920/2 -> 960.0
            input.forceActiveFocus()
            input.text = "1920/2"
            tc.keyClick(Qt.Key_Return)
            tc.compare(dspinCtrl.value, 960.0)

            // Boundary clamp & wrap
            dspinCtrl.value = 1000.0
            dspinCtrl.increase()
            tc.compare(dspinCtrl.value, 1000.0)
            dspinCtrl.wrap = true
            dspinCtrl.increase()
            tc.compare(dspinCtrl.value, 0.0)
            dspinCtrl.wrap = false

            // Horizontal drag scrub on prefix
            dspinModifiedSpy.clear()
            const beforeScrub = dspinCtrl.value
            const cx = prefixScrub.width * 0.5
            const cy = prefixScrub.height * 0.5
            tc.mousePress(prefixScrub, cx, cy, Qt.LeftButton)
            tc.mouseMove(prefixScrub, cx + 28, cy)
            tc.mouseRelease(prefixScrub, cx + 28, cy, Qt.LeftButton)
            tc.verify(dspinCtrl.value > beforeScrub)
            tc.verify(dspinModifiedSpy.count >= 1)

            try {
                AU.Theme.reduceMotion = false
                focusSink.forceActiveFocus()
                tc.tryCompare(dspinCtrl, "springRunning", false)
                input.forceActiveFocus()
                tc.tryCompare(dspinCtrl, "springRunning", false)
                tc.verify(bg.width >= dspinCtrl.width + 3.5)
            } finally {
                AU.Theme.reduceMotion = true
                focusSink.forceActiveFocus()
            }
            tc.tryCompare(dspinCtrl, "springRunning", false)
            tc.verify(Math.abs(bg.width - dspinCtrl.width) < 0.2)
        }

        function test_popover_and_popconfirm_morph_and_themescope_sync() {
            try {
                AU.Theme.reduceMotion = false
                testPopover.openFor(scopedPopoverAnchor)
                tc.tryCompare(testPopover, "opened", true)
                tc.compare(testPopover.AU.ThemeScope.effectiveDark, false)
                tc.compare(testPopover.AU.ThemeScope.density, AU.Density.Compact)
                tc.wait(35)
                tc.verify(testPopover._wP > testPopover._hP)
                tc.tryCompare(testPopover, "springRunning", false)
            } finally {
                AU.Theme.reduceMotion = true
                testPopover.close()
            }
            tc.tryCompare(testPopover, "opened", false)
            tc.tryCompare(testPopover, "springRunning", false)

            popConfirmedSpy.clear()
            popCancelledSpy.clear()
            testPopconfirm.openFor(scopedPopoverAnchor)
            tc.tryCompare(testPopconfirm, "opened", true)
            const popObj = tc.findChild(testPopconfirm, "popconfirmPopover")
            tc.verify(popObj !== null)
            tc.compare(popObj.AU.ThemeScope.effectiveDark, false)
            const okBtn = tc.findChild(popObj.contentItem, "popconfirmConfirmButton")
            tc.verify(okBtn !== null)
            tc.mouseClick(okBtn)
            tc.compare(popConfirmedSpy.count, 1)
            tc.tryCompare(testPopconfirm, "opened", false)

            testPopconfirm.openFor(scopedPopoverAnchor)
            tc.tryCompare(testPopconfirm, "opened", true)
            const cancelBtn = tc.findChild(popObj.contentItem, "popconfirmCancelButton")
            tc.verify(cancelBtn !== null)
            tc.mouseClick(cancelBtn)
            tc.compare(popCancelledSpy.count, 1)
            tc.tryCompare(testPopconfirm, "opened", false)
        }

        function test_toastmanager_stack_dedupe_and_dismiss() {
            toastMgr.clearAll()
            toastDismissedSpy.clear()

            const t1 = toastMgr.info("One", "First", 0)
            const t2 = toastMgr.warning("Two", "Second", 0)
            const t3 = toastMgr.show("Three", "Deduped", AU.Tone.Danger, 0, "Act", "dup-key")
            tc.compare(toastMgr.count, 3)

            const t3b = toastMgr.show("Three", "Deduped again", AU.Tone.Danger, 0, "Act", "dup-key")
            tc.compare(t3b, t3)
            tc.compare(toastMgr.count, 3)

            tc.verify(toastMgr.dismiss(t2))
            tc.compare(toastMgr.count, 2)
            tc.compare(toastDismissedSpy.count, 1)

            tc.verify(t1 > 0)
            toastMgr.clearAll()
            tc.compare(toastMgr.count, 0)
        }

        function test_inlinealert_collapse_and_actions() {
            alertCtrl.open = true
            tc.tryCompare(alertCtrl, "springRunning", false)
            tc.verify(alertCtrl.visible)
            const initialH = alertCtrl.height
            tc.verify(initialH >= 48)

            const actionBtn = tc.findChild(alertCtrl, "inlineAlertActionButton")
            tc.verify(actionBtn !== null)
            alertActionSpy.clear()
            tc.mouseClick(actionBtn)
            tc.compare(alertActionSpy.count, 1)

            alertCtrl.open = false
            tc.tryCompare(alertCtrl, "springRunning", false)
            tc.verify(alertCtrl.height < 1.0)
            tc.verify(!alertCtrl.visible)

            alertCtrl.open = true
            tc.tryCompare(alertCtrl, "springRunning", false)
            tc.verify(alertCtrl.visible)
            tc.verify(alertCtrl.height >= 48)
        }

        function test_expander_and_accordion_exclusivity() {
            const header = tc.findChild(standaloneExp, "expanderHeader")
            const body = tc.findChild(standaloneExp, "expanderBody")
            tc.verify(header !== null && body !== null)
            tc.verify(!standaloneExp.expanded)
            tc.verify(!body.visible)

            tc.mouseClick(header)
            tc.verify(standaloneExp.expanded)
            tc.tryCompare(standaloneExp, "springRunning", false)
            tc.tryVerify(function() { return body.visible && body.height > 10 })

            tc.mouseClick(header)
            tc.verify(!standaloneExp.expanded)
            tc.tryCompare(standaloneExp, "springRunning", false)
            tc.tryVerify(function() { return !body.visible })

            tc.verify(accA.expanded && !accB.expanded)
            const accBHeader = tc.findChild(accB, "expanderHeader")
            tc.verify(accBHeader !== null)
            tc.mouseClick(accBHeader)
            tc.verify(accB.expanded)
            tc.verify(!accA.expanded)
            tc.tryCompare(accA, "springRunning", false)
            tc.tryCompare(accB, "springRunning", false)
        }

        function test_titlebar_and_window_slots() {
            const leadTag = tc.findChild(titleBarCtrl, "tbLeadTag")
            const centerField = tc.findChild(titleBarCtrl, "tbCenterField")
            const trailBtn = tc.findChild(titleBarCtrl, "tbTrailBtn")
            tc.verify(leadTag !== null && centerField !== null && trailBtn !== null)

            titleBarCtrl.registerInteractiveItem(centerField)
            tc.compare(titleBarCtrl._interactiveItems.length, 1)
            const centerPt = centerField.mapToItem(titleBarCtrl, centerField.width * 0.5, centerField.height * 0.5)
            tc.verify(titleBarCtrl._isPointInInteractive(centerPt))
            titleBarCtrl.unregisterInteractiveItem(centerField)
            tc.compare(titleBarCtrl._interactiveItems.length, 0)

            tc.verify(testWin.chrome !== null)
            tc.verify(testWin.titleBarItem !== null)
            tc.verify(testWin.overlayHost !== null)
            tc.verify(testWin.overlayHost.toastManager !== null)

            const maxBtn = tc.findChild(testWin.titleBarItem, "titleBarMaximizeButton")
            tc.verify(maxBtn !== null)
            tc.compare(maxBtn.glyphKind, "maximize")

            tc.verify(tc.findChild(testWin, "windowResizeTopLeft") !== null)
            tc.verify(tc.findChild(testWin, "windowResizeTopRight") !== null)
            tc.verify(tc.findChild(testWin, "windowResizeBottomLeft") !== null)
            tc.verify(tc.findChild(testWin, "windowResizeBottomRight") !== null)
        }

        function test_p0_enhancements_menu_text_combo_datatable() {
            const hdrTxt = tc.findChild(enhMenuHeader, "menuSectionHeaderText")
            const sepLine = tc.findChild(enhMenuSep, "menuSeparatorLine")
            tc.verify(hdrTxt !== null && sepLine !== null)
            enhMenu.open()
            tc.tryCompare(enhMenu, "opened", true)
            enhMenu.close()
            tc.tryCompare(enhMenu, "opened", false)

            const copyBtn = tc.findChild(copyTextCtrl, "textCopyButton")
            const selEdit = tc.findChild(copyTextCtrl, "textSelectableEdit")
            tc.verify(copyBtn !== null && selEdit !== null)
            textCopiedSpy.clear()
            tc.mouseClick(copyBtn)
            tc.compare(textCopiedSpy.count, 1)

            comboEnhCtrl._searchQuery = "bet"
            tc.verify(!comboEnhCtrl.rowMatchesQuery(0))
            tc.verify(comboEnhCtrl.rowMatchesQuery(1))
            comboEnhCtrl._searchQuery = ""

            comboSelectionSpy.clear()
            comboEnhCtrl.toggleIndex(0)
            comboEnhCtrl.toggleIndex(2)
            tc.compare(comboSelectionSpy.count, 2)
            tc.compare(comboEnhCtrl.selectedIndices, [0, 2])
            tc.compare(comboEnhCtrl.selectedTexts, ["Alpha", "Gamma"])

            tc.compare(tableEnhCtrl._rowCount(), 3)
            tableEnhCtrl.filterText = "beta"
            tc.compare(tableEnhCtrl._rowCount(), 1)
            tableEnhCtrl.filterText = ""
            tc.compare(tableEnhCtrl._rowCount(), 3)

            tableEnhCtrl.selectAll()
            tc.compare(tableEnhCtrl.selectedRows.length, 3)
            tableEnhCtrl.toggleRowSelection(1)
            tc.compare(tableEnhCtrl.selectedRows.length, 2)
            tableEnhCtrl.clearSelection()
            tc.compare(tableEnhCtrl.selectedRows.length, 0)
        }
    }
}
