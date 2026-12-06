pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property var model: []
    property int currentIndex: 0
    property int controlSize: AU.ControlSize.Standard
    property bool fillWidth: true
    readonly property bool springRunning: segSpring.running || grabSpring.running

    signal activated(int index)

    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return AU.ThemeScope.metrics.controlHeight + 6
        return AU.ThemeScope.metrics.controlHeight
    }

    readonly property int count: control._computeCount()
    property real _maxSegmentWidth: 56

    // Direct manipulation & hover tracking state
    property int _hoveredIndex: -1
    property real _hoverTargetIndex: 0.0
    property int _pressedIndex: -1
    property bool _hoverPillPrimed: false
    property bool _grabbedActive: false
    property bool _isDragging: false
    property real _pressStartX: 0.0
    property real _pressOriginPos: 0.0
    property real _dragPos: 0.0
    property real _pointerX: 0.0
    property real _pointerY: 0.0
    property bool _pointerInside: false

    readonly property int _visualIndex: (control._isDragging && control.count > 0)
        ? Math.max(0, Math.min(control.count - 1, Math.round(control._dragPos)))
        : control.currentIndex
    readonly property bool _showHoverPill: control.enabled && control._pointerInside && !control._isDragging
        && control._hoveredIndex >= 0 && control._hoveredIndex !== control._visualIndex && control.count > 0
    readonly property bool _pressOnHoverPill: control._showHoverPill && control._pressedIndex === control._hoveredIndex

    function _computeCount(): int {
        if (!control.model)
            return 0
        const len = control.model.length
        return typeof len === "number" ? len : 0
    }

    function _itemAt(idx: int): var {
        if (!control.model || idx < 0 || idx >= control.count)
            return null
        return control.model[idx]
    }

    function _labelAt(idx: int): string {
        const entry = control._itemAt(idx)
        if (entry === null || entry === undefined)
            return ""
        if (typeof entry === "string")
            return entry
        if (typeof entry === "object" && entry.label !== undefined && entry.label !== null)
            return String(entry.label)
        return String(entry)
    }

    function _iconAt(idx: int): int {
        const entry = control._itemAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object" && typeof entry.icon === "number")
            return entry.icon
        return AU.IconName.None
    }

    function _updateMaxSegmentWidth() {
        let maxW = 56
        for (let i = 0; i < segRepeater.count; ++i) {
            const segItem = segRepeater.itemAt(i)
            if (segItem && segItem.implicitWidth > maxW)
                maxW = segItem.implicitWidth
        }
        control._maxSegmentWidth = maxW
    }

    function _selectIndex(idx: int) {
        if (!control.enabled || control.count <= 0)
            return
        const clamped = Math.max(0, Math.min(control.count - 1, idx))
        if (clamped !== control.currentIndex)
            control.currentIndex = clamped
        control.activated(clamped)
    }

    function _applyRubberBand(rawPos: real): real {
        if (control.count <= 1)
            return 0.0
        const maxIdx = control.count - 1
        if (rawPos < 0.0) {
            const over = -rawPos
            return -(over * 0.22) / (1.0 + over * 0.45)
        }
        if (rawPos > maxIdx) {
            const over = rawPos - maxIdx
            return maxIdx + (over * 0.22) / (1.0 + over * 0.45)
        }
        return rawPos
    }

    function _indexAtX(px: real): int {
        if (control.count <= 0)
            return -1
        const w = Math.max(1.0, segContainer.width / control.count)
        return Math.max(0, Math.min(control.count - 1, Math.floor(px / w)))
    }

    onCountChanged: control._updateMaxSegmentWidth()
    onModelChanged: control._updateMaxSegmentWidth()

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 3

    implicitWidth: control.count > 0
        ? (control._maxSegmentWidth * control.count + 6)
        : 120
    implicitHeight: control._targetHeight

    Keys.onLeftPressed: (event) => {
        if (!control.enabled || control.count <= 0)
            return
        event.accepted = true
        if (control.currentIndex > 0)
            control._selectIndex(control.currentIndex - 1)
    }

    Keys.onRightPressed: (event) => {
        if (!control.enabled || control.count <= 0)
            return
        event.accepted = true
        if (control.currentIndex < control.count - 1)
            control._selectIndex(control.currentIndex + 1)
    }

    Keys.onPressed: (event) => {
        if (!control.enabled || control.count <= 0)
            return
        if (event.key === Qt.Key_Home) {
            event.accepted = true
            control._selectIndex(0)
        } else if (event.key === Qt.Key_End) {
            event.accepted = true
            control._selectIndex(control.count - 1)
        }
    }

    // Closed-form spring driving capsule slide (tracks pointer directly during drag, springs cleanly on tap/release)
    AU.SpringBehavior {
        id: segSpring
        preset: "custom"
        stiffness: control._isDragging ? 1800.0 : 780.0
        dampingRatio: control._isDragging ? 0.92 : 0.70
        targetValue: control.count > 0
            ? (control._isDragging
                ? control._dragPos
                : Math.max(0, Math.min(control.count - 1, control.currentIndex)))
            : 0
    }

    // Apple Liquid Glass grab lift: blooms smoothly beyond the track groove on press/drag
    AU.SpringBehavior {
        id: grabSpring
        preset: "custom"
        stiffness: control._grabbedActive ? 1600.0 : 950.0
        dampingRatio: control._grabbedActive ? 0.66 : 0.64
        targetValue: (control.enabled && control._grabbedActive) ? 1.0 : 0.0
    }

    // Velocity-proportional volume-preserving squash & stretch
    readonly property real _velNorm: AU.Theme.reduceMotion ? 0.0 : Math.min(1.0, Math.abs(segSpring.velocity) / 14.0)
    readonly property real _stretchX: 1.0 + control._velNorm * 0.10
    readonly property real _squashY: 1.0 - control._velNorm * 0.06

    on_HoveredIndexChanged: {
        if (control._hoveredIndex >= 0)
            control._hoverTargetIndex = control._hoveredIndex
    }

    // Shared sliding hover pill spring & subtle velocity stretch
    AU.SpringBehavior {
        id: hoverSpring
        preset: "custom"
        stiffness: 680.0
        dampingRatio: 0.72
        targetValue: control._hoverTargetIndex
    }

    readonly property real _hoverVelNorm: AU.Theme.reduceMotion ? 0.0 : Math.min(1.0, Math.abs(hoverSpring.velocity) / 16.0)
    readonly property real _hoverStretchX: 1.0 + control._hoverVelNorm * 0.06
    readonly property real _hoverSquashY: 1.0 - control._hoverVelNorm * 0.04

    // Magnetic pointer parallax on active capsule
    readonly property bool _magActive: !AU.Theme.reduceMotion && control.enabled && control._pointerInside
        && !control._isDragging && control._hoveredIndex === control.currentIndex && control.count > 0
    readonly property real _cellW: control.count > 0 ? Math.max(1.0, segContainer.width / control.count) : 1.0
    readonly property real _activeCellCenterX: (control.currentIndex + 0.5) * control._cellW
    readonly property real _normMagX: control._magActive
        ? Math.max(-1.0, Math.min(1.0, (control._pointerX - control._activeCellCenterX) / (control._cellW * 0.5)))
        : 0.0
    readonly property real _normMagY: (control._magActive && segContainer.height > 0)
        ? Math.max(-1.0, Math.min(1.0, (control._pointerY - segContainer.height * 0.5) / (segContainer.height * 0.5)))
        : 0.0
    readonly property real _magDamp: control._grabbedActive ? 0.45 : 1.0

    AU.SpringBehavior {
        id: magXSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normMagX * 2.2 * control._magDamp) : 0.0
    }

    AU.SpringBehavior {
        id: magYSpring
        preset: "custom"
        stiffness: control._magActive ? 420.0 : 520.0
        dampingRatio: control._magActive ? 0.78 : 0.64
        targetValue: control._magActive ? (control._normMagY * 1.2 * control._magDamp) : 0.0
    }

    background: Rectangle {
        id: track
        implicitWidth: 180
        implicitHeight: control._targetHeight
        radius: AU.ThemeScope.metrics.radiusMd
        color: !control.enabled
            ? AU.ThemeScope.colors.surfaceContainer
            : (AU.ThemeScope.effectiveDark
                ? AU.ThemeScope.colors.surfaceContainerLowest
                : AU.ThemeScope.colors.surfaceContainerHigh)
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: AU.ThemeScope.effectiveDark ? "#1CFFFFFF" : AU.ThemeScope.colors.outlineVariant

        readonly property real segWidth: control.count > 0
            ? Math.max(0, (track.width - 6) / control.count)
            : 0

        // Smart inter-segment hairline dividers (auto-fade when capsule or hover approaches)
        Repeater {
            model: Math.max(0, control.count - 1)

            Rectangle {
                id: interDivider
                required property int index
                readonly property bool hiddenByProximity:
                    Math.abs(segSpring.value - interDivider.index) < 0.72
                    || Math.abs(segSpring.value - (interDivider.index + 1)) < 0.72
                    || (control._showHoverPill && (Math.abs(hoverSpring.value - interDivider.index) < 0.65
                        || Math.abs(hoverSpring.value - (interDivider.index + 1)) < 0.65))

                x: Math.round(3 + (interDivider.index + 1) * track.segWidth)
                y: Math.round((track.height - height) * 0.5)
                width: AU.Theme.hairline
                height: Math.round(track.height * 0.44)
                color: AU.ThemeScope.effectiveDark ? "#28FFFFFF" : AU.ThemeScope.colors.outlineVariant
                opacity: interDivider.hiddenByProximity ? 0.0 : 0.75

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        // Shared elastic sliding hover pill (glides underneath the active capsule)
        Rectangle {
            id: hoverCapsule
            visible: control.count > 0 && opacity > 0.004
            x: 3 + hoverSpring.value * track.segWidth
            y: 3
            width: Math.max(0, track.segWidth)
            height: Math.max(0, track.height - 6)
            radius: Math.max(3, track.radius - 3)
            color: AU.ThemeScope.effectiveDark ? "#FFFFFF" : AU.ThemeScope.colors.onSurface
            opacity: control._showHoverPill
                ? (control._pressOnHoverPill
                    ? (AU.ThemeScope.effectiveDark ? 0.13 : 0.11)
                    : (AU.ThemeScope.effectiveDark ? 0.08 : 0.065))
                : 0.0

            property real _pillScale: control._showHoverPill
                ? (control._pressOnHoverPill ? 0.96 : 1.0)
                : 0.94

            Behavior on opacity {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: control._pressOnHoverPill ? 40 : 140
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on _pillScale {
                enabled: !AU.Theme.reduceMotion
                NumberAnimation {
                    duration: control._pressOnHoverPill ? 40 : 160
                    easing.type: Easing.OutCubic
                }
            }

            transform: Scale {
                origin.x: hoverCapsule.width * 0.5
                origin.y: hoverCapsule.height * 0.5
                xScale: hoverCapsule._pillScale * control._hoverStretchX
                yScale: hoverCapsule._pillScale * control._hoverSquashY
            }
        }

        AU.ElevationShadow {
            id: capsuleShadow
            z: 1
            x: capsule.x
            y: capsule.y
            width: capsule.width
            height: capsule.height
            visible: capsule.visible && control.enabled
            elevation: !control.enabled ? 0 : (control._isDragging ? 3 : (control._grabbedActive ? 2 : 1))
            radius: capsule.radius
            transform: [
                Scale {
                    origin.x: capsule.width * 0.5
                    origin.y: capsule.height * 0.5
                    xScale: capsule.grabScaleX * control._stretchX
                    yScale: capsule.grabScaleY * control._squashY
                },
                Translate {
                    x: magXSpring.value * 0.70
                    y: magYSpring.value * 0.70
                }
            ]
        }

        Rectangle {
            id: capsule
            z: 2
            objectName: "segmentedCapsule"
            readonly property real grabScaleX: 1.0 + grabSpring.value * (8.0 / Math.max(24.0, capsule.width))
            readonly property real grabScaleY: 1.0 + grabSpring.value * (8.0 / Math.max(16.0, capsule.height))
            visible: control.count > 0
                && control.currentIndex >= 0
                && control.currentIndex < control.count
            x: 3 + segSpring.value * track.segWidth
            y: 3
            width: Math.max(0, track.segWidth)
            height: Math.max(0, track.height - 6)
            radius: Math.max(3, track.radius - 3)
            color: {
                if (!control.enabled)
                    return AU.ThemeScope.colors.surfaceContainerHigh
                return AU.ThemeScope.effectiveDark
                    ? AU.ThemeScope.colors.surfaceContainerHighest
                    : AU.ThemeScope.colors.surfaceContainerLowest
            }
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: {
                if (!control.enabled)
                    return AU.ThemeScope.colors.outlineVariant
                if (AU.ThemeScope.effectiveDark)
                    return (control._grabbedActive || control._isDragging)
                        ? "#60FFFFFF"
                        : (control._hoveredIndex === control.currentIndex ? "#52FFFFFF" : "#3AFFFFFF")
                return (control._grabbedActive || control._isDragging)
                    ? "#2C000000"
                    : (control._hoveredIndex === control.currentIndex ? "#24000000" : "#18000000")
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120 }
            }

            transform: [
                Scale {
                    origin.x: capsule.width * 0.5
                    origin.y: capsule.height * 0.5
                    xScale: capsule.grabScaleX * control._stretchX
                    yScale: capsule.grabScaleY * control._squashY
                },
                Translate {
                    x: magXSpring.value
                    y: magYSpring.value
                }
            ]

            // Subtle dark-mode elevated surface tint + hover/grab sheen
            Rectangle {
                anchors.fill: capsule
                radius: capsule.radius
                color: "#FFFFFF"
                opacity: !control.enabled ? 0.0
                    : (AU.ThemeScope.effectiveDark
                        ? (control._grabbedActive ? 0.12
                            : ((control._isDragging || control._hoveredIndex === control.currentIndex) ? 0.08 : 0.04))
                        : 0.0)

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                }
            }

            // Cursor-following radial Gaussian specular sheen inside active capsule
            Item {
                anchors.fill: capsule
                clip: true

                Image {
                    id: capsuleGlow
                    readonly property real glowSize: Math.min(Math.max(capsule.width * 0.72, capsule.height * 1.4), capsule.height * 2.2)
                    readonly property real localPtrX: (control._pointerX + 3.0) - capsule.x
                    readonly property real localPtrY: (control._pointerY + 3.0) - capsule.y
                    readonly property real safeMarginX: Math.min(capsule.width * 0.5, glowSize * 0.34)
                    source: "qrc:/qt/qml/Aether/UI/assets/specular_glow.png"
                    width: glowSize
                    height: glowSize
                    x: Math.max(safeMarginX, Math.min(capsule.width - safeMarginX, localPtrX)) - glowSize * 0.5
                    y: (capsule.height * 0.5 + (localPtrY - capsule.height * 0.5) * 0.30) - glowSize * 0.5
                    opacity: (control.enabled && control._pointerInside && !control._grabbedActive
                        && control._hoveredIndex === control.currentIndex)
                        ? (AU.ThemeScope.effectiveDark ? 0.16 : 0.18)
                        : 0.0
                    visible: opacity > 0.005
                    smooth: true

                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                }
            }

            // Dynamic top specular highlight rim
            Rectangle {
                id: topSpecular
                visible: control.enabled
                x: capsule.radius * 0.5
                y: 1
                width: Math.max(0, capsule.width - capsule.radius)
                height: AU.Theme.hairline
                color: AU.ThemeScope.effectiveDark ? "#48FFFFFF" : "#66FFFFFF"
                opacity: control._grabbedActive ? 1.0 : 0.85

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
                }
            }
        }

        AU.FocusRing {
            id: focusRing
            active: control.visualFocus
            tone: AU.Tone.Primary
            targetRadius: track.radius
            gap: AU.ThemeScope.metrics.focusRingGap
            ringWidth: AU.ThemeScope.metrics.focusRingWidth
        }
    }

    contentItem: Item {
        id: segContainer

        Repeater {
            id: segRepeater
            model: control.count

            delegate: Item {
                id: segDelegate
                required property int index

                readonly property bool isSelected: segDelegate.index === control._visualIndex
                readonly property bool isHovered: control.enabled && control._hoveredIndex === segDelegate.index
                readonly property bool isPressedUnselected: control.enabled && control._pressedIndex === segDelegate.index && !segDelegate.isSelected
                readonly property string segmentLabel: control._labelAt(segDelegate.index)
                readonly property int segmentIcon: control._iconAt(segDelegate.index)
                readonly property bool hasIcon: segDelegate.segmentIcon !== AU.IconName.None
                readonly property bool hasLabel: segDelegate.segmentLabel.length > 0
                readonly property real cellWidth: control.count > 0
                    ? Math.max(0, segContainer.width / control.count)
                    : 0
                readonly property real _naturalContentWidth: (segDelegate.hasIcon ? segIcon.implicitWidth : 0)
                    + (segDelegate.hasIcon && segDelegate.hasLabel ? AU.ThemeScope.metrics.space6 : 0)
                    + (segDelegate.hasLabel ? segLabel.implicitWidth : 0)
                readonly property real _maxContentWidth: Math.max(0, segDelegate.width - AU.ThemeScope.metrics.space12)

                x: segDelegate.index * segDelegate.cellWidth
                y: 0
                width: segDelegate.cellWidth
                height: segContainer.height

                implicitWidth: Math.max(56, segDelegate._naturalContentWidth + AU.ThemeScope.metrics.space24)
                implicitHeight: segContainer.height

                onImplicitWidthChanged: control._updateMaxSegmentWidth()
                Component.onCompleted: control._updateMaxSegmentWidth()

                Row {
                    id: segRow
                    x: Math.round((segDelegate.width - segRow.width) * 0.5)
                    y: Math.round((segDelegate.height - segRow.height) * 0.5)
                    width: Math.min(segDelegate._naturalContentWidth, segDelegate._maxContentWidth)
                    height: Math.max(
                        segDelegate.hasIcon ? segIcon.height : 0,
                        segDelegate.hasLabel ? segLabel.height : 0
                    )
                    spacing: AU.ThemeScope.metrics.space6
                    scale: segDelegate.isSelected
                        ? (1.0 + grabSpring.value * 0.045)
                        : (segDelegate.isPressedUnselected ? 0.95 : 1.0)
                    opacity: segDelegate.isPressedUnselected ? 0.78 : 1.0

                    Behavior on scale {
                        enabled: !AU.Theme.reduceMotion && !segDelegate.isSelected
                        NumberAnimation {
                            duration: segDelegate.isPressedUnselected ? 45 : 120
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on opacity {
                        enabled: !AU.Theme.reduceMotion
                        NumberAnimation {
                            duration: segDelegate.isPressedUnselected ? 45 : 120
                            easing.type: Easing.OutCubic
                        }
                    }

                    transform: Translate {
                        x: segDelegate.index === control.currentIndex ? magXSpring.value * 1.30 : 0.0
                        y: segDelegate.index === control.currentIndex ? magYSpring.value * 1.30 : 0.0
                    }

                    AU.Icon {
                        id: segIcon
                        visible: segDelegate.hasIcon
                        y: Math.round((segRow.height - segIcon.height) * 0.5)
                        name: segDelegate.segmentIcon
                        filled: segDelegate.isSelected
                        size: control.controlSize === AU.ControlSize.Small ? 14 : 16
                        color: !control.enabled
                            ? AU.ThemeScope.colors.outline
                            : ((segDelegate.isSelected || segDelegate.isHovered)
                                ? AU.ThemeScope.colors.onSurface
                                : AU.ThemeScope.colors.onSurfaceVariant)

                        Behavior on color {
                            enabled: !AU.Theme.reduceMotion
                            ColorAnimation { duration: 140 }
                        }
                    }

                    AU.Text {
                        id: segLabel
                        visible: segDelegate.hasLabel
                        y: Math.round((segRow.height - segLabel.height) * 0.5)
                        width: Math.min(
                            segLabel.implicitWidth,
                            Math.max(0, segRow.width - (segDelegate.hasIcon ? (segIcon.width + segRow.spacing) : 0))
                        )
                        height: segLabel.implicitHeight
                        text: segDelegate.segmentLabel
                        typescale: segDelegate.isSelected ? "labelLarge" : "bodyMedium"
                        color: !control.enabled
                            ? AU.ThemeScope.colors.outline
                            : ((segDelegate.isSelected || segDelegate.isHovered)
                                ? AU.ThemeScope.colors.onSurface
                                : AU.ThemeScope.colors.onSurfaceVariant)
                        elide: Text.ElideRight

                        Behavior on color {
                            enabled: !AU.Theme.reduceMotion
                            ColorAnimation { duration: 140 }
                        }
                    }
                }
            }
        }

        // Unified direct-manipulation MouseArea (tap any segment OR grab & drag across segments with rubber-band edge)
        MouseArea {
            id: pointerArea
            anchors.fill: segContainer
            enabled: control.enabled
            hoverEnabled: true
            preventStealing: control._isDragging
            cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

            onPositionChanged: (mouse) => {
                control._pointerX = mouse.x
                control._pointerY = mouse.y
                control._pointerInside = true
                const idx = control._indexAtX(mouse.x)
                if (!control._hoverPillPrimed && idx >= 0) {
                    hoverSpring.snapTo(idx)
                    control._hoverPillPrimed = true
                }
                control._hoveredIndex = idx

                if (pressed && control.count > 1) {
                    if (!control._isDragging && Math.abs(mouse.x - control._pressStartX) > 5.0) {
                        control._isDragging = true
                        control._grabbedActive = true
                        if (control._pressedIndex !== control.currentIndex)
                            control._pressOriginPos = control._indexAtX(mouse.x)
                    }
                    if (control._isDragging) {
                        const cellW = Math.max(1.0, segContainer.width / control.count)
                        const rawPos = control._pressOriginPos + (mouse.x - control._pressStartX) / cellW
                        control._dragPos = control._applyRubberBand(rawPos)
                    }
                }
            }

            onExited: {
                control._pointerInside = false
                control._hoveredIndex = -1
                control._hoverPillPrimed = false
            }

            onPressed: (mouse) => {
                if (control.count <= 0)
                    return
                const idx = control._indexAtX(mouse.x)
                control._pressedIndex = idx
                control._pressStartX = mouse.x
                control._pressOriginPos = control.currentIndex
                control._dragPos = control.currentIndex
                control._grabbedActive = (idx === control.currentIndex)
                control._isDragging = false
            }

            onReleased: (mouse) => {
                if (control.count <= 0)
                    return
                const target = control._isDragging
                    ? Math.max(0, Math.min(control.count - 1, Math.round(control._dragPos)))
                    : control._indexAtX(mouse.x)
                control._isDragging = false
                control._grabbedActive = false
                control._pressedIndex = -1
                control._selectIndex(target)
            }

            onCanceled: {
                control._isDragging = false
                control._grabbedActive = false
                control._pressedIndex = -1
            }
        }
    }
}
