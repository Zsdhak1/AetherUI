pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root

    property Component initialItem: null
    property bool swipeBackEnabled: true
    property real edgeSwipeWidth: 28
    property real popThreshold: 0.35
    property bool hapticOnPop: true
    property bool keyboardBackEnabled: true
    property bool opaquePageBackground: true
    property color pageBackgroundColor: root.AU.ThemeScope.colors.surfaceContainerLowest

    property var _items: []
    property var _owned: []
    property int _depth: 0
    property Item _current: null
    property Item _exitingItem: null
    property bool _exitingOwned: false
    property Item _underItem: null
    property int _animMode: 0 // 0=idle, 1=push, 2=pop, 3=cancelSwipe
    property bool _swipeActive: false
    property real _dragStartX: 0.0
    property double _dragStartTime: 0.0
    property real _swipeProgress: 0.0

    readonly property int depth: root._depth
    readonly property bool canGoBack: root._depth > 1
    readonly property Item currentItem: root._current
    readonly property string currentTitle: root._resolveTitle(root._current)
    readonly property bool draggingBack: root._swipeActive
    readonly property real swipeProgress: root._swipeProgress
    readonly property bool springRunning: transitionSpring.running

    signal pushed(Item item, int depth)
    signal popped(int depth)

    clip: true
    focus: true
    implicitWidth: 360
    implicitHeight: 480

    function _toVar(obj: QtObject): var {
        return obj
    }

    function _syncStackState(): void {
        const len = root._items.length
        root._depth = len
        root._current = len > 0 ? (root._items[len - 1] as Item) : null
    }

    function _resolveTitle(item: Item): string {
        if (!item)
            return ""
        const obj = root._toVar(item)
        if (obj.title !== undefined && obj.title !== null)
            return String(obj.title)
        return ""
    }

    function _syncItemBounds(item: Item): void {
        if (!item)
            return
        item.y = 0
        item.width = pageHost.width
        item.height = pageHost.height
    }

    function _syncAllBounds(): void {
        for (let i = 0; i < root._items.length; ++i) {
            const it = root._items[i] as Item
            if (it)
                root._syncItemBounds(it)
        }
        if (root._exitingItem)
            root._syncItemBounds(root._exitingItem)
    }

    function _finishTransition(): void {
        const mode = root._animMode
        root._animMode = 0
        if (mode === 1 || mode === 3) {
            if (root._underItem) {
                root._underItem.visible = false
                root._underItem.x = 0
                root._underItem.z = 0
                root._underItem = null
            }
            if (root.currentItem) {
                root.currentItem.x = 0
                root.currentItem.visible = true
                root.currentItem.z = 1
            }
        } else if (mode === 2) {
            if (root._exitingItem) {
                root._exitingItem.visible = false
                root._exitingItem.x = 0
                root._exitingItem.z = 0
                if (root._exitingOwned)
                    root._exitingItem.destroy()
                root._exitingItem = null
                root._exitingOwned = false
            }
            if (root.currentItem) {
                root.currentItem.x = 0
                root.currentItem.visible = true
                root.currentItem.z = 1
            }
        }
        underScrim.opacity = 0.0
    }

    function _applyTransitionValues(): void {
        const t = transitionSpring.value
        const w = Math.max(1.0, root.width)
        if (root._animMode === 1) {
            if (root.currentItem)
                root.currentItem.x = w * (1.0 - t)
            if (root._underItem)
                root._underItem.x = -w * 0.28 * t
            underScrim.opacity = 0.18 * t
        } else if (root._animMode === 2) {
            if (root._exitingItem)
                root._exitingItem.x = w * t
            if (root.currentItem)
                root.currentItem.x = -w * 0.28 * (1.0 - t)
            underScrim.opacity = 0.18 * (1.0 - t)
        } else if (root._animMode === 3) {
            if (root.currentItem)
                root.currentItem.x = w * t
            if (root._underItem)
                root._underItem.x = -w * 0.28 * (1.0 - t)
            underScrim.opacity = 0.18 * t
        }
    }

    function _createPageItem(target: var, props: var): var {
        if (!target)
            return { item: null, owned: false }
        if (typeof target.createObject === "function") {
            const comp = target as Component
            const created = comp.createObject(pageHost, props || {})
            return { item: created as Item, owned: true }
        }
        const existing = target as Item
        if (existing) {
            existing.parent = pageHost
            return { item: existing, owned: false }
        }
        return { item: null, owned: false }
    }

    function push(target: var): Item {
        return root.pushWithProperties(target, null)
    }

    function pushWithProperties(target: var, props: var): Item {
        if (root._animMode !== 0)
            root._finishTransition()

        const built = root._createPageItem(target, props)
        const nextItem = built.item as Item
        if (!nextItem)
            return null

        const prevItem = root.currentItem
        root._syncItemBounds(nextItem)

        const nextItems = root._items.slice()
        const nextOwned = root._owned.slice()
        nextItems.push(nextItem)
        nextOwned.push(built.owned === true)
        root._items = nextItems
        root._owned = nextOwned
        root._syncStackState()

        if (!prevItem || AU.Theme.reduceMotion || root.width <= 0) {
            if (prevItem) {
                prevItem.visible = false
                prevItem.x = 0
                prevItem.z = 0
            }
            nextItem.x = 0
            nextItem.z = 1
            nextItem.visible = true
            underScrim.opacity = 0.0
        } else {
            root._underItem = prevItem
            prevItem.visible = true
            prevItem.x = 0
            prevItem.z = 1
            nextItem.z = 3
            nextItem.x = root.width
            nextItem.visible = true
            transitionSpring.snapTo(0.0)
            root._animMode = 1
            transitionSpring.solver.target = 1.0
        }

        root.pushed(nextItem, root._items.length)
        return nextItem
    }

    function _startPopFromProgress(startProgress: real): bool {
        if (!root.canGoBack)
            return false
        if (root._animMode !== 0)
            root._finishTransition()

        const nextItems = root._items.slice()
        const nextOwned = root._owned.slice()
        const exiting = nextItems.pop() as Item
        const exitingOwned = nextOwned.pop() === true
        root._items = nextItems
        root._owned = nextOwned
        root._syncStackState()

        const revealed = root.currentItem
        if (revealed) {
            root._syncItemBounds(revealed)
            revealed.visible = true
            revealed.z = 1
        }

        if (AU.Theme.reduceMotion || root.width <= 0) {
            if (revealed)
                revealed.x = 0
            if (exiting) {
                exiting.visible = false
                if (exitingOwned)
                    exiting.destroy()
            }
            underScrim.opacity = 0.0
        } else {
            root._exitingItem = exiting
            root._exitingOwned = exitingOwned
            exiting.z = 3
            exiting.visible = true
            transitionSpring.snapTo(startProgress)
            root._animMode = 2
            root._applyTransitionValues()
            transitionSpring.solver.target = 1.0
        }

        root.popped(root._items.length)
        return true
    }

    function pop(): bool {
        return root._startPopFromProgress(0.0)
    }

    function popToRoot(): void {
        if (root._items.length <= 1)
            return
        if (root._animMode !== 0)
            root._finishTransition()

        while (root._items.length > 2) {
            const nextItems = root._items.slice()
            const nextOwned = root._owned.slice()
            const dropped = nextItems.pop() as Item
            const owned = nextOwned.pop() === true
            root._items = nextItems
            root._owned = nextOwned
            if (dropped) {
                dropped.visible = false
                if (owned)
                    dropped.destroy()
            }
        }
        root._syncStackState()
        root.pop()
    }

    function replace(target: var): Item {
        if (root._animMode !== 0)
            root._finishTransition()
        const oldTop = root.currentItem
        const oldOwned = root._owned.length > 0 ? (root._owned[root._owned.length - 1] === true) : false

        const built = root._createPageItem(target, null)
        const nextItem = built.item as Item
        if (!nextItem)
            return null
        root._syncItemBounds(nextItem)

        const nextItems = root._items.slice()
        const nextOwned = root._owned.slice()
        if (nextItems.length > 0) {
            nextItems.pop()
            nextOwned.pop()
        }
        nextItems.push(nextItem)
        nextOwned.push(built.owned === true)
        root._items = nextItems
        root._owned = nextOwned
        root._syncStackState()

        nextItem.x = 0
        nextItem.z = 1
        nextItem.visible = true
        if (oldTop && oldTop !== nextItem) {
            oldTop.visible = false
            if (oldOwned)
                oldTop.destroy()
        }
        root.pushed(nextItem, root._items.length)
        return nextItem
    }

    AU.SpringBehavior {
        id: transitionSpring
        preset: "sheetSmooth"
        targetValue: 0.0
        onValueChanged: {
            if (root._animMode !== 0)
                root._applyTransitionValues()
        }
        onRunningChanged: {
            if (!transitionSpring.running && root._animMode !== 0)
                root._finishTransition()
        }
    }

    Connections {
        target: transitionSpring.solver
        function onRunningChanged(): void {
            if (!transitionSpring.solver.running && root._animMode !== 0)
                root._finishTransition()
        }
    }

    Component.onCompleted: {
        transitionSpring.solver.precision = 0.002
        if (root.initialItem !== null)
            root.push(root.initialItem)
    }

    Keys.onEscapePressed: (ev) => {
        if (root.keyboardBackEnabled && root.canGoBack) {
            root.pop()
            ev.accepted = true
        }
    }

    Keys.onPressed: (ev) => {
        if (root.keyboardBackEnabled && root.canGoBack
                && (ev.modifiers & Qt.AltModifier) && ev.key === Qt.Key_Left) {
            root.pop()
            ev.accepted = true
        }
    }

    Item {
        id: pageHost
        anchors.fill: root
        onWidthChanged: root._syncAllBounds()
        onHeightChanged: root._syncAllBounds()

        Rectangle {
            anchors.fill: pageHost
            z: 0
            visible: root.opaquePageBackground
            color: root.pageBackgroundColor
        }

        Rectangle {
            id: underScrim
            anchors.fill: pageHost
            z: 2
            color: "#000000"
            opacity: 0.0
            visible: opacity > 0.001
        }

        Rectangle {
            id: slidingPageBacking
            objectName: "pageStackTopBacking"
            z: 2.5
            visible: root.opaquePageBackground && (root._animMode !== 0 || root._swipeActive)
            x: {
                if (root._animMode === 2 && root._exitingItem)
                    return root._exitingItem.x
                if (root.currentItem)
                    return root.currentItem.x
                return 0
            }
            y: 0
            width: pageHost.width
            height: pageHost.height
            color: root.pageBackgroundColor

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: AU.Theme.hairline
                color: root.AU.ThemeScope.colors.outlineVariant
                opacity: 0.7
            }
        }
    }

    MouseArea {
        id: edgeSwipeZone
        objectName: "pageStackEdgeSwipe"
        anchors.left: root.left
        anchors.top: root.top
        anchors.bottom: root.bottom
        width: root.edgeSwipeWidth
        z: 50
        visible: root.swipeBackEnabled && root.canGoBack
        preventStealing: true

        onPressed: (mouse) => {
            if (root._animMode !== 0)
                root._finishTransition()
            root._dragStartX = mouse.x
            root._dragStartTime = Date.now()
            root._swipeActive = false
            root._swipeProgress = 0.0
        }

        onPositionChanged: (mouse) => {
            if (!pressed || !root.canGoBack || !root.currentItem)
                return
            const dx = Math.max(0.0, mouse.x - root._dragStartX)
            if (!root._swipeActive && dx <= 6.0)
                return
            const prevIdx = root._items.length - 2
            const prevItem = prevIdx >= 0 ? (root._items[prevIdx] as Item) : null
            if (!prevItem)
                return

            root._swipeActive = true
            root._underItem = prevItem
            root._syncItemBounds(prevItem)
            prevItem.visible = true
            prevItem.z = 1
            root.currentItem.z = 3

            const w = Math.max(1.0, root.width)
            const prog = Math.max(0.0, Math.min(1.0, dx / w))
            root._swipeProgress = prog
            root.currentItem.x = dx
            prevItem.x = -w * 0.28 * (1.0 - prog)
            underScrim.opacity = 0.18 * (1.0 - prog)
        }

        onReleased: (mouse) => {
            if (!root._swipeActive) {
                root._swipeProgress = 0.0
                return
            }
            const dx = Math.max(0.0, mouse.x - root._dragStartX)
            const elapsed = Math.max(1.0, Date.now() - root._dragStartTime)
            const prog = root._swipeProgress
            const commit = prog >= root.popThreshold || (dx >= 36.0 && elapsed < 260.0)
            root._swipeActive = false
            root._swipeProgress = 0.0
            root._underItem = null

            if (commit) {
                if (root.hapticOnPop)
                    AU.Haptics.trigger(AU.HapticStyle.Light)
                root._startPopFromProgress(prog)
            } else {
                const prevIdx = root._items.length - 2
                const prevItem = prevIdx >= 0 ? (root._items[prevIdx] as Item) : null
                if (AU.Theme.reduceMotion || root.width <= 0) {
                    if (root.currentItem)
                        root.currentItem.x = 0
                    if (prevItem) {
                        prevItem.visible = false
                        prevItem.x = 0
                        prevItem.z = 0
                    }
                    underScrim.opacity = 0.0
                } else {
                    root._underItem = prevItem
                    transitionSpring.snapTo(prog)
                    root._animMode = 3
                    transitionSpring.solver.target = 0.0
                }
            }
        }

        onCanceled: {
            if (!root._swipeActive)
                return
            root._swipeActive = false
            root._swipeProgress = 0.0
            const prevIdx = root._items.length - 2
            const prevItem = prevIdx >= 0 ? (root._items[prevIdx] as Item) : null
            if (root.currentItem)
                root.currentItem.x = 0
            if (prevItem) {
                prevItem.visible = false
                prevItem.x = 0
                prevItem.z = 0
            }
            root._underItem = null
            underScrim.opacity = 0.0
        }
    }
}
