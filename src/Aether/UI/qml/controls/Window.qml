pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Aether.UI as AU

T.ApplicationWindow {
    id: win

    property bool frameless: true
    property bool syncColorScheme: true
    property int backdrop: AU.WindowBackdrop.None
    property bool showTitleBar: true
    property Component titleBar: null
    property Component overlayHostComponent: null
    property bool avoidKeyboard: true

    readonly property AU.WindowChrome chrome: windowChrome
    readonly property AU.LayoutMetrics layoutMetrics: winLayout
    readonly property int sizeClass: winLayout.sizeClass
    readonly property bool isCompact: winLayout.isCompact
    readonly property bool isMedium: winLayout.isMedium
    readonly property bool isExpanded: winLayout.isExpanded
    readonly property bool isLarge: winLayout.isLarge
    readonly property real safeAreaTop: winLayout.safeAreaTop
    readonly property real safeAreaBottom: winLayout.safeAreaBottom
    readonly property real safeAreaLeft: winLayout.safeAreaLeft
    readonly property real safeAreaRight: winLayout.safeAreaRight
    readonly property real keyboardInset: winLayout.keyboardHeight
    readonly property real contentBottomInset: win.avoidKeyboard ? winLayout.effectiveBottomInset : winLayout.safeAreaBottom
    readonly property Item titleBarItem: titleLoader.item as Item
    readonly property Item overlayHost: overlayHostLoader.item as Item
    property alias overlayContent: overlaySlot.data

    AU.LayoutMetrics {
        id: winLayout
        viewportWidth: win.width
        viewportHeight: win.height
        safeAreaTop: AU.Theme.safeAreaTop
        safeAreaBottom: AU.Theme.safeAreaBottom
        safeAreaLeft: AU.Theme.safeAreaLeft
        safeAreaRight: AU.Theme.safeAreaRight
        keyboardHeight: AU.Theme.keyboardHeight
    }

    flags: win.frameless ? (Qt.Window | Qt.FramelessWindowHint) : Qt.Window
    color: (win.backdrop === AU.WindowBackdrop.None || AU.Theme.reduceTransparency)
        ? win.AU.ThemeScope.colors.surface
        : Qt.rgba(
            win.AU.ThemeScope.colors.surface.r,
            win.AU.ThemeScope.colors.surface.g,
            win.AU.ThemeScope.colors.surface.b,
            0.82
        )

    AU.WindowChrome {
        id: windowChrome
        targetWindow: win
        frameless: win.frameless
        syncColorScheme: win.syncColorScheme
        backdrop: win.backdrop
    }

    Connections {
        target: AU.Theme
        function onEffectiveDarkChanged(): void {
            if (win.syncColorScheme)
                windowChrome.applyThemeColorScheme(AU.Theme.effectiveDark)
        }
    }

    onSyncColorSchemeChanged: {
        if (win.syncColorScheme)
            windowChrome.applyThemeColorScheme(AU.Theme.effectiveDark)
    }

    Component.onCompleted: {
        AU.Theme.syncWithWindow(win)
        if (win.syncColorScheme)
            windowChrome.applyThemeColorScheme(AU.Theme.effectiveDark)
    }

    Component {
        id: defaultTitleBarComponent

        TitleBar {
            chrome: windowChrome
            title: win.title
        }
    }

    header: Loader {
        id: titleLoader
        objectName: "windowTitleBarLoader"
        active: win.showTitleBar && (win.titleBar !== null || win.frameless)
        visible: titleLoader.active
        sourceComponent: win.titleBar !== null ? win.titleBar : defaultTitleBarComponent
    }

    footer: Item {
        id: bottomInsetSpacer
        objectName: "windowBottomInsetSpacer"
        implicitHeight: win.contentBottomInset
        visible: win.contentBottomInset > 0
    }

    Item {
        id: overlaySlot
        objectName: "windowOverlaySlot"
        parent: win.T.Overlay.overlay
        anchors.fill: parent
        anchors.topMargin: win.safeAreaTop
        anchors.leftMargin: win.safeAreaLeft
        anchors.rightMargin: win.safeAreaRight
        anchors.bottomMargin: win.contentBottomInset
        z: AU.OverlayZ.Toast

        Loader {
            id: overlayHostLoader
            anchors.fill: overlaySlot
            active: win.overlayHostComponent !== null
            sourceComponent: win.overlayHostComponent
        }
    }

    // 8-direction frameless resize handles on Overlay.overlay (4 edges + 4 diagonal corners)
    Item {
        id: resizeEdgesHost
        parent: win.T.Overlay.overlay
        anchors.fill: parent
        z: AU.OverlayZ.Tooltip + 1
        visible: win.frameless && win.visibility === Window.Windowed && !AU.Theme.touchActive && !winLayout.isCompact

        readonly property int _edgeThickness: 5
        readonly property int _cornerSize: 10
        readonly property int _topRightCorner: 5

        MouseArea {
            anchors.left: resizeEdgesHost.left
            anchors.top: resizeEdgesHost.top
            anchors.bottom: resizeEdgesHost.bottom
            anchors.topMargin: resizeEdgesHost._cornerSize
            anchors.bottomMargin: resizeEdgesHost._cornerSize
            width: resizeEdgesHost._edgeThickness
            cursorShape: Qt.SizeHorCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.LeftEdge)
            }
        }

        MouseArea {
            anchors.right: resizeEdgesHost.right
            anchors.top: resizeEdgesHost.top
            anchors.bottom: resizeEdgesHost.bottom
            anchors.topMargin: resizeEdgesHost._topRightCorner
            anchors.bottomMargin: resizeEdgesHost._cornerSize
            width: resizeEdgesHost._edgeThickness
            cursorShape: Qt.SizeHorCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.RightEdge)
            }
        }

        MouseArea {
            anchors.left: resizeEdgesHost.left
            anchors.right: resizeEdgesHost.right
            anchors.top: resizeEdgesHost.top
            anchors.leftMargin: resizeEdgesHost._cornerSize
            anchors.rightMargin: resizeEdgesHost._topRightCorner
            height: 3
            cursorShape: Qt.SizeVerCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.TopEdge)
            }
        }

        MouseArea {
            anchors.left: resizeEdgesHost.left
            anchors.right: resizeEdgesHost.right
            anchors.bottom: resizeEdgesHost.bottom
            anchors.leftMargin: resizeEdgesHost._cornerSize
            anchors.rightMargin: resizeEdgesHost._cornerSize
            height: resizeEdgesHost._edgeThickness
            cursorShape: Qt.SizeVerCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.BottomEdge)
            }
        }

        MouseArea {
            objectName: "windowResizeTopLeft"
            anchors.left: resizeEdgesHost.left
            anchors.top: resizeEdgesHost.top
            width: resizeEdgesHost._cornerSize
            height: resizeEdgesHost._cornerSize
            cursorShape: Qt.SizeFDiagCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.TopEdge | Qt.LeftEdge)
            }
        }

        MouseArea {
            objectName: "windowResizeTopRight"
            anchors.right: resizeEdgesHost.right
            anchors.top: resizeEdgesHost.top
            width: resizeEdgesHost._topRightCorner
            height: resizeEdgesHost._topRightCorner
            cursorShape: Qt.SizeBDiagCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.TopEdge | Qt.RightEdge)
            }
        }

        MouseArea {
            objectName: "windowResizeBottomLeft"
            anchors.left: resizeEdgesHost.left
            anchors.bottom: resizeEdgesHost.bottom
            width: resizeEdgesHost._cornerSize
            height: resizeEdgesHost._cornerSize
            cursorShape: Qt.SizeBDiagCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.BottomEdge | Qt.LeftEdge)
            }
        }

        MouseArea {
            objectName: "windowResizeBottomRight"
            anchors.right: resizeEdgesHost.right
            anchors.bottom: resizeEdgesHost.bottom
            width: resizeEdgesHost._cornerSize
            height: resizeEdgesHost._cornerSize
            cursorShape: Qt.SizeFDiagCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.BottomEdge | Qt.RightEdge)
            }
        }
    }
}
