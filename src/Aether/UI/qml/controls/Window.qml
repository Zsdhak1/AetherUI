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

    // Thin frameless resize edges on Overlay.overlay
    Item {
        id: resizeEdgesHost
        parent: win.T.Overlay.overlay
        anchors.fill: parent
        z: AU.OverlayZ.Tooltip + 1
        visible: win.frameless && win.visibility === Window.Windowed && !AU.Theme.touchActive && !winLayout.isCompact

        readonly property int _edgeThickness: 4

        MouseArea {
            anchors.left: resizeEdgesHost.left
            anchors.top: resizeEdgesHost.top
            anchors.bottom: resizeEdgesHost.bottom
            anchors.topMargin: resizeEdgesHost._edgeThickness
            anchors.bottomMargin: resizeEdgesHost._edgeThickness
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
            anchors.topMargin: resizeEdgesHost._edgeThickness
            anchors.bottomMargin: resizeEdgesHost._edgeThickness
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
            anchors.leftMargin: resizeEdgesHost._edgeThickness
            anchors.rightMargin: resizeEdgesHost._edgeThickness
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
            anchors.leftMargin: resizeEdgesHost._edgeThickness
            anchors.rightMargin: resizeEdgesHost._edgeThickness
            height: resizeEdgesHost._edgeThickness
            cursorShape: Qt.SizeVerCursor
            acceptedButtons: Qt.LeftButton
            onPressed: (mouse) => {
                mouse.accepted = true
                windowChrome.startResize(Qt.BottomEdge)
            }
        }
    }
}
