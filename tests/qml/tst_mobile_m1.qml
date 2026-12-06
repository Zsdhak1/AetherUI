pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 800
    height: 600

    AU.LayoutMetrics {
        id: metricsProbe
        viewportWidth: 1280
        viewportHeight: 800
    }

    Rectangle {
        id: compactVisualHost
        x: 60
        y: 60
        width: 20
        height: 20
        color: "transparent"

        AU.TouchHitArea {
            id: hitArea
            anchors.fill: parent
            minTouchSize: 44
            hapticStyle: AU.HapticStyle.Selection
        }
    }

    Rectangle {
        id: stateHost
        x: 160
        y: 40
        width: 120
        height: 40
        color: AU.Theme.colors.surfaceContainer

        AU.StateLayer {
            id: probeStateLayer
            hovered: true
        }
    }

    AU.Button {
        id: probeBtn
        x: 160
        y: 110
        text: "Touch Test"
        variant: AU.ButtonVariant.Filled
    }

    AU.IconButton {
        id: probeIconBtn
        x: 320
        y: 110
        iconName: AU.IconName.Star
        variant: AU.ButtonVariant.Tonal
    }

    AU.Window {
        id: probeWindow
        visible: false
        frameless: false
        showTitleBar: false
        width: 420
        height: 800
    }

    TestCase {
        name: "MobileM1Tests"
        when: windowShown

        function cleanup() {
            AU.Theme.reduceMotion = true
            AU.Theme.resetResponsiveSimulation()
            AU.Theme.density = AU.Density.Standard
            AU.Haptics.enabled = true
            AU.Haptics.resetCounters()
            probeWindow.avoidKeyboard = true
            probeWindow.width = 420
            probeWindow.height = 800
            mouseMove(testRoot, 2, 2)
            waitForRendering(testRoot)
        }

        function test_layout_metrics_breakpoints() {
            metricsProbe.viewportWidth = 390
            metricsProbe.viewportHeight = 844
            compare(metricsProbe.sizeClass, AU.WindowSizeClass.Compact)
            verify(metricsProbe.isCompact)
            verify(metricsProbe.isPortrait)
            compare(metricsProbe.gridColumns, 4)
            compare(metricsProbe.sizeClassName(), "Compact")

            metricsProbe.viewportWidth = 720
            metricsProbe.viewportHeight = 600
            compare(metricsProbe.sizeClass, AU.WindowSizeClass.Medium)
            verify(metricsProbe.isMedium)
            verify(!metricsProbe.isPortrait)
            compare(metricsProbe.gridColumns, 8)

            metricsProbe.viewportWidth = 1024
            compare(metricsProbe.sizeClass, AU.WindowSizeClass.Expanded)
            verify(metricsProbe.isExpanded)
            compare(metricsProbe.gridColumns, 12)

            metricsProbe.viewportWidth = 1320
            compare(metricsProbe.sizeClass, AU.WindowSizeClass.Large)
            verify(metricsProbe.isLarge)

            metricsProbe.safeAreaBottom = 20
            metricsProbe.keyboardHeight = 0
            compare(metricsProbe.effectiveBottomInset, 20)
            metricsProbe.keyboardHeight = 260
            verify(metricsProbe.keyboardVisible)
            compare(metricsProbe.effectiveBottomInset, 260)
        }

        function test_touch_hit_area_expanded_click() {
            AU.Haptics.resetCounters()
            let clickCount = 0
            const conn = function() { clickCount += 1 }
            hitArea.clicked.connect(conn)
            try {
                waitForRendering(testRoot)
                compare(hitArea.hitWidth, 44)
                compare(hitArea.hitHeight, 44)

                // Click outside 20x20 visual bounds (x=60..80) yet inside centered 44x44 zone (x=48..92)
                mouseClick(testRoot, 52, 70)
                compare(clickCount, 1)
                compare(AU.Haptics.triggerCount, 1)
                compare(AU.Haptics.lastStyle, AU.HapticStyle.Selection)

                // Click well outside 44x44 expanded hit zone must not trigger click
                mouseClick(testRoot, 20, 70)
                compare(clickCount, 1)
            } finally {
                hitArea.clicked.disconnect(conn)
            }
        }

        function test_hover_suppressed_under_touch() {
            AU.Theme.reduceMotion = true
            AU.Theme.inputModality = AU.InputModality.Mouse

            mouseMove(probeBtn, probeBtn.width * 0.5, probeBtn.height * 0.5)
            tryCompare(probeBtn, "hovered", true, 500)
            verify(probeBtn._isHovered)
            verify(probeStateLayer.opacity > 0.0)

            // Switch to Touch modality -> sticky hover must suppress immediately
            AU.Theme.inputModality = AU.InputModality.Touch
            verify(AU.Theme.hoverSuppressed)
            verify(!probeBtn._isHovered)
            compare(probeStateLayer.opacity, 0.0)

            mouseMove(probeIconBtn, probeIconBtn.width * 0.5, probeIconBtn.height * 0.5)
            verify(!probeIconBtn._isHovered)

            // Switch to Pen modality -> hover is restored
            AU.Theme.inputModality = AU.InputModality.Pen
            verify(!AU.Theme.hoverSuppressed)
            tryCompare(probeIconBtn, "hovered", true, 500)
            verify(probeIconBtn._isHovered)
        }

        function test_haptics_singleton() {
            AU.Haptics.enabled = true
            AU.Haptics.resetCounters()
            AU.Haptics.trigger(AU.HapticStyle.Impact)
            compare(AU.Haptics.triggerCount, 1)
            compare(AU.Haptics.lastStyle, AU.HapticStyle.Impact)
            compare(AU.Haptics.lastStyleName, "Impact")

            AU.Haptics.enabled = false
            AU.Haptics.trigger(AU.HapticStyle.Error)
            compare(AU.Haptics.triggerCount, 1)
        }

        function test_window_safe_area_and_keyboard_avoidance() {
            compare(probeWindow.sizeClass, AU.WindowSizeClass.Compact)
            verify(probeWindow.isCompact)
            compare(probeWindow.contentBottomInset, 0)
            compare(probeWindow.footer.implicitHeight, 0)
            verify(!probeWindow.footer.visible)

            AU.Theme.safeAreaTop = 28
            AU.Theme.safeAreaBottom = 20
            compare(probeWindow.safeAreaTop, 28)
            compare(probeWindow.safeAreaBottom, 20)
            compare(probeWindow.contentBottomInset, 20)
            compare(probeWindow.footer.implicitHeight, 20)
            verify(probeWindow.footer.visible)

            AU.Theme.simulatedKeyboardHeight = 250
            compare(probeWindow.keyboardInset, 250)
            compare(probeWindow.contentBottomInset, 250)
            compare(probeWindow.footer.implicitHeight, 250)

            probeWindow.avoidKeyboard = false
            compare(probeWindow.contentBottomInset, 20)
            compare(probeWindow.footer.implicitHeight, 20)

            probeWindow.width = 900
            compare(probeWindow.sizeClass, AU.WindowSizeClass.Expanded)
            verify(probeWindow.isExpanded)
        }
    }
}
