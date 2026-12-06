pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.ToolTip {
    id: control

    property string shortcut: ""
    property string title: ""
    property int iconName: AU.IconName.None
    property bool rich: control.title.length > 0
    property int placement: Qt.AlignTop
    property real offset: 8
    property bool showArrow: true
    property real maxWidth: 280
    property bool suppressHoverOnTouch: true

    property int _effectivePlacement: Qt.AlignTop
    property real _enterProgress: 1.0
    property bool _tempVisible: false

    function showTemporarily(durationMs: int): void {
        control._tempVisible = true
        control._resolvePlacement()
        control.open()
        tempHideTimer.interval = Math.max(400, durationMs)
        tempHideTimer.restart()
    }

    function _resolvePlacement(): void {
        let eff = control.placement
        const p = control.parent
        const ov = T.Overlay.overlay
        if (p && ov && ov.width > 0 && ov.height > 0) {
            const pt = p.mapToItem(ov, 0, 0)
            const needH = control.implicitHeight + control.offset + control.margins
            const needW = control.implicitWidth + control.offset + control.margins
            const spaceTop = pt.y
            const spaceBottom = ov.height - (pt.y + p.height)
            const spaceLeft = pt.x
            const spaceRight = ov.width - (pt.x + p.width)
            if (eff === Qt.AlignTop && spaceTop < needH && spaceBottom > spaceTop) {
                eff = Qt.AlignBottom
            } else if (eff === Qt.AlignBottom && spaceBottom < needH && spaceTop > spaceBottom) {
                eff = Qt.AlignTop
            } else if (eff === Qt.AlignLeft && spaceLeft < needW && spaceRight > spaceLeft) {
                eff = Qt.AlignRight
            } else if (eff === Qt.AlignRight && spaceRight < needW && spaceLeft > spaceRight) {
                eff = Qt.AlignLeft
            }
        }
        control._effectivePlacement = eff
    }

    readonly property color _bgColor: control.rich
        ? AU.ThemeScope.colors.surfaceContainerHigh
        : AU.ThemeScope.colors.inverseSurface
    readonly property color _fgColor: control.rich
        ? AU.ThemeScope.colors.onSurface
        : AU.ThemeScope.colors.inverseOnSurface
    readonly property color _subFgColor: control.rich
        ? AU.ThemeScope.colors.onSurfaceVariant
        : AU.ThemeScope.colors.inverseOnSurface
    readonly property color _borderColor: control.rich
        ? AU.ThemeScope.colors.outlineVariant
        : (AU.ThemeScope.effectiveDark ? Qt.rgba(0, 0, 0, 0.16) : Qt.rgba(1, 1, 1, 0.14))
    readonly property color _chipBg: control.rich
        ? AU.ThemeScope.colors.surfaceContainerHighest
        : (AU.ThemeScope.effectiveDark ? Qt.rgba(0, 0, 0, 0.12) : Qt.rgba(1, 1, 1, 0.16))
    readonly property color _chipBorder: control.rich
        ? AU.ThemeScope.colors.outlineVariant
        : (AU.ThemeScope.effectiveDark ? Qt.rgba(0, 0, 0, 0.22) : Qt.rgba(1, 1, 1, 0.24))

    readonly property real _travelX: control._effectivePlacement === Qt.AlignRight
        ? -(1.0 - control._enterProgress) * 5.0
        : (control._effectivePlacement === Qt.AlignLeft ? (1.0 - control._enterProgress) * 5.0 : 0.0)
    readonly property real _travelY: control._effectivePlacement === Qt.AlignBottom
        ? -(1.0 - control._enterProgress) * 5.0
        : (control._effectivePlacement === Qt.AlignTop ? (1.0 - control._enterProgress) * 5.0 : 0.0)

    delay: 280
    timeout: 5000
    margins: 8
    leftPadding: control.rich ? 12 : 10
    rightPadding: control.rich ? 12 : 10
    topPadding: control.rich ? 9 : 6
    bottomPadding: control.rich ? 9 : 6

    implicitWidth: Math.max(
        control.implicitBackgroundWidth + control.leftInset + control.rightInset,
        control.implicitContentWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.implicitBackgroundHeight + control.topInset + control.bottomInset,
        control.implicitContentHeight + control.topPadding + control.bottomPadding
    )

    x: {
        if (!control.parent)
            return 0
        if (control._effectivePlacement === Qt.AlignRight)
            return Math.round(control.parent.width + control.offset)
        if (control._effectivePlacement === Qt.AlignLeft)
            return Math.round(-control.implicitWidth - control.offset)
        return Math.round((control.parent.width - control.implicitWidth) * 0.5)
    }

    y: {
        if (!control.parent)
            return 0
        if (control._effectivePlacement === Qt.AlignBottom)
            return Math.round(control.parent.height + control.offset)
        if (control._effectivePlacement === Qt.AlignLeft || control._effectivePlacement === Qt.AlignRight)
            return Math.round((control.parent.height - control.implicitHeight) * 0.5)
        return Math.round(-control.implicitHeight - control.offset)
    }

    NumberAnimation {
        id: travelAnim
        target: control
        property: "_enterProgress"
        from: 0.0
        to: 1.0
        duration: AU.Theme.reduceMotion ? 0 : 165
        easing.type: Easing.OutCubic
    }

    Timer {
        id: tempHideTimer
        repeat: false
        onTriggered: {
            control._tempVisible = false
            control.close()
        }
    }

    onPlacementChanged: control._resolvePlacement()
    Component.onCompleted: control._resolvePlacement()
    onClosed: {
        control._tempVisible = false
        tempHideTimer.stop()
    }

    onAboutToShow: {
        control._resolvePlacement()
        if (AU.Theme.reduceMotion) {
            travelAnim.stop()
            control._enterProgress = 1.0
        } else {
            travelAnim.restart()
        }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: AU.Theme.reduceMotion ? 0 : 120
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "scale"
                from: 0.92
                to: 1.0
                duration: AU.Theme.reduceMotion ? 0 : 165
                easing.type: Easing.OutBack
                easing.overshoot: 1.1
            }
        }
    }

    exit: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 1.0
                to: 0.0
                duration: AU.Theme.reduceMotion ? 0 : 85
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                property: "scale"
                from: 1.0
                to: 0.95
                duration: AU.Theme.reduceMotion ? 0 : 85
                easing.type: Easing.InCubic
            }
        }
    }

    background: Item {
        id: bgRoot
        implicitWidth: 0
        implicitHeight: 0
        transform: Translate {
            x: control._travelX
            y: control._travelY
        }

        AU.ElevationShadow {
            anchors.fill: bgRect
            elevation: control.rich ? 2 : 1
            radius: bgRect.radius
        }

        Rectangle {
            id: caret
            visible: control.showArrow && bgRect.width >= 20 && bgRect.height >= 18
            width: 8
            height: 8
            radius: 1.5
            rotation: 45
            color: control._bgColor
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control._borderColor
            x: {
                if (control._effectivePlacement === Qt.AlignRight)
                    return -3.5
                if (control._effectivePlacement === Qt.AlignLeft)
                    return bgRect.width - 4.5
                return Math.round(bgRect.width * 0.5 - 4)
            }
            y: {
                if (control._effectivePlacement === Qt.AlignBottom)
                    return -3.5
                if (control._effectivePlacement === Qt.AlignLeft || control._effectivePlacement === Qt.AlignRight)
                    return Math.round(bgRect.height * 0.5 - 4)
                return bgRect.height - 4.5
            }
        }

        Rectangle {
            id: bgRect
            anchors.fill: bgRoot
            radius: control.rich ? AU.ThemeScope.metrics.radiusMd : AU.ThemeScope.metrics.radiusSm
            color: control._bgColor
            border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
            border.color: control._borderColor

            Rectangle {
                id: seamCover
                visible: caret.visible
                color: control._bgColor
                x: {
                    if (control._effectivePlacement === Qt.AlignRight)
                        return -0.5
                    if (control._effectivePlacement === Qt.AlignLeft)
                        return bgRect.width - 1.5
                    return caret.x - 0.5
                }
                y: {
                    if (control._effectivePlacement === Qt.AlignBottom)
                        return -0.5
                    if (control._effectivePlacement === Qt.AlignLeft || control._effectivePlacement === Qt.AlignRight)
                        return caret.y - 0.5
                    return bgRect.height - 1.5
                }
                width: (control._effectivePlacement === Qt.AlignLeft || control._effectivePlacement === Qt.AlignRight) ? 2 : 9
                height: (control._effectivePlacement === Qt.AlignLeft || control._effectivePlacement === Qt.AlignRight) ? 9 : 2
            }
        }
    }

    contentItem: Item {
        id: contentWrap
        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight
        transform: Translate {
            x: control._travelX
            y: control._travelY
        }

        RowLayout {
            id: contentRow
            anchors.fill: contentWrap
            spacing: control.rich ? 10 : 8

            AU.Icon {
                id: tipIcon
                visible: control.iconName !== AU.IconName.None
                name: control.iconName
                size: control.rich ? 18 : 15
                color: control.rich ? AU.ThemeScope.colors.primary : control._fgColor
                Layout.alignment: (control.rich && control.text.length > 0)
                    ? Qt.AlignTop
                    : Qt.AlignVCenter
                Layout.topMargin: (control.rich && control.text.length > 0) ? 1 : 0
            }

            ColumnLayout {
                id: textCol
                Layout.fillWidth: true
                spacing: 2

                AU.Text {
                    id: titleTxt
                    visible: control.title.length > 0
                    text: control.title
                    typescale: "titleSmall"
                    color: control._fgColor
                    Layout.maximumWidth: control.maxWidth
                    wrapMode: Text.WordWrap
                }

                AU.Text {
                    id: tipTxt
                    visible: control.text.length > 0
                    text: control.text
                    typescale: control.rich ? "bodySmall" : "labelMedium"
                    color: control.rich ? control._subFgColor : control._fgColor
                    opacity: control.rich ? 0.92 : 1.0
                    wrapMode: control.rich ? Text.WordWrap : Text.NoWrap
                    Layout.maximumWidth: control.maxWidth
                }
            }

            Rectangle {
                id: shortcutChip
                visible: control.shortcut.length > 0
                radius: 5
                color: control._chipBg
                border.width: AU.Theme.hairline
                border.color: control._chipBorder
                implicitWidth: scTxt.implicitWidth + 12
                implicitHeight: scTxt.implicitHeight + 4
                Layout.alignment: control.rich ? Qt.AlignTop : Qt.AlignVCenter

                AU.Text {
                    id: scTxt
                    anchors.centerIn: shortcutChip
                    text: control.shortcut
                    typescale: "labelSmall"
                    monospace: true
                    color: control._fgColor
                }
            }
        }
    }
}
