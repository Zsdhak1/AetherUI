pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property color color: "#2563EB"
    property bool alphaEnabled: true
    property int colorSpace: AU.ColorSpace.HSV
    property list<string> swatches: [
        "#2563EB", "#0F766E", "#7C3AED", "#DC2626",
        "#D97706", "#16A34A", "#0284C7", "#DB2777"
    ]
    property bool showWcagBadge: true
    property int controlSize: AU.ControlSize.Standard
    property bool invalid: false

    property bool _pickerLoaded: false

    readonly property ColorPicker _loadedPicker: pickerLoader.item as ColorPicker
    readonly property bool popupOpened: colorPopover.opened
    readonly property bool springRunning: focusExpandSpring.running
        || pressSpring.running
        || chevronSpring.running
        || colorPopover.springRunning
        || (control._loadedPicker !== null && control._loadedPicker.springRunning)

    signal colorModified(color value)

    AU.ColorMath {
        id: colorMath
    }

    readonly property bool _focused: control.activeFocus || colorPopover.opened
    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return control.AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return control.AU.ThemeScope.metrics.controlHeight + 6
        return control.AU.ThemeScope.metrics.controlHeight
    }

    readonly property int _padH: control.AU.ThemeScope.metrics.formPaddingH
    readonly property int _swatchSize: control.controlSize === AU.ControlSize.Small
        ? 16
        : (control.controlSize === AU.ControlSize.Large ? 22 : 18)
    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : control.AU.ThemeScope.metrics.iconSizeButton

    readonly property string _hexLabel: colorMath.toHex(
        control.color,
        control.alphaEnabled && control.color.a < 0.999
    )

    function open(): void {
        if (!control.enabled)
            return
        control._pickerLoaded = true
        colorPopover.openFor(control)
    }

    function close(): void {
        colorPopover.close()
    }

    function toggle(): void {
        if (!control.enabled)
            return
        control._pickerLoaded = true
        colorPopover.toggleFor(control)
    }

    AU.SpringBehavior {
        id: focusExpandSpring
        preset: "custom"
        stiffness: control._focused ? 520.0 : 560.0
        dampingRatio: control._focused ? 0.42 : 0.52
        targetValue: (control.enabled && control._focused) ? 1.0 : 0.0
    }

    readonly property real _focusExpand: focusExpandSpring.value * 2.0

    on_FocusedChanged: {
        if (control.enabled && control._focused && !AU.Theme.reduceMotion) {
            focusExpandSpring.solver.velocity = Math.max(focusExpandSpring.solver.velocity, 12.0)
        }
    }

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: triggerMouse.pressed ? 1600.0 : 900.0
        dampingRatio: triggerMouse.pressed ? 0.85 : 0.62
        targetValue: (control.enabled && triggerMouse.pressed) ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: chevronSpring
        preset: "custom"
        stiffness: 560.0
        dampingRatio: 0.56
        targetValue: colorPopover.opened ? 180.0 : 0.0
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 0
    implicitWidth: Math.max(132, contentRow.implicitWidth + control._padH * 2)
    implicitHeight: control._targetHeight

    Keys.onSpacePressed: (event) => {
        if (control.enabled) {
            control.toggle()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: (event) => {
        if (control.enabled) {
            control.toggle()
            event.accepted = true
        }
    }

    Keys.onDownPressed: (event) => {
        if (control.enabled && !colorPopover.opened) {
            control.open()
            event.accepted = true
        }
    }

    background: Item {
        id: bgHost
        implicitWidth: 132
        implicitHeight: control._targetHeight

        Rectangle {
            id: bgRect
            objectName: "colorWellBackground"
            x: -control._focusExpand
            y: -control._focusExpand
            width: Math.max(0.0, bgHost.width + control._focusExpand * 2.0)
            height: Math.max(0.0, bgHost.height + control._focusExpand * 2.0)
            radius: control.AU.ThemeScope.metrics.radiusSm + Math.max(0.0, control._focusExpand) * 0.5
            antialiasing: true
            color: !control.enabled
                ? control.AU.ThemeScope.colors.surfaceContainer
                : (control.AU.ThemeScope.effectiveDark
                    ? control.AU.ThemeScope.colors.surfaceContainerLow
                    : control.AU.ThemeScope.colors.surfaceContainerLowest)
            border.width: AU.Theme.hairline
            border.color: {
                if (control.invalid)
                    return control.AU.ThemeScope.colors.danger
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outlineVariant
                if (control._focused)
                    return control.AU.ThemeScope.colors.primary
                if (control.hovered)
                    return control.AU.ThemeScope.colors.outline
                return control.AU.ThemeScope.colors.outlineVariant
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            transform: Scale {
                origin.x: bgRect.width * 0.5
                origin.y: bgRect.height * 0.5
                xScale: 1.0 - pressSpring.value * 0.025
                yScale: 1.0 - pressSpring.value * 0.025
            }

            AU.StateLayer {
                hovered: control.enabled && control.hovered
                pressed: control.enabled && triggerMouse.pressed
                radius: bgRect.radius
                stateColor: control.AU.ThemeScope.colors.onSurface
            }

            Rectangle {
                id: focusHalo
                objectName: "colorWellFocusHalo"
                z: -1
                readonly property real _haloSpread: Math.max(0.0, focusExpandSpring.value)
                readonly property real _haloOpacity: Math.min(1.0, focusHalo._haloSpread)
                anchors.fill: bgRect
                anchors.margins: -3.0 * focusHalo._haloSpread
                radius: bgRect.radius + 3.0 * focusHalo._haloSpread
                color: "transparent"
                readonly property color haloAccent: control.invalid
                    ? control.AU.ThemeScope.colors.danger
                    : control.AU.ThemeScope.colors.primary
                border.width: 4
                border.color: AU.Theme.withAlpha(focusHalo.haloAccent, control.AU.ThemeScope.effectiveDark ? 0.26 : 0.18)
                opacity: focusHalo._haloOpacity
                visible: focusHalo.opacity > 0.005
                antialiasing: true
            }
        }
    }

    contentItem: Item {
        id: contentRoot
        implicitWidth: contentRow.implicitWidth + control._padH * 2
        implicitHeight: control._targetHeight

        transform: Scale {
            origin.x: contentRoot.width * 0.5
            origin.y: contentRoot.height * 0.5
            xScale: 1.0 - pressSpring.value * 0.025
            yScale: 1.0 - pressSpring.value * 0.025
        }

        RowLayout {
            id: contentRow
            anchors.fill: contentRoot
            anchors.leftMargin: control._padH
            anchors.rightMargin: control._padH
            spacing: control.AU.ThemeScope.metrics.space8

            Rectangle {
                id: wellSwatch
                objectName: "colorWellSwatch"
                Layout.preferredWidth: control._swatchSize
                Layout.preferredHeight: control._swatchSize
                Layout.alignment: Qt.AlignVCenter
                radius: control.AU.ThemeScope.metrics.radiusXs
                clip: true
                antialiasing: true
                border.width: AU.Theme.hairline
                border.color: control.AU.ThemeScope.effectiveDark ? "#33FFFFFF" : "#24000000"

                Image {
                    anchors.fill: wellSwatch
                    visible: control.alphaEnabled && control.color.a < 0.999
                    fillMode: Image.Tile
                    smooth: false
                    source: control.AU.ThemeScope.effectiveDark
                        ? "qrc:/qt/qml/Aether/UI/assets/checker_dark.png"
                        : "qrc:/qt/qml/Aether/UI/assets/checker_light.png"
                }

                Rectangle {
                    anchors.fill: wellSwatch
                    color: control.color
                }
            }

            AU.Text {
                id: hexLabel
                objectName: "colorWellHexLabel"
                text: control._hexLabel
                typescale: control.controlSize === AU.ControlSize.Small ? "labelSmall" : "labelMedium"
                monospace: true
                tabularNumbers: true
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurface
                    : control.AU.ThemeScope.colors.onSurfaceVariant
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            AU.Icon {
                id: chevronIcon
                objectName: "colorWellChevron"
                name: AU.IconName.ExpandMore
                size: control._iconSize
                rotation: chevronSpring.value
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline
                Layout.alignment: Qt.AlignVCenter
            }
        }

        MouseArea {
            id: triggerMouse
            anchors.fill: contentRoot
            enabled: control.enabled
            hoverEnabled: true
            cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: {
                control.forceActiveFocus(Qt.MouseFocusReason)
                control.toggle()
            }
        }
    }

    AU.Popover {
        id: colorPopover
        objectName: "colorWellPopover"
        target: control
        padding: 0
        showArrow: true

        onAboutToShow: {
            control._pickerLoaded = true
            colorPopover.AU.ThemeScope.syncFrom(control)
            if (control._loadedPicker)
                control._loadedPicker.AU.ThemeScope.syncFrom(control)
        }

        Loader {
            id: pickerLoader
            active: control._pickerLoaded || colorPopover.visible
            sourceComponent: ColorPicker {
                objectName: "colorWellPicker"
                selectedColor: control.color
                alphaEnabled: control.alphaEnabled
                colorSpace: control.colorSpace
                swatches: control.swatches
                showWcagBadge: control.showWcagBadge
                contrastReferenceColor: control.AU.ThemeScope.colors.surface

                Component.onCompleted: AU.ThemeScope.syncFrom(control)

                onColorSpaceChanged: {
                    if (control.colorSpace !== colorSpace)
                        control.colorSpace = colorSpace
                }

                onColorModified: (value) => {
                    control.color = value
                    control.colorModified(value)
                }
            }
        }
    }
}
