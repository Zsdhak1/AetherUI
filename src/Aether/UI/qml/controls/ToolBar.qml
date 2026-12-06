pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.ToolBar {
    id: control
    objectName: "toolBar"

    property bool overflowMenuEnabled: true
    property bool framed: true

    default property alias itemsData: measureRow.data

    property real _naturalTotalWidth: 120
    property bool _hasOverflow: false
    property list<Item> _overflowItems: []
    property bool _updatingOverflow: false

    readonly property bool springRunning: overflowMenu.springRunning

    function _itemLabel(it: Item): string {
        if (!it)
            return "Action"
        const btn = it as T.AbstractButton
        if (btn && btn.text.length > 0)
            return btn.text
        if (it.T.ToolTip && typeof it.T.ToolTip.text === "string" && it.T.ToolTip.text.length > 0)
            return it.T.ToolTip.text
        if (it.Accessible && typeof it.Accessible.name === "string" && it.Accessible.name.length > 0)
            return it.Accessible.name
        if (it.objectName.length > 0)
            return it.objectName
        return "Action"
    }

    function _itemIcon(it: Item): int {
        if (!it)
            return AU.IconName.None
        const auBtn = it as AU.Button
        if (auBtn)
            return auBtn.iconName
        const auIconBtn = it as AU.IconButton
        if (auIconBtn)
            return auIconBtn.iconName
        return AU.IconName.None
    }

    function _isDividerItem(it: Item): bool {
        if (!it)
            return true
        const btn = it as T.AbstractButton
        if (btn)
            return false
        return it.implicitWidth <= 4
    }

    function _triggerOverflowItem(it: Item): void {
        if (!it || !it.enabled)
            return
        const btn = it as T.AbstractButton
        if (btn)
            btn.click()
    }

    function _recomputeOverflow(): void {
        if (control._updatingOverflow)
            return
        control._updatingOverflow = true

        const kids = measureRow.children
        let totalW = 0
        let nonZeroCount = 0

        for (let i = 0; i < kids.length; ++i) {
            const it = kids[i] as Item
            if (!it)
                continue
            const natW = it.implicitWidth > 0 ? it.implicitWidth : (it.Layout.fillWidth ? 0 : Math.max(0, it.width))
            if (natW > 0) {
                if (nonZeroCount > 0)
                    totalW += control.spacing
                totalW += natW
                nonZeroCount += 1
            }
        }
        const nextNatural = Math.max(48, totalW)
        if (Math.abs(nextNatural - control._naturalTotalWidth) > 0.5)
            control._naturalTotalWidth = nextNatural

        const availW = contentHost.width
        if (!control.overflowMenuEnabled || availW <= 0 || totalW <= availW + 0.5) {
            for (let i = 0; i < kids.length; ++i) {
                const it = kids[i]
                if (it)
                    it.visible = true
            }
            control._hasOverflow = false
            control._overflowItems = []
            control._updatingOverflow = false
            return
        }

        const btnReserve = overflowBtn.implicitWidth + control.spacing
        const budget = Math.max(0, availW - btnReserve)
        let usedW = 0
        let visibleAny = 0
        let overflowing = false
        const hiddenList = []

        for (let i = 0; i < kids.length; ++i) {
            const it = kids[i] as Item
            if (!it)
                continue
            const natW = it.implicitWidth > 0 ? it.implicitWidth : (it.Layout.fillWidth ? 0 : Math.max(0, it.width))
            if (!overflowing) {
                const gap = (visibleAny > 0 && natW > 0) ? control.spacing : 0
                if (natW > 0 && (usedW + gap + natW > budget + 0.5)) {
                    overflowing = true
                } else {
                    usedW += gap + natW
                    if (natW > 0)
                        visibleAny += 1
                }
            }
            if (overflowing) {
                it.visible = false
                hiddenList.push(it)
            } else {
                it.visible = true
            }
        }

        control._hasOverflow = hiddenList.length > 0
        control._overflowItems = hiddenList
        control._updatingOverflow = false
    }

    function _syncOverflowMenu(): void {
        while (overflowMenu.count > 0) {
            const oldItem = overflowMenu.takeItem(0)
            if (oldItem)
                oldItem.destroy()
        }

        const hidden = control._overflowItems
        let hasActionBefore = false
        for (let i = 0; i < hidden.length; ++i) {
            const it = hidden[i]
            if (!it)
                continue
            if (control._isDividerItem(it)) {
                if (hasActionBefore && i < hidden.length - 1) {
                    const sep = overflowSepComp.createObject(overflowMenu.contentItem)
                    if (sep) {
                        overflowMenu.addItem(sep)
                        hasActionBefore = false
                    }
                }
                continue
            }

            const btn = it as T.AbstractButton
            const isCheckable = btn ? btn.checkable : false
            const isChecked = btn ? btn.checked : false

            const proxy = overflowProxyComp.createObject(overflowMenu.contentItem, {
                sourceItem: it,
                text: control._itemLabel(it),
                iconName: control._itemIcon(it),
                enabled: it.enabled,
                checkable: isCheckable,
                checked: isChecked
            })
            if (proxy) {
                overflowMenu.addItem(proxy)
                hasActionBefore = true
            }
        }
    }

    padding: 5
    spacing: 4
    implicitWidth: Math.max(
        overflowBtn.implicitWidth + control.leftPadding + control.rightPadding,
        control._naturalTotalWidth + control.leftPadding + control.rightPadding
    )
    implicitHeight: Math.max(
        control.AU.ThemeScope.metrics.smallControlHeight + control.topPadding + control.bottomPadding,
        measureRow.implicitHeight + control.topPadding + control.bottomPadding
    )

    onSpacingChanged: control._recomputeOverflow()
    onOverflowMenuEnabledChanged: control._recomputeOverflow()
    Component.onCompleted: recomputeTimer.restart()

    Timer {
        id: recomputeTimer
        interval: 0
        repeat: false
        onTriggered: control._recomputeOverflow()
    }

    Component {
        id: overflowProxyComp

        AU.MenuItem {
            id: proxyItem
            property Item sourceItem: null
            onTriggered: control._triggerOverflowItem(proxyItem.sourceItem)
        }
    }

    Component {
        id: overflowSepComp

        AU.MenuSeparator {}
    }

    AU.Menu {
        id: overflowMenu
        objectName: "toolBarOverflowMenu"
    }

    background: Rectangle {
        id: bgRect
        objectName: "toolBarBackground"
        radius: control.framed ? control.AU.ThemeScope.metrics.radiusMd : 0
        color: control.framed
            ? (control.AU.ThemeScope.effectiveDark
                ? control.AU.ThemeScope.colors.surfaceContainerHigh
                : control.AU.ThemeScope.colors.surfaceContainer)
            : "transparent"
        border.width: (control.framed && AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
        border.color: control.framed ? control.AU.ThemeScope.colors.outlineVariant : "transparent"
        antialiasing: control.framed
    }

    contentItem: Item {
        id: contentHost
        implicitWidth: measureRow.implicitWidth + (control._hasOverflow ? (overflowBtn.implicitWidth + control.spacing) : 0)
        implicitHeight: Math.max(measureRow.implicitHeight, overflowBtn.implicitHeight)
        clip: false

        onWidthChanged: recomputeTimer.restart()

        RowLayout {
            id: measureRow
            x: 0
            anchors.verticalCenter: contentHost.verticalCenter
            width: control._hasOverflow
                ? Math.max(0, contentHost.width - overflowBtn.implicitWidth - control.spacing)
                : contentHost.width
            spacing: control.spacing
            onChildrenChanged: recomputeTimer.restart()
        }

        AU.IconButton {
            id: overflowBtn
            objectName: "toolBarOverflowButton"
            anchors.right: contentHost.right
            anchors.verticalCenter: contentHost.verticalCenter
            visible: control._hasOverflow
            iconName: AU.IconName.MoreHoriz
            variant: AU.ButtonVariant.Text
            tone: AU.Tone.Neutral
            controlSize: AU.ControlSize.Small
            onClicked: {
                if (overflowMenu.visible) {
                    overflowMenu.close()
                } else {
                    control._syncOverflowMenu()
                    overflowMenu.popupFrom(overflowBtn)
                }
            }
        }
    }
}
