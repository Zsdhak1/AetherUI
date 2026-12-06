pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root

    property int shape: AU.ExpressiveShapeType.Cookie9
    property color fillColor: root.AU.ThemeScope.colors.primary
    property color strokeColor: "transparent"
    property real strokeWidth: 0.0
    property bool glowEnabled: false
    property color glowColor: root.fillColor
    property real glowRadius: 18.0
    property real glowOpacity: 0.42
    property color overlayColor: "transparent"
    property real overlayOpacity: 0.0
    property bool topSpecularEnabled: false
    property real topSpecularOpacity: 0.0
    property real amplitudeScale: 1.0
    property bool spinning: false
    property real spinDegreesPerSecond: 24.0
    property real shapeRotation: 0.0
    property bool morphEnabled: true
    default property alias contentData: contentHost.data

    property int _fromShape: AU.ExpressiveShapeType.Cookie9
    property int _toShape: AU.ExpressiveShapeType.Cookie9
    property real _morphTarget: 1.0
    property real _spinAngle: 0.0
    property bool _initialized: false

    readonly property real effectiveRotation: root.shapeRotation + root._spinAngle
    readonly property bool springRunning: morphSpring.running || ampSpring.running
    readonly property real _glowPad: root.glowEnabled ? Math.ceil(Math.max(2.0, root.glowRadius) + 6.0) : 2.0

    readonly property real _morphProgressVal: (AU.Theme.reduceMotion || !root.morphEnabled)
        ? 1.0
        : Math.max(0.0, Math.min(1.18, morphSpring.value))
    readonly property real _ampScaleVal: AU.Theme.reduceMotion ? root.amplitudeScale : ampSpring.value

    function _shapeBaseRadius(shapeType: int, theta: real): real {
        switch (shapeType) {
        case AU.ExpressiveShapeType.Circle:
            return 0.94
        case AU.ExpressiveShapeType.Squircle: {
            const c = Math.abs(Math.cos(theta))
            const s = Math.abs(Math.sin(theta))
            const norm = Math.pow(Math.pow(c, 4.2) + Math.pow(s, 4.2), 1.0 / 4.2)
            return (norm > 1e-5) ? (0.92 / norm) : 0.92
        }
        case AU.ExpressiveShapeType.Cookie4:
            return 0.87 + 0.11 * Math.cos(4.0 * (theta - Math.PI * 0.25))
        case AU.ExpressiveShapeType.Cookie7:
            return 0.91 + 0.085 * Math.cos(7.0 * theta)
        case AU.ExpressiveShapeType.Cookie9:
            return 0.915 + 0.075 * Math.cos(9.0 * theta)
        case AU.ExpressiveShapeType.Cookie12:
            return 0.93 + 0.060 * Math.cos(12.0 * theta)
        case AU.ExpressiveShapeType.Clover:
            return 0.80 + 0.19 * Math.cos(4.0 * (theta - Math.PI * 0.25))
        case AU.ExpressiveShapeType.SoftBurst:
            return 0.86 + 0.13 * Math.cos(8.0 * theta)
        default:
            return 0.94
        }
    }

    function containsShapePoint(px: real, py: real): bool {
        const rx = root.width * 0.5
        const ry = root.height * 0.5
        if (rx <= 0.5 || ry <= 0.5)
            return false

        const dx = (px - rx) / rx
        const dy = (py - ry) / ry
        const distNorm = Math.sqrt(dx * dx + dy * dy)
        if (distNorm <= 0.0001)
            return true

        const rotRad = root.effectiveRotation * (Math.PI / 180.0)
        const worldTheta = Math.atan2(dy, dx)
        const localTheta = worldTheta - rotRad
        const rFrom = root._shapeBaseRadius(root._fromShape, localTheta)
        const rTo = root._shapeBaseRadius(root._toShape, localTheta)
        const blended = rFrom + (rTo - rFrom) * root._morphProgressVal
        const effR = Math.max(0.15, 0.90 + (blended - 0.90) * root._ampScaleVal)
        return distNorm <= effR
    }

    onShapeChanged: {
        if (!root._initialized) {
            root._fromShape = root.shape
            root._toShape = root.shape
            root._morphTarget = 1.0
            morphSpring.snapTo(1.0)
            return
        }
        if (root.shape === root._toShape)
            return
        if (AU.Theme.reduceMotion || !root.morphEnabled) {
            root._fromShape = root.shape
            root._toShape = root.shape
            root._morphTarget = 1.0
            morphSpring.snapTo(1.0)
            return
        }
        root._fromShape = (morphSpring.value < 0.45) ? root._fromShape : root._toShape
        root._toShape = root.shape
        root._morphTarget = 0.0
        morphSpring.snapTo(0.0)
        root._morphTarget = 1.0
    }

    Component.onCompleted: {
        root._fromShape = root.shape
        root._toShape = root.shape
        root._morphTarget = 1.0
        morphSpring.snapTo(1.0)
        ampSpring.snapTo(root.amplitudeScale)
        root._initialized = true
    }

    AU.SpringBehavior {
        id: morphSpring
        preset: "custom"
        stiffness: 420.0
        dampingRatio: 0.62
        targetValue: root._morphTarget
    }

    AU.SpringBehavior {
        id: ampSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.68
        targetValue: root.amplitudeScale
    }

    FrameAnimation {
        id: spinTicker
        running: root.spinning && !AU.Theme.reduceMotion && root.visible && root.AU.ViewportActivity.active
        onTriggered: {
            const dt = Math.min(frameTime, 0.05)
            root._spinAngle = (root._spinAngle + dt * root.spinDegreesPerSecond) % 360.0
        }
    }

    implicitWidth: 64
    implicitHeight: 64

    Loader {
        id: rhiLoader
        active: AU.Theme.rhiAccelerated
        x: -root._glowPad
        y: -root._glowPad
        width: root.width + root._glowPad * 2.0
        height: root.height + root._glowPad * 2.0
        sourceComponent: Component {
            ShaderEffect {
                readonly property vector4d uFillColor: Qt.vector4d(root.fillColor.r, root.fillColor.g, root.fillColor.b, root.fillColor.a)
                readonly property vector4d uStrokeColor: Qt.vector4d(root.strokeColor.r, root.strokeColor.g, root.strokeColor.b, root.strokeColor.a)
                readonly property vector4d uGlowColor: Qt.vector4d(root.glowColor.r, root.glowColor.g, root.glowColor.b, root.glowColor.a)
                readonly property vector4d uOverlayColor: Qt.vector4d(root.overlayColor.r, root.overlayColor.g, root.overlayColor.b, root.overlayColor.a)
                readonly property size uSize: Qt.size(width, height)
                readonly property real uContentInset: root._glowPad
                readonly property real uFromShape: root._fromShape
                readonly property real uShape: root._toShape
                readonly property real uMorphProgress: root._morphProgressVal
                readonly property real uShapeRotation: root.effectiveRotation
                readonly property real uAmplitudeScale: root._ampScaleVal
                readonly property real uStrokeWidth: root.strokeWidth
                readonly property real uGlowEnabled: root.glowEnabled ? 1.0 : 0.0
                readonly property real uGlowRadius: root.glowRadius
                readonly property real uGlowOpacity: root.glowOpacity
                readonly property real uOverlayOpacity: root.overlayOpacity
                readonly property real uTopSpecularEnabled: root.topSpecularEnabled ? 1.0 : 0.0
                readonly property real uTopSpecularOpacity: root.topSpecularOpacity

                fragmentShader: "qrc:/qt/qml/Aether/UI/assets/expressive_shape.frag.qsb"
            }
        }
    }

    Loader {
        id: fallbackLoader
        active: !AU.Theme.rhiAccelerated
        x: -root._glowPad
        y: -root._glowPad
        width: root.width + root._glowPad * 2.0
        height: root.height + root._glowPad * 2.0
        sourceComponent: Component {
            AU.ExpressiveShapePainter {
                contentInset: root._glowPad
                fromShape: root._fromShape
                shape: root._toShape
                morphProgress: root._morphProgressVal
                shapeRotation: root.effectiveRotation
                amplitudeScale: root._ampScaleVal
                fillColor: root.fillColor
                strokeColor: root.strokeColor
                strokeWidth: root.strokeWidth
                glowEnabled: root.glowEnabled
                glowColor: root.glowColor
                glowRadius: root.glowRadius
                glowOpacity: root.glowOpacity
                overlayColor: root.overlayColor
                overlayOpacity: root.overlayOpacity
                topSpecularEnabled: root.topSpecularEnabled
                topSpecularOpacity: root.topSpecularOpacity
            }
        }
    }

    Item {
        id: contentHost
        anchors.fill: root
        z: 1
    }
}
