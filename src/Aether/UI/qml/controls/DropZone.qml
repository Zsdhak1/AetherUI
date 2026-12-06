pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Dialogs
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control
    objectName: "dropZone"

    property list<string> nameFilters: ["All files (*)"]
    property list<string> allowedExtensions: []
    property bool multiple: false
    property string title: "Drop files here"
    property string subtitle: "or click to browse local filesystem"
    property int iconName: AU.IconName.CloudUpload
    property bool invalid: false

    property var _files: []
    property int _fileCount: 0
    property string _firstFileDisplay: ""
    property bool _dropError: false
    property real _shakeX: 0.0

    readonly property bool dragActive: dropArea.containsDrag
    readonly property var selectedFiles: control._files
    readonly property bool springRunning: dragBloomSpring.running
        || focusExpandSpring.running
        || iconLiftSpring.running
        || shakeAnim.running

    signal filesSelected(var files)
    signal invalidDrop(string reason)

    readonly property bool _effectiveInvalid: control.invalid || control._dropError
    readonly property real _bloomPx: AU.Theme.reduceMotion
        ? ((control.dragActive ? 2.5 : (control.activeFocus ? 2.0 : 0.0)))
        : Math.max(dragBloomSpring.value * 2.5, focusExpandSpring.value * 2.0)

    function openDialog(): void {
        if (!control.enabled)
            return
        fileDialog.open()
    }

    function clear(): void {
        control._files = []
        control._fileCount = 0
        control._firstFileDisplay = ""
        control._dropError = false
    }

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    function _extractExtension(fileUrlOrPath: string): string {
        const clean = String(fileUrlOrPath).split("?")[0].split("#")[0]
        const slashIdx = Math.max(clean.lastIndexOf("/"), clean.lastIndexOf("\\"))
        const baseName = slashIdx >= 0 ? clean.slice(slashIdx + 1) : clean
        const dotIdx = baseName.lastIndexOf(".")
        if (dotIdx <= 0 || dotIdx === baseName.length - 1)
            return ""
        return baseName.slice(dotIdx + 1).toLowerCase()
    }

    function _normalizedAllowedExts(): list<string> {
        const list = []
        for (let i = 0; i < control.allowedExtensions.length; ++i) {
            let ext = control.allowedExtensions[i].trim().toLowerCase()
            if (ext.startsWith("."))
                ext = ext.slice(1)
            if (ext.length > 0)
                list.push(ext)
        }
        return list
    }

    function _validateAndCommit(rawList: var): bool {
        if (!rawList || rawList.length === 0)
            return false

        if (!control.multiple && rawList.length > 1) {
            control._dropError = true
            control.shake()
            control.invalidDrop("Only a single file can be selected.")
            return false
        }

        const allowed = control._normalizedAllowedExts()
        const accepted = []
        for (let i = 0; i < rawList.length; ++i) {
            const urlStr = String(rawList[i])
            if (allowed.length > 0) {
                const ext = control._extractExtension(urlStr)
                if (allowed.indexOf(ext) === -1) {
                    control._dropError = true
                    control.shake()
                    control.invalidDrop("Unsupported file type: ." + (ext.length > 0 ? ext : "unknown"))
                    return false
                }
            }
            accepted.push(rawList[i])
        }

        control._dropError = false
        control._files = accepted
        control._fileCount = accepted.length
        control._firstFileDisplay = accepted.length > 0 ? control._fileDisplayName(accepted[0]) : ""
        control.filesSelected(accepted)
        return true
    }

    function _fileDisplayName(entry: var): string {
        const s = String(entry)
        const clean = s.split("?")[0].split("#")[0]
        const idx = Math.max(clean.lastIndexOf("/"), clean.lastIndexOf("\\"))
        return idx >= 0 ? clean.slice(idx + 1) : clean
    }

    AU.SpringBehavior {
        id: dragBloomSpring
        preset: "custom"
        stiffness: control.dragActive ? 520.0 : 560.0
        dampingRatio: control.dragActive ? 0.42 : 0.52
        targetValue: control.dragActive ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: focusExpandSpring
        preset: "custom"
        stiffness: control.activeFocus ? 520.0 : 560.0
        dampingRatio: control.activeFocus ? 0.42 : 0.52
        targetValue: control.activeFocus ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: iconLiftSpring
        preset: "custom"
        stiffness: 620.0
        dampingRatio: 0.62
        targetValue: control.dragActive ? 1.0 : 0.0
    }

    onDragActiveChanged: {
        if (control.dragActive && !AU.Theme.reduceMotion) {
            dragBloomSpring.solver.velocity = Math.max(dragBloomSpring.solver.velocity, 12.0)
        }
    }

    onActiveFocusChanged: {
        if (control.activeFocus && !AU.Theme.reduceMotion) {
            focusExpandSpring.solver.velocity = Math.max(focusExpandSpring.solver.velocity, 12.0)
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: control; property: "_shakeX"; to: -7; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 6; duration: 56; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: -4; duration: 52; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 2; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 0; duration: 46; easing.type: Easing.OutQuad }
    }

    transform: Translate {
        x: control._shakeX
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: 20
    implicitWidth: Math.max(260, contentCol.implicitWidth + control.leftPadding + control.rightPadding)
    implicitHeight: Math.max(148, contentCol.implicitHeight + control.topPadding + control.bottomPadding)

    Keys.onSpacePressed: (event) => {
        if (control.enabled) {
            control.openDialog()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: (event) => {
        if (control.enabled) {
            control.openDialog()
            event.accepted = true
        }
    }

    FileDialog {
        id: fileDialog
        objectName: "dropZoneFileDialog"
        fileMode: control.multiple ? FileDialog.OpenFiles : FileDialog.OpenFile
        nameFilters: control.nameFilters
        onAccepted: {
            if (control.multiple) {
                control._validateAndCommit(fileDialog.selectedFiles)
            } else {
                const sf = fileDialog.selectedFile
                if (sf && String(sf).length > 0)
                    control._validateAndCommit([sf])
            }
        }
    }

    DropArea {
        id: dropArea
        anchors.fill: control
        enabled: control.enabled
        z: 10

        onEntered: (drag) => {
            if (!drag.hasUrls) {
                drag.accepted = false
                return
            }
            control._dropError = false
            drag.accepted = true
        }

        onDropped: (drop) => {
            if (!drop.hasUrls) {
                control._dropError = true
                control.shake()
                control.invalidDrop("Dropped content does not contain files.")
                return
            }
            drop.acceptProposedAction()
            control._validateAndCommit(drop.urls)
        }
    }

    HoverHandler {
        enabled: control.enabled
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    TapHandler {
        id: clickHandler
        enabled: control.enabled
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: control.openDialog()
    }

    background: Item {
        id: bgHost

        Rectangle {
            id: bgRect
            objectName: "dropZoneBackground"
            x: -control._bloomPx
            y: -control._bloomPx
            width: Math.max(0, bgHost.width + control._bloomPx * 2.0)
            height: Math.max(0, bgHost.height + control._bloomPx * 2.0)
            radius: control.AU.ThemeScope.metrics.radiusMd + Math.max(0.0, control._bloomPx) * 0.5
            antialiasing: true
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.surfaceContainer
                if (control.hovered)
                    return control.AU.ThemeScope.colors.surfaceContainerHigh
                return control.AU.ThemeScope.effectiveDark
                    ? control.AU.ThemeScope.colors.surfaceContainerLow
                    : control.AU.ThemeScope.colors.surfaceContainerLowest
            }
            border.width: (control.dragActive || control.activeFocus || control._effectiveInvalid)
                ? AU.Theme.hairline
                : 0
            border.color: {
                if (control._effectiveInvalid)
                    return control.AU.ThemeScope.colors.danger
                if (control.dragActive || control.activeFocus)
                    return control.AU.ThemeScope.colors.primary
                return "transparent"
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
            }

            Rectangle {
                id: stateTintOverlay
                anchors.fill: bgRect
                radius: bgRect.radius
                antialiasing: true
                color: control._effectiveInvalid
                    ? control.AU.ThemeScope.colors.dangerContainer
                    : control.AU.ThemeScope.colors.primaryContainer
                opacity: !control.enabled
                    ? 0.0
                    : (control._effectiveInvalid
                        ? (control.AU.ThemeScope.effectiveDark ? 0.30 : 0.45)
                        : (control.dragActive ? (control.AU.ThemeScope.effectiveDark ? 0.34 : 0.48) : 0.0))
                visible: stateTintOverlay.opacity > 0.005

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
            }

            Rectangle {
                id: focusHalo
                objectName: "dropZoneHalo"
                z: -1
                readonly property real _haloSpread: AU.Theme.reduceMotion
                    ? ((control.dragActive || control.activeFocus) ? 1.0 : 0.0)
                    : Math.max(0.0, Math.max(dragBloomSpring.value, focusExpandSpring.value))
                anchors.fill: bgRect
                anchors.margins: -3.0 * _haloSpread
                radius: bgRect.radius + 3.0 * _haloSpread
                color: "transparent"
                readonly property color _haloAccent: control._effectiveInvalid
                    ? control.AU.ThemeScope.colors.danger
                    : control.AU.ThemeScope.colors.primary
                border.width: 4
                border.color: AU.Theme.withAlpha(focusHalo._haloAccent, control.AU.ThemeScope.effectiveDark ? 0.26 : 0.18)
                opacity: Math.min(1.0, _haloSpread)
                visible: opacity > 0.005
                antialiasing: true
            }

            Item {
                id: dashedBorder
                objectName: "dropZoneDashedBorder"
                anchors.fill: bgRect
                visible: !control.dragActive && !control.activeFocus && !control._effectiveInvalid
                readonly property color strokeColor: !control.enabled
                    ? control.AU.ThemeScope.colors.outlineVariant
                    : (control.hovered
                        ? control.AU.ThemeScope.colors.primary
                        : control.AU.ThemeScope.colors.outline)
                readonly property real cornerR: bgRect.radius

                Loader {
                    anchors.fill: dashedBorder
                    active: dashedBorder.visible && AU.Theme.rhiAccelerated
                    sourceComponent: Component {
                        ShaderEffect {
                            readonly property vector4d uStrokeColor: Qt.vector4d(
                                dashedBorder.strokeColor.r,
                                dashedBorder.strokeColor.g,
                                dashedBorder.strokeColor.b,
                                dashedBorder.strokeColor.a)
                            readonly property size uSize: Qt.size(width, height)
                            readonly property real uRadius: dashedBorder.cornerR
                            readonly property real uLineWidth: 1.25
                            readonly property real uDashLen: 6.0
                            readonly property real uGapLen: 4.0

                            fragmentShader: "qrc:/qt/qml/Aether/UI/assets/dashed_border.frag.qsb"
                        }
                    }
                }

                Loader {
                    anchors.fill: dashedBorder
                    active: dashedBorder.visible && !AU.Theme.rhiAccelerated
                    sourceComponent: Component {
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1.0
                            radius: dashedBorder.cornerR
                            color: "transparent"
                            border.width: 1.25
                            border.color: dashedBorder.strokeColor
                            opacity: 0.72
                            antialiasing: true
                        }
                    }
                }
            }
        }
    }

    contentItem: ColumnLayout {
        id: contentCol
        spacing: 8

        Rectangle {
            id: iconBadge
            objectName: "dropZoneIconBadge"
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 48
            Layout.preferredHeight: 48
            radius: 24
            scale: AU.Theme.reduceMotion
                ? (control.dragActive ? 1.08 : 1.0)
                : (1.0 + 0.08 * iconLiftSpring.value)
            transform: Translate {
                y: AU.Theme.reduceMotion
                    ? (control.dragActive ? -3.0 : 0.0)
                    : (-3.0 * iconLiftSpring.value)
            }
            color: {
                if (control._effectiveInvalid)
                    return control.AU.ThemeScope.colors.dangerContainer
                if (control.dragActive)
                    return control.AU.ThemeScope.colors.primaryContainer
                return control.AU.ThemeScope.colors.surfaceContainerHigh
            }

            AU.Icon {
                anchors.centerIn: iconBadge
                name: control._effectiveInvalid ? AU.IconName.Warning : control.iconName
                size: 24
                color: {
                    if (!control.enabled)
                        return control.AU.ThemeScope.colors.outline
                    if (control._effectiveInvalid)
                        return control.AU.ThemeScope.colors.onDangerContainer
                    if (control.dragActive)
                        return control.AU.ThemeScope.colors.onPrimaryContainer
                    return control.AU.ThemeScope.colors.primary
                }
            }
        }

        AU.Text {
            id: titleText
            objectName: "dropZoneTitle"
            visible: control.title.length > 0
            Layout.fillWidth: true
            text: control.title
            typescale: "titleSmall"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurface
                : control.AU.ThemeScope.colors.outline
        }

        AU.Text {
            id: subtitleText
            objectName: "dropZoneSubtitle"
            visible: control.subtitle.length > 0
            Layout.fillWidth: true
            text: control.subtitle
            typescale: "bodySmall"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: control.enabled
                ? control.AU.ThemeScope.colors.onSurfaceVariant
                : control.AU.ThemeScope.colors.outline
        }

        RowLayout {
            id: selectedFilesRow
            objectName: "dropZoneSelectedRow"
            visible: control._fileCount > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 2
            spacing: 6

            Rectangle {
                id: filePill
                Layout.preferredWidth: Math.min(280, filePillLabel.implicitWidth + 20)
                Layout.preferredHeight: 24
                radius: 12
                color: control.AU.ThemeScope.colors.primaryContainer

                AU.Text {
                    id: filePillLabel
                    anchors.centerIn: filePill
                    width: Math.min(filePillLabel.implicitWidth, filePill.width - 16)
                    text: control._fileCount === 1
                        ? control._firstFileDisplay
                        : (control._fileCount + " files selected")
                    typescale: "labelSmall"
                    elide: Text.ElideMiddle
                    color: control.AU.ThemeScope.colors.onPrimaryContainer
                }
            }

            AU.IconButton {
                id: clearFilesBtn
                objectName: "dropZoneClearButton"
                iconName: AU.IconName.Close
                variant: AU.ButtonVariant.Text
                tone: AU.Tone.Neutral
                controlSize: AU.ControlSize.Small
                onClicked: control.clear()
            }
        }
    }
}
