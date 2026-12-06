pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 900
    height: 700

    AU.PullToRefresh {
        id: ptrCtrl
        x: 20
        y: 20
        width: 280
        height: 200
        target: ptrFlick

        ListView {
            id: ptrFlick
            anchors.fill: parent
            boundsBehavior: Flickable.DragAndOvershootBounds
            model: ["Row 0", "Row 1", "Row 2", "Row 3"]
            delegate: Item {
                width: ptrFlick.width
                height: 40
            }
        }
    }

    SignalSpy {
        id: ptrSpy
        target: ptrCtrl
        signalName: "refreshRequested"
    }

    AU.SwipeListItem {
        id: swipeCtrl
        x: 20
        y: 240
        width: 340
        title: "Sample Entry"
        subtitle: "Swipe test item"
        leadingActions: [
            { id: "pin", label: "Pin", icon: AU.IconName.PushPin, tone: AU.Tone.Primary }
        ]
        trailingActions: [
            { id: "archive", label: "Archive", icon: AU.IconName.Folder, tone: AU.Tone.Info },
            { id: "delete", label: "Delete", icon: AU.IconName.Delete, tone: AU.Tone.Danger }
        ]
    }

    SignalSpy {
        id: swipeActionSpy
        target: swipeCtrl
        signalName: "actionTriggered"
    }

    SignalSpy {
        id: swipeClickSpy
        target: swipeCtrl
        signalName: "clicked"
    }

    AU.WheelPicker {
        id: wheelCtrl
        x: 380
        y: 20
        width: 140
        label: "Preset"
        model: ["Alpha", "Beta", "Gamma", "Delta"]
        currentIndex: 0
    }

    SignalSpy {
        id: wheelSpy
        target: wheelCtrl
        signalName: "activated"
    }

    AU.Carousel {
        id: carouselCtrl
        x: 540
        y: 20
        width: 320
        height: 200
        model: [
            { title: "Slide 1", subtitle: "First card" },
            { title: "Slide 2", subtitle: "Second card" },
            { title: "Slide 3", subtitle: "Third card" },
            { title: "Slide 4", subtitle: "Fourth card" }
        ]
    }

    SignalSpy {
        id: carouselSpy
        target: carouselCtrl
        signalName: "pageChanged"
    }

    AU.PageIndicator {
        id: standaloneIndicator
        x: 540
        y: 240
        count: 4
        currentIndex: 0
    }

    SignalSpy {
        id: indicatorSpy
        target: standaloneIndicator
        signalName: "pageSelected"
    }

    AU.PinchZoomView {
        id: zoomCtrl
        x: 380
        y: 280
        width: 340
        height: 220

        Rectangle {
            anchors.centerIn: parent
            width: 120
            height: 80
            radius: 12
            color: AU.ThemeScope.colors.primaryContainer
        }
    }

    SignalSpy {
        id: zoomSpy
        target: zoomCtrl
        signalName: "zoomScaleChanged"
    }

    AU.ResponsiveGrid {
        id: respGridCtrl
        x: 20
        y: 520
        width: 720
        compactColumns: 1
        mediumColumns: 2
        expandedColumns: 2
        largeColumns: 3
        extraLargeColumns: 4

        Rectangle { Layout.fillWidth: true; implicitHeight: 24 }
        Rectangle { Layout.fillWidth: true; implicitHeight: 24 }
        Rectangle { Layout.fillWidth: true; implicitHeight: 24 }
    }

    AU.ListDetailPane {
        id: listDetailCtrl
        x: 380
        y: 520
        width: 480
        height: 160
        detailTitle: "Detail View"
        listContent: Item { AU.Text { text: "List Pane" } }
        detailContent: Item { AU.Text { text: "Detail Content" } }
    }

    SignalSpy {
        id: listDetailBackSpy
        target: listDetailCtrl
        signalName: "backRequested"
    }

    TestCase {
        name: "MobileM4Tests"
        when: windowShown

        function cleanup() {
            AU.Theme.reduceMotion = true
            AU.Theme.resetResponsiveSimulation()
            AU.Theme.density = AU.Density.Standard
            AU.Haptics.enabled = true
            AU.Haptics.resetCounters()

            ptrCtrl.finishRefresh()
            ptrFlick.contentY = 0
            swipeCtrl.closeActions()
            wheelCtrl.selectIndex(0)
            carouselCtrl.goTo(0)
            standaloneIndicator.currentIndex = 0
            zoomCtrl.resetZoom()

            ptrSpy.clear()
            swipeActionSpy.clear()
            swipeClickSpy.clear()
            wheelSpy.clear()
            carouselSpy.clear()
            indicatorSpy.clear()
            waitForRendering(testRoot)
        }

        function test_pull_to_refresh_trigger_and_finish() {
            AU.Theme.reduceMotion = true
            verify(!ptrCtrl.refreshing)
            compare(ptrCtrl.pullProgress, 0.0)

            ptrFlick.contentY = -80
            compare(ptrCtrl.pullProgress, 1.0)
            verify(ptrCtrl.armed)

            ptrCtrl.triggerRefresh()
            verify(ptrCtrl.refreshing)
            compare(ptrSpy.count, 1)

            ptrCtrl.finishRefresh()
            verify(!ptrCtrl.refreshing)
            ptrFlick.contentY = 0

            // Direct downward drag straight from top (contentY === 0) without scrolling up first
            compare(ptrFlick.contentY, 0.0)
            mousePress(ptrCtrl, ptrCtrl.width * 0.5, 40)
            mouseMove(ptrCtrl, ptrCtrl.width * 0.5, 56)
            mouseMove(ptrCtrl, ptrCtrl.width * 0.5, 190)
            verify(ptrCtrl.pullProgress >= 1.0)
            verify(ptrCtrl.armed)
            mouseRelease(ptrCtrl, ptrCtrl.width * 0.5, 190)
            verify(ptrCtrl.refreshing)
            compare(ptrSpy.count, 2)
            ptrCtrl.finishRefresh()
            verify(!ptrCtrl.refreshing)
        }

        function test_swipe_list_item_reveal_trigger_and_close() {
            AU.Theme.reduceMotion = true
            swipeCtrl.openTrailingActions()
            tryVerify(function() { return swipeCtrl.openTrailing && swipeCtrl.swipeOffset < -50 })

            const delBtn = findChild(swipeCtrl, "swipeAction_delete")
            verify(delBtn !== null && delBtn.visible)
            mouseClick(delBtn)
            compare(swipeActionSpy.count, 1)
            compare(swipeActionSpy.signalArguments[0][0], "delete")
            compare(swipeActionSpy.signalArguments[0][1], 1)
            tryVerify(function() { return !swipeCtrl.openTrailing && Math.abs(swipeCtrl.swipeOffset) < 0.5 })

            // Drag right past midpoint reveals leading tray; click closes without firing clicked()
            const fg = findChild(swipeCtrl, "swipeForeground")
            verify(fg !== null)
            mousePress(fg, fg.width * 0.25, fg.height * 0.5)
            mouseMove(fg, fg.width * 0.25 + 60, fg.height * 0.5)
            mouseRelease(fg, fg.width * 0.25 + 60, fg.height * 0.5)
            tryVerify(function() { return swipeCtrl.openLeading && swipeCtrl.swipeOffset > 40 })

            mouseClick(fg)
            tryVerify(function() { return !swipeCtrl.openLeading && Math.abs(swipeCtrl.swipeOffset) < 0.5 })
            compare(swipeClickSpy.count, 0)

            mouseClick(fg)
            compare(swipeClickSpy.count, 1)

            // Full-swipe trailing across item triggers last trailing action ("delete") automatically
            mousePress(fg, fg.width * 0.90, fg.height * 0.5)
            mouseMove(fg, fg.width * 0.80, fg.height * 0.5)
            mouseMove(fg, fg.width * 0.05, fg.height * 0.5)
            mouseRelease(fg, fg.width * 0.05, fg.height * 0.5)
            compare(swipeActionSpy.count, 2)
            compare(swipeActionSpy.signalArguments[1][0], "delete")
            compare(swipeActionSpy.signalArguments[1][1], 1)
            tryVerify(function() { return !swipeCtrl.openTrailing && Math.abs(swipeCtrl.swipeOffset) < 0.5 })
        }

        function test_wheel_picker_select_and_clamp() {
            AU.Theme.reduceMotion = true
            compare(wheelCtrl.currentIndex, 0)
            compare(wheelCtrl.currentText, "Alpha")

            wheelCtrl.selectIndex(2)
            compare(wheelCtrl.currentIndex, 2)
            compare(wheelCtrl.currentText, "Gamma")
            compare(wheelSpy.count, 1)
            compare(wheelSpy.signalArguments[0][0], 2)
            compare(wheelSpy.signalArguments[0][1], "Gamma")

            wheelCtrl.selectIndex(99)
            compare(wheelCtrl.currentIndex, 3)
            compare(wheelCtrl.currentText, "Delta")
        }

        function test_carousel_and_page_indicator() {
            AU.Theme.reduceMotion = true
            compare(carouselCtrl.count, 4)
            compare(carouselCtrl.currentIndex, 0)

            carouselCtrl.next()
            compare(carouselCtrl.currentIndex, 1)
            compare(carouselSpy.count, 1)
            compare(carouselSpy.signalArguments[0][0], 1)

            carouselCtrl.previous()
            compare(carouselCtrl.currentIndex, 0)
            compare(carouselSpy.count, 2)

            const dot2 = findChild(standaloneIndicator, "pageIndicatorDot_2")
            verify(dot2 !== null)
            mouseClick(dot2)
            compare(standaloneIndicator.currentIndex, 2)
            compare(indicatorSpy.count, 1)
            compare(indicatorSpy.signalArguments[0][0], 2)
        }

        function test_pinch_zoom_view_controls_and_reset() {
            AU.Theme.reduceMotion = true
            compare(zoomCtrl.zoomScale, 1.0)
            verify(!zoomCtrl.zoomed)

            zoomCtrl.zoomIn()
            verify(zoomCtrl.zoomScale > 1.2)
            verify(zoomCtrl.zoomed)

            zoomCtrl.setZoom(99.0)
            compare(zoomCtrl.zoomScale, 4.0)

            const resetBtn = findChild(zoomCtrl, "pinchZoomResetBtn")
            verify(resetBtn !== null && resetBtn.visible)
            mouseClick(resetBtn)
            compare(zoomCtrl.zoomScale, 1.0)
            verify(!zoomCtrl.zoomed)

            const zoomInBtn = findChild(zoomCtrl, "pinchZoomInBtn")
            verify(zoomInBtn !== null)
            mouseClick(zoomInBtn)
            mouseClick(zoomInBtn)
            verify(zoomCtrl.zoomScale > 1.7)
            verify(zoomCtrl.zoomed)
        }

        function test_responsive_grid_and_list_detail_pane() {
            AU.Theme.reduceMotion = true

            // ResponsiveGrid breakpoints (Compact=1, Medium=2, Large=3, ExtraLarge=4)
            respGridCtrl.width = 390
            compare(respGridCtrl.effectiveColumns, 1)
            compare(respGridCtrl.defaultGutter, 8)

            respGridCtrl.width = 720
            compare(respGridCtrl.effectiveColumns, 2)
            compare(respGridCtrl.defaultGutter, 16)

            respGridCtrl.width = 1320
            compare(respGridCtrl.effectiveColumns, 3)
            compare(respGridCtrl.defaultGutter, 24)

            respGridCtrl.width = 1680
            compare(respGridCtrl.effectiveColumns, 4)

            // ListDetailPane switches Compact (<600) vs DualPane (>=600)
            listDetailCtrl.width = 720
            verify(listDetailCtrl.isDualPane)
            verify(!listDetailCtrl.isCompact)
            const listPane = findChild(listDetailCtrl, "listDetailListPane")
            const detailPane = findChild(listDetailCtrl, "listDetailDetailPane")
            verify(listPane !== null && detailPane !== null)
            verify(listPane.visible && detailPane.visible)
            verify(detailPane.x >= listPane.width)

            listDetailCtrl.width = 420
            listDetailCtrl.detailActive = false
            verify(listDetailCtrl.isCompact)
            verify(listPane.visible)

            listDetailCtrl.detailActive = true
            verify(detailPane.visible)
            const backBtn = findChild(listDetailCtrl, "listDetailBackButton")
            verify(backBtn !== null && backBtn.visible)
            mouseClick(backBtn)
            compare(listDetailBackSpy.count, 1)
            verify(!listDetailCtrl.detailActive)
        }
    }
}
