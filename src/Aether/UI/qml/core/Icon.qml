pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root

    property int name: AU.IconName.None
    property bool filled: false
    property url source: ""
    property real size: 20
    property color color: AU.ThemeScope.colors.onSurface

    readonly property bool _useSvg: root.source.toString().length > 0

    implicitWidth: root.size
    implicitHeight: root.size

    Text {
        id: glyphText
        anchors.centerIn: parent
        visible: !root._useSvg && root.name !== AU.IconName.None
        text: AU.Theme.iconGlyph(root.name)
        color: root.color
        font.family: root.filled ? AU.Theme.iconFilledFamily : AU.Theme.iconOutlineFamily
        font.pixelSize: root.size
        font.preferTypoLineMetrics: false
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.CurveRendering
    }

    Image {
        id: svgImage
        anchors.fill: parent
        visible: root._useSvg
        source: root._useSvg ? root.source : ""
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        sourceSize: Qt.size(
            Math.max(1, Math.ceil(root.size * AU.Theme.devicePixelRatio)),
            Math.max(1, Math.ceil(root.size * AU.Theme.devicePixelRatio))
        )
    }
}
