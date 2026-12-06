pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 800
    height: 600

    AU.DateTimePicker {
        id: lazyDateTimePicker
        x: 20
        y: 20
        width: 260
    }

    Flickable {
        id: clipFlick
        x: 20
        y: 90
        width: 260
        height: 180
        contentWidth: 260
        contentHeight: 1600
        clip: true

        AU.BusyIndicator {
            id: offscreenSpinner
            x: 16
            y: 1200
            running: true
        }
    }

    AU.ProgressBar {
        id: testProgress
        x: 320
        y: 40
        width: 220
        value: 0.65
        wavy: true
    }

    AU.BusyIndicator {
        id: testBusyRing
        x: 320
        y: 100
        running: true
        wavy: true
    }

    AU.BusyIndicator {
        id: testBusyMorph
        x: 400
        y: 100
        running: true
        morphing: true
        contained: true
    }

    AU.ExpressiveShape {
        id: testShape
        x: 320
        y: 180
        width: 84
        height: 84
        shape: AU.ExpressiveShapeType.Cookie9
        glowEnabled: true
        strokeWidth: 2.0
        strokeColor: testRoot.AU.ThemeScope.colors.primaryContainer
    }

    TestCase {
        id: tc
        name: "PerfOptRegression"
        when: tc.windowShown

        property bool _origSimSoftware: false
        property bool _origPauseHidden: true

        function init() {
            tc._origSimSoftware = AU.Theme.simulateSoftwareFallback
            tc._origPauseHidden = AU.Theme.pauseAnimationsWhenHidden
        }

        function cleanup() {
            lazyDateTimePicker.closePopup()
            clipFlick.contentY = 0
            AU.Theme.simulateSoftwareFallback = tc._origSimSoftware
            AU.Theme.pauseAnimationsWhenHidden = tc._origPauseHidden
        }

        function test_01_datetimepicker_lazy_popup() {
            tc.compare(lazyDateTimePicker._popupLoaded, false)
            lazyDateTimePicker.openPopup()
            tc.compare(lazyDateTimePicker._popupLoaded, true)
            tc.wait(50)
            lazyDateTimePicker.closePopup()
        }

        function test_02_viewport_activity_flickable_gating() {
            AU.Theme.pauseAnimationsWhenHidden = true
            clipFlick.contentY = 0
            tc.tryCompare(offscreenSpinner.AU.ViewportActivity, "inViewport", false)
            tc.compare(offscreenSpinner.AU.ViewportActivity.active, false)

            clipFlick.contentY = 1140
            tc.tryCompare(offscreenSpinner.AU.ViewportActivity, "inViewport", true)
            tc.compare(offscreenSpinner.AU.ViewportActivity.active, true)

            clipFlick.contentY = 0
            tc.tryCompare(offscreenSpinner.AU.ViewportActivity, "inViewport", false)
            tc.compare(offscreenSpinner.AU.ViewportActivity.active, false)

            AU.Theme.pauseAnimationsWhenHidden = false
            tc.compare(offscreenSpinner.AU.ViewportActivity.inViewport, false)
            tc.compare(offscreenSpinner.AU.ViewportActivity.active, true)
        }

        function test_03_shader_and_software_dual_mode_hit_test() {
            // Software fallback path
            AU.Theme.simulateSoftwareFallback = true
            tc.compare(AU.Theme.rhiAccelerated, false)
            tc.wait(30)
            tc.verify(testShape.containsShapePoint(testShape.width * 0.5, testShape.height * 0.5))
            tc.verify(!testShape.containsShapePoint(-20, -20))

            // Restore normal backend path (RHI when available, Software when backend is software)
            AU.Theme.simulateSoftwareFallback = false
            tc.wait(30)
            tc.verify(testShape.containsShapePoint(testShape.width * 0.5, testShape.height * 0.5))
            tc.verify(!testShape.containsShapePoint(-20, -20))

            // Verify progress and busy controls stay valid across switches
            tc.verify(testProgress.implicitHeight > 0)
            tc.verify(testBusyRing.implicitWidth > 0)
            tc.verify(testBusyMorph.implicitHeight > 0)
        }
    }
}
