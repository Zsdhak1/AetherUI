pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

AU.Card {
    id: section

    property string title: ""
    property string subtitle: ""
    property string motionTag: ""
    property bool showDescription: false
    property alias headerExtra: extraSlot.data
    default property alias sectionContent: bodyCol.data

    Layout.fillWidth: true
    variant: AU.CardVariant.Elevated
    elevation: 0
    padding: 16

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                AU.Text {
                    Layout.fillWidth: true
                    text: section.title
                    typescale: "titleMedium"
                    elide: Text.ElideRight
                }

                AU.Text {
                    visible: section.showDescription && section.subtitle.length > 0
                    Layout.fillWidth: true
                    text: section.subtitle
                    typescale: "bodySmall"
                    color: AU.ThemeScope.colors.onSurfaceVariant
                    wrapMode: Text.WordWrap
                }
            }

            RowLayout {
                id: extraSlot
                spacing: 8
            }
        }

        ColumnLayout {
            id: bodyCol
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 12
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
