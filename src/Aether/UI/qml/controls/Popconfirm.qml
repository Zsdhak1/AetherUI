pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

Item {
    id: control

    property string title: ""
    property string description: ""
    property int tone: AU.Tone.Warning
    property int iconName: AU.IconName.Warning
    property string confirmText: "Confirm"
    property string cancelText: "Cancel"
    property bool destructive: false
    property bool confirmLoading: false

    property alias target: popover.target
    property alias preferredEdge: popover.preferredEdge
    property alias showArrow: popover.showArrow
    property alias offset: popover.offset

    readonly property bool opened: popover.opened
    readonly property bool springRunning: popover.springRunning

    signal confirmed()
    signal cancelled()

    property bool _actionHandled: false

    readonly property int _effectiveTone: control.destructive ? AU.Tone.Danger : control.tone

    function openFor(anchorItem: Item): void {
        if (!anchorItem) {
            popover.AU.ThemeScope.syncFrom(control)
            popover.open()
            return
        }
        popover.openFor(anchorItem)
    }

    function toggleFor(anchorItem: Item): void {
        if (!anchorItem) {
            if (popover.opened)
                popover.close()
            else
                control.openFor(null)
            return
        }
        popover.toggleFor(anchorItem)
    }

    function close(): void {
        popover.close()
    }

    width: 0
    height: 0
    implicitWidth: 0
    implicitHeight: 0

    AU.Popover {
        id: popover
        objectName: "popconfirmPopover"
        padding: 14
        closePolicy: control.confirmLoading
            ? T.Popup.NoAutoClose
            : (T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside)

        readonly property color _accentColor: {
            switch (control._effectiveTone) {
            case AU.Tone.Info:
                return popover.AU.ThemeScope.colors.info
            case AU.Tone.Success:
                return popover.AU.ThemeScope.colors.success
            case AU.Tone.Warning:
                return popover.AU.ThemeScope.colors.warning
            case AU.Tone.Danger:
                return popover.AU.ThemeScope.colors.danger
            case AU.Tone.Neutral:
                return popover.AU.ThemeScope.colors.onSurfaceVariant
            case AU.Tone.Primary:
            default:
                return popover.AU.ThemeScope.colors.primary
            }
        }

        onAboutToShow: {
            control._actionHandled = false
        }

        onClosed: {
            if (!control._actionHandled) {
                control._actionHandled = true
                control.cancelled()
            }
        }

        ColumnLayout {
            id: bodyLayout
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                AU.Icon {
                    id: statusIcon
                    objectName: "popconfirmIcon"
                    visible: control.iconName !== AU.IconName.None
                    name: control.iconName
                    filled: true
                    size: 18
                    color: popover._accentColor
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: 1
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    AU.Text {
                        id: titleTxt
                        objectName: "popconfirmTitle"
                        visible: control.title.length > 0
                        Layout.fillWidth: true
                        Layout.maximumWidth: 260
                        text: control.title
                        typescale: "titleSmall"
                        color: popover.AU.ThemeScope.colors.onSurface
                        wrapMode: Text.WordWrap
                    }

                    AU.Text {
                        id: descTxt
                        objectName: "popconfirmDescription"
                        visible: control.description.length > 0
                        Layout.fillWidth: true
                        Layout.maximumWidth: 260
                        text: control.description
                        typescale: "bodySmall"
                        color: popover.AU.ThemeScope.colors.onSurfaceVariant
                        wrapMode: Text.WordWrap
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Item {
                    Layout.fillWidth: true
                }

                AU.Button {
                    id: cancelBtn
                    objectName: "popconfirmCancelButton"
                    visible: control.cancelText.length > 0
                    text: control.cancelText
                    controlSize: AU.ControlSize.Small
                    variant: AU.ButtonVariant.Outlined
                    tone: AU.Tone.Neutral
                    enabled: !control.confirmLoading
                    onClicked: {
                        control._actionHandled = true
                        control.cancelled()
                        popover.close()
                    }
                }

                AU.Button {
                    id: confirmBtn
                    objectName: "popconfirmConfirmButton"
                    visible: control.confirmText.length > 0
                    text: control.confirmText
                    controlSize: AU.ControlSize.Small
                    variant: AU.ButtonVariant.Filled
                    tone: control._effectiveTone
                    loading: control.confirmLoading
                    enabled: !control.confirmLoading
                    onClicked: {
                        control._actionHandled = true
                        control.confirmed()
                        if (!control.confirmLoading)
                            popover.close()
                    }
                }
            }
        }
    }
}
