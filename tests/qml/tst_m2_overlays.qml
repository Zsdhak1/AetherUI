pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 900
    height: 700

    AU.Divider {
        id: hDivider
        x: 16
        y: 16
        width: 180
    }

    AU.Divider {
        id: vDivider
        x: 210
        y: 16
        height: 40
        orientation: Qt.Vertical
        strong: true
    }

    AU.Divider {
        id: richDivider
        x: 16
        y: 28
        width: 240
        label: "Section"
        iconName: AU.IconName.Bolt
        fadeEdges: true
        tone: AU.Tone.Primary
    }

    AU.Badge {
        id: badgeCtrl
        x: 240
        y: 16
        count: 0
    }

    AU.Button {
        id: tipTarget
        x: 320
        y: 16
        text: "Save"

        AU.Tooltip {
            id: tooltipCtrl
            text: "Save project"
            shortcut: "Ctrl+S"
        }
    }

    AU.Card {
        id: elevatedCard
        x: 16
        y: 64
        width: 180
        height: 72
        variant: AU.CardVariant.Elevated

        AU.Text {
            text: "Elevated"
        }
    }

    AU.Card {
        id: interactiveCard
        x: 210
        y: 64
        width: 180
        height: 72
        variant: AU.CardVariant.Outlined
        interactive: true

        AU.Text {
            text: "Interactive"
        }
    }

    AU.Card {
        id: filledCard
        x: 404
        y: 64
        width: 160
        height: 72
        variant: AU.CardVariant.Filled

        AU.Text {
            text: "Filled"
        }
    }

    AU.FormField {
        id: formFieldCtrl
        x: 16
        y: 152
        width: 240
        label: "Server Port"
        helperText: "Range 1024-65535"
        requiredField: true
        trailingMeta: "TCP"

        AU.TextField {
            id: formInnerField
            width: 240
            text: "8080"
        }
    }

    AU.ToastBanner {
        id: toastCtrl
        x: 280
        y: 152
        width: 400
        title: "Sync Complete"
        message: "All configuration changes were saved."
        tone: AU.Tone.Info
        actionText: "Undo"
        closable: true
    }

    AU.SpinBox {
        id: spinCtrl
        x: 16
        y: 264
        from: 0
        to: 10
        value: 3
        suffix: "ms"
    }

    AU.SpinBox {
        id: richSpin
        x: 16
        y: 408
        width: 180
        from: -10
        to: 10
        stepSize: 2
        value: 0
        prefix: "±"
        suffix: "dB"
        pill: true
        monospace: true
        editable: true
        controlSize: AU.ControlSize.Large
    }

    AU.ComboBox {
        id: comboCtrl
        x: 180
        y: 264
        width: 180
        placeholderText: "Choose item"
        model: ["Alpha", "Beta", "Gamma"]
        currentIndex: -1
    }

    AU.ComboBox {
        id: objComboCtrl
        x: 380
        y: 264
        width: 180
        textRole: "text"
        valueRole: "val"
        model: [
            { text: "One", val: 1 },
            { text: "Two", val: 2 },
            { text: "Three", val: 3 }
        ]
        currentIndex: 0
    }

    AU.ComboBox {
        id: richCombo
        x: 220
        y: 408
        width: 200
        pill: true
        clearable: true
        controlSize: AU.ControlSize.Large
        leadingIcon: AU.IconName.Layers
        placeholderText: "Pick mode"
        model: ["Alpha", "Beta", "Gamma", "Delta"]
        currentIndex: 1
    }

    AU.FormField {
        id: richFormField
        x: 440
        y: 408
        width: 340
        label: "Telemetry Port"
        labelIcon: AU.IconName.Dns
        optionalField: true
        orientation: Qt.Horizontal
        labelWidth: 132
        reserveFooterSpace: true
        helperText: "Default UDP port"

        AU.TextField {
            width: parent.width
            text: "8080"
        }
    }

    AU.DateTimePicker {
        id: dateTimeCtrl
        x: 16
        y: 470
        width: 240
        mode: AU.PickerMode.DateTime
        clearable: true
        year: 2026
        month: 12
        day: 4
        hour: 14
        minute: 30
    }

    AU.DateTimePicker {
        id: dateOnlyCtrl
        x: 276
        y: 470
        width: 180
        mode: AU.PickerMode.Date
        pill: true
        year: 2026
        month: 12
        day: 4
    }

    AU.DateTimePicker {
        id: timeOnlyCtrl
        x: 476
        y: 470
        width: 180
        mode: AU.PickerMode.Time
        showSeconds: true
        use24Hour: false
        hour: 14
        minute: 30
        second: 15
    }

    AU.Button {
        id: menuAnchor
        x: 16
        y: 320
        text: "Menu"
        onClicked: contextMenu.open()
    }

    AU.Menu {
        id: contextMenu
        x: 16
        y: 360

        AU.MenuItem {
            id: cutItem
            text: "Cut"
            iconName: AU.IconName.ContentCut
            shortcutText: "Ctrl+X"
        }

        AU.MenuItem {
            id: pinItem
            text: "Pin"
            checkable: true
            checked: false
        }

        AU.MenuItem {
            id: deleteItem
            text: "Delete"
            iconName: AU.IconName.Delete
            tone: AU.Tone.Danger
        }
    }

    AU.Dialog {
        id: confirmDialog
        title: "Confirm Removal"
        subtitle: "This will permanently remove the selected node."
        iconName: AU.IconName.Warning
        acceptText: "Remove"
        rejectText: "Cancel"
        destructive: true

        AU.Text {
            text: "Proceed with removal?"
            typescale: "bodyMedium"
        }
    }

    Item {
        id: scopedLightCompact
        x: 580
        y: 264
        width: 280
        height: 180
        AU.ThemeScope.colorMode: AU.ThemeMode.Light
        AU.ThemeScope.density: AU.Density.Compact
        AU.ThemeScope.accentSeed: "#0F766E"

        AU.ComboBox {
            id: scopedCombo
            x: 0
            y: 0
            width: 200
            model: ["Light A", "Light B"]
            currentIndex: 0
        }

        AU.SpinBox {
            id: scopedSpin
            x: 0
            y: 44
            from: 1
            to: 99
            value: 5
        }
    }

    SignalSpy {
        id: cardClickSpy
        target: interactiveCard
        signalName: "clicked"
    }

    SignalSpy {
        id: toastActionSpy
        target: toastCtrl
        signalName: "actionTriggered"
    }

    SignalSpy {
        id: toastClosedSpy
        target: toastCtrl
        signalName: "closed"
    }

    SignalSpy {
        id: spinModifiedSpy
        target: spinCtrl
        signalName: "valueModified"
    }

    SignalSpy {
        id: cutTriggeredSpy
        target: cutItem
        signalName: "triggered"
    }

    SignalSpy {
        id: pinTriggeredSpy
        target: pinItem
        signalName: "triggered"
    }

    SignalSpy {
        id: dialogAcceptedSpy
        target: confirmDialog
        signalName: "accepted"
    }

    SignalSpy {
        id: dialogRejectedSpy
        target: confirmDialog
        signalName: "rejected"
    }

    SignalSpy {
        id: dateTimeAcceptedSpy
        target: dateTimeCtrl
        signalName: "accepted"
    }

    SignalSpy {
        id: dateTimeClearedSpy
        target: dateTimeCtrl
        signalName: "cleared"
    }

    TestCase {
        id: tc
        name: "AetherM2Overlays"
        when: windowShown

        function init() {
            AU.Theme.colorMode = AU.ThemeMode.Dark
            AU.Theme.density = AU.Density.Standard
            AU.Theme.contrastLevel = 0.0
            AU.Theme.seedColor = "#2563EB"
            AU.Theme.reduceMotion = true

            badgeCtrl.count = 0
            badgeCtrl.dot = false
            badgeCtrl.showZero = false
            badgeCtrl.text = ""

            interactiveCard.selected = false

            formFieldCtrl.errorText = ""
            formInnerField.invalid = false

            toastCtrl.tone = AU.Tone.Info
            toastCtrl.iconName = AU.IconName.None

            spinCtrl.value = 3
            spinCtrl.invalid = false
            comboCtrl.currentIndex = -1
            comboCtrl.invalid = false
            objComboCtrl.currentIndex = 0
            scopedCombo.currentIndex = 0
            pinItem.checked = false

            if (tooltipCtrl.visible)
                tooltipCtrl.close()
            if (comboCtrl.popup.visible)
                comboCtrl.popup.close()
            if (scopedCombo.popup.visible)
                scopedCombo.popup.close()
            if (contextMenu.visible)
                contextMenu.close()
            if (confirmDialog.visible)
                confirmDialog.close()
            if (dateTimeCtrl.popupOpened)
                dateTimeCtrl.closePopup()
            dateTimeCtrl.setDate(2026, 12, 4)
            dateTimeCtrl.setTime(14, 30, 0)
            dateTimeCtrl.invalid = false

            cardClickSpy.clear()
            toastActionSpy.clear()
            toastClosedSpy.clear()
            spinModifiedSpy.clear()
            cutTriggeredSpy.clear()
            pinTriggeredSpy.clear()
            dialogAcceptedSpy.clear()
            dialogRejectedSpy.clear()
            dateTimeAcceptedSpy.clear()
            dateTimeClearedSpy.clear()
        }

        function test_divider_and_badge() {
            tc.compare(hDivider.orientation, Qt.Horizontal)
            tc.compare(hDivider.implicitWidth, 120)
            tc.compare(hDivider.implicitHeight, AU.Theme.hairline)

            tc.compare(vDivider.orientation, Qt.Vertical)
            tc.compare(vDivider.implicitWidth, AU.Theme.hairline)
            tc.compare(vDivider.implicitHeight, 24)

            tc.verify(!badgeCtrl.visible)
            badgeCtrl.showZero = true
            tc.verify(badgeCtrl.visible)
            tc.compare(badgeCtrl._displayText, "0")

            badgeCtrl.showZero = false
            badgeCtrl.count = 7
            tc.verify(badgeCtrl.visible)
            tc.compare(badgeCtrl._displayText, "7")
            tc.compare(badgeCtrl.implicitHeight, 16)

            badgeCtrl.count = 150
            tc.compare(badgeCtrl._displayText, "99+")

            badgeCtrl.dot = true
            tc.verify(badgeCtrl.visible)
            tc.compare(badgeCtrl.implicitWidth, 6)
            tc.compare(badgeCtrl.implicitHeight, 6)
        }

        function test_divider_variants_and_label() {
            tc.verify(richDivider.implicitHeight > AU.Theme.hairline)
            tc.verify(richDivider.implicitWidth >= 120)

            richDivider.label = ""
            richDivider.iconName = AU.IconName.None
            tc.compare(richDivider.implicitHeight, AU.Theme.hairline)

            richDivider.thickness = 2
            tc.compare(richDivider.implicitHeight, 2)

            richDivider.dashed = true
            richDivider.fadeEdges = false
            tc.verify(richDivider.dashed)

            richDivider.thickness = -1
            richDivider.dashed = false
            richDivider.fadeEdges = true
            richDivider.iconName = AU.IconName.Bolt
            richDivider.label = "Section"
            tc.verify(richDivider.implicitHeight > AU.Theme.hairline)
        }

        function test_tooltip_open_close_and_shortcut() {
            tc.compare(tooltipCtrl.text, "Save project")
            tc.compare(tooltipCtrl.shortcut, "Ctrl+S")
            tc.verify(!tooltipCtrl.visible)

            // At y=16 near the top edge, AlignTop auto-flips to AlignBottom
            tooltipCtrl.open()
            tc.tryCompare(tooltipCtrl, "opened", true)
            tc.verify(tooltipCtrl.visible)
            tc.verify(tooltipCtrl.implicitWidth > 60)
            tc.verify(tooltipCtrl.implicitHeight >= 24)
            tc.verify(tooltipCtrl.background.width >= tooltipCtrl.implicitWidth - 1)
            tc.verify(tooltipCtrl.background.height >= tooltipCtrl.implicitHeight - 1)
            tc.compare(tooltipCtrl._effectivePlacement, Qt.AlignBottom)
            tc.verify(tooltipCtrl.y > 0)

            // With ample top headroom, AlignTop stays above trigger and Rich Bottom flips cleanly
            tooltipCtrl.close()
            tc.tryCompare(tooltipCtrl, "opened", false)
            tipTarget.y = 120
            tooltipCtrl.open()
            tc.tryCompare(tooltipCtrl, "opened", true)
            tc.compare(tooltipCtrl._effectivePlacement, Qt.AlignTop)
            tc.verify(tooltipCtrl.y < 0)

            tooltipCtrl.title = "Save Details"
            tc.verify(tooltipCtrl.rich)
            tooltipCtrl.placement = Qt.AlignBottom
            tc.compare(tooltipCtrl._effectivePlacement, Qt.AlignBottom)
            tc.verify(tooltipCtrl.y > 0)

            tooltipCtrl.title = ""
            tooltipCtrl.placement = Qt.AlignTop
            tipTarget.y = 16

            tooltipCtrl.close()
            tc.tryCompare(tooltipCtrl, "opened", false)
            tc.verify(!tooltipCtrl.visible)
        }

        function test_card_variants_interactive_and_selected() {
            tc.compare(elevatedCard.variant, AU.CardVariant.Elevated)
            tc.compare(elevatedCard._effElev, 1)
            tc.compare(filledCard.variant, AU.CardVariant.Filled)
            tc.compare(filledCard._effElev, 0)
            tc.compare(interactiveCard.variant, AU.CardVariant.Outlined)
            tc.compare(interactiveCard._effElev, 0)

            tc.mouseClick(interactiveCard)
            tc.compare(cardClickSpy.count, 1)

            interactiveCard.selected = true
            tc.compare(interactiveCard._borderWidth, 2)

            interactiveCard.showSelectedIndicator = true
            tc.verify(interactiveCard.selected)
            interactiveCard.elevation = 2
            tc.mousePress(interactiveCard)
            tc.compare(interactiveCard._effElev, 0)
            tc.mouseRelease(interactiveCard)
            interactiveCard.elevation = -1
            interactiveCard.showSelectedIndicator = false
            interactiveCard.selected = false
        }

        function test_formfield_and_toastbanner() {
            tc.compare(formFieldCtrl.label, "Server Port")
            tc.compare(formFieldCtrl.helperText, "Range 1024-65535")
            tc.verify(!formFieldCtrl.hasError)

            formFieldCtrl.errorText = "Port already in use"
            tc.verify(formFieldCtrl.hasError)

            formFieldCtrl.errorText = ""
            tc.verify(!formFieldCtrl.hasError)

            tc.compare(toastCtrl._effectiveIcon, AU.IconName.Info)
            toastCtrl.tone = AU.Tone.Success
            tc.compare(toastCtrl._effectiveIcon, AU.IconName.CheckCircle)
            toastCtrl.tone = AU.Tone.Warning
            tc.compare(toastCtrl._effectiveIcon, AU.IconName.Warning)
            toastCtrl.tone = AU.Tone.Danger
            tc.compare(toastCtrl._effectiveIcon, AU.IconName.Error)

            const kids = toastCtrl.contentItem.children
            tc.verify(kids.length >= 4)
            const actionChild = kids[2]
            const closeChild = kids[3]
            tc.verify(actionChild.visible)
            tc.verify(closeChild.visible)

            tc.mouseClick(actionChild)
            tc.compare(toastActionSpy.count, 1)

            tc.mouseClick(closeChild)
            tc.compare(toastClosedSpy.count, 1)

            toastCtrl.timestamp = "2s ago"
            toastCtrl.compact = true
            toastCtrl.duration = 4000
            tc.verify(toastCtrl.remainingFraction > 0.0)

            toastCtrl.open = false
            tc.verify(!toastCtrl.visible)
            toastCtrl.open = true
            toastCtrl.compact = false
            toastCtrl.duration = 0
            toastCtrl.timestamp = ""
            tc.verify(toastCtrl.visible)

            // Left rubber-band drag should resist and NOT dismiss
            tc.mousePress(toastCtrl, 140, toastCtrl.height * 0.5)
            tc.mouseMove(toastCtrl, 80, toastCtrl.height * 0.5)
            tc.verify(toastCtrl._dragging)
            tc.verify(toastCtrl._swipeX < 0 && toastCtrl._swipeX > -28)
            tc.mouseRelease(toastCtrl, 80, toastCtrl.height * 0.5)
            tc.compare(toastClosedSpy.count, 1)
            tc.verify(toastCtrl.visible)

            // Right swipe past threshold should dismiss and emit closed()
            const prevClosed = toastClosedSpy.count
            tc.mousePress(toastCtrl, 80, toastCtrl.height * 0.5)
            tc.mouseMove(toastCtrl, 140, toastCtrl.height * 0.5)
            tc.verify(toastCtrl._swipeX > 50)
            tc.mouseMove(toastCtrl, 240, toastCtrl.height * 0.5)
            tc.verify(toastCtrl._swipeX > 140)
            tc.mouseRelease(toastCtrl, 240, toastCtrl.height * 0.5)
            tc.compare(toastClosedSpy.count, prevClosed + 1)
            tc.verify(!toastCtrl.visible)

            toastCtrl.open = false
            toastCtrl.open = true
        }

        function test_spinbox_stepping_clamping_and_suffix() {
            tc.compare(spinCtrl.value, 3)
            tc.compare(spinCtrl.suffix, "ms")
            tc.compare(spinCtrl.height, AU.Theme.metrics.controlHeight)

            spinCtrl.increase()
            tc.compare(spinCtrl.value, 4)
            spinCtrl.decrease()
            tc.compare(spinCtrl.value, 3)

            tc.mouseClick(spinCtrl, spinCtrl.width - 8, spinCtrl.height * 0.5)
            tc.compare(spinCtrl.value, 4)
            tc.compare(spinModifiedSpy.count, 1)

            tc.mouseClick(spinCtrl, 8, spinCtrl.height * 0.5)
            tc.compare(spinCtrl.value, 3)
            tc.compare(spinModifiedSpy.count, 2)

            spinCtrl.value = 50
            tc.compare(spinCtrl.value, 10)
            spinCtrl.value = -5
            tc.compare(spinCtrl.value, 0)
        }

        function test_spinbox_focus_expansion_prefix_pill_wheel_and_shake() {
            const bg = tc.findChild(richSpin, "spinBoxBackground")
            const halo = tc.findChild(richSpin, "spinBoxFocusHalo")
            const prefix = tc.findChild(richSpin, "spinBoxPrefix")
            const suffix = tc.findChild(richSpin, "spinBoxSuffix")

            tc.verify(bg !== null && halo !== null && prefix !== null && suffix !== null)
            tc.verify(prefix.visible && suffix.visible)
            tc.verify(richSpin.height > spinCtrl.height)
            tc.verify(Math.abs(bg.radius - bg.height * 0.5) < 0.5)
            tc.compare(bg.border.width, AU.Theme.hairline)
            tc.verify(!richSpin.wheelEnabled)
            tc.verify(halo.opacity < 0.01)
            tc.verify(Math.abs(bg.width - richSpin.width) < 0.1)

            richSpin.value = -10
            tc.verify(!richSpin._downEnabled)
            tc.verify(richSpin._upEnabled)
            richSpin.value = 10
            tc.verify(richSpin._downEnabled)
            tc.verify(!richSpin._upEnabled)
            richSpin.value = 0

            try {
                AU.Theme.reduceMotion = false
                let maxW = bg.width
                richSpin.forceActiveFocus()
                tc.verify(richSpin.wheelEnabled)
                for (let tick = 0; tick < 20; ++tick) {
                    tc.wait(16)
                    if (bg.width > maxW)
                        maxW = bg.width
                    if (!richSpin.springRunning && tick > 6)
                        break
                }
                tc.verify(maxW > richSpin.width + 4.3)
                tc.tryCompare(richSpin, "springRunning", false)
                tc.verify(Math.abs(bg.width - (richSpin.width + 4.0)) < 0.2)
                tc.verify(halo.opacity > 0.9)
            } finally {
                AU.Theme.reduceMotion = true
                comboCtrl.forceActiveFocus()
            }
            tc.tryCompare(richSpin, "springRunning", false)
            tc.verify(Math.abs(bg.width - richSpin.width) < 0.1)
            tc.verify(!richSpin.wheelEnabled)

            richSpin.shake()
            tc.tryCompare(richSpin, "springRunning", false)
        }

        function test_combobox_models_popup_and_scope() {
            tc.compare(comboCtrl.height, AU.Theme.metrics.controlHeight)
            tc.compare(comboCtrl.currentIndex, -1)
            tc.compare(comboCtrl.textAt(0), "Alpha")
            tc.compare(comboCtrl.textAt(2), "Gamma")

            comboCtrl.currentIndex = 1
            tc.compare(comboCtrl.displayText, "Beta")

            comboCtrl.popup.open()
            tc.tryCompare(comboCtrl.popup, "opened", true)
            comboCtrl.popup.close()
            tc.tryCompare(comboCtrl.popup, "opened", false)

            tc.compare(objComboCtrl.textAt(1), "Two")
            objComboCtrl.currentIndex = 1
            tc.compare(objComboCtrl.displayText, "Two")
            tc.compare(objComboCtrl.currentValue, 2)

            tc.compare(scopedCombo.AU.ThemeScope.effectiveDark, false)
            tc.compare(scopedCombo.height, 28)
            tc.compare(scopedSpin.AU.ThemeScope.effectiveDark, false)
            tc.compare(scopedSpin.height, 28)

            scopedCombo.popup.open()
            tc.tryCompare(scopedCombo.popup, "opened", true)
            scopedCombo.popup.close()
            tc.tryCompare(scopedCombo.popup, "opened", false)
        }

        function test_combobox_focus_expansion_morph_clearable_and_shake() {
            const bg = tc.findChild(richCombo, "comboBoxBackground")
            const halo = tc.findChild(richCombo, "comboBoxFocusHalo")
            const clearBtn = tc.findChild(richCombo, "comboClearButton")
            const chevron = tc.findChild(richCombo, "comboChevron")

            tc.verify(bg !== null && halo !== null && clearBtn !== null && chevron !== null)
            tc.verify(richCombo.height > comboCtrl.height)
            tc.verify(Math.abs(bg.radius - bg.height * 0.5) < 0.5)
            tc.compare(bg.border.width, AU.Theme.hairline)
            tc.verify(clearBtn.visible)
            tc.verify(halo.opacity < 0.01)

            tc.mouseClick(clearBtn)
            tc.compare(richCombo.currentIndex, -1)
            tc.tryCompare(richCombo, "springRunning", false)
            tc.verify(!clearBtn.visible)

            richCombo.currentIndex = 2
            tc.tryCompare(richCombo, "springRunning", false)
            tc.verify(clearBtn.visible)

            try {
                AU.Theme.reduceMotion = false
                richCombo.popup.open()
                tc.tryCompare(richCombo.popup, "opened", true)
                tc.wait(45)
                tc.verify(richCombo._popupWP > richCombo._popupHP)

                const clipVp = tc.findChild(richCombo.popup.contentItem, "comboClipViewport")
                const hoverPill = tc.findChild(richCombo.popup.contentItem, "comboHoverPill")
                tc.verify(clipVp !== null && hoverPill !== null)

                tc.tryCompare(richCombo, "springRunning", false)
                tc.verify(bg.width >= richCombo.width + 3.5)
                tc.verify(halo.opacity > 0.9)
                tc.verify(Math.abs(chevron.rotation - 180) < 1.0)
            } finally {
                AU.Theme.reduceMotion = true
                richCombo.popup.close()
                spinCtrl.forceActiveFocus()
            }
            tc.tryCompare(richCombo.popup, "opened", false)
            tc.tryCompare(richCombo, "springRunning", false)
            tc.verify(Math.abs(bg.width - richCombo.width) < 0.1)
            tc.verify(Math.abs(chevron.rotation) < 0.5)

            richCombo.shake()
            tc.tryCompare(richCombo, "springRunning", false)
        }

        function test_menu_and_menuitem() {
            tc.compare(cutItem.shortcutText, "Ctrl+X")
            tc.compare(deleteItem.tone, AU.Tone.Danger)
            tc.verify(pinItem.checkable)
            tc.verify(!pinItem.checked)

            contextMenu.open()
            tc.tryCompare(contextMenu, "opened", true)
            tc.mouseClick(cutItem)
            tc.compare(cutTriggeredSpy.count, 1)
            tc.tryCompare(contextMenu, "opened", false)

            contextMenu.open()
            tc.tryCompare(contextMenu, "opened", true)
            tc.mouseClick(pinItem)
            tc.compare(pinTriggeredSpy.count, 1)
            tc.verify(pinItem.checked)
            tc.tryCompare(contextMenu, "opened", false)
        }

        function test_menu_morph_popup_from_and_hover_pill() {
            tc.verify(contextMenu.morphEnabled)

            // Instant mode check: popupFrom sets anchor morph start dimensions & opens cleanly
            contextMenu.popupFrom(menuAnchor)
            tc.tryCompare(contextMenu, "opened", true)
            tc.verify(contextMenu.morphStartWidth >= 24 && contextMenu.morphStartWidth <= Math.min(menuAnchor.width, 68) + 1)
            tc.verify(contextMenu.morphStartHeight >= 22 && contextMenu.morphStartHeight <= Math.min(menuAnchor.height, 30) + 1)

            const bg = tc.findChild(contextMenu.background, "menuBackground")
            const pill = tc.findChild(contextMenu.contentItem, "menuHoverPill")
            tc.verify(bg !== null && pill !== null)
            tc.verify(Math.abs(bg.height - contextMenu.height) < 1.5)

            // Navigate via keyboard so shared gliding highlight pill lights up
            contextMenu.currentIndex = 0
            tc.tryVerify(function() { return pill.opacity > 0.5 })
            tc.compare(pill.y, cutItem.y)

            contextMenu.close()
            tc.tryCompare(contextMenu, "opened", false)

            // Live non-uniform spring morph check: width expands faster than height via clip-reveal
            AU.Theme.reduceMotion = false
            const clipViewport = tc.findChild(contextMenu.contentItem, "menuClipViewport")
            tc.verify(clipViewport !== null)
            contextMenu.popupFrom(menuAnchor)
            tc.tryCompare(contextMenu, "opened", true)
            tc.wait(45)
            tc.verify(contextMenu._wP > contextMenu._hP)
            tc.tryCompare(contextMenu, "springRunning", false)
            tc.verify(Math.abs(bg.width - contextMenu.width) < 1.5)
            tc.verify(Math.abs(bg.height - contextMenu.height) < 1.5)
            contextMenu.close()
            tc.tryCompare(contextMenu, "opened", false)
            AU.Theme.reduceMotion = true
        }

        function test_dialog_open_accept_reject_and_destructive() {
            tc.verify(confirmDialog.destructive)
            tc.verify(!confirmDialog.dismissOnOutsideClick)
            tc.compare(confirmDialog.title, "Confirm Removal")

            confirmDialog.open()
            tc.tryCompare(confirmDialog, "opened", true)
            tc.verify(confirmDialog.parent !== null && confirmDialog.parent !== testRoot)
            tc.verify(Math.abs(confirmDialog.x - (confirmDialog.parent.width - confirmDialog.width) * 0.5) <= 2)
            tc.verify(Math.abs(confirmDialog.y - (confirmDialog.parent.height - confirmDialog.height) * 0.5) <= 2)
            confirmDialog.shake()
            const acceptBtn = tc.findChild(confirmDialog.footer, "dialogAcceptButton")
            tc.verify(acceptBtn !== null)
            confirmDialog.acceptLoading = true
            tc.verify(!acceptBtn.enabled)
            confirmDialog.acceptLoading = false
            tc.verify(acceptBtn.enabled)
            tc.mouseClick(acceptBtn)
            tc.compare(dialogAcceptedSpy.count, 1)
            tc.tryCompare(confirmDialog, "opened", false)

            confirmDialog.open()
            tc.tryCompare(confirmDialog, "opened", true)
            const rejectBtn = tc.findChild(confirmDialog.footer, "dialogRejectButton")
            tc.verify(rejectBtn !== null)
            tc.mouseClick(rejectBtn)
            tc.compare(dialogRejectedSpy.count, 1)
            tc.tryCompare(confirmDialog, "opened", false)
        }

        function test_formfield_statuses_horizontal_reserve_and_shake() {
            const header = tc.findChild(richFormField, "formFieldHeader")
            const controlHost = tc.findChild(richFormField, "formFieldControlHost")
            const footer = tc.findChild(richFormField, "formFieldFooter")
            const statusIcon = tc.findChild(richFormField, "formFieldStatusIcon")
            const optionalMark = tc.findChild(richFormField, "formFieldOptional")
            const requiredMark = tc.findChild(richFormField, "formFieldRequired")

            tc.verify(header !== null && controlHost !== null && footer !== null && statusIcon !== null)
            tc.verify(optionalMark !== null && requiredMark !== null)
            tc.verify(optionalMark.visible && !requiredMark.visible)
            tc.verify(controlHost.x > header.x)

            richFormField.orientation = Qt.Vertical
            tc.tryVerify(function() { return controlHost.y > header.y })
            richFormField.orientation = Qt.Horizontal
            tc.tryVerify(function() { return controlHost.x > header.x })

            richFormField.requiredField = true
            tc.verify(requiredMark.visible && !optionalMark.visible)

            tc.verify(!richFormField.hasSuccess && !richFormField.hasWarning && !richFormField.hasError)
            tc.verify(!statusIcon.visible)

            richFormField.successText = "Port available"
            tc.verify(richFormField.hasSuccess)
            tc.verify(statusIcon.visible && statusIcon.name === AU.IconName.CheckCircle)

            richFormField.warningText = "Port privileged"
            tc.verify(richFormField.hasWarning && !richFormField.hasSuccess)
            tc.verify(statusIcon.name === AU.IconName.Warning)

            richFormField.errorText = "Port conflict"
            tc.verify(richFormField.hasError && !richFormField.hasWarning)
            tc.verify(statusIcon.name === AU.IconName.Error)
            tc.tryCompare(richFormField, "springRunning", false)

            richFormField.errorText = ""
            tc.verify(richFormField.hasWarning)
            richFormField.warningText = ""
            tc.verify(richFormField.hasSuccess)
            richFormField.successText = ""
            tc.verify(!richFormField.hasSuccess)
            tc.compare(richFormField._footerText, "Default UDP port")

            richFormField.helperText = ""
            tc.verify(footer.visible && footer.height >= 18)

            richFormField.helperText = "Default UDP port"
            richFormField.requiredField = false
            richFormField.shake()
            tc.tryCompare(richFormField, "springRunning", false)
        }

        function test_datetimepicker_modes_formatting_calendar_and_morph() {
            tc.compare(dateTimeCtrl.formattedText, "2026-12-04 14:30")
            tc.compare(dateOnlyCtrl.formattedText, "2026-12-04")
            tc.compare(timeOnlyCtrl.formattedText, "02:30:15 PM")

            dateTimeCtrl.setDate(2024, 2, 29)
            tc.compare(dateTimeCtrl.day, 29)
            dateTimeCtrl.setDate(2025, 2, 31)
            tc.compare(dateTimeCtrl.day, 28)
            dateTimeCtrl.setTime(29, 75, -2)
            tc.compare(dateTimeCtrl.hour, 23)
            tc.compare(dateTimeCtrl.minute, 59)
            tc.compare(dateTimeCtrl.second, 0)

            dateTimeCtrl.setDate(2026, 12, 4)
            dateTimeCtrl.setTime(14, 30, 0)

            const bg = tc.findChild(dateTimeCtrl, "dateTimeBackground")
            const halo = tc.findChild(dateTimeCtrl, "dateTimeFocusHalo")
            const clearBtn = tc.findChild(dateTimeCtrl, "dateTimeClearButton")
            const chevron = tc.findChild(dateTimeCtrl, "dateTimeChevron")
            const dateBg = tc.findChild(dateOnlyCtrl, "dateTimeBackground")

            tc.verify(bg !== null && halo !== null && clearBtn !== null && chevron !== null && dateBg !== null)
            tc.compare(bg.border.width, AU.Theme.hairline)
            tc.verify(Math.abs(dateBg.radius - dateBg.height * 0.5) < 0.5)
            tc.verify(clearBtn.visible)

            tc.mouseClick(clearBtn)
            tc.verify(!dateTimeCtrl.hasValue)
            tc.compare(dateTimeCtrl.formattedText, "")
            tc.compare(dateTimeClearedSpy.count, 1)
            tc.tryCompare(dateTimeCtrl, "springRunning", false)
            tc.verify(!clearBtn.visible)

            dateTimeCtrl.setDate(2026, 12, 4)
            dateTimeCtrl.setTime(14, 30, 0)
            tc.verify(dateTimeCtrl.hasValue)
            tc.tryCompare(dateTimeCtrl, "springRunning", false)
            tc.verify(clearBtn.visible)

            try {
                AU.Theme.reduceMotion = false
                dateTimeCtrl.openPopup()
                tc.tryCompare(dateTimeCtrl, "popupOpened", true)
                tc.wait(45)
                tc.verify(dateTimeCtrl._popupWP > dateTimeCtrl._popupHP)

                const clipVp = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeClipViewport")
                const dayPill = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeSelectedDayPill")
                tc.verify(clipVp !== null && dayPill !== null)

                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.verify(bg.width >= dateTimeCtrl.width + 3.5)
                tc.verify(halo.opacity > 0.9)
                tc.verify(Math.abs(chevron.rotation - 180) < 1.0)
            } finally {
                AU.Theme.reduceMotion = true
                dateTimeCtrl.closePopup()
                spinCtrl.forceActiveFocus()
            }

            tc.tryCompare(dateTimeCtrl, "popupOpened", false)
            tc.tryCompare(dateTimeCtrl, "springRunning", false)
            tc.verify(Math.abs(bg.width - dateTimeCtrl.width) < 0.1)
            tc.verify(Math.abs(chevron.rotation) < 0.5)

            dateTimeCtrl.shake()
            tc.tryCompare(dateTimeCtrl, "springRunning", false)
        }

        function test_datetimepicker_drag_scrub_and_hover_pills() {
            try {
                AU.Theme.reduceMotion = false
                dateTimeCtrl.openPopup()
                tc.tryCompare(dateTimeCtrl, "popupOpened", true)
                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.wait(20)

                const daysArea = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeDaysMouseArea")
                const dayHoverPill = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeDayHoverPill")
                const hourArea = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeHourMouseArea")
                const hourHoverPill = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeHourHoverPill")
                tc.verify(daysArea !== null && dayHoverPill !== null && hourArea !== null && hourHoverPill !== null)

                // Hover over Dec 9 (col 2, row 1 -> x=84, y=50) activates gliding hover pill
                tc.mouseMove(daysArea, 84, 50)
                tc.tryVerify(function() { return dayHoverPill.opacity > 0.5 })
                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.verify(Math.abs(dayHoverPill.x - 68) < 1.5 && Math.abs(dayHoverPill.y - 34) < 1.5)

                // Press-and-drag scrub across Dec 4 -> Dec 10 -> Dec 17
                tc.mousePress(daysArea, 152, 16)
                tc.mouseMove(daysArea, 118, 50)
                tc.compare(dateTimeCtrl.day, 10)
                tc.mouseMove(daysArea, 118, 84)
                tc.compare(dateTimeCtrl.day, 17)
                tc.mouseRelease(daysArea, 118, 84)
                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.compare(dateTimeCtrl.day, 17)

                // Hover over HR column activates gliding hour hover pill
                tc.mouseMove(hourArea, 25, 42)
                tc.tryVerify(function() { return hourHoverPill.opacity > 0.5 })

                // Press-and-drag scrub vertically in HR column
                tc.mousePress(hourArea, 25, 42)
                const pressedHour = dateTimeCtrl.hour
                tc.mouseMove(hourArea, 25, 160)
                tc.verify(dateTimeCtrl.hour > pressedHour)
                tc.mouseRelease(hourArea, 25, 160)
                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.verify(dateTimeCtrl.hour > pressedHour)

                // Month switch directional slide + crossfade settles cleanly to x=0, opacity=1
                const daysHost = tc.findChild(dateTimeCtrl.popup.contentItem, "dateTimeDaysSlideHost")
                tc.verify(daysHost !== null)
                dateTimeCtrl._stepMonth(1)
                tc.verify(daysHost.x > 10.0)
                tc.verify(dateTimeCtrl.springRunning)
                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.verify(Math.abs(daysHost.x) < 0.1)
                tc.verify(Math.abs(daysHost.opacity - 1.0) < 0.05)

                dateTimeCtrl._stepMonth(-1)
                tc.verify(daysHost.x < -10.0)
                tc.tryCompare(dateTimeCtrl, "springRunning", false)
                tc.verify(Math.abs(daysHost.x) < 0.1)
            } finally {
                AU.Theme.reduceMotion = true
                dateTimeCtrl.closePopup()
                spinCtrl.forceActiveFocus()
            }

            tc.tryCompare(dateTimeCtrl, "popupOpened", false)
            tc.tryCompare(dateTimeCtrl, "springRunning", false)
        }

        function test_wave_v72_combobox_multiselect_chip_budget() {
            const clearBtn = tc.findChild(richCombo, "comboClearButton")
            const chipsRow = tc.findChild(richCombo, "comboMultiChips")
            tc.verify(clearBtn !== null && chipsRow !== null)

            const origMulti = richCombo.multiSelect
            const origSel = richCombo.selectedIndices
            try {
                richCombo.multiSelect = true
                richCombo.selectedIndices = [0, 1, 2, 3]
                tc.tryVerify(function() { return clearBtn.visible && chipsRow.visible })
                tc.waitForRendering(testRoot)
                tc.compare(chipsRow.clip, true)
                const chipsEdge = chipsRow.mapToItem(richCombo, chipsRow.width, 0).x
                tc.verify(chipsEdge <= clearBtn.x + 1.0)
                tc.verify(chipsEdge <= richCombo.width - richCombo.rightPadding + 1.0)
            } finally {
                richCombo.multiSelect = origMulti
                richCombo.selectedIndices = origSel
            }
        }
    }
}
