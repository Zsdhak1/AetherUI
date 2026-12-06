pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 800
    height: 600

    AU.Button {
        id: actionBtn
        x: 16
        y: 16
        text: "Primary Action"
        variant: AU.ButtonVariant.Filled
        tone: AU.Tone.Primary
    }

    AU.Button {
        id: checkableBtn
        x: 16
        y: 60
        text: "Toggle"
        checkable: true
        variant: AU.ButtonVariant.Tonal
        tone: AU.Tone.Info
    }

    AU.Button {
        id: variantToneBtn
        x: 16
        y: 104
        text: "Variant Probe"
    }

    AU.IconButton {
        id: iconToggleBtn
        x: 200
        y: 16
        iconName: AU.IconName.Star
        checkedIconName: AU.IconName.Favorite
        checkable: true
    }

    AU.CheckBox {
        id: twoStateCheck
        x: 200
        y: 60
        text: "Accept"
    }

    AU.CheckBox {
        id: triStateCheck
        x: 200
        y: 96
        text: "Partial"
        tristate: true
    }

    Row {
        id: radioGroupRow
        x: 200
        y: 136
        spacing: 12

        AU.RadioButton {
            id: radioA
            text: "Option A"
            checked: true
        }

        AU.RadioButton {
            id: radioB
            text: "Option B"
        }
    }

    AU.Switch {
        id: switchCtrl
        x: 16
        y: 180
        text: "Enable Sync"
        tone: AU.Tone.Success
    }

    AU.Slider {
        id: sliderCtrl
        x: 16
        y: 232
        width: 220
        from: 0
        to: 100
        stepSize: 10
        value: 20
        showTicks: true
        showValueBubble: true
        valueDecimals: 0
        tone: AU.Tone.Primary
    }

    AU.TextField {
        id: plainField
        x: 16
        y: 280
        width: 240
        placeholderText: "Type here"
        clearable: true
    }

    AU.TextField {
        id: passwordField
        x: 16
        y: 328
        width: 260
        leadingIcon: AU.IconName.Lock
        trailingIcon: AU.IconName.Check
        clearable: true
        passwordToggle: true
        text: "secret"
    }

    AU.SegmentedControl {
        id: segCtrl
        x: 16
        y: 380
        width: 300
        model: ["Overview", "Metrics", "Logs"]
        currentIndex: 0
    }

    AU.SegmentedControl {
        id: segObjCtrl
        x: 16
        y: 426
        width: 260
        model: [
            { label: "Home", icon: AU.IconName.Home },
            { label: "Settings", icon: AU.IconName.Settings }
        ]
        currentIndex: 0
    }

    AU.Tag {
        id: checkableTag
        x: 340
        y: 16
        text: "Filter"
        checkable: true
        tone: AU.Tone.Primary
    }

    AU.Tag {
        id: closableTag
        x: 340
        y: 56
        text: "Removable"
        closable: true
        tone: AU.Tone.Warning
    }

    AU.Tag {
        id: richTag
        x: 340
        y: 484
        text: "Live Node"
        tone: AU.Tone.Info
        controlSize: AU.ControlSize.Large
        pill: true
        dot: true
        clickable: true
    }

    AU.Tag {
        id: smallTag
        x: 470
        y: 488
        text: "v2"
        controlSize: AU.ControlSize.Small
    }

    AU.TextField {
        id: richField
        x: 340
        y: 540
        width: 240
        leadingIcon: AU.IconName.Search
        prefixText: "wss://"
        suffixText: "ms"
        pill: true
        clearable: true
        maximumLength: 20
        showCounter: true
        controlSize: AU.ControlSize.Large
    }

    AU.ProgressBar {
        id: progressCtrl
        x: 340
        y: 104
        width: 180
        from: 0
        to: 100
        value: 50
    }

    AU.ProgressBar {
        id: indetProgressCtrl
        x: 340
        y: 124
        width: 180
        indeterminate: true
        visible: true
    }

    AU.BusyIndicator {
        id: busyCtrl
        x: 340
        y: 150
        running: true
        visible: true
    }

    AU.CheckBox {
        id: richCheck
        x: 540
        y: 16
        width: 240
        text: "Arm Actuators"
        description: "Sync bus clock"
        invalid: true
        controlSize: AU.ControlSize.Large
    }

    AU.RadioButton {
        id: richRadio
        x: 540
        y: 96
        width: 240
        text: "Safe Telemetry"
        description: "Balanced mode"
        invalid: true
        controlSize: AU.ControlSize.Small
    }

    AU.Switch {
        id: richSwitch
        x: 540
        y: 160
        text: "Hardware Lock"
        description: "Lock telemetry bus"
        showIcons: true
        controlSize: AU.ControlSize.Large
    }

    AU.Switch {
        id: smallSwitch
        x: 540
        y: 224
        text: "Compact Toggle"
        controlSize: AU.ControlSize.Small
    }

    AU.Slider {
        id: bipolarSlider
        x: 16
        y: 492
        width: 220
        from: -50
        to: 50
        value: 25
        centered: true
        valueSuffix: "°"
        resetOnDoubleClick: true
        defaultValue: 0
        alwaysShowBubble: true
    }

    Item {
        id: nestedLightCompactScope
        x: 340
        y: 220
        width: 420
        height: 240
        AU.ThemeScope.colorMode: AU.ThemeMode.Light
        AU.ThemeScope.density: AU.Density.Compact
        AU.ThemeScope.accentSeed: "#0F766E"

        AU.Button {
            id: scopedBtn
            x: 0
            y: 0
            text: "Compact"
        }

        AU.Switch {
            id: scopedSwitch
            x: 0
            y: 40
            text: "Compact Switch"
        }

        AU.TextField {
            id: scopedField
            x: 0
            y: 80
            width: 180
            placeholderText: "Compact Field"
        }

        AU.Tag {
            id: scopedTag
            x: 0
            y: 120
            text: "Compact Tag"
        }
    }

    SignalSpy {
        id: btnClickSpy
        target: actionBtn
        signalName: "clicked"
    }

    SignalSpy {
        id: segActivatedSpy
        target: segCtrl
        signalName: "activated"
    }

    SignalSpy {
        id: tagClosedSpy
        target: closableTag
        signalName: "closed"
    }

    SignalSpy {
        id: richTagClickedSpy
        target: richTag
        signalName: "clicked"
    }

    TestCase {
        id: tc
        name: "AetherM1Controls"
        when: windowShown

        function init() {
            AU.Theme.colorMode = AU.ThemeMode.Dark
            AU.Theme.density = AU.Density.Standard
            AU.Theme.contrastLevel = 0.0
            AU.Theme.seedColor = "#2563EB"
            AU.Theme.reduceMotion = true

            actionBtn.loading = false
            checkableBtn.checked = false
            iconToggleBtn.checked = false
            twoStateCheck.checked = false
            triStateCheck.checkState = Qt.Unchecked
            radioA.checked = true
            switchCtrl.checked = false
            sliderCtrl.value = 20
            plainField.text = ""
            plainField.invalid = false
            richField.text = ""
            passwordField.text = "secret"
            passwordField._passwordRevealed = false
            segCtrl.currentIndex = 0
            segObjCtrl.currentIndex = 0
            checkableTag.checked = false
            tagClosedSpy.clear()
            richTagClickedSpy.clear()
            progressCtrl.value = 50
            indetProgressCtrl.visible = true
            busyCtrl.visible = true
            richCheck.checked = false
            richCheck.invalid = true
            richRadio.checked = false
            richRadio.invalid = true
            richSwitch.checked = false
            richSwitch.loading = false
            smallSwitch.checked = false
            bipolarSlider.value = 25

            btnClickSpy.clear()
            segActivatedSpy.clear()
            tagClosedSpy.clear()
        }

        function test_button_variants_tones_and_loading() {
            tc.mouseClick(actionBtn)
            tc.compare(btnClickSpy.count, 1)

            tc.mouseClick(checkableBtn)
            tc.verify(checkableBtn.checked)
            tc.mouseClick(checkableBtn)
            tc.verify(!checkableBtn.checked)

            const idleWidth = actionBtn.width
            actionBtn.loading = true
            tc.compare(actionBtn.width, idleWidth)
            tc.mouseClick(actionBtn)
            tc.compare(btnClickSpy.count, 1)

            const variants = [
                AU.ButtonVariant.Filled,
                AU.ButtonVariant.Tonal,
                AU.ButtonVariant.Outlined,
                AU.ButtonVariant.Text,
                AU.ButtonVariant.Elevated
            ]
            const tones = [
                AU.Tone.Neutral,
                AU.Tone.Primary,
                AU.Tone.Info,
                AU.Tone.Success,
                AU.Tone.Warning,
                AU.Tone.Danger
            ]
            for (let vi = 0; vi < variants.length; ++vi) {
                variantToneBtn.variant = variants[vi]
                for (let ti = 0; ti < tones.length; ++ti) {
                    variantToneBtn.tone = tones[ti]
                    tc.verify(variantToneBtn.implicitWidth > 0)
                    tc.verify(variantToneBtn.implicitHeight > 0)
                }
            }
        }

        function test_iconbutton_toggle() {
            tc.compare(iconToggleBtn.iconName, AU.IconName.Star)
            tc.compare(iconToggleBtn.checkedIconName, AU.IconName.Favorite)
            tc.verify(!iconToggleBtn.checked)
            tc.mouseClick(iconToggleBtn)
            tc.verify(iconToggleBtn.checked)
            tc.mouseClick(iconToggleBtn)
            tc.verify(!iconToggleBtn.checked)
        }

        function test_checkbox_and_radiobutton() {
            tc.verify(!twoStateCheck.checked)
            tc.mouseClick(twoStateCheck)
            tc.verify(twoStateCheck.checked)
            tc.compare(twoStateCheck.checkState, Qt.Checked)
            tc.mouseClick(twoStateCheck)
            tc.verify(!twoStateCheck.checked)

            tc.compare(triStateCheck.checkState, Qt.Unchecked)
            tc.mouseClick(triStateCheck)
            tc.compare(triStateCheck.checkState, Qt.PartiallyChecked)
            tc.mouseClick(triStateCheck)
            tc.compare(triStateCheck.checkState, Qt.Checked)
            tc.mouseClick(triStateCheck)
            tc.compare(triStateCheck.checkState, Qt.Unchecked)

            tc.verify(radioA.checked)
            tc.verify(!radioB.checked)
            tc.mouseClick(radioB)
            tc.verify(!radioA.checked)
            tc.verify(radioB.checked)
        }

        function test_checkbox_and_radiobutton_description_invalid_and_sizes() {
            const checkDesc = tc.findChild(richCheck, "checkBoxDescription")
            const radioDesc = tc.findChild(richRadio, "radioDescription")
            const checkInd = tc.findChild(richCheck, "checkBoxIndicator")
            const radioInd = tc.findChild(richRadio, "radioIndicator")

            tc.verify(checkDesc !== null && checkDesc.visible)
            tc.verify(radioDesc !== null && radioDesc.visible)
            tc.verify(richCheck.implicitHeight > twoStateCheck.implicitHeight)
            tc.verify(richRadio.implicitHeight > radioA.implicitHeight)

            tc.verify(checkInd !== null && checkInd.width === 20)
            tc.verify(radioInd !== null && radioInd.width === 16)
            tc.compare(richCheck._boxBorder, richCheck.AU.ThemeScope.colors.danger)
            tc.compare(richRadio._circleBorder, richRadio.AU.ThemeScope.colors.danger)

            tc.mouseClick(richCheck)
            tc.verify(richCheck.checked)
            tc.tryCompare(richCheck, "springRunning", false)

            tc.mouseClick(richRadio)
            tc.verify(richRadio.checked)
            tc.tryCompare(richRadio, "springRunning", false)

            const stdInd = tc.findChild(radioA, "radioIndicator")
            const stdDot = tc.findChild(radioA, "radioInnerDot")
            const smallDot = tc.findChild(richRadio, "radioInnerDot")
            tc.verify(stdInd !== null && stdDot !== null && smallDot !== null)
            tc.compare(stdInd.width, 18)
            tc.compare(stdDot.width, 8)
            tc.compare(smallDot.width, 6)
            tc.verify(Math.abs((stdDot.x + stdDot.width * 0.5) - stdInd.width * 0.5) < 0.01)
            tc.verify(Math.abs((stdDot.y + stdDot.height * 0.5) - stdInd.height * 0.5) < 0.01)
            tc.verify(Math.abs((smallDot.x + smallDot.width * 0.5) - radioInd.width * 0.5) < 0.01)
            tc.verify(Math.abs((smallDot.y + smallDot.height * 0.5) - radioInd.height * 0.5) < 0.01)
        }

        function test_switch_toggle_and_reduce_motion_snap() {
            const thumb = tc.findChild(switchCtrl, "switchThumb")
            tc.verify(thumb !== null)
            const offX = thumb.x
            tc.verify(!switchCtrl.checked)

            tc.mouseClick(switchCtrl)
            tc.verify(switchCtrl.checked)
            tc.compare(switchCtrl.visualPosition, 1.0)
            tc.verify(thumb.x > offX)

            tc.mouseClick(switchCtrl)
            tc.verify(!switchCtrl.checked)
            tc.compare(switchCtrl.visualPosition, 0.0)
            tc.compare(thumb.x, offX)
        }

        function test_switch_icons_description_sizes_and_loading() {
            const thumbIcon = tc.findChild(richSwitch, "switchThumbIcon")
            const spinner = tc.findChild(richSwitch, "switchLoadingSpinner")
            const desc = tc.findChild(richSwitch, "switchDescription")
            const largeTrack = tc.findChild(richSwitch, "switchTrack")
            const smallTrack = tc.findChild(smallSwitch, "switchTrack")

            tc.verify(thumbIcon !== null && thumbIcon.visible)
            tc.verify(spinner !== null && !spinner.visible)
            tc.verify(desc !== null && desc.visible)
            tc.verify(richSwitch.implicitHeight > switchCtrl.implicitHeight)
            tc.verify(richSwitch.implicitWidth > 120)
            tc.verify(largeTrack !== null && largeTrack.width === 52 && largeTrack.height === 28)
            tc.verify(smallTrack !== null && smallTrack.width === 36 && smallTrack.height === 20)

            richSwitch.loading = true
            tc.verify(spinner.visible)
            tc.verify(!thumbIcon.visible)
            tc.mouseClick(richSwitch)
            tc.verify(!richSwitch.checked)

            richSwitch.loading = false
            tc.verify(thumbIcon.visible)

            // Static press-and-hold blooms thumb outside the track height
            const largeThumb = tc.findChild(richSwitch, "switchThumb")
            tc.verify(largeThumb !== null)
            tc.mousePress(richSwitch, 20, richSwitch.height * 0.5)
            tc.tryVerify(function() {
                return largeThumb.grabScaleY * largeThumb.height > largeTrack.height + 2.0
            })
            tc.mouseRelease(richSwitch, 20, richSwitch.height * 0.5)
            tc.verify(richSwitch.checked)
            tc.tryCompare(richSwitch, "springRunning", false)
            tc.verify(Math.abs(largeThumb.grabScaleY - 1.0) < 0.02)
        }

        function test_slider_value_and_keyboard_stepping() {
            tc.compare(sliderCtrl.value, 20)
            tc.compare(sliderCtrl.snapMode, 1) // T.Slider.SnapAlways for stepSize > 0
            tc.compare(bipolarSlider.snapMode, 0) // T.Slider.NoSnap for continuous
            sliderCtrl.value = 150
            tc.compare(sliderCtrl.value, 100)
            sliderCtrl.value = 30

            const trackSpan = sliderCtrl.width - 18
            tc.mouseClick(sliderCtrl, 9 + 0.43 * trackSpan, sliderCtrl.height * 0.5)
            tc.compare(sliderCtrl.value, 40)
            tc.mouseClick(sliderCtrl, 9 + 0.67 * trackSpan, sliderCtrl.height * 0.5)
            tc.compare(sliderCtrl.value, 70)
            sliderCtrl.value = 30

            sliderCtrl.forceActiveFocus(Qt.TabFocusReason)
            tc.verify(sliderCtrl.visualFocus)
            tc.keyClick(Qt.Key_Right)
            tc.compare(sliderCtrl.value, 40)
            tc.keyClick(Qt.Key_Left)
            tc.compare(sliderCtrl.value, 30)
        }

        function test_slider_bipolar_bloom_bubble_keys_and_reset() {
            const track = tc.findChild(bipolarSlider, "sliderTrack")
            const fill = tc.findChild(bipolarSlider, "sliderActiveFill")
            const thumb = tc.findChild(bipolarSlider, "sliderThumb")
            const bubble = tc.findChild(bipolarSlider, "sliderValueBubble")
            const bubbleTxt = tc.findChild(bipolarSlider, "sliderValueBubbleText")

            tc.verify(track !== null && fill !== null && thumb !== null)
            tc.verify(bubble !== null && bubble.visible)
            tc.verify(bubbleTxt !== null)

            tc.tryCompare(bipolarSlider, "springRunning", false)
            tc.verify(Math.abs(fill.x - track.width * 0.5) < 2.0)

            bipolarSlider.value = -25
            tc.tryCompare(bipolarSlider, "springRunning", false)
            tc.verify(fill.x < track.width * 0.4)
            tc.compare(bubbleTxt.text, "-25°")

            const thumbCenter = thumb.mapToItem(bipolarSlider, thumb.width * 0.5, thumb.height * 0.5)
            tc.mouseMove(bipolarSlider, thumbCenter.x, thumbCenter.y)
            tc.mousePress(bipolarSlider, thumbCenter.x, thumbCenter.y)
            tc.tryVerify(function() { return thumb.pressScale > 1.15 })
            tc.mouseRelease(bipolarSlider, thumbCenter.x, thumbCenter.y)
            tc.tryCompare(bipolarSlider, "springRunning", false)
            tc.verify(thumb.pressScale < 1.15)

            tc.wait(420)
            tc.mouseDoubleClickSequence(bipolarSlider, thumbCenter.x, thumbCenter.y)
            tc.compare(bipolarSlider.value, 0)
            tc.mouseMove(testRoot, 2, 2)
            tc.tryCompare(bipolarSlider, "hovered", false)
            tc.tryCompare(bipolarSlider, "springRunning", false)
            tc.tryVerify(function() { return Math.abs(thumb.pressScale - 1.0) < 0.02 })

            bipolarSlider.forceActiveFocus(Qt.TabFocusReason)
            tc.keyClick(Qt.Key_Home)
            tc.compare(bipolarSlider.value, -50)
            tc.keyClick(Qt.Key_End)
            tc.compare(bipolarSlider.value, 50)
            tc.tryCompare(bipolarSlider, "springRunning", false)
        }

        function test_textfield_typing_clear_password_invalid_and_padding() {
            plainField.forceActiveFocus()
            tc.keyClick(Qt.Key_A)
            tc.keyClick(Qt.Key_B)
            tc.compare(plainField.text, "ab")

            const clearBtn = tc.findChild(plainField, "clearButton")
            tc.verify(clearBtn !== null)
            tc.verify(clearBtn.visible)
            tc.mouseClick(clearBtn)
            tc.compare(plainField.text, "")

            plainField.invalid = true
            tc.verify(plainField.invalid)

            tc.compare(passwordField.echoMode, TextInput.Password)
            const pwBtn = tc.findChild(passwordField, "passwordToggleButton")
            tc.verify(pwBtn !== null)
            tc.mouseClick(pwBtn)
            tc.compare(passwordField.echoMode, TextInput.Normal)
            tc.mouseClick(pwBtn)
            tc.compare(passwordField.echoMode, TextInput.Password)

            tc.verify(passwordField.leftPadding > AU.Theme.metrics.formPaddingH)
            tc.verify(passwordField.rightPadding > AU.Theme.metrics.formPaddingH + 40)
        }

        function test_textfield_prefix_suffix_counter_pill_escape_and_shake() {
            const bg = tc.findChild(richField, "textFieldBackground")
            const halo = tc.findChild(richField, "textFieldFocusHalo")
            const prefix = tc.findChild(richField, "textFieldPrefix")
            const suffix = tc.findChild(richField, "textFieldSuffix")
            const counter = tc.findChild(richField, "textFieldCounter")

            tc.verify(bg !== null && halo !== null && prefix !== null && suffix !== null && counter !== null)
            tc.verify(richField.height > plainField.height)
            tc.verify(Math.abs(bg.radius - bg.height * 0.5) < 0.5)
            tc.verify(prefix.visible && suffix.visible && counter.visible)
            tc.compare(counter.text, "0/20")
            tc.verify(richField.leftPadding > passwordField.leftPadding)
            tc.verify(Math.abs(bg.width - richField.width) < 0.1)
            tc.verify(Math.abs(bg.height - richField.height) < 0.1)
            tc.compare(bg.border.width, AU.Theme.hairline)
            tc.verify(halo.opacity < 0.01)

            richField.forceActiveFocus()
            tc.tryCompare(richField, "springRunning", false)
            tc.verify(bg.width >= richField.width + 3.5)
            tc.verify(bg.height >= richField.height + 3.5)
            tc.verify(halo.opacity > 0.9)
            tc.compare(bg.border.width, AU.Theme.hairline)
            tc.keyClick(Qt.Key_H)
            tc.keyClick(Qt.Key_I)
            tc.compare(richField.text, "hi")
            tc.compare(counter.text, "2/20")

            tc.keyClick(Qt.Key_Escape)
            tc.compare(richField.text, "")
            tc.compare(counter.text, "0/20")

            richField.shake()
            tc.tryCompare(richField, "springRunning", false)

            plainField.forceActiveFocus()
            tc.tryCompare(richField, "springRunning", false)
            tc.verify(Math.abs(bg.width - richField.width) < 0.1)
            tc.verify(Math.abs(bg.height - richField.height) < 0.1)
            tc.verify(halo.opacity < 0.01)

            try {
                AU.Theme.reduceMotion = false
                let maxW = bg.width
                richField.forceActiveFocus()
                for (let tick = 0; tick < 20; ++tick) {
                    tc.wait(16)
                    if (bg.width > maxW)
                        maxW = bg.width
                    if (!richField.springRunning && tick > 6)
                        break
                }
                tc.verify(maxW > richField.width + 4.3)
                tc.tryCompare(richField, "springRunning", false)
                tc.verify(Math.abs(bg.width - (richField.width + 4.0)) < 0.2)
            } finally {
                AU.Theme.reduceMotion = true
                plainField.forceActiveFocus()
            }
            tc.tryCompare(richField, "springRunning", false)
            tc.verify(Math.abs(bg.width - richField.width) < 0.1)
        }

        function test_segmented_control_pointer_keyboard_and_snap() {
            const capsule = tc.findChild(segCtrl, "segmentedCapsule")
            tc.verify(capsule !== null)
            const initialX = capsule.x

            tc.mouseClick(segCtrl, segCtrl.width * 0.5, segCtrl.height * 0.5)
            tc.compare(segCtrl.currentIndex, 1)
            tc.compare(segActivatedSpy.count, 1)
            tc.verify(capsule.x > initialX)

            segCtrl.forceActiveFocus(Qt.TabFocusReason)
            tc.verify(segCtrl.visualFocus)
            tc.keyClick(Qt.Key_Right)
            tc.compare(segCtrl.currentIndex, 2)
            tc.keyClick(Qt.Key_Left)
            tc.compare(segCtrl.currentIndex, 1)
            tc.keyClick(Qt.Key_Home)
            tc.compare(segCtrl.currentIndex, 0)
            tc.compare(capsule.x, initialX)
            tc.keyClick(Qt.Key_End)
            tc.compare(segCtrl.currentIndex, 2)

            tc.mouseClick(segObjCtrl, segObjCtrl.width * 0.75, segObjCtrl.height * 0.5)
            tc.compare(segObjCtrl.currentIndex, 1)
        }

        function test_tag_progressbar_and_busyindicator() {
            tc.verify(!checkableTag.checked)
            tc.mouseClick(checkableTag)
            tc.verify(checkableTag.checked)

            tc.mouseClick(closableTag, closableTag.width - 12, closableTag.height * 0.5)
            tc.compare(tagClosedSpy.count, 1)

            tc.compare(progressCtrl.visualPosition, 0.5)
            progressCtrl.value = 200
            tc.compare(progressCtrl.visualPosition, 1.0)
            progressCtrl.value = -25
            tc.compare(progressCtrl.visualPosition, 0.0)

            progressCtrl.wavy = true
            tc.verify(progressCtrl.implicitHeight > progressCtrl.trackHeight)
            progressCtrl.showStopIndicator = false
            progressCtrl.wavy = false
            progressCtrl.showStopIndicator = true
            indetProgressCtrl.wavy = true
            indetProgressCtrl.wavy = false

            indetProgressCtrl.visible = false
            tc.verify(!indetProgressCtrl.visible)
            indetProgressCtrl.visible = true
            tc.verify(indetProgressCtrl.visible)

            tc.verify(busyCtrl.running)
            busyCtrl.visible = false
            tc.verify(!busyCtrl.visible)
            busyCtrl.visible = true
            tc.verify(busyCtrl.visible)

            busyCtrl.indeterminate = false
            busyCtrl.value = 0.75
            tc.compare(busyCtrl.visualPosition, 0.75)
            busyCtrl.wavy = true
            busyCtrl.morphing = true
            busyCtrl.contained = true
            busyCtrl.morphing = false
            busyCtrl.contained = false
            busyCtrl.wavy = false
            busyCtrl.indeterminate = true
        }

        function test_tag_sizes_pill_dot_checkmark_and_keyboard() {
            const checkSlot = tc.findChild(checkableTag, "tagCheckSlot")
            const richDot = tc.findChild(richTag, "tagDot")
            const richBg = tc.findChild(richTag, "tagBackground")

            tc.verify(checkSlot !== null && !checkSlot.visible)
            tc.mouseClick(checkableTag)
            tc.verify(checkableTag.checked)
            tc.tryVerify(function() { return checkSlot.visible && checkSlot.width > 0 })

            checkableTag.forceActiveFocus(Qt.TabFocusReason)
            tc.keyClick(Qt.Key_Space)
            tc.verify(!checkableTag.checked)
            tc.tryVerify(function() { return !checkSlot.visible })

            tc.keyClick(Qt.Key_Return)
            tc.verify(checkableTag.checked)
            tc.tryVerify(function() { return checkSlot.visible })

            closableTag.forceActiveFocus(Qt.TabFocusReason)
            tc.keyClick(Qt.Key_Delete)
            tc.compare(tagClosedSpy.count, 1)

            tc.verify(richDot !== null && richDot.visible)
            tc.verify(richBg !== null && Math.abs(richBg.radius - richBg.height * 0.5) < 0.5)
            tc.verify(richTag.height > checkableTag.height)
            tc.verify(smallTag.height < checkableTag.height)

            tc.mouseClick(richTag)
            tc.compare(richTagClickedSpy.count, 1)
            tc.tryCompare(richTag, "springRunning", false)
        }

        function test_themescope_nested_light_compact_override() {
            tc.compare(nestedLightCompactScope.AU.ThemeScope.effectiveDark, false)
            tc.compare(nestedLightCompactScope.AU.ThemeScope.metrics.controlHeight, 28)

            tc.compare(scopedBtn.AU.ThemeScope.effectiveDark, false)
            tc.compare(scopedBtn.AU.ThemeScope.metrics.controlHeight, 28)
            tc.compare(scopedBtn.height, 28)
            tc.verify(scopedBtn.AU.ThemeScope.colors !== AU.Theme.colors)

            tc.compare(scopedSwitch.AU.ThemeScope.effectiveDark, false)
            tc.compare(scopedSwitch.AU.ThemeScope.metrics.controlHeight, 28)

            tc.compare(scopedField.AU.ThemeScope.effectiveDark, false)
            tc.compare(scopedField.AU.ThemeScope.metrics.controlHeight, 28)
            tc.compare(scopedField.height, 28)

            tc.compare(scopedTag.AU.ThemeScope.effectiveDark, false)
            tc.compare(scopedTag.AU.ThemeScope.metrics.controlHeight, 28)
        }

        function test_wave_v72_segmented_exit_does_not_jump_to_zero() {
            try {
                AU.Theme.reduceMotion = false
                segCtrl.currentIndex = 0
                tc.waitForRendering(testRoot)

                // Hover rightmost segment (index 2)
                tc.mouseMove(segCtrl, segCtrl.width - 16, segCtrl.height * 0.5)
                tc.tryCompare(segCtrl, "_hoveredIndex", 2)
                tc.compare(segCtrl._hoverTargetIndex, 2)

                // Move pointer off SegmentedControl: target index stays at 2 during fade-out
                tc.mouseMove(testRoot, 2, 2)
                tc.tryCompare(segCtrl, "_hoveredIndex", -1)
                tc.compare(segCtrl._hoverTargetIndex, 2)
            } finally {
                tc.mouseMove(testRoot, 2, 2)
                AU.Theme.reduceMotion = true
            }
        }
    }
}
