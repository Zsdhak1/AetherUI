pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string text: ""
    property int tone: AU.Tone.Neutral
    property int iconName: AU.IconName.None
    property bool iconFilled: true
    property bool outlined: false
    property bool closable: false
    property bool checkable: false
    property bool checked: false
    property bool clickable: false
    property bool pill: false
    property bool dot: false
    property bool showCheckmark: true
    property bool tabularNumbers: false
    property int controlSize: AU.ControlSize.Standard

    signal clicked()
    signal closed()

    readonly property bool springRunning: pressSpring.running || checkSpring.running

    readonly property bool _isInteractive: control.checkable || control.closable || control.clickable
    readonly property bool _isFilterUnchecked: control.checkable && !control.checked
    readonly property bool _isFilterChecked: control.checkable && control.checked
    readonly property bool _showAutoCheck: control.checkable
        && control.showCheckmark
        && control.iconName === AU.IconName.None
        && !control.dot
    readonly property bool _isCheckedNeutral: control.tone === AU.Tone.Neutral && control._isFilterChecked

    readonly property int _height: control.controlSize === AU.ControlSize.Small
        ? Math.max(20, control.AU.ThemeScope.metrics.smallControlHeight - 8)
        : (control.controlSize === AU.ControlSize.Large
            ? Math.max(30, control.AU.ThemeScope.metrics.smallControlHeight + 2)
            : Math.max(24, control.AU.ThemeScope.metrics.smallControlHeight - 4))
    readonly property int _padH: control.controlSize === AU.ControlSize.Small
        ? 7
        : (control.controlSize === AU.ControlSize.Large ? 12 : 9)
    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small
        ? 11
        : (control.controlSize === AU.ControlSize.Large ? 15 : 13)
    readonly property int _closeBtnSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : (control.controlSize === AU.ControlSize.Large ? 18 : 16)
    readonly property int _dotSize: control.controlSize === AU.ControlSize.Small
        ? 5
        : (control.controlSize === AU.ControlSize.Large ? 7 : 6)
    readonly property string _typescale: control.controlSize === AU.ControlSize.Small
        ? "labelSmall"
        : (control.controlSize === AU.ControlSize.Large ? "labelLarge" : "labelMedium")

    readonly property color _containerBg: {
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.primaryContainer
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Neutral:
        default:
            return control._isCheckedNeutral
                ? control.AU.ThemeScope.colors.primaryContainer
                : control.AU.ThemeScope.colors.surfaceContainerHigh
        }
    }

    readonly property color _containerFg: {
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Neutral:
        default:
            return control._isCheckedNeutral
                ? control.AU.ThemeScope.colors.onPrimaryContainer
                : control.AU.ThemeScope.colors.onSurface
        }
    }

    readonly property color _toneOutline: {
        switch (control.tone) {
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.primary
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.outline
        }
    }

    readonly property color _bgColor: !control.enabled
        ? (control.outlined ? "transparent" : control.AU.ThemeScope.colors.surfaceContainer)
        : (control.outlined
            ? (control._isFilterChecked ? control._containerBg : "transparent")
            : (control._isFilterUnchecked
                ? control.AU.ThemeScope.colors.surfaceContainerHigh
                : control._containerBg))

    readonly property color _fgColor: !control.enabled
        ? control.AU.ThemeScope.colors.onSurfaceVariant
        : (control._isFilterUnchecked
            ? ((control.outlined && control.tone !== AU.Tone.Neutral)
                ? control._toneOutline
                : control.AU.ThemeScope.colors.onSurface)
            : ((control.outlined && !control._isFilterChecked)
                ? (control.tone === AU.Tone.Neutral
                    ? control.AU.ThemeScope.colors.onSurface
                    : control._toneOutline)
                : control._containerFg))

    readonly property bool _hasBorder: control.outlined
        || (AU.Theme.contrastLevel >= 0.8 && (control._isFilterUnchecked || control._isFilterChecked))

    readonly property color _borderColor: !control.enabled
        ? control.AU.ThemeScope.colors.outlineVariant
        : (control.outlined
            ? control._toneOutline
            : (control._isFilterChecked
                ? (control.tone === AU.Tone.Neutral
                    ? control.AU.ThemeScope.colors.primary
                    : control._toneOutline)
                : (control._isFilterUnchecked
                    ? control.AU.ThemeScope.colors.outlineVariant
                    : "transparent")))

    readonly property color _dotColor: !control.enabled
        ? control.AU.ThemeScope.colors.onSurfaceVariant
        : (control.tone === AU.Tone.Neutral
            ? control._fgColor
            : control._toneOutline)

    readonly property bool _bodyPressed: control.enabled
        && control._isInteractive
        && bodyTap.pressed
        && !closeTap.pressed

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: control._bodyPressed ? 1600.0 : 900.0
        dampingRatio: control._bodyPressed ? 0.85 : 0.62
        targetValue: control._bodyPressed ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: checkSpring
        preset: "custom"
        stiffness: 900.0
        dampingRatio: 0.68
        targetValue: (control._showAutoCheck && control.checked) ? 1.0 : 0.0
    }

    readonly property real _pressScale: 1.0 - pressSpring.value * 0.045

    implicitWidth: Math.max(
        control._height + 8,
        control.implicitContentWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: control._height
    leftPadding: control._padH
    rightPadding: control.closable ? Math.max(4, control._padH - 3) : control._padH
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: control._isInteractive
    activeFocusOnTab: control._isInteractive

    Keys.onSpacePressed: (event) => {
        if (control.enabled && (control.checkable || control.clickable)) {
            if (control.checkable)
                control.checked = !control.checked
            control.clicked()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: (event) => {
        if (control.enabled && (control.checkable || control.clickable)) {
            if (control.checkable)
                control.checked = !control.checked
            control.clicked()
            event.accepted = true
        }
    }

    Keys.onPressed: (event) => {
        if ((event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace)
                && control.enabled
                && control.closable) {
            control.closed()
            event.accepted = true
        }
    }

    background: Rectangle {
        id: bgRect
        objectName: "tagBackground"
        radius: control.pill
            ? bgRect.height * 0.5
            : (control.controlSize === AU.ControlSize.Small
                ? control.AU.ThemeScope.metrics.radiusXs
                : control.AU.ThemeScope.metrics.radiusSm)
        antialiasing: true
        color: control._bgColor
        border.width: control._hasBorder ? AU.Theme.hairline : 0
        border.color: control._hasBorder ? control._borderColor : "transparent"

        Behavior on color {
            enabled: !AU.Theme.reduceMotion
            ColorAnimation { duration: 140 }
        }

        Behavior on border.color {
            enabled: !AU.Theme.reduceMotion
            ColorAnimation { duration: 140 }
        }

        transform: Scale {
            origin.x: bgRect.width * 0.5
            origin.y: bgRect.height * 0.5
            xScale: control._pressScale
            yScale: control._pressScale
        }

        HoverHandler {
            id: bodyHover
            enabled: control.enabled && control._isInteractive
            cursorShape: (control.enabled && control._isInteractive)
                ? Qt.PointingHandCursor
                : Qt.ArrowCursor
        }

        TapHandler {
            id: bodyTap
            enabled: control.enabled && control._isInteractive
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: {
                if (closeHover.hovered || closeTap.pressed)
                    return
                if (control.checkable)
                    control.checked = !control.checked
                control.clicked()
            }
        }

        AU.StateLayer {
            visible: control.enabled && control._isInteractive
            hovered: bodyHover.hovered && !closeHover.hovered
            pressed: control._bodyPressed
            selected: control.checkable && control.checked
            radius: bgRect.radius
            stateColor: control._fgColor
        }

        AU.FocusRing {
            active: control.visualFocus
            tone: control.tone === AU.Tone.Danger ? AU.Tone.Danger : AU.Tone.Primary
            targetRadius: bgRect.radius
            gap: control.AU.ThemeScope.metrics.focusRingGap
            ringWidth: control.AU.ThemeScope.metrics.focusRingWidth
        }
    }

    contentItem: Item {
        id: contentRoot
        clip: true
        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight

        transform: Scale {
            origin.x: contentRoot.width * 0.5
            origin.y: contentRoot.height * 0.5
            xScale: control._pressScale
            yScale: control._pressScale
        }

        RowLayout {
            id: contentRow
            anchors.centerIn: contentRoot
            width: Math.min(contentRow.implicitWidth, Math.max(0, contentRoot.width))
            spacing: control.controlSize === AU.ControlSize.Small ? 4 : 5

            Rectangle {
                id: statusDot
                objectName: "tagDot"
                visible: control.dot
                implicitWidth: control._dotSize
                implicitHeight: control._dotSize
                radius: control._dotSize * 0.5
                antialiasing: true
                color: control._dotColor
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                id: checkSlot
                objectName: "tagCheckSlot"
                readonly property real prog: Math.max(0.0, Math.min(1.0, checkSpring.value))
                visible: checkSlot.prog > 0.01
                implicitWidth: Math.round(control._iconSize * checkSlot.prog)
                implicitHeight: control._iconSize
                Layout.preferredWidth: Math.round(control._iconSize * checkSlot.prog)
                Layout.preferredHeight: control._iconSize
                Layout.alignment: Qt.AlignVCenter
                clip: true

                AU.Icon {
                    anchors.centerIn: checkSlot
                    name: AU.IconName.Check
                    size: control._iconSize
                    color: control._fgColor
                    scale: 0.45 + 0.55 * checkSlot.prog
                    opacity: checkSlot.prog
                }
            }

            AU.Icon {
                visible: control.iconName !== AU.IconName.None
                name: control.iconName
                filled: control.iconFilled
                size: control._iconSize
                color: control._fgColor
                Layout.alignment: Qt.AlignVCenter
            }

            AU.Text {
                id: tagTextLabel
                visible: control.text.length > 0
                text: control.text
                typescale: control._typescale
                tabularNumbers: control.tabularNumbers
                color: control._fgColor
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                id: closeArea
                objectName: "tagCloseButton"
                visible: control.closable
                implicitWidth: control._closeBtnSize
                implicitHeight: control._closeBtnSize
                Layout.preferredWidth: control._closeBtnSize
                Layout.preferredHeight: control._closeBtnSize
                Layout.alignment: Qt.AlignVCenter

                HoverHandler {
                    id: closeHover
                    enabled: control.enabled && control.closable
                    cursorShape: (control.enabled && control.closable)
                        ? Qt.PointingHandCursor
                        : Qt.ArrowCursor
                }

                TapHandler {
                    id: closeTap
                    enabled: control.enabled && control.closable
                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    onTapped: control.closed()
                }

                AU.StateLayer {
                    visible: control.enabled && control.closable
                    hovered: closeHover.hovered
                    pressed: closeTap.pressed
                    radius: closeArea.width * 0.5
                    stateColor: control._fgColor
                }

                AU.Icon {
                    anchors.centerIn: closeArea
                    name: AU.IconName.Close
                    size: control._iconSize
                    color: control._fgColor
                    scale: closeTap.pressed ? 0.86 : 1.0
                }
            }
        }
    }
}
