pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property string text: ""
    property bool uppercase: true

    enabled: false
    hoverEnabled: false
    focusPolicy: Qt.NoFocus
    padding: 0
    leftPadding: 12
    rightPadding: 12

    implicitWidth: Math.max(160, sectionLabel.implicitWidth + control.leftPadding + control.rightPadding)
    implicitHeight: 26

    background: Item {}

    contentItem: AU.Text {
        id: sectionLabel
        objectName: "menuSectionHeaderText"
        text: control.uppercase ? control.text.toUpperCase() : control.text
        typescale: "labelSmall"
        font.letterSpacing: 0.6
        color: control.AU.ThemeScope.colors.onSurfaceVariant
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
}
