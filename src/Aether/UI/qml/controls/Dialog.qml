pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Dialog {
    id: control

    property string subtitle: ""
    property int iconName: AU.IconName.None
    property int tone: AU.Tone.Primary
    property bool showCloseButton: true
    property string acceptText: ""
    property string rejectText: ""
    property bool destructive: false
    property bool dismissOnOutsideClick: !control.destructive
    property bool acceptEnabled: true
    property bool acceptLoading: false

    readonly property bool springRunning: iconPopSpring.running
        || enterRiseAnim.running
        || shakeAnim.running

    function shake(): void {
        if (AU.Theme.reduceMotion)
            return
        shakeAnim.restart()
    }

    property real _shakeX: 0.0
    property real _enterY: 0.0

    readonly property int _effectiveTone: control.destructive ? AU.Tone.Danger : control.tone

    readonly property color _accentColor: {
        switch (control._effectiveTone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.danger
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.outlineVariant
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primary
        }
    }

    readonly property color _badgeBg: {
        switch (control._effectiveTone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.infoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.successContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.warningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.dangerContainer
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.surfaceContainerHighest
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.primaryContainer
        }
    }

    readonly property color _badgeFg: {
        switch (control._effectiveTone) {
        case AU.Tone.Info:
            return control.AU.ThemeScope.colors.onInfoContainer
        case AU.Tone.Success:
            return control.AU.ThemeScope.colors.onSuccessContainer
        case AU.Tone.Warning:
            return control.AU.ThemeScope.colors.onWarningContainer
        case AU.Tone.Danger:
            return control.AU.ThemeScope.colors.onDangerContainer
        case AU.Tone.Neutral:
            return control.AU.ThemeScope.colors.onSurface
        case AU.Tone.Primary:
        default:
            return control.AU.ThemeScope.colors.onPrimaryContainer
        }
    }

    parent: T.Overlay.overlay
    modal: true
    closePolicy: control.dismissOnOutsideClick
        ? (T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside)
        : T.Popup.CloseOnEscape
    x: control.parent
        ? Math.round((control.parent.width - control.width) * 0.5 + control._shakeX)
        : 0
    y: control.parent
        ? Math.round((control.parent.height - control.height) * 0.5 + control._enterY)
        : 0
    padding: 0
    leftPadding: 20
    rightPadding: 20
    topPadding: 14
    bottomPadding: 16

    implicitWidth: Math.max(
        360,
        headerRoot.implicitWidth,
        control.implicitContentWidth + control.leftPadding + control.rightPadding,
        footerRoot.implicitWidth
    )
    implicitHeight: Math.max(
        control.implicitBackgroundHeight + control.topInset + control.bottomInset,
        control.contentHeight + control.topPadding + control.bottomPadding
            + (headerRoot.visible ? headerRoot.implicitHeight + control.spacing : 0)
            + (footerRoot.visible ? footerRoot.implicitHeight + control.spacing : 0)
    )

    AU.SpringBehavior {
        id: iconPopSpring
        preset: "custom"
        stiffness: 650
        dampingRatio: 0.52
        targetValue: 1.0
    }

    NumberAnimation {
        id: enterRiseAnim
        target: control
        property: "_enterY"
        from: 12.0
        to: 0.0
        duration: AU.Theme.reduceMotion ? 0 : 220
        easing.type: Easing.OutCubic
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: control; property: "_shakeX"; to: 8.0; duration: 45; easing.type: Easing.InOutSine }
        NumberAnimation { target: control; property: "_shakeX"; to: -7.0; duration: 55; easing.type: Easing.InOutSine }
        NumberAnimation { target: control; property: "_shakeX"; to: 5.0; duration: 55; easing.type: Easing.InOutSine }
        NumberAnimation { target: control; property: "_shakeX"; to: -3.0; duration: 50; easing.type: Easing.InOutSine }
        NumberAnimation { target: control; property: "_shakeX"; to: 1.5; duration: 45; easing.type: Easing.InOutSine }
        NumberAnimation { target: control; property: "_shakeX"; to: 0.0; duration: 45; easing.type: Easing.InOutSine }
    }

    onAboutToShow: {
        shakeAnim.stop()
        control._shakeX = 0.0
        if (AU.Theme.reduceMotion) {
            enterRiseAnim.stop()
            control._enterY = 0.0
            iconPopSpring.snapTo(1.0)
        } else {
            enterRiseAnim.restart()
            iconPopSpring.snapTo(0.58)
            iconPopSpring.solver.target = 1.0
        }
    }

    onAboutToHide: {
        shakeAnim.stop()
        control._shakeX = 0.0
    }

    T.Overlay.modal: Rectangle {
        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.scrim, control.AU.ThemeScope.effectiveDark ? 0.46 : 0.32)

        MouseArea {
            anchors.fill: parent
            enabled: !control.dismissOnOutsideClick && control.opened
            onClicked: control.shake()
        }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 0.0
                to: 1.0
                duration: AU.Theme.reduceMotion ? 0 : 150
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "scale"
                from: 0.90
                to: 1.0
                duration: AU.Theme.reduceMotion ? 0 : 240
                easing.type: Easing.OutBack
                easing.overshoot: 1.08
            }
        }
    }

    exit: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 1.0
                to: 0.0
                duration: AU.Theme.reduceMotion ? 0 : 120
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                property: "scale"
                from: 1.0
                to: 0.94
                duration: AU.Theme.reduceMotion ? 0 : 120
                easing.type: Easing.InCubic
            }
        }
    }

    background: Item {
        id: bgRoot

        AU.ElevationShadow {
            anchors.fill: dlgBg
            elevation: 3
            radius: dlgBg.radius
        }

        Rectangle {
            id: dlgBg
            anchors.fill: bgRoot
            radius: control.AU.ThemeScope.metrics.radiusXl
            color: control.AU.ThemeScope.colors.surfaceContainerHigh
            border.width: (control.destructive || AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
            border.color: control.destructive
                ? AU.Theme.withAlpha(control._accentColor, control.AU.ThemeScope.effectiveDark ? 0.45 : 0.35)
                : control.AU.ThemeScope.colors.outlineVariant

            Rectangle {
                id: destructiveGlow
                visible: control.destructive
                anchors.top: dlgBg.top
                anchors.left: dlgBg.left
                anchors.right: dlgBg.right
                anchors.topMargin: 1
                anchors.leftMargin: 3
                anchors.rightMargin: 3
                height: 54
                radius: dlgBg.radius
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: AU.Theme.withAlpha(control._accentColor, control.AU.ThemeScope.effectiveDark ? 0.14 : 0.08)
                    }
                    GradientStop {
                        position: 1.0
                        color: "transparent"
                    }
                }
            }

            Rectangle {
                id: destructiveTopBar
                visible: control.destructive
                anchors.top: dlgBg.top
                anchors.left: dlgBg.left
                anchors.right: dlgBg.right
                anchors.leftMargin: Math.round(dlgBg.radius * 0.55)
                anchors.rightMargin: Math.round(dlgBg.radius * 0.55)
                height: 2
                radius: 1
                color: control._accentColor
                opacity: 0.85
            }
        }
    }

    header: ColumnLayout {
        id: headerRoot
        spacing: 0
        visible: control.title.length > 0
            || control.subtitle.length > 0
            || control.iconName !== AU.IconName.None
            || control.showCloseButton

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 20
            Layout.rightMargin: 20
            Layout.topMargin: 16
            Layout.bottomMargin: 12
            spacing: 12

            Rectangle {
                id: iconBadge
                visible: control.iconName !== AU.IconName.None
                implicitWidth: 34
                implicitHeight: 34
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                Layout.alignment: Qt.AlignVCenter
                radius: control.AU.ThemeScope.metrics.radiusMd
                color: control._badgeBg
                border.width: 0
                scale: AU.Theme.reduceMotion ? 1.0 : iconPopSpring.value

                AU.Icon {
                    anchors.centerIn: iconBadge
                    name: control.iconName
                    size: 18
                    color: control._badgeFg
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                AU.Text {
                    visible: control.title.length > 0
                    Layout.fillWidth: true
                    text: control.title
                    typescale: "headlineSmall"
                    color: control.AU.ThemeScope.colors.onSurface
                    elide: Text.ElideRight
                }

                AU.Text {
                    visible: control.subtitle.length > 0
                    Layout.fillWidth: true
                    text: control.subtitle
                    typescale: "bodySmall"
                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                    wrapMode: Text.WordWrap
                }
            }

            AU.IconButton {
                id: closeBtn
                objectName: "dialogCloseButton"
                visible: control.showCloseButton
                Layout.alignment: Qt.AlignTop
                iconName: AU.IconName.Close
                controlSize: AU.ControlSize.Small
                variant: AU.ButtonVariant.Text
                onClicked: control.reject()
            }
        }

        AU.Divider {
            Layout.fillWidth: true
        }
    }

    footer: ColumnLayout {
        id: footerRoot
        spacing: 0
        visible: control.acceptText.length > 0 || control.rejectText.length > 0

        AU.Divider {
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 20
            Layout.rightMargin: 20
            Layout.topMargin: 12
            Layout.bottomMargin: 16
            spacing: 8

            Item {
                Layout.fillWidth: true
            }

            AU.Button {
                id: rejectBtn
                objectName: "dialogRejectButton"
                visible: control.rejectText.length > 0
                text: control.rejectText
                variant: AU.ButtonVariant.Outlined
                tone: AU.Tone.Neutral
                onClicked: control.reject()
            }

            AU.Button {
                id: acceptBtn
                objectName: "dialogAcceptButton"
                visible: control.acceptText.length > 0
                text: control.acceptText
                enabled: control.acceptEnabled && !control.acceptLoading
                loading: control.acceptLoading
                variant: AU.ButtonVariant.Filled
                tone: control.destructive ? AU.Tone.Danger : control.tone
                onClicked: control.accept()
            }
        }
    }
}
