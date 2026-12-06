pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property color selectedColor: "#2563EB"
    property bool alphaEnabled: true
    property int colorSpace: AU.ColorSpace.HSV
    property list<string> swatches: [
        "#2563EB", "#0F766E", "#7C3AED", "#DC2626",
        "#D97706", "#16A34A", "#0284C7", "#DB2777"
    ]
    readonly property list<string> _spaceLabels: ["HSV", "HCT", "RGB"]
    property color contrastReferenceColor: control.AU.ThemeScope.colors.surface
    property bool showWcagBadge: true
    property bool showSliders: true

    readonly property bool springRunning: canvasThumbXSpring.running
        || canvasThumbYSpring.running
        || canvasGrabSpring.running
        || canvasPreviewSpring.running
        || huePosSpring.running
        || hueGrabSpring.running
        || alphaPosSpring.running
        || alphaGrabSpring.running
        || hoverSwatchXSpring.running
        || hoverSwatchYSpring.running
        || hoverSwatchOpacitySpring.running
        || swatchGrabSpring.running
        || hexField.springRunning
        || spaceSeg.springRunning
        || ch1Slider.springRunning
        || ch2Slider.springRunning
        || ch3Slider.springRunning

    signal colorModified(color value)

    AU.ColorMath {
        id: colorMath
    }

    property real _hue: 221.0
    property real _sat: 0.84
    property real _val: 0.92
    property real _hctHue: 260.0
    property real _hctChroma: 62.0
    property real _hctTone: 45.0
    property real _alpha: 1.0
    property bool _syncingColor: false
    property bool _initialized: false
    property bool _hexInvalid: false

    property bool _canvasDragging: false
    property bool _hueDragging: false
    property bool _alphaDragging: false
    property bool _swatchDragging: false
    property int _hoveredSwatchIdx: -1
    property real _hoverSwatchTargetX: 0.0
    property real _hoverSwatchTargetY: 0.0
    property int _pressedSwatchIdx: -1
    property bool _swatchHoverPrimed: false

    on_HoveredSwatchIdxChanged: {
        if (control._hoveredSwatchIdx >= 0) {
            control._hoverSwatchTargetX = (control._hoveredSwatchIdx % control._swatchCols) * control._swatchStride
            control._hoverSwatchTargetY = Math.floor(control._hoveredSwatchIdx / control._swatchCols) * control._swatchStride
        }
    }

    readonly property color _opaqueColor: control.colorSpace === AU.ColorSpace.HCT
        ? colorMath.hctToColor(control._hctHue, control._hctChroma, control._hctTone, 1.0)
        : colorMath.hsvToColor(control._hue, control._sat, control._val, 1.0)

    readonly property string _formattedHex: colorMath.toHex(
        control.selectedColor,
        control.alphaEnabled && control.selectedColor.a < 0.999
    )

    readonly property int _rgbR: Math.round(control.selectedColor.r * 255.0)
    readonly property int _rgbG: Math.round(control.selectedColor.g * 255.0)
    readonly property int _rgbB: Math.round(control.selectedColor.b * 255.0)

    readonly property color _wcagEffectiveFg: {
        const fg = control.selectedColor
        const bg = control.contrastReferenceColor
        const a = control.alphaEnabled ? fg.a : 1.0
        return AU.Theme.fromRgba(
            fg.r * a + bg.r * (1.0 - a),
            fg.g * a + bg.g * (1.0 - a),
            fg.b * a + bg.b * (1.0 - a),
            1.0
        )
    }
    readonly property real _wcagRatio: colorMath.contrastRatio(control._wcagEffectiveFg, control.contrastReferenceColor)
    readonly property string _wcagGrade: colorMath.wcagGrade(control._wcagEffectiveFg, control.contrastReferenceColor)

    readonly property real _canvasNormX: control.colorSpace === AU.ColorSpace.HCT
        ? Math.max(0.0, Math.min(1.0, control._hctChroma / 120.0))
        : Math.max(0.0, Math.min(1.0, control._sat))
    readonly property real _canvasNormY: control.colorSpace === AU.ColorSpace.HCT
        ? Math.max(0.0, Math.min(1.0, 1.0 - control._hctTone / 100.0))
        : Math.max(0.0, Math.min(1.0, 1.0 - control._val))

    readonly property real _hueNorm: control.colorSpace === AU.ColorSpace.HCT
        ? Math.max(0.0, Math.min(1.0, control._hctHue / 360.0))
        : Math.max(0.0, Math.min(1.0, control._hue / 360.0))

    readonly property int _swatchCount: swatchRepeater.count
    readonly property int _swatchCols: Math.min(8, Math.max(1, control._swatchCount))
    readonly property int _swatchRows: control._swatchCount > 0
        ? Math.ceil(control._swatchCount / control._swatchCols)
        : 0
    readonly property int _swatchSize: 24
    readonly property int _swatchGap: 6
    readonly property int _swatchStride: control._swatchSize + control._swatchGap

    readonly property int _activeSwatchIdx: {
        const targetHex = colorMath.toHex(control.selectedColor, false)
        for (let i = 0; i < control._swatchCount; ++i) {
            const parsed = colorMath.parseHex(String(control.swatches[i]))
            if (parsed.ok) {
                const hsv = colorMath.colorToHsv(parsed.color)
                const c = colorMath.hsvToColor(hsv.h, hsv.s, hsv.v, 1.0)
                if (colorMath.toHex(c, false) === targetHex)
                    return i
            }
        }
        return -1
    }

    function _syncFromExternalColor(col: color, forceHue: bool): void {
        const hsv = colorMath.colorToHsv(col)
        const hct = colorMath.colorToHct(col)
        if (forceHue || (hsv.s > 0.002 && hsv.v > 0.002))
            control._hue = hsv.h
        control._sat = hsv.s
        control._val = hsv.v
        if (forceHue || hct.c > 1.5)
            control._hctHue = hct.h
        control._hctChroma = hct.c
        control._hctTone = hct.t
        control._alpha = control.alphaEnabled ? hsv.a : 1.0
        if (!hexField.activeFocus) {
            hexField.text = colorMath.toHex(col, control.alphaEnabled && control._alpha < 0.999)
            control._hexInvalid = false
        }
    }

    function _commitColor(nextColor: color, preserveHsvHue: bool, preserveHctHue: bool): void {
        control._syncingColor = true
        const hsv = colorMath.colorToHsv(nextColor)
        const hct = colorMath.colorToHct(nextColor)
        if (!preserveHsvHue && hsv.s > 0.002 && hsv.v > 0.002)
            control._hue = hsv.h
        if (!preserveHsvHue) {
            control._sat = hsv.s
            control._val = hsv.v
        }
        if (!preserveHctHue && hct.c > 1.5)
            control._hctHue = hct.h
        if (!preserveHctHue) {
            control._hctChroma = hct.c
            control._hctTone = hct.t
        }
        control.selectedColor = nextColor
        if (!hexField.activeFocus) {
            hexField.text = colorMath.toHex(nextColor, control.alphaEnabled && control._alpha < 0.999)
            control._hexInvalid = false
        }
        control._syncingColor = false
        control.colorModified(nextColor)
    }

    function _commitFromHsv(): void {
        const c = colorMath.hsvToColor(control._hue, control._sat, control._val, control.alphaEnabled ? control._alpha : 1.0)
        control._commitColor(c, true, false)
    }

    function _commitFromHct(): void {
        const c = colorMath.hctToColor(control._hctHue, control._hctChroma, control._hctTone, control.alphaEnabled ? control._alpha : 1.0)
        control._commitColor(c, false, true)
    }

    function _commitFromRgb(r: int, g: int, b: int): void {
        const cr = Math.max(0, Math.min(255, r)) / 255.0
        const cg = Math.max(0, Math.min(255, g)) / 255.0
        const cb = Math.max(0, Math.min(255, b)) / 255.0
        const ca = control.alphaEnabled ? control._alpha : 1.0
        control._commitColor(AU.Theme.fromRgba(cr, cg, cb, ca), false, false)
    }

    function _applyAlpha(nextAlpha: real): void {
        control._alpha = control.alphaEnabled ? Math.max(0.0, Math.min(1.0, nextAlpha)) : 1.0
        const c = AU.Theme.withAlpha(control.selectedColor, control._alpha)
        control._commitColor(c, true, true)
    }

    function _applyChannelValue(chIndex: int, val: real): void {
        if (control.colorSpace === AU.ColorSpace.HCT) {
            if (chIndex === 0)
                control._hctHue = Math.max(0.0, Math.min(360.0, val))
            else if (chIndex === 1)
                control._hctChroma = Math.max(0.0, Math.min(120.0, val))
            else
                control._hctTone = Math.max(0.0, Math.min(100.0, val))
            control._commitFromHct()
        } else if (control.colorSpace === AU.ColorSpace.RGB) {
            const r = chIndex === 0 ? Math.round(val) : control._rgbR
            const g = chIndex === 1 ? Math.round(val) : control._rgbG
            const b = chIndex === 2 ? Math.round(val) : control._rgbB
            control._commitFromRgb(r, g, b)
        } else {
            if (chIndex === 0)
                control._hue = Math.max(0.0, Math.min(360.0, val))
            else if (chIndex === 1)
                control._sat = Math.max(0.0, Math.min(1.0, val / 100.0))
            else
                control._val = Math.max(0.0, Math.min(1.0, val / 100.0))
            control._commitFromHsv()
        }
    }

    function _selectSwatchAt(idx: int): void {
        if (idx < 0 || idx >= control._swatchCount)
            return
        const parsed = colorMath.parseHex(String(control.swatches[idx]))
        if (!parsed.ok)
            return
        const hsv = colorMath.colorToHsv(parsed.color)
        const col = colorMath.hsvToColor(hsv.h, hsv.s, hsv.v, control.alphaEnabled ? control._alpha : 1.0)
        control._syncingColor = true
        control._syncFromExternalColor(col, true)
        control.selectedColor = col
        control._syncingColor = false
        control.colorModified(col)
    }

    function _parseSwatchColor(idx: int): color {
        if (idx < 0 || idx >= control._swatchCount)
            return "#808080"
        const parsed = colorMath.parseHex(String(control.swatches[idx]))
        if (parsed.ok) {
            const hsv = colorMath.colorToHsv(parsed.color)
            return colorMath.hsvToColor(hsv.h, hsv.s, hsv.v, 1.0)
        }
        return "#808080"
    }

    function _swatchIndexAt(px: real, py: real): int {
        if (control._swatchCount <= 0 || px < 0 || py < 0)
            return -1
        const col = Math.floor(px / control._swatchStride)
        const row = Math.floor(py / control._swatchStride)
        if (col < 0 || col >= control._swatchCols || row < 0 || row >= control._swatchRows)
            return -1
        const localX = px - col * control._swatchStride
        const localY = py - row * control._swatchStride
        if (localX > control._swatchSize || localY > control._swatchSize)
            return -1
        const idx = row * control._swatchCols + col
        return idx < control._swatchCount ? idx : -1
    }

    onSelectedColorChanged: {
        if (control._syncingColor)
            return
        control._syncFromExternalColor(control.selectedColor, !control._initialized)
        control._initialized = true
    }

    onAlphaEnabledChanged: {
        if (!control.alphaEnabled && control._alpha < 0.999) {
            control._applyAlpha(1.0)
        } else if (!hexField.activeFocus) {
            hexField.text = control._formattedHex
        }
    }

    Component.onCompleted: {
        control._syncFromExternalColor(control.selectedColor, true)
        control._initialized = true
        canvasThumbXSpring.snapTo(control._canvasNormX)
        canvasThumbYSpring.snapTo(control._canvasNormY)
        huePosSpring.snapTo(control._hueNorm)
        alphaPosSpring.snapTo(control._alpha)
    }

    hoverEnabled: true
    padding: 12
    implicitWidth: Math.max(264, rootCol.implicitWidth + control.leftPadding + control.rightPadding)
    implicitHeight: rootCol.implicitHeight + control.topPadding + control.bottomPadding

    AU.SpringBehavior {
        id: canvasThumbXSpring
        preset: "custom"
        stiffness: control._canvasDragging ? 1800.0 : 780.0
        dampingRatio: control._canvasDragging ? 0.92 : 0.68
        targetValue: control._canvasNormX
    }

    AU.SpringBehavior {
        id: canvasThumbYSpring
        preset: "custom"
        stiffness: control._canvasDragging ? 1800.0 : 780.0
        dampingRatio: control._canvasDragging ? 0.92 : 0.68
        targetValue: control._canvasNormY
    }

    AU.SpringBehavior {
        id: canvasGrabSpring
        preset: "custom"
        stiffness: control._canvasDragging ? 1500.0 : 900.0
        dampingRatio: control._canvasDragging ? 0.62 : 0.60
        targetValue: (control.enabled && control._canvasDragging) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: canvasPreviewSpring
        preset: "custom"
        stiffness: control._canvasDragging ? 920.0 : 1200.0
        dampingRatio: control._canvasDragging ? 0.64 : 0.85
        targetValue: (control.enabled && control._canvasDragging) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: huePosSpring
        preset: "custom"
        stiffness: control._hueDragging ? 1800.0 : 780.0
        dampingRatio: control._hueDragging ? 0.92 : 0.68
        targetValue: control._hueNorm
    }

    AU.SpringBehavior {
        id: hueGrabSpring
        preset: "custom"
        stiffness: control._hueDragging ? 1500.0 : 900.0
        dampingRatio: control._hueDragging ? 0.62 : 0.60
        targetValue: (control.enabled && control._hueDragging) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: alphaPosSpring
        preset: "custom"
        stiffness: control._alphaDragging ? 1800.0 : 780.0
        dampingRatio: control._alphaDragging ? 0.92 : 0.68
        targetValue: control._alpha
    }

    AU.SpringBehavior {
        id: alphaGrabSpring
        preset: "custom"
        stiffness: control._alphaDragging ? 1500.0 : 900.0
        dampingRatio: control._alphaDragging ? 0.62 : 0.60
        targetValue: (control.enabled && control._alphaDragging) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: hoverSwatchXSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverSwatchTargetX
    }

    AU.SpringBehavior {
        id: hoverSwatchYSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverSwatchTargetY
    }

    readonly property bool _showSwatchHoverRing: control.enabled
        && !control._swatchDragging
        && control._hoveredSwatchIdx >= 0
        && control._hoveredSwatchIdx !== control._activeSwatchIdx

    AU.SpringBehavior {
        id: hoverSwatchOpacitySpring
        preset: "custom"
        stiffness: 1400.0
        dampingRatio: 0.90
        targetValue: control._showSwatchHoverRing ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: swatchGrabSpring
        preset: "custom"
        stiffness: control._swatchDragging ? 1600.0 : 950.0
        dampingRatio: control._swatchDragging ? 0.66 : 0.64
        targetValue: (control.enabled && control._swatchDragging) ? 1.0 : 0.0
    }

    background: Rectangle {
        id: pickerBg
        objectName: "colorPickerBackground"
        radius: control.AU.ThemeScope.metrics.radiusMd
        color: control.AU.ThemeScope.effectiveDark
            ? control.AU.ThemeScope.colors.surfaceContainerHigh
            : control.AU.ThemeScope.colors.surfaceContainerLowest
        border.width: AU.Theme.hairline
        border.color: control.AU.ThemeScope.colors.outlineVariant
        antialiasing: true
    }

    contentItem: ColumnLayout {
        id: rootCol
        spacing: control.AU.ThemeScope.metrics.space12

        // 2D Saturation-Value / Chroma-Tone Canvas
        Item {
            id: colorCanvas
            objectName: "colorPickerCanvas"
            Layout.fillWidth: true
            Layout.preferredWidth: 240
            Layout.preferredHeight: 152

            Rectangle {
                id: canvasClipRect
                anchors.fill: colorCanvas
                radius: control.AU.ThemeScope.metrics.radiusSm
                clip: true
                antialiasing: true
                color: control.colorSpace === AU.ColorSpace.HCT
                    ? colorMath.hctToColor(control._hctHue, 110.0, 55.0, 1.0)
                    : colorMath.hsvToColor(control._hue, 1.0, 1.0, 1.0)

                Rectangle {
                    rotation: -90
                    transformOrigin: Item.Center
                    visible: control.colorSpace !== AU.ColorSpace.HCT
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#FFFFFFFF" }
                        GradientStop { position: 1.0; color: "#00FFFFFF" }
                    }
                    width: canvasClipRect.height
                    height: canvasClipRect.width
                    x: (canvasClipRect.width - width) * 0.5
                    y: (canvasClipRect.height - height) * 0.5
                }

                // HCT horizontal chroma falloff (achromatic mid-gray on left -> full chroma on right)
                Rectangle {
                    visible: control.colorSpace === AU.ColorSpace.HCT
                    rotation: -90
                    transformOrigin: Item.Center
                    width: canvasClipRect.height
                    height: canvasClipRect.width
                    x: (canvasClipRect.width - width) * 0.5
                    y: (canvasClipRect.height - height) * 0.5
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#FF8A8A8A" }
                        GradientStop { position: 1.0; color: "#008A8A8A" }
                    }
                }

                // Vertical Value (HSV/RGB) or Tone (HCT) overlay
                Rectangle {
                    anchors.fill: canvasClipRect
                    visible: control.colorSpace !== AU.ColorSpace.HCT
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#00000000" }
                        GradientStop { position: 1.0; color: "#FF000000" }
                    }
                }

                Rectangle {
                    anchors.fill: canvasClipRect
                    visible: control.colorSpace === AU.ColorSpace.HCT
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#FFFFFFFF" }
                        GradientStop { position: 0.40; color: "#00FFFFFF" }
                        GradientStop { position: 0.58; color: "#00000000" }
                        GradientStop { position: 1.0; color: "#FF000000" }
                    }
                }

                // Crisp 1px inner border
                Rectangle {
                    anchors.fill: canvasClipRect
                    radius: canvasClipRect.radius
                    color: "transparent"
                    border.width: AU.Theme.hairline
                    border.color: control.AU.ThemeScope.effectiveDark ? "#26FFFFFF" : "#1F000000"
                }
            }

            // 2D Thumb
            Item {
                id: canvasThumbWrap
                objectName: "colorPickerCanvasThumb"
                readonly property real cx: Math.max(0.0, Math.min(1.0, canvasThumbXSpring.value)) * colorCanvas.width
                readonly property real cy: Math.max(0.0, Math.min(1.0, canvasThumbYSpring.value)) * colorCanvas.height
                x: cx - width * 0.5
                y: cy - height * 0.5
                width: 16
                height: 16
                z: 4

                AU.ElevationShadow {
                    anchors.fill: canvasThumbRing
                    elevation: control._canvasDragging ? 3 : 2
                    radius: canvasThumbRing.radius
                    scale: canvasThumbRing.scale
                }

                Rectangle {
                    id: canvasThumbRing
                    anchors.fill: canvasThumbWrap
                    radius: 8
                    antialiasing: true
                    color: control._opaqueColor
                    border.width: 2.5
                    border.color: "#FFFFFF"
                    scale: 1.0 + canvasGrabSpring.value * 0.22

                    Rectangle {
                        anchors.fill: canvasThumbRing
                        anchors.margins: -1
                        radius: canvasThumbRing.radius + 1
                        color: "transparent"
                        border.width: AU.Theme.hairline
                        border.color: "#55000000"
                    }
                }

                // Floating color preview ring while dragging
                Item {
                    id: canvasFloatingPreview
                    readonly property real prog: Math.max(0.0, Math.min(1.0, canvasPreviewSpring.value))
                    x: (canvasThumbWrap.width - width) * 0.5
                    y: -height - 10 + (1.0 - prog) * 6.0
                    width: 28
                    height: 28
                    opacity: prog
                    visible: opacity > 0.01
                    scale: 0.78 + prog * 0.22
                    transformOrigin: Item.Bottom

                    AU.ElevationShadow {
                        anchors.fill: previewCircle
                        elevation: 3
                        radius: previewCircle.radius
                    }

                    Rectangle {
                        id: previewCircle
                        anchors.fill: canvasFloatingPreview
                        radius: 14
                        antialiasing: true
                        color: control._opaqueColor
                        border.width: 2.5
                        border.color: "#FFFFFF"

                        Rectangle {
                            anchors.fill: previewCircle
                            anchors.margins: -1
                            radius: previewCircle.radius + 1
                            color: "transparent"
                            border.width: AU.Theme.hairline
                            border.color: "#44000000"
                        }
                    }
                }
            }

            MouseArea {
                id: canvasMouseArea
                anchors.fill: colorCanvas
                enabled: control.enabled
                hoverEnabled: true
                preventStealing: true
                cursorShape: control.enabled ? Qt.CrossCursor : Qt.ArrowCursor

                function updateFromMouse(mx: real, my: real): void {
                    const nx = Math.max(0.0, Math.min(1.0, mx / Math.max(1.0, colorCanvas.width)))
                    const ny = Math.max(0.0, Math.min(1.0, my / Math.max(1.0, colorCanvas.height)))
                    if (control.colorSpace === AU.ColorSpace.HCT) {
                        control._hctChroma = nx * 120.0
                        control._hctTone = (1.0 - ny) * 100.0
                        control._commitFromHct()
                    } else {
                        control._sat = nx
                        control._val = 1.0 - ny
                        control._commitFromHsv()
                    }
                }

                onPressed: (mouse) => {
                    control._canvasDragging = true
                    updateFromMouse(mouse.x, mouse.y)
                }
                onPositionChanged: (mouse) => {
                    if (pressed)
                        updateFromMouse(mouse.x, mouse.y)
                }
                onReleased: control._canvasDragging = false
                onCanceled: control._canvasDragging = false
            }
        }

        // Hue Spectrum Bar
        Item {
            id: hueBar
            objectName: "colorPickerHueBar"
            Layout.fillWidth: true
            Layout.preferredWidth: 240
            Layout.preferredHeight: 16

            Rectangle {
                id: hueTrack
                anchors.verticalCenter: hueBar.verticalCenter
                anchors.left: hueBar.left
                anchors.right: hueBar.right
                height: 12
                radius: 6
                clip: true
                antialiasing: true

                Rectangle {
                    anchors.centerIn: hueTrack
                    rotation: -90
                    width: hueTrack.height
                    height: hueTrack.width
                    gradient: Gradient {
                        GradientStop { position: 0.0000; color: "#FF0000" }
                        GradientStop { position: 0.1667; color: "#FFFF00" }
                        GradientStop { position: 0.3333; color: "#00FF00" }
                        GradientStop { position: 0.5000; color: "#00FFFF" }
                        GradientStop { position: 0.6667; color: "#0000FF" }
                        GradientStop { position: 0.8333; color: "#FF00FF" }
                        GradientStop { position: 1.0000; color: "#FF0000" }
                    }
                }

                Rectangle {
                    anchors.fill: hueTrack
                    radius: hueTrack.radius
                    color: "transparent"
                    border.width: AU.Theme.hairline
                    border.color: control.AU.ThemeScope.effectiveDark ? "#26FFFFFF" : "#1F000000"
                }
            }

            Item {
                id: hueThumbWrap
                readonly property real usableW: Math.max(0.0, hueBar.width - width)
                x: Math.max(0.0, Math.min(1.0, huePosSpring.value)) * usableW
                y: (hueBar.height - height) * 0.5
                width: 16
                height: 16

                AU.ElevationShadow {
                    anchors.fill: hueThumb
                    elevation: control._hueDragging ? 3 : 2
                    radius: hueThumb.radius
                    scale: hueThumb.scale
                }

                Rectangle {
                    id: hueThumb
                    anchors.fill: hueThumbWrap
                    radius: 8
                    antialiasing: true
                    color: colorMath.hsvToColor(control._hueNorm * 360.0, 1.0, 1.0, 1.0)
                    border.width: 2.5
                    border.color: "#FFFFFF"
                    scale: 1.0 + hueGrabSpring.value * 0.22

                    Rectangle {
                        anchors.fill: hueThumb
                        anchors.margins: -1
                        radius: hueThumb.radius + 1
                        color: "transparent"
                        border.width: AU.Theme.hairline
                        border.color: "#44000000"
                    }
                }
            }

            MouseArea {
                anchors.fill: hueBar
                enabled: control.enabled
                preventStealing: true
                cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                function updateHue(mx: real): void {
                    const pad = hueThumbWrap.width * 0.5
                    const usable = Math.max(1.0, hueBar.width - hueThumbWrap.width)
                    const norm = Math.max(0.0, Math.min(1.0, (mx - pad) / usable))
                    const deg = norm * 360.0
                    if (control.colorSpace === AU.ColorSpace.HCT) {
                        control._hctHue = deg
                        control._commitFromHct()
                    } else {
                        control._hue = deg
                        control._commitFromHsv()
                    }
                }

                onPressed: (mouse) => {
                    control._hueDragging = true
                    updateHue(mouse.x)
                }
                onPositionChanged: (mouse) => {
                    if (pressed)
                        updateHue(mouse.x)
                }
                onReleased: control._hueDragging = false
                onCanceled: control._hueDragging = false
            }
        }

        // Optional Alpha Bar with checkerboard
        Item {
            id: alphaBar
            objectName: "colorPickerAlphaBar"
            visible: control.alphaEnabled
            Layout.fillWidth: true
            Layout.preferredWidth: 240
            Layout.preferredHeight: 16

            Rectangle {
                id: alphaTrack
                anchors.verticalCenter: alphaBar.verticalCenter
                anchors.left: alphaBar.left
                anchors.right: alphaBar.right
                height: 12
                radius: 6
                clip: true
                antialiasing: true

                Image {
                    anchors.fill: alphaTrack
                    fillMode: Image.Tile
                    smooth: false
                    source: control.AU.ThemeScope.effectiveDark
                        ? "qrc:/qt/qml/Aether/UI/assets/checker_dark.png"
                        : "qrc:/qt/qml/Aether/UI/assets/checker_light.png"
                }

                Rectangle {
                    anchors.centerIn: alphaTrack
                    rotation: -90
                    width: alphaTrack.height
                    height: alphaTrack.width
                    gradient: Gradient {
                        GradientStop {
                            position: 0.0
                            color: "transparent"
                        }
                        GradientStop {
                            position: 1.0
                            color: control._opaqueColor
                        }
                    }
                }

                Rectangle {
                    anchors.fill: alphaTrack
                    radius: alphaTrack.radius
                    color: "transparent"
                    border.width: AU.Theme.hairline
                    border.color: control.AU.ThemeScope.effectiveDark ? "#26FFFFFF" : "#1F000000"
                }
            }

            Item {
                id: alphaThumbWrap
                readonly property real usableW: Math.max(0.0, alphaBar.width - width)
                x: Math.max(0.0, Math.min(1.0, alphaPosSpring.value)) * usableW
                y: (alphaBar.height - height) * 0.5
                width: 16
                height: 16

                AU.ElevationShadow {
                    anchors.fill: alphaThumb
                    elevation: control._alphaDragging ? 3 : 2
                    radius: alphaThumb.radius
                    scale: alphaThumb.scale
                }

                Rectangle {
                    id: alphaThumb
                    anchors.fill: alphaThumbWrap
                    radius: 8
                    antialiasing: true
                    color: control.selectedColor
                    border.width: 2.5
                    border.color: "#FFFFFF"
                    scale: 1.0 + alphaGrabSpring.value * 0.22

                    Rectangle {
                        anchors.fill: alphaThumb
                        anchors.margins: -1
                        radius: alphaThumb.radius + 1
                        color: "transparent"
                        border.width: AU.Theme.hairline
                        border.color: "#44000000"
                    }
                }
            }

            MouseArea {
                anchors.fill: alphaBar
                enabled: control.enabled && control.alphaEnabled
                preventStealing: true
                cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                function updateAlpha(mx: real): void {
                    const pad = alphaThumbWrap.width * 0.5
                    const usable = Math.max(1.0, alphaBar.width - alphaThumbWrap.width)
                    const norm = Math.max(0.0, Math.min(1.0, (mx - pad) / usable))
                    control._applyAlpha(norm)
                }

                onPressed: (mouse) => {
                    control._alphaDragging = true
                    updateAlpha(mouse.x)
                }
                onPositionChanged: (mouse) => {
                    if (pressed)
                        updateAlpha(mouse.x)
                }
                onReleased: control._alphaDragging = false
                onCanceled: control._alphaDragging = false
            }
        }

        // Color space segmented switch + Hex + WCAG badge row
        RowLayout {
            Layout.fillWidth: true
            spacing: control.AU.ThemeScope.metrics.space8

            AU.SegmentedControl {
                id: spaceSeg
                objectName: "colorPickerSpaceSwitch"
                model: control._spaceLabels
                controlSize: AU.ControlSize.Small
                currentIndex: control.colorSpace
                Layout.fillWidth: true
                onActivated: (idx) => {
                    control.colorSpace = idx
                }
            }
        }

        // Optional numeric channel sliders
        ColumnLayout {
            id: slidersCol
            visible: control.showSliders
            Layout.fillWidth: true
            spacing: control.AU.ThemeScope.metrics.space4

            readonly property string label1: control.colorSpace === AU.ColorSpace.RGB ? "R" : "H"
            readonly property string label2: control.colorSpace === AU.ColorSpace.HCT
                ? "C"
                : (control.colorSpace === AU.ColorSpace.RGB ? "G" : "S")
            readonly property string label3: control.colorSpace === AU.ColorSpace.HCT
                ? "T"
                : (control.colorSpace === AU.ColorSpace.RGB ? "B" : "V")

            readonly property real max1: control.colorSpace === AU.ColorSpace.RGB ? 255.0 : 360.0
            readonly property real max2: control.colorSpace === AU.ColorSpace.HCT
                ? 120.0
                : (control.colorSpace === AU.ColorSpace.RGB ? 255.0 : 100.0)
            readonly property real max3: control.colorSpace === AU.ColorSpace.RGB ? 255.0 : 100.0

            readonly property real val1: control.colorSpace === AU.ColorSpace.HCT
                ? control._hctHue
                : (control.colorSpace === AU.ColorSpace.RGB ? control._rgbR : control._hue)
            readonly property real val2: control.colorSpace === AU.ColorSpace.HCT
                ? control._hctChroma
                : (control.colorSpace === AU.ColorSpace.RGB ? control._rgbG : control._sat * 100.0)
            readonly property real val3: control.colorSpace === AU.ColorSpace.HCT
                ? control._hctTone
                : (control.colorSpace === AU.ColorSpace.RGB ? control._rgbB : control._val * 100.0)

            RowLayout {
                Layout.fillWidth: true
                spacing: control.AU.ThemeScope.metrics.space8

                AU.Text {
                    text: slidersCol.label1
                    typescale: "labelSmall"
                    monospace: true
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    Layout.preferredWidth: 14
                }
                AU.Slider {
                    id: ch1Slider
                    objectName: "colorPickerChannel1Slider"
                    from: 0
                    to: slidersCol.max1
                    stepSize: 1
                    value: Math.round(slidersCol.val1)
                    controlSize: AU.ControlSize.Small
                    showValueBubble: false
                    Layout.fillWidth: true
                    onMoved: control._applyChannelValue(0, ch1Slider.value)
                }
                AU.Text {
                    text: Math.round(slidersCol.val1) + (control.colorSpace === AU.ColorSpace.RGB ? "" : "\u00B0")
                    typescale: "labelSmall"
                    tabularNumbers: true
                    horizontalAlignment: Text.AlignRight
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    Layout.preferredWidth: 32
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: control.AU.ThemeScope.metrics.space8

                AU.Text {
                    text: slidersCol.label2
                    typescale: "labelSmall"
                    monospace: true
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    Layout.preferredWidth: 14
                }
                AU.Slider {
                    id: ch2Slider
                    objectName: "colorPickerChannel2Slider"
                    from: 0
                    to: slidersCol.max2
                    stepSize: 1
                    value: Math.round(slidersCol.val2)
                    controlSize: AU.ControlSize.Small
                    showValueBubble: false
                    Layout.fillWidth: true
                    onMoved: control._applyChannelValue(1, ch2Slider.value)
                }
                AU.Text {
                    text: Math.round(slidersCol.val2) + (control.colorSpace === AU.ColorSpace.HSV ? "%" : "")
                    typescale: "labelSmall"
                    tabularNumbers: true
                    horizontalAlignment: Text.AlignRight
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    Layout.preferredWidth: 32
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: control.AU.ThemeScope.metrics.space8

                AU.Text {
                    text: slidersCol.label3
                    typescale: "labelSmall"
                    monospace: true
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    Layout.preferredWidth: 14
                }
                AU.Slider {
                    id: ch3Slider
                    objectName: "colorPickerChannel3Slider"
                    from: 0
                    to: slidersCol.max3
                    stepSize: 1
                    value: Math.round(slidersCol.val3)
                    controlSize: AU.ControlSize.Small
                    showValueBubble: false
                    Layout.fillWidth: true
                    onMoved: control._applyChannelValue(2, ch3Slider.value)
                }
                AU.Text {
                    text: Math.round(slidersCol.val3) + (control.colorSpace === AU.ColorSpace.HSV ? "%" : "")
                    typescale: "labelSmall"
                    tabularNumbers: true
                    horizontalAlignment: Text.AlignRight
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    Layout.preferredWidth: 32
                }
            }
        }

        // Hex Input + Live WCAG Contrast Badge
        RowLayout {
            Layout.fillWidth: true
            spacing: control.AU.ThemeScope.metrics.space8

            Rectangle {
                id: previewWell
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                radius: control.AU.ThemeScope.metrics.radiusSm
                clip: true
                antialiasing: true
                border.width: AU.Theme.hairline
                border.color: control.AU.ThemeScope.colors.outlineVariant

                Image {
                    anchors.fill: previewWell
                    visible: control.alphaEnabled && control.selectedColor.a < 0.999
                    fillMode: Image.Tile
                    smooth: false
                    source: control.AU.ThemeScope.effectiveDark
                        ? "qrc:/qt/qml/Aether/UI/assets/checker_dark.png"
                        : "qrc:/qt/qml/Aether/UI/assets/checker_light.png"
                }

                Rectangle {
                    anchors.fill: previewWell
                    color: control.selectedColor
                }
            }

            AU.TextField {
                id: hexField
                objectName: "colorPickerHexInput"
                controlSize: AU.ControlSize.Small
                monospace: true
                tabularNumbers: true
                invalid: control._hexInvalid
                placeholderText: "#RRGGBB"
                maximumLength: control.alphaEnabled ? 9 : 7
                Layout.fillWidth: true
                Layout.preferredWidth: 100

                onTextEdited: {
                    const parsed = colorMath.parseHex(hexField.text)
                    if (parsed.ok) {
                        control._hexInvalid = false
                        const hsv = colorMath.colorToHsv(parsed.color)
                        const c = colorMath.hsvToColor(
                            hsv.h,
                            hsv.s,
                            hsv.v,
                            control.alphaEnabled ? hsv.a : 1.0
                        )
                        control._syncingColor = true
                        control._syncFromExternalColor(c, true)
                        control.selectedColor = c
                        control._syncingColor = false
                        control.colorModified(c)
                    } else {
                        control._hexInvalid = true
                    }
                }

                onAccepted: {
                    const parsed = colorMath.parseHex(hexField.text)
                    if (!parsed.ok) {
                        control._hexInvalid = true
                        hexField.shake()
                    }
                }

                onActiveFocusChanged: {
                    if (!hexField.activeFocus) {
                        const parsed = colorMath.parseHex(hexField.text)
                        if (!parsed.ok) {
                            control._hexInvalid = false
                            hexField.text = control._formattedHex
                        } else {
                            hexField.text = control._formattedHex
                        }
                    }
                }
            }

            AU.Tag {
                id: wcagBadge
                objectName: "colorPickerWcagBadge"
                visible: control.showWcagBadge
                controlSize: AU.ControlSize.Small
                tabularNumbers: true
                text: control._wcagRatio.toFixed(1) + ":1 " + control._wcagGrade
                tone: (control._wcagGrade === "AAA" || control._wcagGrade === "AA")
                    ? AU.Tone.Success
                    : (control._wcagGrade === "AA Large" ? AU.Tone.Warning : AU.Tone.Danger)
            }
        }

        // Swatches Grid with Shared Gliding Hover Ring & Scrubbing
        Item {
            id: swatchesContainer
            objectName: "colorPickerSwatches"
            visible: control._swatchCount > 0
            Layout.fillWidth: true
            Layout.preferredWidth: control._swatchCols * control._swatchStride - control._swatchGap
            Layout.preferredHeight: control._swatchRows > 0
                ? (control._swatchRows * control._swatchStride - control._swatchGap)
                : 0

            // Shared gliding hover ring (INTERACTION_SPEC.md Rule 2)
            Rectangle {
                id: swatchHoverRing
                objectName: "colorPickerSwatchHoverRing"
                z: 0
                x: hoverSwatchXSpring.value - 3
                y: hoverSwatchYSpring.value - 3
                width: control._swatchSize + 6
                height: control._swatchSize + 6
                radius: control.AU.ThemeScope.metrics.radiusSm + 2
                color: "transparent"
                border.width: 2
                border.color: control.AU.ThemeScope.colors.primary
                opacity: Math.max(0.0, Math.min(1.0, hoverSwatchOpacitySpring.value)) * 0.72
                visible: opacity > 0.005
                antialiasing: true
            }

            Repeater {
                id: swatchRepeater
                model: control.swatches

                delegate: Item {
                    id: swatchDelegate
                    required property int index

                    readonly property color swatchColor: control._parseSwatchColor(swatchDelegate.index)
                    readonly property bool isActive: swatchDelegate.index === control._activeSwatchIdx
                    readonly property bool isPressed: swatchDelegate.index === control._pressedSwatchIdx
                    readonly property int colIdx: swatchDelegate.index % control._swatchCols
                    readonly property int rowIdx: Math.floor(swatchDelegate.index / control._swatchCols)

                    x: swatchDelegate.colIdx * control._swatchStride
                    y: swatchDelegate.rowIdx * control._swatchStride
                    width: control._swatchSize
                    height: control._swatchSize
                    z: swatchDelegate.isActive ? 2 : 1

                    Rectangle {
                        id: swatchChip
                        objectName: "colorPickerSwatchItem"
                        anchors.fill: swatchDelegate
                        radius: control.AU.ThemeScope.metrics.radiusSm
                        color: swatchDelegate.swatchColor
                        antialiasing: true
                        scale: swatchDelegate.isActive
                            ? (1.0 + swatchGrabSpring.value * 0.12)
                            : (swatchDelegate.isPressed ? 0.92 : 1.0)
                        border.width: swatchDelegate.isActive ? 2 : AU.Theme.hairline
                        border.color: swatchDelegate.isActive
                            ? control.AU.ThemeScope.colors.primary
                            : (control.AU.ThemeScope.effectiveDark ? "#28FFFFFF" : "#22000000")

                        Behavior on scale {
                            enabled: !AU.Theme.reduceMotion && !swatchDelegate.isActive
                            NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
                        }

                        AU.Icon {
                            anchors.centerIn: swatchChip
                            visible: swatchDelegate.isActive
                            name: AU.IconName.Check
                            size: 14
                            color: colorMath.contrastRatio(swatchDelegate.swatchColor, "#FFFFFF") >= 4.5
                                ? "#FFFFFF"
                                : "#111827"
                        }
                    }
                }
            }

            MouseArea {
                id: swatchMouseArea
                anchors.fill: swatchesContainer
                enabled: control.enabled && control._swatchCount > 0
                hoverEnabled: true
                preventStealing: true
                cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onPositionChanged: (mouse) => {
                    const idx = control._swatchIndexAt(mouse.x, mouse.y)
                    if (!control._swatchHoverPrimed && idx >= 0) {
                        const cx = (idx % control._swatchCols) * control._swatchStride
                        const cy = Math.floor(idx / control._swatchCols) * control._swatchStride
                        hoverSwatchXSpring.snapTo(cx)
                        hoverSwatchYSpring.snapTo(cy)
                        control._swatchHoverPrimed = true
                    }
                    control._hoveredSwatchIdx = idx
                    if (pressed && idx >= 0) {
                        control._swatchDragging = true
                        control._pressedSwatchIdx = idx
                        control._selectSwatchAt(idx)
                    }
                }

                onExited: {
                    control._hoveredSwatchIdx = -1
                    control._swatchHoverPrimed = false
                }

                onPressed: (mouse) => {
                    const idx = control._swatchIndexAt(mouse.x, mouse.y)
                    control._pressedSwatchIdx = idx
                    if (idx >= 0) {
                        control._swatchDragging = true
                        control._selectSwatchAt(idx)
                    }
                }

                onReleased: {
                    control._swatchDragging = false
                    control._pressedSwatchIdx = -1
                }

                onCanceled: {
                    control._swatchDragging = false
                    control._pressedSwatchIdx = -1
                }
            }
        }
    }
}
