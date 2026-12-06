pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Switch {
    id: control

    property int tone: AU.Tone.Primary
    property string description: ""
    property int controlSize: AU.ControlSize.Standard
    property bool showIcons: false
    property bool loading: false

    readonly property bool springRunning: thumbSpring.running || pressSpring.running

    readonly property int _trackW: control.controlSize === AU.ControlSize.Small
        ? 36
        : (control.controlSize === AU.ControlSize.Large ? 52 : 44)
    readonly property int _trackH: control.controlSize === AU.ControlSize.Small
        ? 20
        : (control.controlSize === AU.ControlSize.Large ? 28 : 24)
    readonly property real _trackMargin: 3.0
    readonly property int _thumbBase: control._trackH - 6
    readonly property real _thumbStretch: control.controlSize === AU.ControlSize.Small
        ? 3.0
        : 4.0
    readonly property real _textOffset: (control.text.length > 0 || control.description.length > 0)
        ? (control._trackW + control.spacing)
        : control._trackW

    readonly property color _toneColor: {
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
            return control.AU.ThemeScope.colors.secondary
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _onToneColor: {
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
            return control.AU.ThemeScope.colors.onSecondary
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.onPrimary
        }
    }

    readonly property color _thumbFill: {
        if (!control.enabled) {
            if (control.checked) {
                return control.AU.ThemeScope.effectiveDark
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.surfaceContainerLowest
            }
            return control.AU.ThemeScope.effectiveDark
                ? control.AU.ThemeScope.colors.outlineVariant
                : control.AU.ThemeScope.colors.outline
        }
        if (control.checked)
            return control._onToneColor
        if (control.AU.ThemeScope.effectiveDark) {
            return (control.hovered || control.down)
                ? control.AU.ThemeScope.colors.onSurface
                : control.AU.ThemeScope.colors.onSurfaceVariant
        }
        return control.AU.ThemeScope.colors.surfaceContainerLowest
    }

    readonly property color _thumbBorderColor: {
        if (!control.enabled)
            return control.AU.ThemeScope.colors.outlineVariant
        return control.AU.ThemeScope.effectiveDark
            ? control.AU.ThemeScope.colors.outlineVariant
            : control.AU.ThemeScope.colors.outline
    }

    readonly property color _trackBorderColor: !control.enabled
        ? control.AU.ThemeScope.colors.outlineVariant
        : ((control.hovered || control.visualFocus)
            ? control.AU.ThemeScope.colors.onSurface
            : control.AU.ThemeScope.colors.outline)

    property real _firstLineHeight: 20.0

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 0
    spacing: (control.text.length > 0 || control.description.length > 0)
        ? control.AU.ThemeScope.metrics.space8
        : 0

    implicitWidth: Math.max(
        trackContainer.implicitWidth,
        control.implicitContentWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.AU.ThemeScope.metrics.smallControlHeight,
        trackContainer.implicitHeight,
        control.implicitContentHeight + control.topPadding + control.bottomPadding
    )

    AU.SpringBehavior {
        id: thumbSpring
        preset: "custom"
        stiffness: control.down ? 1800.0 : 780.0
        dampingRatio: control.down ? 0.90 : 0.66
        targetValue: control.visualPosition
    }

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: control.down ? 1500.0 : 900.0
        dampingRatio: control.down ? 0.62 : 0.60
        targetValue: (control.enabled && !control.loading && control.down) ? 1.0 : 0.0
    }

    readonly property real _velNorm: AU.Theme.reduceMotion
        ? 0.0
        : Math.min(1.0, Math.abs(thumbSpring.velocity) / 14.0)
    readonly property real _stretchX: 1.0 + control._velNorm * 0.14
    readonly property real _squashY: 1.0 - control._velNorm * 0.08

    Keys.onSpacePressed: (event) => {
        if (control.loading)
            event.accepted = true
    }

    HoverHandler {
        cursorShape: (control.enabled && !control.loading) ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    // Intercept clicks while loading without dimming into disabled visuals
    MouseArea {
        z: 10
        anchors.fill: control
        visible: control.loading
        enabled: control.loading
        preventStealing: true
        cursorShape: Qt.ArrowCursor
        onPressed: (mouse) => { mouse.accepted = true }
    }

    indicator: Item {
        id: trackContainer
        x: control.leftPadding
        y: control.description.length > 0
            ? (control.topPadding + Math.round((control._firstLineHeight - trackContainer.height) * 0.5))
            : Math.round((control.height - trackContainer.height) * 0.5)
        implicitWidth: control._trackW
        implicitHeight: control._trackH
        width: control._trackW
        height: control._trackH

        Rectangle {
            id: track
            objectName: "switchTrack"
            anchors.fill: trackContainer
            radius: control._trackH * 0.5
            antialiasing: true
            color: {
                if (!control.enabled) {
                    return control.checked
                        ? control.AU.ThemeScope.colors.outlineVariant
                        : control.AU.ThemeScope.colors.surfaceContainer
                }
                return control.checked
                    ? control._toneColor
                    : control.AU.ThemeScope.colors.surfaceContainerHighest
            }
            border.width: (!control.enabled || !control.checked) ? 1.5 : 0
            border.color: control._trackBorderColor

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation {
                    duration: 140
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

            AU.StateLayer {
                id: trackStateLayer
                radius: track.radius
                hovered: control.enabled && !control.loading && control.hovered
                pressed: control.enabled && !control.loading && control.down
                stateColor: control.checked
                    ? control._onToneColor
                    : control.AU.ThemeScope.colors.onSurface
            }

            AU.ElevationShadow {
                id: thumbShadow
                z: 1
                x: thumb.x
                y: thumb.y
                width: thumb.width
                height: thumb.height
                elevation: !control.enabled ? 0 : (control.down ? 3 : 1)
                radius: thumb.radius
                transform: Scale {
                    origin.x: thumb.width * 0.5
                    origin.y: thumb.height * 0.5
                    xScale: thumb.grabScaleX * control._stretchX
                    yScale: thumb.grabScaleY * control._squashY
                }
            }

            Rectangle {
                id: thumb
                z: 2
                objectName: "switchThumb"
                readonly property real _effPos: Math.max(0.0, Math.min(1.0, thumbSpring.value))
                readonly property real grabScaleX: 1.0 + pressSpring.value * (10.0 / Math.max(12.0, thumb.width))
                readonly property real grabScaleY: 1.0 + pressSpring.value * (10.0 / Math.max(12.0, control._thumbBase))
                y: Math.round((track.height - thumb.height) * 0.5)
                x: control._trackMargin + thumb._effPos * (track.width - 2.0 * control._trackMargin - thumb.width)
                width: control._thumbBase + pressSpring.value * control._thumbStretch
                height: control._thumbBase
                radius: control._thumbBase * 0.5
                antialiasing: true
                color: control._thumbFill
                border.width: (control.enabled && control.checked && !control.down) ? 0 : AU.Theme.hairline
                border.color: control._thumbBorderColor

                transform: Scale {
                    origin.x: thumb.width * 0.5
                    origin.y: thumb.height * 0.5
                    xScale: thumb.grabScaleX * control._stretchX
                    yScale: thumb.grabScaleY * control._squashY
                }

                Behavior on color {
                    enabled: !AU.Theme.reduceMotion
                    ColorAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }

                AU.Icon {
                    id: thumbIcon
                    objectName: "switchThumbIcon"
                    visible: control.showIcons && !control.loading
                    anchors.centerIn: thumb
                    name: control.checked ? AU.IconName.Check : AU.IconName.Close
                    size: Math.max(10, control._thumbBase - 6)
                    color: control.checked
                        ? control._toneColor
                        : (control.AU.ThemeScope.effectiveDark
                            ? control.AU.ThemeScope.colors.surfaceContainerHighest
                            : control.AU.ThemeScope.colors.onSurfaceVariant)
                    opacity: control.enabled ? 1.0 : 0.55
                }

                AU.BusyIndicator {
                    id: loadingSpinner
                    objectName: "switchLoadingSpinner"
                    visible: control.loading
                    running: control.loading
                    anchors.centerIn: thumb
                    indicatorSize: Math.max(8, control._thumbBase - 8)
                    strokeWidth: 1.5
                    tone: control.tone
                }
            }

            AU.FocusRing {
                id: focusRing
                active: control.visualFocus
                tone: control.tone === AU.Tone.Neutral ? AU.Tone.Primary : control.tone
                targetRadius: track.radius
                gap: control.AU.ThemeScope.metrics.focusRingGap
                ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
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
                objectName: "switchDescription"
                visible: control.description.length > 0
                width: labelCol.width > 0 ? labelCol.width : descLabel.implicitWidth
                text: control.description
                typescale: "bodySmall"
                color: control.enabled
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline
                wrapMode: Text.WordWrap
            }
        }
    }
}
