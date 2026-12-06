pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property AU.WindowChrome chrome: null
    property string title: ""
    property int iconName: AU.IconName.None
    property bool showSystemButtons: true
    property bool macOsTrafficLightInset: Qt.platform.os === "osx"
    property Component leadingContent: null
    property Component centerContent: null
    property Component trailingContent: null

    property var _interactiveItems: []

    readonly property bool _isMaximized: (control.chrome && control.chrome.targetWindow)
        ? (control.chrome.targetWindow.visibility === Window.Maximized)
        : (control.Window.visibility === Window.Maximized)
    readonly property bool springRunning: minBtn.springRunning
        || maxBtn.springRunning
        || closeBtn.springRunning

    function registerInteractiveItem(item: Item): void {
        if (!item)
            return
        if (control._interactiveItems.indexOf(item) === -1) {
            const next = control._interactiveItems.slice()
            next.push(item)
            control._interactiveItems = next
        }
    }

    function unregisterInteractiveItem(item: Item): void {
        const idx = control._interactiveItems.indexOf(item)
        if (idx >= 0) {
            const next = control._interactiveItems.slice()
            next.splice(idx, 1)
            control._interactiveItems = next
        }
    }

    function _isPointInInteractive(posInControl: point): bool {
        for (let i = 0; i < control._interactiveItems.length; ++i) {
            const it = control._interactiveItems[i]
            if (!it || !it.visible || !it.enabled)
                continue
            const localPt = control.mapToItem(it, posInControl.x, posInControl.y)
            if (localPt.x >= 0 && localPt.y >= 0 && localPt.x <= it.width && localPt.y <= it.height)
                return true
        }
        return false
    }

    component SystemChromeButton: T.AbstractButton {
        id: sysBtn

        property int iconName: AU.IconName.None
        property bool destructive: false
        readonly property bool springRunning: pressSpring.running

        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        padding: 0
        implicitWidth: 38
        implicitHeight: 30

        AU.SpringBehavior {
            id: pressSpring
            preset: "custom"
            stiffness: sysBtn.down ? 9000.0 : 950.0
            dampingRatio: sysBtn.down ? 1.0 : 0.62
            targetValue: sysBtn.down ? 0.88 : 1.0
        }

        HoverHandler {
            enabled: sysBtn.enabled
            cursorShape: sysBtn.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        }

        background: Item {
            id: btnBgHost

            Rectangle {
                id: dangerFill
                anchors.fill: btnBgHost
                visible: sysBtn.destructive
                color: control.AU.ThemeScope.colors.danger
                opacity: sysBtn.down
                    ? 0.88
                    : (sysBtn.hovered
                        ? (control.AU.ThemeScope.effectiveDark ? 0.28 : 0.16)
                        : 0.0)

                Behavior on opacity {
                    enabled: !AU.Theme.reduceMotion
                    NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                }
            }

            AU.StateLayer {
                visible: !sysBtn.destructive
                hovered: sysBtn.hovered && sysBtn.enabled
                pressed: sysBtn.down && sysBtn.enabled
                stateColor: control.AU.ThemeScope.colors.onSurface
            }
        }

        contentItem: Item {
            AU.Icon {
                anchors.centerIn: parent
                name: sysBtn.iconName
                size: 16
                scale: pressSpring.value
                color: {
                    if (sysBtn.destructive) {
                        if (sysBtn.down)
                            return control.AU.ThemeScope.colors.onDanger
                        if (sysBtn.hovered)
                            return control.AU.ThemeScope.colors.danger
                    }
                    return sysBtn.hovered
                        ? control.AU.ThemeScope.colors.onSurface
                        : control.AU.ThemeScope.colors.onSurfaceVariant
                }

                Behavior on color {
                    enabled: !AU.Theme.reduceMotion
                    ColorAnimation { duration: 110; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    padding: 0
    leftPadding: 12
    rightPadding: 0
    implicitWidth: 360
    implicitHeight: control.chrome ? control.chrome.titleBarHeight : 38

    background: Rectangle {
        id: barBg
        objectName: "titleBarBackground"
        color: control.AU.ThemeScope.colors.surfaceContainerLow

        AU.Divider {
            anchors.left: barBg.left
            anchors.right: barBg.right
            anchors.bottom: barBg.bottom
            color: control.AU.ThemeScope.colors.outlineVariant
        }
    }

    contentItem: Item {
        id: barContentRoot

        Item {
            id: dragArea
            objectName: "titleBarDragArea"
            anchors.fill: barContentRoot
            z: 0

            TapHandler {
                id: doubleTapHandler
                acceptedButtons: Qt.LeftButton
                onDoubleTapped: (eventPoint, button) => {
                    void button
                    if (control.chrome && !control._isPointInInteractive(
                            dragArea.mapToItem(control, eventPoint.position.x, eventPoint.position.y))) {
                        control.chrome.toggleMaximize()
                    }
                }
            }

            DragHandler {
                id: moveDragHandler
                target: null
                dragThreshold: 4
                onActiveChanged: {
                    if (moveDragHandler.active && control.chrome) {
                        const pt = dragArea.mapToItem(
                            control,
                            moveDragHandler.centroid.pressPosition.x,
                            moveDragHandler.centroid.pressPosition.y
                        )
                        if (!control._isPointInInteractive(pt))
                            control.chrome.startMove()
                    }
                }
            }
        }

        RowLayout {
            id: barRow
            anchors.fill: barContentRoot
            spacing: 8
            z: 1

            Item {
                id: macInsetSpacer
                objectName: "titleBarMacInset"
                visible: control.macOsTrafficLightInset
                Layout.preferredWidth: 72
                Layout.fillHeight: true
            }

            Loader {
                id: leadingLoader
                active: control.leadingContent !== null
                visible: leadingLoader.active
                Layout.alignment: Qt.AlignVCenter
                sourceComponent: control.leadingContent
            }

            AU.Icon {
                visible: control.iconName !== AU.IconName.None
                Layout.alignment: Qt.AlignVCenter
                name: control.iconName
                size: 16
                color: control.AU.ThemeScope.colors.primary
            }

            AU.Text {
                id: titleLbl
                objectName: "titleBarTitle"
                visible: control.title.length > 0
                Layout.alignment: Qt.AlignVCenter
                Layout.maximumWidth: Math.max(80, barContentRoot.width * 0.45)
                text: control.title
                typescale: "labelLarge"
                color: control.AU.ThemeScope.colors.onSurface
                elide: Text.ElideRight
            }

            Loader {
                id: centerLoader
                active: control.centerContent !== null
                visible: centerLoader.active
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                sourceComponent: control.centerContent
            }

            Item {
                Layout.fillWidth: true
                visible: control.centerContent === null
            }

            Loader {
                id: trailingLoader
                active: control.trailingContent !== null
                visible: trailingLoader.active
                Layout.alignment: Qt.AlignVCenter
                sourceComponent: control.trailingContent
            }

            RowLayout {
                id: sysButtonsRow
                objectName: "titleBarSystemButtons"
                visible: control.showSystemButtons && !control.macOsTrafficLightInset
                Layout.fillHeight: true
                spacing: 0

                SystemChromeButton {
                    id: minBtn
                    objectName: "titleBarMinimizeButton"
                    Layout.preferredWidth: 38
                    Layout.fillHeight: true
                    iconName: AU.IconName.Minimize
                    Accessible.name: "Minimize"
                    onClicked: {
                        if (control.chrome)
                            control.chrome.minimize()
                    }
                }

                SystemChromeButton {
                    id: maxBtn
                    objectName: "titleBarMaximizeButton"
                    Layout.preferredWidth: 38
                    Layout.fillHeight: true
                    iconName: control._isMaximized ? AU.IconName.FullscreenExit : AU.IconName.Fullscreen
                    Accessible.name: control._isMaximized ? "Restore" : "Maximize"
                    onClicked: {
                        if (control.chrome)
                            control.chrome.toggleMaximize()
                    }
                }

                SystemChromeButton {
                    id: closeBtn
                    objectName: "titleBarCloseButton"
                    Layout.preferredWidth: 40
                    Layout.fillHeight: true
                    iconName: AU.IconName.Close
                    destructive: true
                    Accessible.name: "Close"
                    onClicked: {
                        if (control.chrome)
                            control.chrome.closeWindow()
                    }
                }
            }
        }
    }
}
