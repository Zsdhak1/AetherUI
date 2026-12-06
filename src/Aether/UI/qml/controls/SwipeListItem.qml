pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: control

    property string title: ""
    property string subtitle: ""
    property string overline: ""
    property int leadingIcon: AU.IconName.None
    property string trailingText: ""
    property int badgeCount: 0
    property var leadingActions: []
    property var trailingActions: []
    property real actionWidth: 74
    property bool fullSwipeEnabled: true
    property bool hapticEnabled: true
    property real radius: control.AU.ThemeScope.metrics.radiusMd
    property bool selected: false
    property bool showDivider: false

    property real _dragX: 0.0
    property bool _dragging: false
    property real _pressX: 0.0
    property real _pressY: 0.0
    property real _pressStartOffset: 0.0
    property bool _horizontalLocked: false
    property real _restOffset: 0.0
    property bool _fullSwipeArmed: false

    readonly property real _leadingTrayWidth: control._actionCount(control.leadingActions) * control.actionWidth
    readonly property real _trailingTrayWidth: control._actionCount(control.trailingActions) * control.actionWidth
    readonly property real _fullLeadThreshold: control._leadingTrayWidth > 0
        ? Math.min(Math.max(control._leadingTrayWidth + 44, control.width * 0.48), control.width * 0.62)
        : 9999.0
    readonly property real _fullTrailThreshold: control._trailingTrayWidth > 0
        ? Math.min(Math.max(control._trailingTrayWidth + 44, control.width * 0.48), control.width * 0.62)
        : 9999.0
    readonly property real swipeOffset: control._dragging ? control._dragX : offsetSpring.value
    readonly property bool openLeading: !control._dragging && control._restOffset > 1.0
    readonly property bool openTrailing: !control._dragging && control._restOffset < -1.0
    readonly property bool springRunning: offsetSpring.running

    signal clicked()
    signal actionTriggered(string actionId, int side)

    function _actionCount(arr: var): int {
        if (!arr)
            return 0
        const len = arr.length
        return typeof len === "number" ? len : 0
    }

    function _actionAt(arr: var, idx: int): var {
        if (!arr || idx < 0 || idx >= control._actionCount(arr))
            return null
        return arr[idx]
    }

    function _toneBg(toneVal: int): color {
        switch (toneVal) {
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    function _toneFg(toneVal: int): color {
        switch (toneVal) {
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDanger
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccess
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarning
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfo
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.onSurface
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.onPrimary
        }
    }

    function _settleTo(targetX: real): void {
        const startX = control._dragging ? control._dragX : offsetSpring.value
        control._restOffset = targetX
        if (AU.Theme.reduceMotion) {
            offsetSpring.snapTo(targetX)
        } else {
            offsetSpring.snapTo(startX)
            offsetSpring.solver.target = targetX
        }
    }

    function closeActions(): void {
        control._dragging = false
        control._horizontalLocked = false
        control._settleTo(0.0)
    }

    function openLeadingActions(): void {
        if (control._leadingTrayWidth <= 0)
            return
        control._dragging = false
        control._horizontalLocked = false
        control._settleTo(control._leadingTrayWidth)
    }

    function openTrailingActions(): void {
        if (control._trailingTrayWidth <= 0)
            return
        control._dragging = false
        control._horizontalLocked = false
        control._settleTo(-control._trailingTrayWidth)
    }

    clip: true
    implicitWidth: 260
    implicitHeight: (control.subtitle.length > 0 || control.overline.length > 0)
        ? Math.max(58, control.AU.ThemeScope.metrics.rowHeight + 20)
        : Math.max(46, control.AU.ThemeScope.metrics.rowHeight + 6)

    AU.SpringBehavior {
        id: offsetSpring
        preset: "sheetSmooth"
        targetValue: 0.0
    }

    // Rounded background action container
    Rectangle {
        id: trayBg
        anchors.fill: control
        radius: control.radius
        clip: true
        color: control.AU.ThemeScope.colors.surfaceContainerHighest

        // Left (leading) swipe actions
        Row {
            id: leadingRow
            anchors.left: trayBg.left
            anchors.top: trayBg.top
            anchors.bottom: trayBg.bottom
            visible: control.swipeOffset > 0.5 && control._leadingTrayWidth > 0

            Repeater {
                model: control.leadingActions

                Rectangle {
                    id: leadingBtn
                    required property int index
                    required property var modelData
                    readonly property string aid: modelData && modelData.id !== undefined ? String(modelData.id) : String(index)
                    readonly property string alabel: modelData && modelData.label !== undefined ? String(modelData.label) : aid
                    readonly property int aicon: modelData && typeof modelData.icon === "number" ? modelData.icon : AU.IconName.None
                    readonly property int atone: modelData && typeof modelData.tone === "number" ? modelData.tone : AU.Tone.Primary

                    objectName: "swipeAction_" + leadingBtn.aid
                    width: control.actionWidth
                    height: trayBg.height
                    topLeftRadius: leadingBtn.index === 0 ? control.radius : 0
                    bottomLeftRadius: leadingBtn.index === 0 ? control.radius : 0
                    topRightRadius: 0
                    bottomRightRadius: 0
                    color: control._toneBg(leadingBtn.atone)

                    AU.StateLayer {
                        hovered: leadMouse.containsMouse
                        pressed: leadMouse.pressed
                        topLeftRadius: leadingBtn.topLeftRadius
                        bottomLeftRadius: leadingBtn.bottomLeftRadius
                        topRightRadius: 0
                        bottomRightRadius: 0
                        stateColor: control._toneFg(leadingBtn.atone)
                    }

                    ColumnLayout {
                        anchors.centerIn: leadingBtn
                        spacing: 2

                        AU.Icon {
                            Layout.alignment: Qt.AlignHCenter
                            visible: leadingBtn.aicon !== AU.IconName.None
                            name: leadingBtn.aicon
                            size: 18
                            color: control._toneFg(leadingBtn.atone)
                        }

                        AU.Text {
                            Layout.alignment: Qt.AlignHCenter
                            visible: leadingBtn.alabel.length > 0
                            text: leadingBtn.alabel
                            typescale: "labelSmall"
                            color: control._toneFg(leadingBtn.atone)
                        }
                    }

                    MouseArea {
                        id: leadMouse
                        anchors.fill: leadingBtn
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (control.hapticEnabled)
                                AU.Haptics.trigger(AU.HapticStyle.Selection)
                            control.actionTriggered(leadingBtn.aid, -1)
                            control.closeActions()
                        }
                    }
                }
            }
        }

        // Right (trailing) swipe actions
        Row {
            id: trailingRow
            anchors.right: trayBg.right
            anchors.top: trayBg.top
            anchors.bottom: trayBg.bottom
            visible: control.swipeOffset < -0.5 && control._trailingTrayWidth > 0

            Repeater {
                model: control.trailingActions

                Rectangle {
                    id: trailingBtn
                    required property int index
                    required property var modelData
                    readonly property string aid: modelData && modelData.id !== undefined ? String(modelData.id) : String(index)
                    readonly property string alabel: modelData && modelData.label !== undefined ? String(modelData.label) : aid
                    readonly property int aicon: modelData && typeof modelData.icon === "number" ? modelData.icon : AU.IconName.None
                    readonly property int atone: modelData && typeof modelData.tone === "number" ? modelData.tone : AU.Tone.Danger

                    objectName: "swipeAction_" + trailingBtn.aid
                    width: control.actionWidth
                    height: trayBg.height
                    topLeftRadius: 0
                    bottomLeftRadius: 0
                    topRightRadius: trailingBtn.index === control._actionCount(control.trailingActions) - 1 ? control.radius : 0
                    bottomRightRadius: trailingBtn.index === control._actionCount(control.trailingActions) - 1 ? control.radius : 0
                    color: control._toneBg(trailingBtn.atone)

                    AU.StateLayer {
                        hovered: trailMouse.containsMouse
                        pressed: trailMouse.pressed
                        topLeftRadius: 0
                        bottomLeftRadius: 0
                        topRightRadius: trailingBtn.topRightRadius
                        bottomRightRadius: trailingBtn.bottomRightRadius
                        stateColor: control._toneFg(trailingBtn.atone)
                    }

                    ColumnLayout {
                        anchors.centerIn: trailingBtn
                        spacing: 2

                        AU.Icon {
                            Layout.alignment: Qt.AlignHCenter
                            visible: trailingBtn.aicon !== AU.IconName.None
                            name: trailingBtn.aicon
                            size: 18
                            color: control._toneFg(trailingBtn.atone)
                        }

                        AU.Text {
                            Layout.alignment: Qt.AlignHCenter
                            visible: trailingBtn.alabel.length > 0
                            text: trailingBtn.alabel
                            typescale: "labelSmall"
                            color: control._toneFg(trailingBtn.atone)
                        }
                    }

                    MouseArea {
                        id: trailMouse
                        anchors.fill: trailingBtn
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (control.hapticEnabled) {
                                AU.Haptics.trigger(trailingBtn.atone === AU.Tone.Danger
                                    ? AU.HapticStyle.Warning
                                    : AU.HapticStyle.Selection)
                            }
                            control.actionTriggered(trailingBtn.aid, 1)
                            control.closeActions()
                        }
                    }
                }
            }
        }
    }

    // Foreground sliding card
    Rectangle {
        id: foregroundCard
        objectName: "swipeForeground"
        anchors.fill: control
        radius: control.radius
        color: control.selected
            ? control.AU.ThemeScope.colors.primaryContainer
            : (control.AU.ThemeScope.effectiveDark
                ? control.AU.ThemeScope.colors.surfaceContainerHigh
                : control.AU.ThemeScope.colors.surfaceContainerLowest)
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: control.selected
            ? control.AU.ThemeScope.colors.primary
            : control.AU.ThemeScope.colors.outlineVariant

        transform: Translate {
            x: Math.round(control.swipeOffset)
        }

        AU.StateLayer {
            hovered: dragArea.containsMouse && !control._dragging
            pressed: dragArea.pressed && !control._horizontalLocked
            selected: control.selected
            radius: foregroundCard.radius
            stateColor: control.selected
                ? control.AU.ThemeScope.colors.onPrimaryContainer
                : control.AU.ThemeScope.colors.onSurface
        }

        RowLayout {
            anchors.fill: foregroundCard
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            AU.Icon {
                visible: control.leadingIcon !== AU.IconName.None
                name: control.leadingIcon
                size: 20
                color: control.selected
                    ? control.AU.ThemeScope.colors.onPrimaryContainer
                    : control.AU.ThemeScope.colors.onSurfaceVariant
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                AU.Text {
                    visible: control.overline.length > 0
                    Layout.fillWidth: true
                    text: control.overline
                    typescale: "labelSmall"
                    color: control.selected
                        ? control.AU.ThemeScope.colors.onPrimaryContainer
                        : control.AU.ThemeScope.colors.primary
                    elide: Text.ElideRight
                }

                AU.Text {
                    Layout.fillWidth: true
                    text: control.title
                    typescale: "bodyMedium"
                    color: control.selected
                        ? control.AU.ThemeScope.colors.onPrimaryContainer
                        : control.AU.ThemeScope.colors.onSurface
                    elide: Text.ElideRight
                }

                AU.Text {
                    visible: control.subtitle.length > 0
                    Layout.fillWidth: true
                    text: control.subtitle
                    typescale: "bodySmall"
                    color: control.selected
                        ? control.AU.ThemeScope.colors.onPrimaryContainer
                        : control.AU.ThemeScope.colors.onSurfaceVariant
                    elide: Text.ElideRight
                }
            }

            AU.Text {
                visible: control.trailingText.length > 0
                text: control.trailingText
                typescale: "labelSmall"
                tabularNumbers: true
                color: control.selected
                    ? control.AU.ThemeScope.colors.onPrimaryContainer
                    : control.AU.ThemeScope.colors.onSurfaceVariant
            }

            AU.Badge {
                visible: control.badgeCount > 0
                count: control.badgeCount
            }

            AU.Icon {
                visible: control._leadingTrayWidth > 0 || control._trailingTrayWidth > 0
                name: AU.IconName.DragIndicator
                size: 16
                opacity: 0.55
                color: control.AU.ThemeScope.colors.onSurfaceVariant
            }
        }

        AU.Divider {
            visible: control.showDivider
            anchors.left: foregroundCard.left
            anchors.right: foregroundCard.right
            anchors.bottom: foregroundCard.bottom
        }

        MouseArea {
            id: dragArea
            anchors.fill: foregroundCard
            hoverEnabled: true
            preventStealing: control._horizontalLocked
            cursorShape: Qt.PointingHandCursor

            onPressed: (mouse) => {
                const pt = dragArea.mapToItem(control, mouse.x, mouse.y)
                control._pressX = pt.x
                control._pressY = pt.y
                control._pressStartOffset = control.swipeOffset
                control._horizontalLocked = false
                control._dragging = false
                control._fullSwipeArmed = false
            }

            onPositionChanged: (mouse) => {
                if (!dragArea.pressed)
                    return
                const pt = dragArea.mapToItem(control, mouse.x, mouse.y)
                const dx = pt.x - control._pressX
                const dy = pt.y - control._pressY
                if (!control._horizontalLocked) {
                    if (Math.abs(dx) > 8.0 && Math.abs(dx) >= Math.abs(dy)) {
                        control._horizontalLocked = true
                        control._dragging = true
                    } else {
                        return
                    }
                }
                const raw = control._pressStartOffset + dx
                if (raw >= 0) {
                    const maxW = control._leadingTrayWidth
                    if (maxW <= 0) {
                        control._dragX = Math.min(18.0, raw * 0.22)
                    } else if (raw <= maxW) {
                        control._dragX = raw
                    } else if (control.fullSwipeEnabled) {
                        control._dragX = Math.min(control.width * 0.72, maxW + (raw - maxW) * 0.68)
                    } else {
                        control._dragX = maxW + 48.0 * (1.0 - Math.exp(-(raw - maxW) / 96.0))
                    }
                } else {
                    const maxW = control._trailingTrayWidth
                    const neg = -raw
                    if (maxW <= 0) {
                        control._dragX = -Math.min(18.0, neg * 0.22)
                    } else if (neg <= maxW) {
                        control._dragX = -neg
                    } else if (control.fullSwipeEnabled) {
                        control._dragX = -Math.min(control.width * 0.72, maxW + (neg - maxW) * 0.68)
                    } else {
                        control._dragX = -(maxW + 48.0 * (1.0 - Math.exp(-(neg - maxW) / 96.0)))
                    }
                }

                const nowArmed = control.fullSwipeEnabled && (
                    (control._leadingTrayWidth > 0 && control._dragX >= control._fullLeadThreshold)
                    || (control._trailingTrayWidth > 0 && -control._dragX >= control._fullTrailThreshold)
                )
                if (nowArmed && !control._fullSwipeArmed && control.hapticEnabled)
                    AU.Haptics.trigger(AU.HapticStyle.Light)
                control._fullSwipeArmed = nowArmed
            }

            onReleased: {
                if (!control._horizontalLocked) {
                    if (Math.abs(control._restOffset) > 1.0)
                        control.closeActions()
                    else
                        control.clicked()
                    return
                }
                const curX = control._dragX
                control._dragging = false
                control._horizontalLocked = false
                control._fullSwipeArmed = false

                const leadCnt = control._actionCount(control.leadingActions)
                const trailCnt = control._actionCount(control.trailingActions)

                if (control.fullSwipeEnabled && leadCnt > 0 && curX >= control._fullLeadThreshold) {
                    const firstLead = control._actionAt(control.leadingActions, 0)
                    const lid = firstLead && firstLead.id !== undefined ? String(firstLead.id) : "0"
                    if (control.hapticEnabled)
                        AU.Haptics.trigger(AU.HapticStyle.Impact)
                    control.actionTriggered(lid, -1)
                    offsetSpring.snapTo(curX)
                    control._settleTo(0.0)
                    return
                }

                if (control.fullSwipeEnabled && trailCnt > 0 && -curX >= control._fullTrailThreshold) {
                    const lastTrail = control._actionAt(control.trailingActions, trailCnt - 1)
                    const tid = lastTrail && lastTrail.id !== undefined ? String(lastTrail.id) : String(trailCnt - 1)
                    if (control.hapticEnabled)
                        AU.Haptics.trigger(AU.HapticStyle.Impact)
                    control.actionTriggered(tid, 1)
                    offsetSpring.snapTo(curX)
                    control._settleTo(0.0)
                    return
                }

                offsetSpring.snapTo(curX)
                if (curX > control._leadingTrayWidth * 0.45 && control._leadingTrayWidth > 0) {
                    control._settleTo(control._leadingTrayWidth)
                } else if (-curX > control._trailingTrayWidth * 0.45 && control._trailingTrayWidth > 0) {
                    control._settleTo(-control._trailingTrayWidth)
                } else {
                    control._settleTo(0.0)
                }
            }

            onCanceled: {
                const curX = control._dragX
                control._dragging = false
                control._horizontalLocked = false
                control._fullSwipeArmed = false
                offsetSpring.snapTo(curX)
                control._settleTo(control._restOffset)
            }
        }
    }
}
