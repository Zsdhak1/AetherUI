pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.MenuSeparator {
    id: control

    enabled: false
    hoverEnabled: false
    focusPolicy: Qt.NoFocus
    padding: 0
    implicitWidth: 160
    implicitHeight: 9

    contentItem: Item {
        id: sepHost
        implicitWidth: 160
        implicitHeight: 9

        Rectangle {
            id: sepLine
            objectName: "menuSeparatorLine"
            anchors.left: sepHost.left
            anchors.right: sepHost.right
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.verticalCenter: sepHost.verticalCenter
            height: AU.Theme.hairline
            color: control.AU.ThemeScope.colors.outlineVariant
        }
    }

    background: Item {}
}
