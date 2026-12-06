pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root
    objectName: "toastManager"

    property bool alignTop: true
    property bool alignRight: true
    property int alignment: Qt.AlignTop | Qt.AlignRight
    property int maxVisible: 4
    property real stackSpacing: 10
    property real widthLimit: 380
    property real margin: 16

    readonly property int count: queueModel.count
    readonly property bool springRunning: root._runningSpringCount > 0

    signal actionTriggered(int toastId)
    signal toastDismissed(int toastId)

    property bool _syncingAlignment: false
    property int _layoutRevision: 0
    property int _runningSpringCount: 0

    function show(title: string, message: string, tone: int, durationMs: int, actionText: string, dedupeKey: string): int {
        const effTitle = title !== undefined ? title : ""
        const effMessage = message !== undefined ? message : ""
        const effTone = tone !== undefined ? tone : AU.Tone.Info
        const effDuration = durationMs !== undefined ? durationMs : 4000
        const effAction = actionText !== undefined ? actionText : ""
        const effDedupe = dedupeKey !== undefined ? dedupeKey : ""
        return queueModel.enqueue(effTitle, effMessage, effTone, effDuration, effAction, effDedupe)
    }

    function info(title: string, message: string, durationMs: int): int {
        const effDuration = durationMs !== undefined ? durationMs : 4000
        return root.show(title, message, AU.Tone.Info, effDuration, "", "")
    }

    function success(title: string, message: string, durationMs: int): int {
        const effDuration = durationMs !== undefined ? durationMs : 4000
        return root.show(title, message, AU.Tone.Success, effDuration, "", "")
    }

    function warning(title: string, message: string, durationMs: int): int {
        const effDuration = durationMs !== undefined ? durationMs : 4000
        return root.show(title, message, AU.Tone.Warning, effDuration, "", "")
    }

    function error(title: string, message: string, durationMs: int): int {
        const effDuration = durationMs !== undefined ? durationMs : 4000
        return root.show(title, message, AU.Tone.Danger, effDuration, "", "")
    }

    function dismiss(toastId: int): bool {
        const removed = queueModel.dismiss(toastId)
        if (removed)
            root.toastDismissed(toastId)
        return removed
    }

    function clearAll(): void {
        queueModel.clearAll()
    }

    function _syncFromBooleans(): void {
        if (root._syncingAlignment)
            return
        root._syncingAlignment = true
        root.alignment = (root.alignTop ? Qt.AlignTop : Qt.AlignBottom)
            | (root.alignRight ? Qt.AlignRight : Qt.AlignLeft)
        root._syncingAlignment = false
        root._layoutRevision += 1
    }

    function _computeItemY(idx: int, rev: int): real {
        if (rev < 0)
            return 0.0
        let offset = 0.0
        for (let i = 0; i < idx; ++i) {
            const it = toastRepeater.itemAt(i)
            if (it)
                offset += it.height + root.stackSpacing
        }
        if (root.alignTop)
            return offset
        const selfItem = toastRepeater.itemAt(idx)
        const selfH = selfItem ? selfItem.height : 0.0
        return Math.max(0.0, stackArea.height - offset - selfH)
    }

    onAlignTopChanged: root._syncFromBooleans()
    onAlignRightChanged: root._syncFromBooleans()
    onAlignmentChanged: {
        if (root._syncingAlignment)
            return
        root._syncingAlignment = true
        root.alignTop = (root.alignment & Qt.AlignBottom) === 0
        root.alignRight = (root.alignment & Qt.AlignLeft) === 0
        root._syncingAlignment = false
        root._layoutRevision += 1
    }
    onStackSpacingChanged: root._layoutRevision += 1

    anchors.fill: parent
    z: AU.OverlayZ.Toast

    AU.ToastQueueModel {
        id: queueModel
        maxVisible: root.maxVisible
    }

    Item {
        id: stackArea
        objectName: "toastStackArea"
        x: root.alignRight
            ? Math.max(root.margin, root.width - root.margin - stackArea.width)
            : root.margin
        y: root.margin
        width: Math.min(root.widthLimit, Math.max(220, root.width - root.margin * 2))
        height: Math.max(0, root.height - root.margin * 2)

        Repeater {
            id: toastRepeater
            model: queueModel

            onItemAdded: {
                root._layoutRevision += 1
            }

            onItemRemoved: {
                root._layoutRevision += 1
            }

            delegate: Item {
                id: toastSlot
                objectName: "toastSlot"

                required property int index
                required property int toastId
                required property string title
                required property string message
                required property int tone
                required property int duration
                required property string actionText
                required property string dedupeKey
                required property int repeatCount

                readonly property real targetY: root._computeItemY(toastSlot.index, root._layoutRevision)
                readonly property bool itemSpringRunning: ySpring.running || banner.springRunning
                property bool _countedRunning: false

                function _syncRunningCount(): void {
                    const want = toastSlot.itemSpringRunning
                    if (want === toastSlot._countedRunning)
                        return
                    toastSlot._countedRunning = want
                    root._runningSpringCount = Math.max(0, root._runningSpringCount + (want ? 1 : -1))
                }

                width: stackArea.width
                height: banner.implicitHeight
                y: AU.Theme.reduceMotion ? toastSlot.targetY : ySpring.value

                AU.SpringBehavior {
                    id: ySpring
                    preset: "custom"
                    stiffness: 520.0
                    dampingRatio: 0.78
                    targetValue: toastSlot.targetY
                }

                Connections {
                    target: AU.Theme
                    function onReduceMotionChanged(): void {
                        if (AU.Theme.reduceMotion)
                            ySpring.snapTo(toastSlot.targetY)
                    }
                }

                Component.onCompleted: {
                    ySpring.snapTo(toastSlot.targetY)
                    root._layoutRevision += 1
                    toastSlot._syncRunningCount()
                }

                Component.onDestruction: {
                    if (toastSlot._countedRunning) {
                        toastSlot._countedRunning = false
                        root._runningSpringCount = Math.max(0, root._runningSpringCount - 1)
                    }
                }

                onHeightChanged: root._layoutRevision += 1
                onItemSpringRunningChanged: toastSlot._syncRunningCount()
                onRepeatCountChanged: {
                    if (toastSlot.repeatCount > 1)
                        banner.restartTimer()
                }

                AU.ToastBanner {
                    id: banner
                    objectName: "toastBanner"
                    width: toastSlot.width
                    title: toastSlot.title
                    message: toastSlot.message
                    tone: toastSlot.tone
                    duration: toastSlot.duration
                    actionText: toastSlot.actionText
                    elevated: true
                    enterDirection: root.alignTop ? -1 : 1

                    onActionTriggered: root.actionTriggered(toastSlot.toastId)
                    onClosed: banner.dismiss()
                    onDismissed: {
                        if (queueModel.dismiss(toastSlot.toastId))
                            root.toastDismissed(toastSlot.toastId)
                    }
                }

                AU.Badge {
                    id: repeatBadge
                    objectName: "toastRepeatBadge"
                    z: 10
                    anchors.top: banner.top
                    anchors.right: banner.right
                    anchors.topMargin: -6
                    anchors.rightMargin: -4
                    visible: toastSlot.repeatCount > 1
                    count: toastSlot.repeatCount
                    tone: toastSlot.tone === AU.Tone.Neutral ? AU.Tone.Primary : toastSlot.tone
                    followOffsetX: banner._swipeX
                    followOffsetY: banner._visualY
                    followScale: banner._visualScale
                }
            }
        }
    }
}
