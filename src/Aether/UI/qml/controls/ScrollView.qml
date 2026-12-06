pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.ScrollView {
    id: control

    property bool alwaysVisible: false
    property int verticalPolicy: T.ScrollBar.AsNeeded
    property int horizontalPolicy: T.ScrollBar.AsNeeded
    property bool showTrackOnHover: true
    property int scrollBarTone: AU.Tone.Primary
    property bool showEdgeFades: false
    property color edgeFadeColor: control.AU.ThemeScope.effectiveDark
        ? control.AU.ThemeScope.colors.surfaceContainerLow
        : control.AU.ThemeScope.colors.surfaceContainerLowest

    readonly property bool _bothScrollable: vBar.visible
        && vBar.size < 1.0
        && hBar.visible
        && hBar.size < 1.0
    readonly property real _topFadeAlpha: (control.showEdgeFades && vBar.size < 1.0)
        ? Math.min(1.0, Math.max(0.0, vBar.position / 0.04))
        : 0.0
    readonly property real _bottomFadeAlpha: (control.showEdgeFades && vBar.size < 1.0)
        ? Math.min(1.0, Math.max(0.0, (1.0 - vBar.size - vBar.position) / 0.04))
        : 0.0

    clip: true

    T.ScrollBar.vertical: AU.ScrollBar {
        id: vBar
        parent: control
        z: 12
        x: control.width - vBar.width
        y: control.topPadding
        height: Math.max(0, control.availableHeight - (control._bothScrollable ? hBar.height : 0))
        policy: control.verticalPolicy
        alwaysVisible: control.alwaysVisible
        showTrackOnHover: control.showTrackOnHover
        tone: control.scrollBarTone
        active: hBar.active
    }

    T.ScrollBar.horizontal: AU.ScrollBar {
        id: hBar
        parent: control
        z: 12
        x: control.leftPadding
        y: control.height - hBar.height
        width: Math.max(0, control.availableWidth - (control._bothScrollable ? vBar.width : 0))
        policy: control.horizontalPolicy
        alwaysVisible: control.alwaysVisible
        showTrackOnHover: control.showTrackOnHover
        tone: control.scrollBarTone
        active: vBar.active
    }

    data: [
        Loader {
            id: edgeFadeLoader
            active: control.showEdgeFades
            x: control.leftPadding
            y: control.topPadding
            width: control.availableWidth
            height: control.availableHeight
            z: 10

            sourceComponent: Component {
                Item {
                    enabled: false

                    Rectangle {
                        id: topFade
                        objectName: "scrollTopFade"
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 22
                        opacity: control._topFadeAlpha
                        visible: topFade.opacity > 0.01

                        gradient: Gradient {
                            GradientStop {
                                position: 0.0
                                color: control.edgeFadeColor
                            }
                            GradientStop {
                                position: 1.0
                                color: Qt.rgba(control.edgeFadeColor.r, control.edgeFadeColor.g, control.edgeFadeColor.b, 0.0)
                            }
                        }
                    }

                    Rectangle {
                        id: bottomFade
                        objectName: "scrollBottomFade"
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 22
                        opacity: control._bottomFadeAlpha
                        visible: bottomFade.opacity > 0.01

                        gradient: Gradient {
                            GradientStop {
                                position: 0.0
                                color: Qt.rgba(control.edgeFadeColor.r, control.edgeFadeColor.g, control.edgeFadeColor.b, 0.0)
                            }
                            GradientStop {
                                position: 1.0
                                color: control.edgeFadeColor
                            }
                        }
                    }
                }
            }
        }
    ]
}
