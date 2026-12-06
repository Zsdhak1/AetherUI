pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control
    objectName: "inlineAlert"

    property int tone: AU.Tone.Info
    property int iconName: AU.IconName.None
    property string title: ""
    property string message: ""
    property bool open: true
    property bool closable: false
    property string actionText: ""
    property bool compact: false

    default property alias extraContent: extraHost.data

    readonly property bool springRunning: collapseSpring.running || iconSpring.running

    signal actionTriggered()
    signal closed()

    property bool _internallyClosed: false
    readonly property bool _effectiveOpen: control.open && !control._internallyClosed

    readonly property real _collapseVal: AU.Theme.reduceMotion
        ? (control._effectiveOpen ? 1.0 : 0.0)
        : collapseSpring.value
    readonly property real _collapseClamped: Math.max(0.0, Math.min(1.0, control._collapseVal))

    readonly property int _effectiveIcon: {
        if (control.iconName !== AU.IconName.None)
            return control.iconName
        switch (control.tone) {
        case AU.Tone.Info:
            return AU.IconName.Info
        case AU.Tone.Success:
            return AU.IconName.CheckCircle
        case AU.Tone.Warning:
            return AU.IconName.Warning
        case AU.Tone.Danger:
            return AU.IconName.Error
        case AU.Tone.Primary:
        case AU.Tone.Neutral:
        default:
            return AU.IconName.Info
        }
    }

    readonly property color _containerBg: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.primaryContainer
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.surfaceContainer
        }
    }

    readonly property color _containerFg: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.onSurface
        }
    }

    readonly property color _accentColor: {
        switch (control.tone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Primary:
            return control.AU.ThemeScope.colors.primary
        case AU.Tone.Neutral:
        default:
            return control.AU.ThemeScope.colors.outlineVariant
        }
    }

    readonly property real _naturalHeight: Math.max(
        control.compact ? 38 : 48,
        contentRow.implicitHeight + control.topPadding + control.bottomPadding
    )

    AU.SpringBehavior {
        id: collapseSpring
        preset: "custom"
        stiffness: 560.0
        dampingRatio: 0.78
        targetValue: control._effectiveOpen ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: iconSpring
        preset: "custom"
        stiffness: 820.0
        dampingRatio: 0.52
        targetValue: control._effectiveOpen ? 1.0 : 0.55
    }

    onOpenChanged: {
        if (control.open)
            control._internallyClosed = false
    }

    on_EffectiveOpenChanged: {
        if (control._effectiveOpen && !AU.Theme.reduceMotion) {
            iconSpring.snapTo(0.55)
            iconSpring.solver.target = 1.0
        }
    }

    Connections {
        target: AU.Theme
        function onReduceMotionChanged(): void {
            if (AU.Theme.reduceMotion) {
                collapseSpring.snapTo(control._effectiveOpen ? 1.0 : 0.0)
                iconSpring.snapTo(control._effectiveOpen ? 1.0 : 0.55)
            }
        }
    }

    clip: true
    visible: control._effectiveOpen || control.height > 0.5
    enabled: control._effectiveOpen
    opacity: control._collapseClamped

    leftPadding: 16
    rightPadding: 10
    topPadding: control.compact ? 8 : 11
    bottomPadding: control.compact ? 8 : 11

    implicitWidth: Math.max(240, contentRow.implicitWidth + control.leftPadding + control.rightPadding)
    implicitHeight: control._naturalHeight * control._collapseClamped

    background: Rectangle {
        id: bgRect
        objectName: "inlineAlertBackground"
        radius: control.AU.ThemeScope.metrics.radiusMd
        color: control._containerBg
        border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
        border.color: Qt.rgba(
            control._accentColor.r,
            control._accentColor.g,
            control._accentColor.b,
            control.tone === AU.Tone.Neutral ? 0.72 : 0.34
        )

        Rectangle {
            id: accentStrip
            objectName: "inlineAlertAccentStrip"
            x: 5
            y: 8
            width: 3
            height: Math.max(0, bgRect.height - 16)
            radius: 1.5
            color: control._accentColor
            opacity: control.tone === AU.Tone.Neutral ? 0.55 : 0.92
        }
    }

    contentItem: Item {
        id: contentHost
        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight

        RowLayout {
            id: contentRow
            x: 0
            y: 0
            width: contentHost.width
            height: contentRow.implicitHeight
            spacing: 10

            AU.Icon {
                id: leadingIcon
                objectName: "inlineAlertIcon"
                visible: control._effectiveIcon !== AU.IconName.None
                name: control._effectiveIcon
                filled: true
                size: control.compact ? 16 : 18
                color: control.tone === AU.Tone.Neutral
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control._accentColor
                scale: AU.Theme.reduceMotion ? 1.0 : iconSpring.value
                Layout.alignment: (control.title.length > 0 && (control.message.length > 0 || extraHost.visible))
                    ? Qt.AlignTop
                    : Qt.AlignVCenter
                Layout.topMargin: (control.title.length > 0 && (control.message.length > 0 || extraHost.visible)) ? 1 : 0
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                AU.Text {
                    id: titleTxt
                    objectName: "inlineAlertTitle"
                    visible: control.title.length > 0
                    Layout.fillWidth: true
                    text: control.title
                    typescale: "titleSmall"
                    color: control._containerFg
                    wrapMode: Text.WordWrap
                }

                AU.Text {
                    id: messageTxt
                    objectName: "inlineAlertMessage"
                    visible: control.message.length > 0
                    Layout.fillWidth: true
                    text: control.message
                    typescale: "bodySmall"
                    color: control._containerFg
                    opacity: control.title.length > 0 ? 0.88 : 1.0
                    wrapMode: Text.WordWrap
                }

                Item {
                    id: extraHost
                    objectName: "inlineAlertExtraContent"
                    visible: extraHost.children.length > 0
                    Layout.fillWidth: true
                    Layout.topMargin: (control.title.length > 0 || control.message.length > 0) ? 4 : 0

                    readonly property real _singleChildW: extraHost.children.length === 1
                        ? extraHost.children[0].implicitWidth
                        : 0
                    readonly property real _singleChildH: extraHost.children.length === 1
                        ? extraHost.children[0].implicitHeight
                        : 0

                    implicitWidth: Math.max(extraHost.childrenRect.width, extraHost._singleChildW)
                    implicitHeight: Math.max(extraHost.childrenRect.height, extraHost._singleChildH)
                }
            }

            AU.Button {
                id: actionBtn
                objectName: "inlineAlertActionButton"
                visible: control.actionText.length > 0
                enabled: control._effectiveOpen
                text: control.actionText
                controlSize: AU.ControlSize.Small
                variant: AU.ButtonVariant.Outlined
                tone: control.tone
                Layout.alignment: Qt.AlignVCenter
                onClicked: control.actionTriggered()
            }

            AU.IconButton {
                id: closeBtn
                objectName: "inlineAlertCloseButton"
                visible: control.closable
                enabled: control._effectiveOpen
                iconName: AU.IconName.Close
                controlSize: AU.ControlSize.Small
                variant: AU.ButtonVariant.Text
                tone: control.tone
                Layout.alignment: Qt.AlignVCenter
                onClicked: {
                    if (!control._internallyClosed) {
                        control._internallyClosed = true
                        control.closed()
                    }
                }
            }
        }
    }
}
