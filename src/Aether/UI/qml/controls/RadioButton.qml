pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.RadioButton {
    id: control

    property int tone: AU.Tone.Primary
    property string description: ""
    property bool invalid: false
    property int controlSize: AU.ControlSize.Standard

    readonly property bool springRunning: circleSpring.running || dotSpring.running
    readonly property int _boxSize: control.controlSize === AU.ControlSize.Small
        ? 16
        : (control.controlSize === AU.ControlSize.Large ? 20 : 18)
    readonly property int _dotSize: control.controlSize === AU.ControlSize.Small ? 6 : 8
    readonly property real _textOffset: (control.text.length > 0 || control.description.length > 0)
        ? (control._boxSize + control.spacing)
        : control._boxSize

    readonly property color _toneBase: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.inverseSurface
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _toneOnBase: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfo
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccess
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDanger
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.inverseOnSurface
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.onPrimary
        }
    }

    readonly property color _activeFill: (control.invalid && control.enabled)
        ? control.AU.ThemeScope.colors.danger
        : control._toneBase

    readonly property color _activeOnFill: (control.invalid && control.enabled)
        ? control.AU.ThemeScope.colors.onDanger
        : control._toneOnBase

    readonly property color _circleFill: !control.enabled
        ? (control.checked
            ? control.AU.ThemeScope.colors.surfaceContainerHighest
            : control.AU.ThemeScope.colors.surfaceContainer)
        : (control.checked
            ? control._activeFill
            : control.AU.ThemeScope.colors.surfaceContainerLowest)

    readonly property color _onToneColor: control.enabled
        ? control._activeOnFill
        : control.AU.ThemeScope.colors.onSurfaceVariant

    readonly property color _circleBorder: !control.enabled
        ? control.AU.ThemeScope.colors.outlineVariant
        : (control.invalid
            ? control.AU.ThemeScope.colors.danger
            : ((control.hovered || control.visualFocus)
                ? control.AU.ThemeScope.colors.onSurface
                : control.AU.ThemeScope.colors.outline))

    property real _firstLineHeight: 20.0

    implicitWidth: Math.max(
        control.implicitBackgroundWidth + control.leftInset + control.rightInset,
        control.implicitContentWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.AU.ThemeScope.metrics.smallControlHeight,
        control.implicitContentHeight + control.topPadding + control.bottomPadding,
        indicatorRoot.implicitHeight + control.topPadding + control.bottomPadding
    )

    padding: 5
    spacing: 8
    hoverEnabled: true
    activeFocusOnTab: true

    AU.SpringBehavior {
        id: circleSpring
        preset: "custom"
        stiffness: control.down ? 1800.0 : 900.0
        dampingRatio: control.down ? 0.72 : 0.56
        targetValue: (control.enabled && control.down) ? 0.88 : 1.0
    }

    AU.SpringBehavior {
        id: dotSpring
        preset: "custom"
        stiffness: control.checked ? 950.0 : 1400.0
        dampingRatio: control.checked ? 0.54 : 0.86
        targetValue: control.checked ? 1.0 : 0.0
    }

    HoverHandler {
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    indicator: Item {
        id: indicatorRoot
        x: control.leftPadding
        y: control.description.length > 0
            ? (control.topPadding + Math.round((control._firstLineHeight - indicatorRoot.height) * 0.5))
            : (control.topPadding + (control.availableHeight - indicatorRoot.height) * 0.5)
        implicitWidth: control._boxSize
        implicitHeight: control._boxSize
        width: control._boxSize
        height: control._boxSize

        Item {
            id: haloContainer
            anchors.centerIn: indicatorRoot
            width: control._boxSize + 10
            height: control._boxSize + 10

            AU.StateLayer {
                hovered: control.enabled && control.hovered
                pressed: control.enabled && control.down
                radius: haloContainer.width * 0.5
                stateColor: control.checked
                    ? control._activeFill
                    : (control.invalid ? control.AU.ThemeScope.colors.danger : control.AU.ThemeScope.colors.onSurface)
            }
        }

        Rectangle {
            id: indicatorCircle
            objectName: "radioIndicator"
            anchors.fill: indicatorRoot
            radius: indicatorCircle.width * 0.5
            antialiasing: true
            color: control._circleFill
            border.width: control.checked ? 0 : 1.5
            border.color: control._circleBorder
            scale: circleSpring.value
            transformOrigin: Item.Center

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }

            Rectangle {
                id: innerDot
                objectName: "radioInnerDot"
                x: (indicatorCircle.width - innerDot.width) * 0.5
                y: (indicatorCircle.height - innerDot.height) * 0.5
                width: control._dotSize
                height: control._dotSize
                radius: control._dotSize * 0.5
                antialiasing: true
                color: control._onToneColor
                scale: Math.max(0.0, dotSpring.value)
                transformOrigin: Item.Center
                visible: dotSpring.value > 0.005
            }

            AU.FocusRing {
                active: control.visualFocus
                tone: control.invalid
                    ? AU.Tone.Danger
                    : (control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone)
                targetRadius: indicatorCircle.radius
            }
        }
    }

    contentItem: Item {
        id: contentWrap
        readonly property real _naturalTextWidth: Math.max(
            control.text.length > 0 ? primaryLabel.implicitWidth : 0,
            control.description.length > 0 ? descLabel.implicitWidth : 0
        )
        implicitWidth: control._textOffset + contentWrap._naturalTextWidth
        implicitHeight: labelCol.implicitHeight

        Column {
            id: labelCol
            x: control._textOffset
            y: control.description.length > 0
                ? 0
                : Math.round((contentWrap.height - primaryLabel.implicitHeight) * 0.5)
            width: Math.max(0, contentWrap.width - control._textOffset)
            spacing: 2

            AU.Text {
                id: primaryLabel
                visible: control.text.length > 0
                width: labelCol.width > 0 ? labelCol.width : primaryLabel.implicitWidth
                text: control.text
                typescale: control.controlSize === AU.ControlSize.Small
                    ? "bodySmall"
                    : (control.controlSize === AU.ControlSize.Large ? "bodyLarge" : "bodyMedium")
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurface
                    : control.AU.ThemeScope.colors.onSurfaceVariant
                elide: Text.ElideRight

                onImplicitHeightChanged: control._firstLineHeight = primaryLabel.implicitHeight
                Component.onCompleted: control._firstLineHeight = primaryLabel.implicitHeight
            }

            AU.Text {
                id: descLabel
                objectName: "radioDescription"
                visible: control.description.length > 0
                width: labelCol.width > 0 ? labelCol.width : descLabel.implicitWidth
                text: control.description
                typescale: "bodySmall"
                color: !control.enabled
                    ? control.AU.ThemeScope.colors.outline
                    : (control.invalid
                        ? control.AU.ThemeScope.colors.danger
                        : control.AU.ThemeScope.colors.onSurfaceVariant)
                wrapMode: Text.WordWrap
            }
        }
    }
}
