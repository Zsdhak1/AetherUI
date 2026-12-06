pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root

    property var actions: []
    property bool expanded: false
    property int iconName: AU.IconName.Add
    property int closeIconName: AU.IconName.Close
    property int tone: AU.Tone.Primary
    property int variant: AU.ButtonVariant.Filled
    property bool hapticEnabled: true

    readonly property bool springRunning: openSpring.running || primaryFab.springRunning
    readonly property int _actionCount: root._count()
    readonly property real _openP: Math.max(0.0, Math.min(1.0, openSpring.value))

    signal actionTriggered(int index, string actionId)

    function _count(): int {
        if (!root.actions)
            return 0
        const len = root.actions.length
        return typeof len === "number" ? len : 0
    }

    function _entryAt(idx: int): var {
        if (!root.actions || idx < 0 || idx >= root._count())
            return null
        return root.actions[idx]
    }

    function _labelAt(idx: int): string {
        const entry = root._entryAt(idx)
        if (entry === null || entry === undefined)
            return ""
        if (typeof entry === "string")
            return entry
        if (typeof entry === "object") {
            if (entry.label !== undefined && entry.label !== null)
                return String(entry.label)
            if (entry.text !== undefined && entry.text !== null)
                return String(entry.text)
        }
        return ""
    }

    function _idAt(idx: int): string {
        const entry = root._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && entry.id !== undefined && entry.id !== null)
            return String(entry.id)
        return String(idx)
    }

    function _iconAt(idx: int): int {
        const entry = root._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object") {
            if (typeof entry.icon === "number")
                return entry.icon
            if (typeof entry.iconName === "number")
                return entry.iconName
        }
        return AU.IconName.Star
    }

    function _toneAt(idx: int): int {
        const entry = root._entryAt(idx)
        if (entry !== null && entry !== undefined && typeof entry === "object"
                && typeof entry.tone === "number")
            return entry.tone
        return root.tone
    }

    implicitWidth: primaryFab.implicitWidth
    implicitHeight: primaryFab.implicitHeight

    AU.SpringBehavior {
        id: openSpring
        preset: "custom"
        stiffness: root.expanded ? 580.0 : 880.0
        dampingRatio: root.expanded ? 0.72 : 0.90
        targetValue: root.expanded ? 1.0 : 0.0
    }

    Column {
        id: menuStack
        visible: root._openP > 0.02 || root.expanded
        anchors.right: primaryFab.right
        anchors.bottom: primaryFab.top
        anchors.bottomMargin: 12
        spacing: 10
        z: 10

        Repeater {
            model: root._actionCount

            Item {
                id: pillSlot
                required property int index

                readonly property int revIndex: (root._actionCount - 1) - pillSlot.index
                readonly property real localStart: revIndex * 0.10
                readonly property real itemP: Math.max(0.0, Math.min(1.0, (root._openP - localStart) / Math.max(0.15, 1.0 - localStart)))
                readonly property string itemLabel: root._labelAt(pillSlot.index)
                readonly property string itemId: root._idAt(pillSlot.index)
                readonly property int itemIcon: root._iconAt(pillSlot.index)
                readonly property int itemTone: root._toneAt(pillSlot.index)

                objectName: "fabMenuItem_" + pillSlot.index
                anchors.right: menuStack.right
                implicitWidth: pillRow.implicitWidth + 28
                implicitHeight: 44
                width: implicitWidth
                height: implicitHeight
                opacity: itemP
                scale: 0.78 + 0.22 * itemP
                transformOrigin: Item.BottomRight

                AU.ElevationShadow {
                    anchors.fill: pillRect
                    elevation: 2
                    radius: pillRect.radius
                }

                Rectangle {
                    id: pillRect
                    anchors.fill: pillSlot
                    radius: 22
                    clip: true
                    color: pillSlot.itemTone === AU.Tone.Danger
                        ? root.AU.ThemeScope.colors.dangerContainer
                        : root.AU.ThemeScope.colors.primaryContainer
                    border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                    border.color: root.AU.ThemeScope.colors.outlineVariant

                    AU.StateLayer {
                        hovered: pillHover.hovered
                        pressed: pillTap.pressed
                        radius: pillRect.radius
                        stateColor: pillSlot.itemTone === AU.Tone.Danger
                            ? root.AU.ThemeScope.colors.onDangerContainer
                            : root.AU.ThemeScope.colors.onPrimaryContainer
                    }
                }

                RowLayout {
                    id: pillRow
                    anchors.centerIn: pillRect
                    spacing: 8

                    AU.Icon {
                        name: pillSlot.itemIcon
                        size: 18
                        color: pillSlot.itemTone === AU.Tone.Danger
                            ? root.AU.ThemeScope.colors.onDangerContainer
                            : root.AU.ThemeScope.colors.onPrimaryContainer
                    }

                    AU.Text {
                        text: pillSlot.itemLabel
                        typescale: "labelLarge"
                        color: pillSlot.itemTone === AU.Tone.Danger
                            ? root.AU.ThemeScope.colors.onDangerContainer
                            : root.AU.ThemeScope.colors.onPrimaryContainer
                    }
                }

                HoverHandler {
                    id: pillHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    id: pillTap
                    onTapped: {
                        if (root.hapticEnabled)
                            AU.Haptics.trigger(AU.HapticStyle.Selection)
                        root.expanded = false
                        root.actionTriggered(pillSlot.index, pillSlot.itemId)
                    }
                }
            }
        }
    }

    AU.Fab {
        id: primaryFab
        objectName: "fabMenuTrigger"
        anchors.right: root.right
        anchors.bottom: root.bottom
        fabSize: AU.FabSize.Standard
        tone: root.tone
        variant: root.variant
        hapticEnabled: root.hapticEnabled
        iconName: root.expanded && root.iconName !== AU.IconName.Add
            ? root.closeIconName
            : root.iconName
        rotation: (root.expanded && root.iconName === AU.IconName.Add) ? 45 : 0
        onClicked: root.expanded = !root.expanded

        Behavior on rotation {
            enabled: !AU.Theme.reduceMotion
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }
    }
}
