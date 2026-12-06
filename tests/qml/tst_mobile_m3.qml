pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 900
    height: 700

    AU.BottomSheet {
        id: sheetCtrl
        title: "Details"
        subtitle: "Sheet subtitle"
        detent: AU.BottomSheetDetent.Half
        peekRatio: 0.30
        halfRatio: 0.55
        fullRatio: 0.88
        showCloseButton: true

        AU.Text {
            text: "Sheet Body Content"
        }
    }

    AU.ActionSheet {
        id: actionSheetCtrl
        title: "Select Action"
        message: "Pick an option"
        actions: [
            { id: "copy", label: "Copy Item", icon: AU.IconName.ContentCopy },
            { id: "remove", label: "Remove", icon: AU.IconName.Delete, destructive: true }
        ]
    }

    SignalSpy {
        id: actionTriggeredSpy
        target: actionSheetCtrl
        signalName: "actionTriggered"
    }

    SignalSpy {
        id: actionCanceledSpy
        target: actionSheetCtrl
        signalName: "canceled"
    }

    AU.Fab {
        id: smallFab
        x: 16
        y: 16
        fabSize: AU.FabSize.Small
        iconName: AU.IconName.Edit
    }

    AU.Fab {
        id: stdFab
        x: 72
        y: 16
        fabSize: AU.FabSize.Standard
        iconName: AU.IconName.Add
    }

    AU.Fab {
        id: largeFab
        x: 144
        y: 16
        fabSize: AU.FabSize.Large
        iconName: AU.IconName.Layers
    }

    AU.ExtendedFab {
        id: extFab
        x: 16
        y: 130
        iconName: AU.IconName.Edit
        text: "New Entry"
        expanded: true
    }

    AU.FabMenu {
        id: fabMenuCtrl
        x: 680
        y: 520
        actions: [
            { id: "first", label: "First Action", icon: AU.IconName.Add },
            { id: "second", label: "Second Action", icon: AU.IconName.Edit }
        ]
    }

    SignalSpy {
        id: fabMenuActionSpy
        target: fabMenuCtrl
        signalName: "actionTriggered"
    }

    AU.Button {
        id: menuAnchorBtn
        x: 20
        y: 220
        text: "Anchor"

        AU.Tooltip {
            id: probeTooltip
            text: "Helper hint"
        }
    }

    AU.Menu {
        id: mobileAdaptMenu
        adaptToMobileSheet: true
        AU.MenuItem { text: "Option A" }
        AU.MenuItem { text: "Option B" }
    }

    AU.SplitView {
        id: splitTouchProbe
        x: 20
        y: 300
        width: 300
        height: 120
        Item { implicitWidth: 140 }
        Item { implicitWidth: 140 }
    }

    TestCase {
        name: "MobileM3Tests"
        when: windowShown

        function cleanup() {
            AU.Theme.reduceMotion = true
            AU.Theme.resetResponsiveSimulation()
            AU.Theme.density = AU.Density.Standard
            AU.Haptics.enabled = true
            AU.Haptics.resetCounters()

            sheetCtrl.close()
            sheetCtrl.detent = AU.BottomSheetDetent.Half
            actionSheetCtrl.close()
            mobileAdaptMenu.close()
            probeTooltip.close()

            fabMenuCtrl.expanded = false
            extFab.expanded = true
            actionTriggeredSpy.clear()
            actionCanceledSpy.clear()
            fabMenuActionSpy.clear()
            waitForRendering(testRoot)
        }

        function test_bottom_sheet_detents_drag_and_dismiss() {
            AU.Theme.reduceMotion = true
            sheetCtrl.detent = AU.BottomSheetDetent.Half
            sheetCtrl.open()
            tryCompare(sheetCtrl, "opened", true)
            const hHalf = sheetCtrl.sheetHeight

            sheetCtrl.detent = AU.BottomSheetDetent.Full
            tryVerify(function() { return sheetCtrl.sheetHeight > hHalf + 50 })

            sheetCtrl.detent = AU.BottomSheetDetent.Peek
            tryVerify(function() { return sheetCtrl.sheetHeight < hHalf - 50 })

            // Drag handle down > 90px past peek dismiss threshold
            const handle = findChild(sheetCtrl.contentItem, "bottomSheetDragHandle")
            verify(handle !== null && handle.visible)
            mousePress(handle, handle.width * 0.5, handle.height * 0.5)
            mouseMove(handle, handle.width * 0.5, handle.height * 0.5 + 110)
            mouseRelease(handle, handle.width * 0.5, handle.height * 0.5 + 110)
            tryCompare(sheetCtrl, "opened", false)

            // Re-open and close via close button
            sheetCtrl.detent = AU.BottomSheetDetent.Half
            sheetCtrl.open()
            tryCompare(sheetCtrl, "opened", true)
            const closeBtn = findChild(sheetCtrl.contentItem, "bottomSheetCloseButton")
            verify(closeBtn !== null)
            mouseClick(closeBtn)
            tryCompare(sheetCtrl, "opened", false)
        }

        function test_action_sheet_actions_and_cancel() {
            AU.Theme.reduceMotion = true
            actionSheetCtrl.open()
            tryCompare(actionSheetCtrl, "opened", true)

            const item0 = findChild(actionSheetCtrl.contentItem, "actionSheetItem_0")
            const item1 = findChild(actionSheetCtrl.contentItem, "actionSheetItem_1")
            verify(item0 !== null && item1 !== null)
            mouseClick(item0)
            tryCompare(actionSheetCtrl, "opened", false)
            compare(actionTriggeredSpy.count, 1)
            compare(actionTriggeredSpy.signalArguments[0][1], "copy")

            // Slide-to-scrub from item 0 to item 1 triggers item 1
            actionSheetCtrl.open()
            tryCompare(actionSheetCtrl, "opened", true)
            mousePress(item0, item0.width * 0.5, item0.height * 0.5)
            mouseMove(item1, item1.width * 0.5, item1.height * 0.5)
            mouseRelease(item1, item1.width * 0.5, item1.height * 0.5)
            tryCompare(actionSheetCtrl, "opened", false)
            compare(actionTriggeredSpy.count, 2)
            compare(actionTriggeredSpy.signalArguments[1][1], "remove")

            // Keyboard Down + Return triggers first enabled item
            mouseMove(testRoot, 2, 2)
            actionSheetCtrl.open()
            tryCompare(actionSheetCtrl, "opened", true)
            tryCompare(actionSheetCtrl.contentItem, "activeFocus", true)
            keyClick(Qt.Key_Down)
            keyClick(Qt.Key_Return)
            tryCompare(actionSheetCtrl, "opened", false)
            compare(actionTriggeredSpy.count, 3)
            compare(actionTriggeredSpy.signalArguments[2][1], "copy")

            // Detached cancel button closes and emits canceled
            actionSheetCtrl.open()
            tryCompare(actionSheetCtrl, "opened", true)
            const cancelBtn = findChild(actionSheetCtrl.contentItem, "actionSheetCancelButton")
            verify(cancelBtn !== null)
            mouseClick(cancelBtn)
            tryCompare(actionSheetCtrl, "opened", false)
            compare(actionCanceledSpy.count, 1)
        }

        function test_fab_extended_fab_and_fab_menu() {
            AU.Theme.reduceMotion = true
            compare(smallFab.width, 40)
            compare(stdFab.width, 56)
            compare(largeFab.width, 96)

            const wideExtW = extFab.implicitWidth
            verify(wideExtW > 80)
            extFab.expanded = false
            tryCompare(extFab, "implicitWidth", 56)
            extFab.expanded = true
            tryCompare(extFab, "implicitWidth", wideExtW)

            const trigger = findChild(fabMenuCtrl, "fabMenuTrigger")
            verify(trigger !== null)
            mouseClick(trigger)
            verify(fabMenuCtrl.expanded)

            const menuItem0 = findChild(fabMenuCtrl, "fabMenuItem_0")
            verify(menuItem0 !== null && menuItem0.visible)
            mouseClick(menuItem0)
            verify(!fabMenuCtrl.expanded)
            compare(fabMenuActionSpy.count, 1)
            compare(fabMenuActionSpy.signalArguments[0][1], "first")
        }

        function test_menu_mobile_sheet_tooltip_and_splitview_touch() {
            AU.Theme.reduceMotion = true
            AU.Theme.inputModality = AU.InputModality.Touch

            mobileAdaptMenu.popupFrom(menuAnchorBtn)
            tryCompare(mobileAdaptMenu, "opened", true)
            compare(mobileAdaptMenu.morphOrigin, Item.Bottom)
            mobileAdaptMenu.close()
            tryCompare(mobileAdaptMenu, "opened", false)

            probeTooltip.showTemporarily(450)
            tryCompare(probeTooltip, "opened", true)
            tryCompare(probeTooltip, "opened", false, 1200)

            const handle = findChild(splitTouchProbe, "splitHandle")
            verify(handle !== null)
            verify(handle.implicitWidth >= 28)

            AU.Theme.inputModality = AU.InputModality.Mouse
            compare(handle.implicitWidth, 10)
        }

        function test_action_sheet_upward_pull_and_bottom_sheet_rebound() {
            AU.Theme.reduceMotion = false

            actionSheetCtrl.open()
            tryCompare(actionSheetCtrl, "opened", true)
            tryVerify(function() { return !actionSheetCtrl.springRunning }, 1500)

            const dragHandle = findChild(actionSheetCtrl.contentItem, "actionSheetDragHandle")
            verify(dragHandle !== null)

            // Upward pull triggers bounded rubber-band offset and springs smoothly back to 0.0
            mousePress(dragHandle, dragHandle.width * 0.5, dragHandle.height * 0.5)
            mouseMove(dragHandle, dragHandle.width * 0.5, dragHandle.height * 0.5 - 120)
            verify(actionSheetCtrl.dragOffsetY < -8.0 && actionSheetCtrl.dragOffsetY > -34.0)
            mouseRelease(dragHandle, dragHandle.width * 0.5, dragHandle.height * 0.5 - 120)
            verify(actionSheetCtrl.opened)
            tryVerify(function() {
                return Math.abs(actionSheetCtrl.dragOffsetY) < 0.5 && !actionSheetCtrl.springRunning
            }, 1500)

            // Short slow downward pull (below dismiss threshold) springs back to 0.0
            mousePress(dragHandle, dragHandle.width * 0.5, dragHandle.height * 0.5)
            mouseMove(dragHandle, dragHandle.width * 0.5, dragHandle.height * 0.5 + 28)
            wait(280)
            verify(actionSheetCtrl.dragOffsetY > 15.0)
            mouseRelease(dragHandle, dragHandle.width * 0.5, dragHandle.height * 0.5 + 28)
            verify(actionSheetCtrl.opened)
            tryVerify(function() {
                return Math.abs(actionSheetCtrl.dragOffsetY) < 0.5 && !actionSheetCtrl.springRunning
            }, 1500)

            actionSheetCtrl.close()
            tryCompare(actionSheetCtrl, "opened", false, 1000)

            // BottomSheet over-pull above Full detent rebounds cleanly back to Full
            sheetCtrl.detent = AU.BottomSheetDetent.Full
            sheetCtrl.open()
            tryCompare(sheetCtrl, "opened", true)
            tryVerify(function() { return !sheetCtrl.springRunning }, 1500)
            const fullH = sheetCtrl.sheetHeight

            const sheetHandle = findChild(sheetCtrl.contentItem, "bottomSheetDragHandle")
            verify(sheetHandle !== null)
            mousePress(sheetHandle, sheetHandle.width * 0.5, sheetHandle.height * 0.5)
            mouseMove(sheetHandle, sheetHandle.width * 0.5, sheetHandle.height * 0.5 - 120)
            verify(sheetCtrl.sheetHeight > fullH + 5)
            mouseRelease(sheetHandle, sheetHandle.width * 0.5, sheetHandle.height * 0.5 - 120)
            verify(sheetCtrl.opened)
            tryVerify(function() {
                return Math.abs(sheetCtrl.sheetHeight - fullH) <= 2 && !sheetCtrl.springRunning
            }, 1500)
        }
    }
}
