pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 640
    height: 480

    AU.Text {
        id: sampleText
        text: "测试 Text · 123.45"
        typescale: "bodyMedium"
        tabularNumbers: true
    }

    AU.Text {
        id: displayMedText
        text: "Hero"
        typescale: "displayMedium"
    }

    AU.Text {
        id: emphasizedText
        text: "Bold"
        typescale: "titleLarge"
        emphasized: true
    }

    AU.Icon {
        id: sampleIcon
        name: AU.IconName.Settings
        size: 20
    }

    Rectangle {
        id: stateHost
        width: 120
        height: 36
        property bool isHovered: false
        property bool isPressed: false
        property bool hasFocus: false

        AU.StateLayer {
            id: stateLayer
            hovered: stateHost.isHovered
            pressed: stateHost.isPressed
        }

        AU.FocusRing {
            id: focusRing
            active: stateHost.hasFocus
        }

        AU.ElevationShadow {
            id: elevShadow
            anchors.fill: parent
            elevation: 2
            forceSoftwareFallback: true
        }
    }

    AU.SpringBehavior {
        id: springDriver
        preset: "microSnappy"
        targetValue: 0
    }

    Rectangle {
        id: scopedParent
        AU.ThemeScope.colorMode: AU.ThemeMode.Light
        AU.ThemeScope.density: AU.Density.Compact
        AU.ThemeScope.accentSeed: "#0F766E"

        Item {
            id: scopedChild
        }
    }

    Item {
        id: unoverriddenItem
    }

    TestCase {
        name: "AetherL0Primitives"
        when: windowShown

        function init() {
            AU.Theme.colorMode = AU.ThemeMode.Dark
            AU.Theme.density = AU.Density.Standard
            AU.Theme.contrastLevel = 0.0
            AU.Theme.seedColor = "#2563EB"
            AU.Theme.reduceMotion = true
        }

        function test_text_and_icon_primitives() {
            verify(sampleText.implicitWidth > 0)
            verify(sampleText.implicitHeight >= 20)
            compare(displayMedText.font.pixelSize, 40)
            compare(displayMedText.font.weight, Font.Normal)
            compare(emphasizedText.font.weight, Font.DemiBold)
            compare(AU.Theme.metrics.radiusSm, 8)
            compare(AU.Theme.metrics.radiusMd, 12)
            compare(AU.Theme.metrics.radiusLg, 16)
            compare(AU.Theme.metrics.radiusLgIncreased, 20)
            compare(AU.Theme.metrics.radiusXl, 28)
            verify(sampleIcon.implicitWidth === 20)
            verify(AU.Theme.iconGlyph(AU.IconName.Home).length > 0)
        }

        function test_statelayer_focusring_and_shadow() {
            compare(stateLayer.targetOpacity, 0.0)
            stateHost.isHovered = true
            compare(stateLayer.targetOpacity, 0.08)
            stateHost.isPressed = true
            compare(stateLayer.targetOpacity, 0.12)
            stateHost.isPressed = false
            stateHost.isHovered = false

            verify(!focusRing.visible)
            stateHost.hasFocus = true
            compare(focusRing.opacity, 1.0)
            verify(focusRing.visible)

            verify(elevShadow.visible)
        }

        function test_spring_reduce_motion_snap() {
            springDriver.targetValue = 42.0
            compare(springDriver.value, 42.0)
            verify(!springDriver.running)
        }

        function test_themescope_propagation_and_zero_alloc() {
            compare(unoverriddenItem.AU.ThemeScope.colors, AU.Theme.colors)
            compare(unoverriddenItem.AU.ThemeScope.metrics, AU.Theme.metrics)
            compare(scopedParent.AU.ThemeScope.effectiveDark, false)
            compare(scopedChild.AU.ThemeScope.effectiveDark, false)
            compare(scopedChild.AU.ThemeScope.metrics.controlHeight, 28)
            verify(scopedChild.AU.ThemeScope.colors !== AU.Theme.colors)
        }
    }
}
