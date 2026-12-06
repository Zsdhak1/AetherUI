pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root
    objectName: "overlayHost"

    default property alias contentData: overlayLayer.data
    readonly property alias toastManager: defaultToastManager

    anchors.fill: parent
    z: AU.OverlayZ.Toast

    Item {
        id: overlayLayer
        objectName: "overlayHostLayer"
        anchors.fill: root
    }

    AU.ToastManager {
        id: defaultToastManager
        objectName: "overlayHostToastManager"
        anchors.fill: root
    }
}
