pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 800
    height: 600

    AU.ExpressiveShape {
        id: morphShape
        x: 20
        y: 20
        width: 80
        height: 80
        shape: AU.ExpressiveShapeType.Circle
        spinning: false
        spinDegreesPerSecond: 180.0
    }

    AU.ExpressiveButton {
        id: heroBtn
        x: 130
        y: 20
        heroSize: 84
        shape: AU.ExpressiveShapeType.Circle
        activeShape: AU.ExpressiveShapeType.Cookie9
        iconName: AU.IconName.PlayArrow
        activeIconName: AU.IconName.Pause
        running: false
        spinWhenActive: true
        spinDegreesPerSecond: 180.0
        pulseWhenActive: true
        glowEnabled: true
    }

    AU.ExpressiveButton {
        id: checkHeroBtn
        x: 250
        y: 20
        heroSize: 96
        checkable: true
        shape: AU.ExpressiveShapeType.Squircle
        activeShape: AU.ExpressiveShapeType.Clover
        variant: AU.ButtonVariant.Tonal
        tone: AU.Tone.Success
    }

    AU.ExpressiveButton {
        id: loadingHeroBtn
        x: 370
        y: 20
        heroSize: 64
        loading: true
    }

    AU.Button {
        id: pillBtn
        x: 20
        y: 160
        text: "Capsule Action"
        pill: true
    }

    AU.Button {
        id: radiusFullBtn
        x: 180
        y: 160
        text: "Full Radius"
        cornerRadius: AU.Theme.metrics.radiusFull
    }

    AU.Button {
        id: narrowBtn
        x: 320
        y: 160
        width: 110
        text: "Extremely Long Button Label For Truncation"
    }

    AU.Button {
        id: wideBtn
        x: 20
        y: 210
        width: 320
        text: "Wide Action"
    }

    AU.Button {
        id: touchSmallBtn
        x: 20
        y: 260
        text: "Sm"
        controlSize: AU.ControlSize.Small
    }

    AU.Button {
        id: touchStdBtn
        x: 120
        y: 260
        text: "Std"
        controlSize: AU.ControlSize.Standard
    }

    AU.Button {
        id: touchLgBtn
        x: 220
        y: 260
        text: "Lg"
        controlSize: AU.ControlSize.Large
    }

    AU.IconButton {
        id: customCircleIconBtn
        x: 340
        y: 260
        width: 52
        height: 52
        circular: true
        iconName: AU.IconName.Bolt
        variant: AU.ButtonVariant.Filled
    }

    AU.SplitButton {
        id: splitAdaptBtn
        x: 20
        y: 330
        width: 140
        height: 44
        pill: true
        text: "Long Split Button Text"
        AU.MenuItem { text: "Action A" }
    }

    TestCase {
        name: "ExpressiveAndAdaptiveButtons"
        when: windowShown

        function cleanup() {
            AU.Theme.reduceMotion = true
            AU.Theme.density = AU.Density.Standard
            morphShape.spinning = false
            morphShape.shape = AU.ExpressiveShapeType.Circle
            heroBtn.running = false
            checkHeroBtn.checked = false
            pillBtn.down = false
            radiusFullBtn.down = false
            wideBtn.down = false
        }

        function test_expressiveShapeMorphAndSpin() {
            AU.Theme.reduceMotion = false
            morphShape.shape = AU.ExpressiveShapeType.Circle
            tryCompare(morphShape, "springRunning", false, 1500)

            morphShape.shape = AU.ExpressiveShapeType.Cookie9
            verify(morphShape.springRunning)
            tryCompare(morphShape, "springRunning", false, 1500)

            const startRot = morphShape.effectiveRotation
            morphShape.spinning = true
            wait(120)
            morphShape.spinning = false
            verify(morphShape.effectiveRotation > startRot)

            AU.Theme.reduceMotion = true
            const pausedRot = morphShape.effectiveRotation
            morphShape.spinning = true
            wait(60)
            compare(morphShape.effectiveRotation, pausedRot)
        }

        function test_expressiveButtonDynamicStates() {
            AU.Theme.reduceMotion = false
            compare(heroBtn.width, 84)
            compare(heroBtn.height, 84)
            compare(heroBtn.currentShape, AU.ExpressiveShapeType.Circle)
            verify(heroBtn.implicitWidth === 84 && heroBtn.implicitHeight === 84)

            const rot0 = heroBtn.shapeRotationValue
            heroBtn.running = true
            compare(heroBtn.currentShape, AU.ExpressiveShapeType.Cookie9)
            wait(120)
            heroBtn.running = false
            const rot1 = heroBtn.shapeRotationValue
            verify(rot1 > rot0)

            tryCompare(heroBtn, "springRunning", false, 1500)

            // Proportional icon scaling for large custom hero size (96px -> ~38px icon)
            verify(checkHeroBtn.implicitWidth === 96)
            const heroIconRatio = Math.round(96 * 0.40)
            compare(checkHeroBtn.contentItem.implicitWidth, heroIconRatio)

            let clickedCount = 0
            const conn = function() { clickedCount++ }
            checkHeroBtn.clicked.connect(conn)
            try {
                mouseClick(checkHeroBtn)
                verify(checkHeroBtn.checked)
                compare(clickedCount, 1)
                compare(checkHeroBtn.currentShape, AU.ExpressiveShapeType.Clover)
            } finally {
                checkHeroBtn.clicked.disconnect(conn)
            }

            let loadClicks = 0
            const lConn = function() { loadClicks++ }
            loadingHeroBtn.clicked.connect(lConn)
            try {
                mouseClick(loadingHeroBtn)
                compare(loadClicks, 0)
            } finally {
                loadingHeroBtn.clicked.disconnect(lConn)
            }
        }

        function test_standardButtonsAdaptiveGeometry() {
            AU.Theme.reduceMotion = true

            // 1. Touch density monotonic icon sizes (fixes Large < Standard inversion)
            AU.Theme.density = AU.Density.Touch
            verify(touchSmallBtn.height < touchStdBtn.height)
            verify(touchStdBtn.height < touchLgBtn.height)

            // 2. Pill & radiusFull preserve visible press corner morph
            const pillBg = pillBtn.background.children[1]
            const pillRestRadius = pillBg.radius
            compare(pillRestRadius, pillBtn.height * 0.5)
            pillBtn.down = true
            verify(pillBg.radius < pillRestRadius - 1.0)
            pillBtn.down = false

            const fullBg = radiusFullBtn.background.children[1]
            const fullRestRadius = fullBg.radius
            compare(fullRestRadius, radiusFullBtn.height * 0.5)
            radiusFullBtn.down = true
            verify(fullBg.radius < fullRestRadius - 1.0)
            radiusFullBtn.down = false

            // 3. Wide button caps horizontal squeeze to <= ~8px total
            wideBtn.down = true
            verify(wideBtn.visualScale >= (1.0 - 9.0 / wideBtn.width))
            wideBtn.down = false

            // 4. Custom 52x52 circular IconButton scales radius & icon cleanly
            const iconBg = customCircleIconBtn.background.children[1]
            compare(iconBg.radius, 26.0)
            verify(customCircleIconBtn.contentItem.implicitWidth >= 22)

            // 5. Narrow button does not overflow its content container
            verify(narrowBtn.contentItem.children[0].width <= narrowBtn.width)

            // 6. SplitButton aligns radiusSm / pill & custom height
            compare(splitAdaptBtn.height, 44)
        }
    }
}
