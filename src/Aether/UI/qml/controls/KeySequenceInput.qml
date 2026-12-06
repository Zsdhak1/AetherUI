pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string sequence: ""
    readonly property string nativeText: capture.nativeText
    readonly property bool recording: capture.recording
    property int maxChordLength: 1
    property string placeholderText: "Click to record shortcut..."
    property bool invalid: false
    property bool clearable: true
    property int controlSize: AU.ControlSize.Standard

    readonly property bool springRunning: focusExpandSpring.running
        || clearSpring.running
        || shakeAnim.running

    signal sequenceEdited(string portable)
    signal conflictCheckRequested(string portable)
    signal recordingCancelled()

    function startRecording(): void {
        if (!control.enabled)
            return
        capture.startRecording()
    }

    function stopRecording(): void {
        capture.stopRecording()
    }

    function clear(): void {
        capture.clear()
        control.sequenceEdited("")
    }

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    property bool _syncingSeq: false
    property real _shakeX: 0.0
    property real _pulsePhase: 1.0

    readonly property bool _focused: control.activeFocus || capture.activeFocus || capture.recording
    readonly property bool _showClear: control.clearable
        && control.enabled
        && !capture.recording
        && control.sequence.length > 0

    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return control.AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return control.AU.ThemeScope.metrics.controlHeight + 6
        return control.AU.ThemeScope.metrics.controlHeight
    }

    readonly property int _padH: control.AU.ThemeScope.metrics.formPaddingH
    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : control.AU.ThemeScope.metrics.iconSizeButton
    readonly property int _clearBtnSize: Math.max(20, control._iconSize + 4)

    readonly property string _displaySource: capture.recording
        ? (capture.previewText.length > 0 ? capture.previewText : "")
        : (capture.nativeText.length > 0 ? capture.nativeText : control.sequence)

    readonly property list<string> _tokens: control._parseKeyTokens(control._displaySource)

    function _parseKeyTokens(text: string): list<string> {
        if (!text || text.length === 0)
            return []
        const result = []
        const chords = text.split(", ")
        for (let c = 0; c < chords.length; ++c) {
            if (c > 0)
                result.push("__CHORD_SEP__")
            let chord = chords[c].trim()
            if (chord.length === 0)
                continue
            const hasTrailingPlus = chord.endsWith("++") || chord === "+"
            chord = chord.split("++").join("+__PLUS__")
            const parts = chord.split("+")
            for (let i = 0; i < parts.length; ++i) {
                let tok = parts[i].trim()
                if (tok === "__PLUS__")
                    tok = "+"
                if (tok.length === 0)
                    continue
                result.push(tok)
            }
            if (hasTrailingPlus && parts.length === 1 && parts[0] === "")
                result.push("+")
        }
        return result
    }

    onSequenceChanged: {
        if (control._syncingSeq)
            return
        control._syncingSeq = true
        capture.sequence = control.sequence
        control._syncingSeq = false
    }

    onActiveFocusChanged: {
        if (control.activeFocus && !capture.activeFocus && control.enabled) {
            capture.forceActiveFocus(Qt.TabFocusReason)
        }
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
        id: clearSpring
        preset: "custom"
        stiffness: 900.0
        dampingRatio: 0.56
        targetValue: control._showClear ? 1.0 : 0.0
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: control; property: "_shakeX"; to: -7; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 6; duration: 56; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: -4; duration: 52; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 2; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 0; duration: 46; easing.type: Easing.OutQuad }
    }

    SequentialAnimation {
        id: pulseAnim
        running: capture.recording && !AU.Theme.reduceMotion
        loops: Animation.Infinite
        NumberAnimation { target: control; property: "_pulsePhase"; from: 1.0; to: 0.35; duration: 680; easing.type: Easing.InOutSine }
        NumberAnimation { target: control; property: "_pulsePhase"; from: 0.35; to: 1.0; duration: 680; easing.type: Easing.InOutSine }
        onRunningChanged: {
            if (!pulseAnim.running)
                control._pulsePhase = 1.0
        }
    }

    transform: Translate {
        x: control._shakeX
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 0
    implicitWidth: Math.max(240, contentRow.implicitWidth + control._padH * 2)
    implicitHeight: control._targetHeight

    HoverHandler {
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    background: Item {
        id: bgHost
        implicitWidth: 240
        implicitHeight: control._targetHeight

        Rectangle {
            id: bgRect
            objectName: "keySequenceBackground"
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

            Rectangle {
                id: focusHalo
                objectName: "keySequenceFocusHalo"
                z: -1
                readonly property real _haloSpread: Math.max(0.0, focusExpandSpring.value)
                readonly property real _haloOpacity: Math.min(1.0, focusHalo._haloSpread)
                    * (capture.recording ? (0.65 + 0.35 * control._pulsePhase) : 1.0)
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

        AU.KeySequenceCapture {
            id: capture
            objectName: "keySequenceCapture"
            anchors.fill: contentRoot
            enabled: control.enabled
            maxChordLength: control.maxChordLength

            onSequenceChanged: {
                if (control._syncingSeq)
                    return
                control._syncingSeq = true
                control.sequence = capture.sequence
                control._syncingSeq = false
            }

            onSequenceEdited: (portable) => control.sequenceEdited(portable)
            onConflictCheckRequested: (portable) => control.conflictCheckRequested(portable)
            onRecordingCancelled: () => control.recordingCancelled()

            Keys.onReturnPressed: (event) => {
                if (!capture.recording && control.enabled) {
                    capture.startRecording()
                    event.accepted = true
                }
            }

            Keys.onSpacePressed: (event) => {
                if (!capture.recording && control.enabled) {
                    capture.startRecording()
                    event.accepted = true
                }
            }

            Keys.onPressed: (event) => {
                if (!capture.recording && control.enabled
                        && (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete)
                        && control.clearable && control.sequence.length > 0) {
                    control.clear()
                    event.accepted = true
                }
            }
        }

        RowLayout {
            id: contentRow
            anchors.fill: contentRoot
            anchors.leftMargin: control._padH
            anchors.rightMargin: control._padH
            spacing: control.AU.ThemeScope.metrics.space6

            AU.Icon {
                id: leadingIcon
                name: AU.IconName.Keyboard
                size: control._iconSize
                color: !control.enabled
                    ? control.AU.ThemeScope.colors.outline
                    : (control.invalid
                        ? control.AU.ThemeScope.colors.danger
                        : (control._focused
                            ? control.AU.ThemeScope.colors.primary
                            : control.AU.ThemeScope.colors.onSurfaceVariant))
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                id: tokenViewport
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitWidth: Math.max(80, tokenFlow.implicitWidth)
                implicitHeight: tokenFlow.implicitHeight

                Row {
                    id: tokenFlow
                    anchors.left: tokenViewport.left
                    anchors.verticalCenter: tokenViewport.verticalCenter
                    spacing: 4
                    visible: control._tokens.length > 0

                    Repeater {
                        id: tokenRepeater
                        model: control._tokens

                        delegate: Item {
                            id: tokenDelegate
                            required property int index
                            required property string modelData

                            readonly property bool isSep: tokenDelegate.modelData === "__CHORD_SEP__"
                            readonly property bool isEllipsis: tokenDelegate.modelData === "..."
                            readonly property string labelText: tokenDelegate.isSep ? "," : tokenDelegate.modelData
                            readonly property int capHeight: control.controlSize === AU.ControlSize.Small
                                ? 18
                                : (control.controlSize === AU.ControlSize.Large ? 24 : 20)

                            implicitWidth: tokenDelegate.isSep
                                ? sepText.implicitWidth + 2
                                : Math.max(tokenDelegate.capHeight, keyLabel.implicitWidth + 12)
                            implicitHeight: tokenDelegate.capHeight
                            width: tokenDelegate.implicitWidth
                            height: tokenDelegate.implicitHeight

                            property real _popScale: AU.Theme.reduceMotion ? 1.0 : 0.84
                            Component.onCompleted: {
                                if (!AU.Theme.reduceMotion)
                                    tokenDelegate._popScale = 1.0
                            }
                            Behavior on _popScale {
                                enabled: !AU.Theme.reduceMotion
                                NumberAnimation { duration: 130; easing.type: Easing.OutBack }
                            }

                            AU.Text {
                                id: sepText
                                visible: tokenDelegate.isSep
                                anchors.centerIn: tokenDelegate
                                text: tokenDelegate.labelText
                                typescale: "labelMedium"
                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                            }

                            Rectangle {
                                id: keycapPill
                                objectName: "keySequenceKeycap"
                                visible: !tokenDelegate.isSep
                                anchors.fill: tokenDelegate
                                scale: tokenDelegate._popScale
                                radius: control.AU.ThemeScope.metrics.radiusXs + 1
                                antialiasing: true
                                color: !control.enabled
                                    ? control.AU.ThemeScope.colors.surfaceContainerHigh
                                    : (tokenDelegate.isEllipsis
                                        ? control.AU.ThemeScope.colors.primaryContainer
                                        : (control.AU.ThemeScope.effectiveDark
                                            ? control.AU.ThemeScope.colors.surfaceContainerHigh
                                            : control.AU.ThemeScope.colors.surfaceContainerLowest))
                                border.width: AU.Theme.hairline
                                border.color: tokenDelegate.isEllipsis
                                    ? control.AU.ThemeScope.colors.primary
                                    : (control.AU.ThemeScope.effectiveDark
                                        ? "#2CFFFFFF"
                                        : control.AU.ThemeScope.colors.outlineVariant)

                                // Subtle beveled keycap bottom lip
                                Rectangle {
                                    visible: !tokenDelegate.isEllipsis
                                    anchors.left: keycapPill.left
                                    anchors.right: keycapPill.right
                                    anchors.bottom: keycapPill.bottom
                                    anchors.leftMargin: 1
                                    anchors.rightMargin: 1
                                    anchors.bottomMargin: 1
                                    height: 1.5
                                    radius: 1
                                    color: control.AU.ThemeScope.effectiveDark ? "#40000000" : "#1A000000"
                                }

                                AU.Text {
                                    id: keyLabel
                                    anchors.centerIn: keycapPill
                                    text: tokenDelegate.labelText
                                    typescale: "labelSmall"
                                    monospace: true
                                    color: !control.enabled
                                        ? control.AU.ThemeScope.colors.onSurfaceVariant
                                        : (tokenDelegate.isEllipsis
                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                            : control.AU.ThemeScope.colors.onSurface)
                                }
                            }
                        }
                    }
                }

                AU.Text {
                    id: placeholderLabel
                    objectName: "keySequencePlaceholder"
                    anchors.left: tokenViewport.left
                    anchors.right: tokenViewport.right
                    anchors.verticalCenter: tokenViewport.verticalCenter
                    visible: control._tokens.length === 0
                    text: capture.recording ? "Press keys..." : control.placeholderText
                    typescale: control.controlSize === AU.ControlSize.Small ? "bodySmall" : "bodyMedium"
                    color: capture.recording
                        ? control.AU.ThemeScope.colors.primary
                        : control.AU.ThemeScope.colors.onSurfaceVariant
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: recordingBadge
                objectName: "keySequenceRecordingBadge"
                visible: capture.recording
                implicitWidth: recRow.implicitWidth + 12
                implicitHeight: control.controlSize === AU.ControlSize.Small ? 18 : 22
                Layout.preferredWidth: recordingBadge.implicitWidth
                Layout.preferredHeight: recordingBadge.implicitHeight
                Layout.alignment: Qt.AlignVCenter
                radius: recordingBadge.implicitHeight * 0.5
                color: control.AU.ThemeScope.colors.primaryContainer
                border.width: AU.Theme.hairline
                border.color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.primary, 0.35)

                Row {
                    id: recRow
                    anchors.centerIn: recordingBadge
                    spacing: 5

                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        anchors.verticalCenter: recRow.verticalCenter
                        color: control.AU.ThemeScope.colors.danger
                        opacity: control._pulsePhase
                    }

                    AU.Text {
                        anchors.verticalCenter: recRow.verticalCenter
                        text: "Recording..."
                        typescale: "labelSmall"
                        color: control.AU.ThemeScope.colors.onPrimaryContainer
                    }
                }
            }

            Item {
                id: clearButton
                objectName: "keySequenceClearButton"
                z: 4
                visible: control._showClear || clearSpring.value > 0.02
                implicitWidth: control._showClear ? control._clearBtnSize : 0
                implicitHeight: control._clearBtnSize
                Layout.preferredWidth: clearButton.implicitWidth
                Layout.preferredHeight: control._clearBtnSize
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    id: clearBg
                    anchors.fill: clearButton
                    radius: clearButton.width * 0.5
                    color: "transparent"

                    AU.StateLayer {
                        radius: clearBg.radius
                        hovered: clearMouse.containsMouse
                        pressed: clearMouse.pressed
                        stateColor: control.AU.ThemeScope.colors.onSurface
                    }
                }

                AU.Icon {
                    anchors.centerIn: clearButton
                    name: AU.IconName.Close
                    size: control._iconSize - 2
                    scale: clearSpring.value * 0.45 + 0.55
                    opacity: Math.max(0.0, Math.min(1.0, clearSpring.value))
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: clearButton
                    enabled: control._showClear
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: (mouse) => {
                        mouse.accepted = true
                    }
                    onClicked: {
                        control.clear()
                        capture.forceActiveFocus()
                    }
                }
            }
        }
    }
}
