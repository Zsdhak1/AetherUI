pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU
import Aether.UI.Impl as Impl

// Single-pass dual-layer analytic SDF rounded-box shadow on RHI,
// with automatic lossless fallback on Software scenegraph backend.
Item {
    id: root

    // Preset elevation levels: 0..4 (matching desktop surface hierarchy).
    property int elevation: 1
    property real topLeftRadius: 10
    property real topRightRadius: 10
    property real bottomLeftRadius: 10
    property real bottomRightRadius: 10
    property real radius: -1
    property real blur: -1
    property real spread: 0
    property real offsetX: 0
    property real offsetY: -1
    property color shadowColor: AU.ThemeScope.colors.shadow
    property color fallbackBorderColor: AU.Theme.withAlpha(AU.ThemeScope.colors.outlineVariant, 0.45)
    property bool forceSoftwareFallback: false

    readonly property int _clampedElev: Math.max(0, Math.min(4, root.elevation))
    readonly property bool _useRhiShader: AU.Theme.rhiAccelerated && !root.forceSoftwareFallback
    readonly property real _effBlur: root.blur >= 0 ? root.blur
        : (_clampedElev === 0 ? 0.0 : (_clampedElev === 1 ? 8.0 : (_clampedElev === 2 ? 14.0 : (_clampedElev === 3 ? 22.0 : 36.0))))
    readonly property real _effOffsetY: root.offsetY >= 0 ? root.offsetY
        : (_clampedElev === 0 ? 0.0 : (_clampedElev === 1 ? 2.0 : (_clampedElev === 2 ? 4.0 : (_clampedElev === 3 ? 7.0 : 14.0))))
    readonly property real _effKeyAlpha: _clampedElev === 0 ? 0.0
        : (AU.ThemeScope.effectiveDark
            ? (_clampedElev === 1 ? 0.24 : (_clampedElev === 2 ? 0.30 : (_clampedElev === 3 ? 0.38 : 0.48)))
            : (_clampedElev === 1 ? 0.09 : (_clampedElev === 2 ? 0.13 : (_clampedElev === 3 ? 0.17 : 0.24))))
    readonly property real _effAmbBlur: _clampedElev === 0 ? 0.0
        : (_clampedElev === 1 ? 3.0 : (_clampedElev === 2 ? 5.0 : (_clampedElev === 3 ? 7.0 : 10.0)))
    readonly property real _effAmbAlpha: _clampedElev === 0 ? 0.0
        : (AU.ThemeScope.effectiveDark
            ? (_clampedElev === 1 ? 0.12 : (_clampedElev === 2 ? 0.14 : (_clampedElev === 3 ? 0.16 : 0.20)))
            : (_clampedElev === 1 ? 0.05 : (_clampedElev === 2 ? 0.06 : (_clampedElev === 3 ? 0.07 : 0.09))))
    readonly property real _tl: root.radius >= 0 ? root.radius : root.topLeftRadius
    readonly property real _tr: root.radius >= 0 ? root.radius : root.topRightRadius
    readonly property real _bl: root.radius >= 0 ? root.radius : root.bottomLeftRadius
    readonly property real _br: root.radius >= 0 ? root.radius : root.bottomRightRadius
    readonly property real _pad: Math.ceil(Math.max(root._effBlur, root._effAmbBlur) * 2.2 + Math.abs(root.offsetX) + Math.abs(root._effOffsetY) + Math.max(0, root.spread) + 4)

    visible: root._clampedElev > 0 && root.width > 0 && root.height > 0

    Loader {
        id: rhiLoader
        active: root.visible && root._useRhiShader
        x: -root._pad
        y: -root._pad
        width: root.width + 2.0 * root._pad
        height: root.height + 2.0 * root._pad
        sourceComponent: Component {
            ShaderEffect {
                readonly property real uBlur: root._effBlur
                readonly property real uSpread: root.spread
                readonly property real uPad: root._pad
                readonly property vector4d uRadii: Qt.vector4d(root._tr, root._br, root._tl, root._bl)
                readonly property color uColor: Qt.rgba(root.shadowColor.r, root.shadowColor.g, root.shadowColor.b, root._effKeyAlpha)
                readonly property color uAmbientColor: Qt.rgba(root.shadowColor.r, root.shadowColor.g, root.shadowColor.b, root._effAmbAlpha)
                readonly property size uBoxSize: Qt.size(root.width, root.height)
                readonly property point uOffset: Qt.point(root.offsetX, root._effOffsetY)
                readonly property real uAmbientBlur: root._effAmbBlur
                readonly property real uAmbientOffsetY: 1.0

                fragmentShader: "qrc:/qt/qml/Aether/UI/assets/rounded_shadow.frag.qsb"
            }
        }
    }

    Loader {
        id: fallbackLoader
        active: root.visible && !root._useRhiShader
        anchors.fill: parent
        sourceComponent: Component {
            Impl.SoftwareShadowFallback {
                anchors.fill: parent
                targetRadius: Math.max(root._tl, root._tr, root._bl, root._br)
                elevation: root._clampedElev
                shadowColor: root.shadowColor
                borderColor: root.fallbackBorderColor
                hairlineWidth: AU.Theme.hairline
            }
        }
    }
}
