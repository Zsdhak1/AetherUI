pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 1620
    height: 760

    AU.ScrollBar {
        id: standaloneScrollBar
        x: 16
        y: 16
        height: 110
        orientation: Qt.Vertical
        policy: T.ScrollBar.AlwaysOn
        size: 0.4
        position: 0.1
    }

    AU.ScrollView {
        id: scrollViewCtrl
        x: 40
        y: 16
        width: 160
        height: 110
        clip: true

        Column {
            id: scrollCol
            width: 140
            spacing: 4

            Repeater {
                model: 10

                Rectangle {
                    id: scrollRowDel
                    required property int index
                    width: 140
                    height: 24
                    color: "transparent"

                    AU.Text {
                        text: "Scroll Row " + scrollRowDel.index
                    }
                }
            }
        }
    }

    AU.ScrollView {
        id: fadeScrollView
        x: 16
        y: 480
        width: 180
        height: 110
        alwaysVisible: true
        verticalPolicy: T.ScrollBar.AlwaysOn
        showEdgeFades: true
        contentWidth: availableWidth

        Rectangle {
            implicitWidth: 180
            implicitHeight: 320
            color: "transparent"
        }
    }

    AU.ListItem {
        id: listItemCtrl
        x: 220
        y: 16
        width: 240
        title: "Network"
        subtitle: "Connected via Ethernet"
        badgeCount: 3
        selected: false
    }

    Item {
        id: compactListScope
        x: 220
        y: 88
        width: 240
        height: 44
        AU.ThemeScope.density: AU.Density.Compact

        AU.ListItem {
            id: compactListItem
            width: 240
            title: "Compact Row"
        }
    }

    AU.ListItem {
        id: richListItem
        x: 472
        y: 16
        width: 280
        overline: "TELEMETRY"
        title: "Thermal Guard"
        subtitle: "Active limit"
        leadingIcon: AU.IconName.Warning
        leadingBadge: true
        tone: AU.Tone.Warning
        showSelectedIndicator: true
        trailingContent: AU.Tag {
            id: listTrailingTag
            text: "65°C"
            tone: AU.Tone.Warning
        }
    }

    AU.TabBar {
        id: tabBarCtrl
        x: 16
        y: 144
        width: 340

        AU.TabButton {
            id: tab0
            text: "Overview"
        }

        AU.TabButton {
            id: tab1
            text: "Metrics"
            closable: true
        }

        AU.TabButton {
            id: tab2
            text: "Logs"
        }
    }

    AU.TabBar {
        id: pillTabCtrl
        x: 16
        y: 604
        width: 320
        pillStyle: true
        tone: AU.Tone.Info

        trailingContent: AU.IconButton {
            id: pillAddBtn
            iconName: AU.IconName.Add
            controlSize: AU.ControlSize.Small
            variant: AU.ButtonVariant.Text
        }

        AU.TabButton {
            id: pillTab0
            text: "Overview"
        }

        AU.TabButton {
            id: pillTab1
            text: "Live"
            closable: true
            modified: true
            badgeDot: true
            badgeTone: AU.Tone.Warning
        }
    }

    AU.NavigationRail {
        id: navRailCtrl
        x: 16
        y: 204
        height: 240
        title: "Workspace"
        brandIcon: AU.IconName.AutoAwesome
        expanded: true
        currentIndex: 0
        model: [
            { icon: AU.IconName.Home, label: "Home" },
            { icon: AU.IconName.Settings, label: "Settings" },
            { icon: AU.IconName.Info, label: "About" }
        ]
    }

    AU.NavigationRail {
        id: richNavRailCtrl
        x: 964
        y: 16
        height: 320
        title: "Cluster"
        subtitle: "v0.1"
        tone: AU.Tone.Info
        brandIcon: AU.IconName.Hub
        expanded: true
        currentIndex: 0
        model: [
            { section: "MONITORING", icon: AU.IconName.Dashboard, label: "Overview", badge: 2 },
            { icon: AU.IconName.Sensors, label: "Maintenance", enabled: false },
            { section: "SYSTEM", icon: AU.IconName.Settings, label: "Settings", badgeDot: true, badgeTone: AU.Tone.Warning }
        ]
    }

    AU.SplitView {
        id: splitViewCtrl
        x: 272
        y: 204
        width: 320
        height: 100
        orientation: Qt.Horizontal

        Rectangle {
            id: splitPaneLeft
            T.SplitView.preferredWidth: 110
            T.SplitView.minimumWidth: 60
            color: "transparent"
        }

        Rectangle {
            id: splitPaneRight
            T.SplitView.fillWidth: true
            T.SplitView.minimumWidth: 80
            color: "transparent"
        }
    }

    AU.SplitView {
        id: vSplitCtrl
        x: 272
        y: 312
        width: 240
        height: 160
        orientation: Qt.Vertical
        handleSize: 12
        tone: AU.Tone.Info

        Rectangle {
            id: vSplitTop
            T.SplitView.preferredHeight: 60
            T.SplitView.minimumHeight: 40
            color: "transparent"
        }

        Rectangle {
            id: vSplitBottom
            T.SplitView.fillHeight: true
            T.SplitView.minimumHeight: 40
            color: "transparent"
        }
    }

    AU.DataTable {
        id: tableCtrl
        x: 608
        y: 16
        width: 336
        height: 180
        columns: [
            { key: "name", title: "Service", fill: true, sortable: true },
            { key: "latency", title: "Latency", width: 96, numeric: true, sortable: true }
        ]
        rows: [
            { name: "Auth", latency: "12 ms" },
            { name: "Gateway", latency: "4 ms" },
            { name: "Storage", latency: "28 ms" }
        ]
    }

    AU.DataTable {
        id: richTableCtrl
        x: 1220
        y: 16
        width: 380
        height: 220
        currentRow: 0
        resizableColumns: true
        columns: [
            { key: "name", title: "Service", fill: true, sortable: true },
            { key: "status", title: "Status", width: 110, badge: true, toneKey: "statusTone" },
            { key: "rate", title: "Rate", width: 110, numeric: true }
        ]
        rows: [
            { name: "Core", status: "Nominal", statusTone: AU.Tone.Success, rate: "250 Hz" },
            { name: "Vision", status: "Busy", statusTone: AU.Tone.Warning, rate: "120 Hz" }
        ]

        footerContent: AU.Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "2 rows"
        }
    }

    Item {
        id: compactTableScope
        x: 608
        y: 204
        width: 336
        height: 132
        AU.ThemeScope.density: AU.Density.Compact

        AU.DataTable {
            id: compactTableCtrl
            anchors.fill: compactTableScope
            columns: [
                { key: "name", title: "Node", fill: true },
                { key: "state", title: "State", width: 90 }
            ]
            rows: [
                { name: "alpha-1", state: "Ready" }
            ]
        }
    }

    AU.AppShell {
        id: appShellCtrl
        x: 200
        y: 356
        width: 744
        height: 380
        appTitle: "Aether"
        pageTitle: "Overview"
        pageSubtitle: "Cluster status"
        navExpanded: true
        currentNavIndex: 0
        inspectorVisible: false
        inspectorWidth: 200
        navModel: [
            { icon: AU.IconName.Dashboard, label: "Overview" },
            { icon: AU.IconName.Storage, label: "Nodes" }
        ]

        toolbarActions: [
            AU.IconButton {
                id: shellToolbarBtn
                iconName: AU.IconName.Refresh
            }
        ]

        AU.Text {
            id: shellBodyText
            text: "Main Workspace"
        }

        inspectorContent: AU.Text {
            id: shellInspectorText
            text: "Inspector Details"
        }
    }

    AU.AppShell {
        id: richAppShellCtrl
        x: 964
        y: 356
        width: 640
        height: 380
        appTitle: "Arena"
        appSubtitle: "v0.1"
        tone: AU.Tone.Info
        pageTitle: "Telemetry"
        pageBadge: "Live"
        pageBadgeTone: AU.Tone.Success
        showInspectorToggle: true
        inspectorVisible: false
        inspectorTitle: "Properties"
        inspectorSubtitle: "Node A"
        inspectorWidth: 200
        navModel: [
            { section: "CORE", icon: AU.IconName.Dashboard, label: "Main" },
            { icon: AU.IconName.Sensors, label: "Metrics" }
        ]

        statusBarContent: AU.Text {
            id: richShellStatusText
            anchors.verticalCenter: parent.verticalCenter
            text: "Status: Ready"
        }

        AU.Text {
            text: "Rich Workspace"
        }

        inspectorContent: AU.Text {
            text: "Property Values"
        }
    }

    AU.Drawer {
        id: drawerCtrl
        title: "Inspector"
        subtitle: "Node configuration"
        edge: Qt.RightEdge
        showCloseButton: true

        drawerContent: AU.Text {
            id: drawerBodyText
            text: "Drawer Body"
        }

        footerContent: AU.Button {
            id: drawerDoneBtn
            text: "Done"
            onClicked: drawerCtrl.close()
        }
    }

    AU.Drawer {
        id: resizableDrawer
        edge: Qt.RightEdge
        width: 320
        floating: true
        resizable: true
        minDrawerWidth: 260
        maxDrawerWidth: 460
        iconName: AU.IconName.Tune
        title: "Floating Inspector"
        drawerContent: AU.Text {
            text: "Resizable Body"
        }
    }

    SignalSpy {
        id: listItemClickSpy
        target: listItemCtrl
        signalName: "clicked"
    }

    SignalSpy {
        id: tabCloseSpy
        target: tab1
        signalName: "closeRequested"
    }

    SignalSpy {
        id: pillCloseSpy
        target: pillTab1
        signalName: "closeRequested"
    }

    SignalSpy {
        id: railActivatedSpy
        target: navRailCtrl
        signalName: "activated"
    }

    SignalSpy {
        id: tableRowClickSpy
        target: tableCtrl
        signalName: "rowClicked"
    }

    SignalSpy {
        id: tableRowDblClickSpy
        target: tableCtrl
        signalName: "rowDoubleClicked"
    }

    SignalSpy {
        id: tableSortSpy
        target: tableCtrl
        signalName: "sortRequested"
    }

    SignalSpy {
        id: shellNavSpy
        target: appShellCtrl
        signalName: "navActivated"
    }

    TestCase {
        id: tc
        name: "AetherM3Shell"
        when: windowShown

        function _toVar(obj: QtObject): var {
            return obj
        }

        function _findTextItem(node: Item, wanted: string): Item {
            if (!node)
                return null
            if (node instanceof Text) {
                const txt = tc._toVar(node)
                if (txt.visible && txt.text === wanted)
                    return node
            }
            const kids = node.children
            for (let i = 0; i < kids.length; ++i) {
                const childItem = kids[i]
                if (childItem) {
                    const hit = tc._findTextItem(childItem, wanted)
                    if (hit)
                        return hit
                }
            }
            return null
        }

        function _findIconButton(node: Item): Item {
            if (!node)
                return null
            if (node instanceof AU.IconButton && node.visible)
                return node
            const kids = node.children
            for (let i = 0; i < kids.length; ++i) {
                const childItem = kids[i]
                if (childItem) {
                    const hit = tc._findIconButton(childItem)
                    if (hit)
                        return hit
                }
            }
            return null
        }

        function _findLastVisibleLeaf(node: Item): Item {
            if (!node)
                return null
            const kids = node.children
            for (let i = kids.length - 1; i >= 0; --i) {
                const child = kids[i]
                if (child && child.visible && child.width > 0 && child.height > 0)
                    return child
            }
            return null
        }

        function init() {
            AU.Theme.colorMode = AU.ThemeMode.Dark
            AU.Theme.density = AU.Density.Standard
            AU.Theme.contrastLevel = 0.0
            AU.Theme.seedColor = "#2563EB"
            AU.Theme.reduceMotion = true

            standaloneScrollBar.policy = T.ScrollBar.AlwaysOn
            standaloneScrollBar.size = 0.4
            standaloneScrollBar.position = 0.1
            const fl = fadeScrollView.contentItem as Flickable
            if (fl)
                fl.contentY = 0.0

            listItemCtrl.selected = false
            listItemCtrl.badgeCount = 3

            tabBarCtrl.currentIndex = 0
            pillTabCtrl.currentIndex = 0
            navRailCtrl.expanded = true
            navRailCtrl.currentIndex = 0

            tableCtrl.columns = [
                { key: "name", title: "Service", fill: true, sortable: true },
                { key: "latency", title: "Latency", width: 96, numeric: true, sortable: true }
            ]
            tableCtrl.rows = [
                { name: "Auth", latency: "12 ms" },
                { name: "Gateway", latency: "4 ms" },
                { name: "Storage", latency: "28 ms" }
            ]
            tableCtrl.currentRow = -1
            tableCtrl.sortColumn = -1
            tableCtrl.sortAscending = true
            richTableCtrl.currentRow = 0
            richTableCtrl.loading = false

            appShellCtrl.currentNavIndex = 0
            appShellCtrl.navExpanded = true
            appShellCtrl.inspectorVisible = false

            if (drawerCtrl.visible)
                drawerCtrl.close()
            if (resizableDrawer.visible)
                resizableDrawer.close()
            resizableDrawer.width = 320
            richListItem.selected = false
            vSplitCtrl.showGripPill = true

            listItemClickSpy.clear()
            tabCloseSpy.clear()
            pillCloseSpy.clear()
            railActivatedSpy.clear()
            tableRowClickSpy.clear()
            tableRowDblClickSpy.clear()
            tableSortSpy.clear()
            shellNavSpy.clear()
        }

        function test_scrollbar_and_scrollview() {
            tc.compare(standaloneScrollBar.orientation, Qt.Vertical)
            tc.compare(standaloneScrollBar.policy, T.ScrollBar.AlwaysOn)
            tc.verify(standaloneScrollBar.visible)
            tc.verify(standaloneScrollBar.contentItem !== null)
            tc.verify(standaloneScrollBar.contentItem.width > 0)
            tc.verify(standaloneScrollBar.contentItem.height > 0)

            const vBar = scrollViewCtrl.T.ScrollBar.vertical
            tc.verify(vBar !== null)
            tc.verify(scrollViewCtrl.contentHeight > scrollViewCtrl.height)
            tc.verify(vBar.size < 1.0)

            vBar.policy = T.ScrollBar.AlwaysOn
            tc.verify(vBar.visible)

            vBar.policy = T.ScrollBar.AlwaysOff
            tc.verify(!vBar.visible)
        }

        function test_scrollview_always_visible_alignment_and_edge_fades() {
            const vBar = fadeScrollView.T.ScrollBar.vertical
            const hBar = fadeScrollView.T.ScrollBar.horizontal
            const fl = fadeScrollView.contentItem as Flickable
            tc.verify(vBar !== null && fl !== null)
            tc.compare(fl.contentHeight, 320)
            tc.compare(fadeScrollView.contentHeight, 320)
            tc.verify(hBar.size >= 1.0)
            tc.verify(vBar.visible)
            tc.verify(vBar.alwaysVisible)
            tc.verify(vBar.interactive)
            tc.verify(Math.abs(vBar.x - (fadeScrollView.width - vBar.width)) <= 1)

            const topFade = tc.findChild(fadeScrollView, "scrollTopFade")
            const bottomFade = tc.findChild(fadeScrollView, "scrollBottomFade")
            tc.verify(topFade !== null && bottomFade !== null)

            // Content -> ScrollBar sync & edge fades
            fl.contentY = 0
            tc.compare(vBar.position, 0)
            tc.verify(topFade.opacity < 0.05)
            tc.verify(bottomFade.opacity > 0.5)

            fl.contentY = 105
            tc.verify(vBar.position > 0.25 && vBar.position < 0.40)
            tc.verify(topFade.opacity > 0.5)
            tc.verify(bottomFade.opacity > 0.5)

            fl.contentY = 320 - 110
            tc.verify(Math.abs(vBar.position - (1.0 - vBar.size)) < 0.02)
            tc.verify(bottomFade.opacity < 0.05)
            tc.verify(topFade.opacity > 0.5)

            // ScrollBar mouse drag -> Content sync
            fl.contentY = 0
            tc.compare(vBar.position, 0)
            tc.mousePress(vBar, vBar.width * 0.5, 16)
            tc.mouseMove(vBar, vBar.width * 0.5, 64)
            tc.mouseRelease(vBar, vBar.width * 0.5, 64)
            tc.verify(vBar.position > 0.15)
            tc.verify(fl.contentY > 40)
        }

        function test_listitem_interaction_badge_and_density() {
            tc.compare(listItemCtrl.title, "Network")
            tc.compare(listItemCtrl.subtitle, "Connected via Ethernet")
            tc.compare(listItemCtrl.badgeCount, 3)
            tc.verify(!listItemCtrl.selected)

            tc.mouseClick(listItemCtrl)
            tc.compare(listItemClickSpy.count, 1)

            listItemCtrl.selected = true
            tc.verify(listItemCtrl.selected)

            tc.compare(compactListItem.AU.ThemeScope.metrics.rowHeight, 28)
            tc.compare(compactListItem.implicitHeight, 28)
        }

        function test_listitem_tones_badge_overline_and_slots() {
            tc.verify(richListItem.implicitHeight >= 68)
            const badge = tc.findChild(richListItem.contentItem, "listItemLeadingBadge")
            tc.verify(badge !== null && badge.visible)
            tc.verify(listTrailingTag.visible)
            tc.compare(richListItem._toneAccent, richListItem.AU.ThemeScope.colors.warning)

            richListItem.selected = true
            tc.tryCompare(richListItem, "springRunning", false)
            const indicator = tc.findChild(richListItem, "listItemSelectedIndicator")
            tc.verify(indicator !== null && indicator.visible)
        }

        function test_tabbar_and_tabbutton() {
            tc.compare(tabBarCtrl.count, 3)
            tc.compare(tabBarCtrl.currentIndex, 0)
            tc.verify(tab0.checked)

            tc.mouseClick(tab1, Math.min(24, tab1.width * 0.25), tab1.height * 0.5)
            tc.compare(tabBarCtrl.currentIndex, 1)
            tc.verify(tab1.checked)

            const indicator = tc.findChild(tabBarCtrl, "tabIndicator")
            if (indicator) {
                tc.tryCompare(indicator, "x", tab1.x)
                tc.tryCompare(indicator, "width", tab1.width)
            }

            tc.mouseClick(tab2)
            tc.compare(tabBarCtrl.currentIndex, 2)
            tc.verify(tab2.checked)

            let closeBtn = tc.findChild(tab1, "tabCloseButton")
            if (!closeBtn)
                closeBtn = tc._findIconButton(tab1)
            if (!closeBtn && tab1.contentItem)
                closeBtn = tc._findLastVisibleLeaf(tab1.contentItem)
            tc.verify(closeBtn !== null)

            tc.mouseClick(closeBtn)
            tc.compare(tabCloseSpy.count, 1)
        }

        function test_tabbar_pill_modified_dot_and_middle_click() {
            tc.verify(pillTabCtrl.pillStyle)
            tc.verify(pillTabCtrl.rightPadding >= pillAddBtn.implicitWidth + 8)

            const tabList = pillTabCtrl.contentItem as Flickable
            tc.verify(tabList !== null)
            const startX = pillTab0.x

            tc.mouseMove(pillAddBtn, pillAddBtn.width * 0.5, pillAddBtn.height * 0.5)
            tc.wait(30)
            tc.mouseMove(testRoot, 2, 2)
            tc.wait(30)
            tc.compare(tabList.contentX, 0)
            tc.compare(pillTab0.x, startX)

            const modDot = tc.findChild(pillTab1, "tabModifiedDot")
            const closeBtn = tc.findChild(pillTab1, "tabCloseButton")
            tc.verify(modDot !== null && modDot.visible)
            tc.verify(closeBtn !== null && closeBtn.visible)

            tc.mouseClick(pillTab1, Math.min(24, pillTab1.width * 0.25), pillTab1.height * 0.5)
            tc.compare(pillTabCtrl.currentIndex, 1)
            const indicator = tc.findChild(pillTabCtrl, "tabIndicator")
            tc.verify(indicator !== null)
            tc.tryCompare(indicator, "x", pillTab1.x)
            tc.tryCompare(indicator, "width", pillTab1.width)

            tc.mouseClick(pillTab1, pillTab1.width * 0.5, pillTab1.height * 0.5, Qt.MiddleButton)
            tc.compare(pillCloseSpy.count, 1)
        }

        function test_tabbar_drag_to_switch_and_hover_pill() {
            tc.verify(pillTabCtrl.dragToSwitch)
            tc.verify(tc.findChild(pillTabCtrl, "tabHoverPill") !== null)
            const indClip = tc.findChild(pillTabCtrl, "tabIndicatorClip")
            const pillFill = tc.findChild(pillTabCtrl, "tabPillFill")
            tc.verify(indClip !== null)
            tc.verify(!indClip.clip)
            tc.verify(pillFill !== null)

            pillTabCtrl.currentIndex = 0
            tc.compare(pillTabCtrl.currentIndex, 0)

            // Static press-and-hold on active tab blooms pill outside track borders immediately
            tc.mousePress(pillTab0, pillTab0.width * 0.5, pillTab0.height * 0.5)
            tc.verify(pillTabCtrl._grabbedActive)
            tc.tryVerify(function() {
                return pillFill.grabScaleY * pillFill.height > pillTabCtrl.height + 2.0
            })
            tc.mouseRelease(pillTab0, pillTab0.width * 0.5, pillTab0.height * 0.5)
            tc.verify(!pillTabCtrl._grabbedActive)
            tc.tryVerify(function() {
                return Math.abs(pillFill.grabScaleY - 1.0) < 0.02
            })

            const yMid = pillTabCtrl.height * 0.5
            const x0 = pillTab0.x + pillTab0.width * 0.5
            const x1 = pillTab1.x + pillTab1.width * 0.4

            tc.mousePress(pillTabCtrl, x0, yMid)
            tc.mouseMove(pillTabCtrl, x0 + (x1 - x0) * 0.35, yMid)
            tc.mouseMove(pillTabCtrl, x0 + (x1 - x0) * 0.70, yMid)
            tc.mouseMove(pillTabCtrl, x1, yMid)
            tc.mouseRelease(pillTabCtrl, x1, yMid)
            tc.compare(pillTabCtrl.currentIndex, 1)

            tc.mousePress(pillTabCtrl, x1, yMid)
            tc.mouseMove(pillTabCtrl, x1 + (x0 - x1) * 0.35, yMid)
            tc.mouseMove(pillTabCtrl, x1 + (x0 - x1) * 0.70, yMid)
            tc.mouseMove(pillTabCtrl, x0, yMid)
            tc.mouseRelease(pillTabCtrl, x0, yMid)
            tc.compare(pillTabCtrl.currentIndex, 0)
            tc.mouseMove(testRoot, 2, 2)
            tc.wait(20)
        }

        function test_navigation_rail_click_expand_and_keyboard() {
            tc.tryCompare(navRailCtrl, "width", AU.Theme.metrics.railExpandedWidth)

            const settingsLabel = tc._findTextItem(navRailCtrl, "Settings")
            tc.verify(settingsLabel !== null)
            tc.mouseClick(settingsLabel)
            tc.compare(navRailCtrl.currentIndex, 1)
            tc.compare(railActivatedSpy.count, 1)

            navRailCtrl.expanded = false
            tc.tryCompare(navRailCtrl, "width", AU.Theme.metrics.railCollapsedWidth)

            navRailCtrl.expanded = true
            tc.tryCompare(navRailCtrl, "width", AU.Theme.metrics.railExpandedWidth)

            navRailCtrl.forceActiveFocus()
            tc.tryCompare(navRailCtrl, "activeFocus", true)

            tc.keyClick(Qt.Key_Down)
            tc.compare(navRailCtrl.currentIndex, 2)

            tc.keyClick(Qt.Key_Up)
            tc.compare(navRailCtrl.currentIndex, 1)

            tc.keyClick(Qt.Key_Home)
            tc.compare(navRailCtrl.currentIndex, 0)

            tc.keyClick(Qt.Key_End)
            tc.compare(navRailCtrl.currentIndex, 2)
        }

        function test_navigation_rail_sections_disabled_indicator_and_toggle() {
            const activeInd = tc.findChild(richNavRailCtrl, "navActiveIndicator")
            const activeAcc = tc.findChild(richNavRailCtrl, "navActiveAccent")
            const hoverPill = tc.findChild(richNavRailCtrl, "navHoverPill")
            const toggleBtn = tc.findChild(richNavRailCtrl, "navRailToggleButton")
            tc.verify(activeInd !== null && activeInd.visible)
            tc.verify(activeAcc !== null && activeAcc.visible)
            tc.verify(hoverPill !== null)
            tc.verify(toggleBtn !== null && toggleBtn.visible)

            const monSection = tc._findTextItem(richNavRailCtrl, "MONITORING")
            tc.verify(monSection !== null && monSection.visible)

            const initIndY = activeInd.y
            const disabledLabel = tc._findTextItem(richNavRailCtrl, "Maintenance")
            tc.verify(disabledLabel !== null)
            tc.mouseClick(disabledLabel)
            tc.compare(richNavRailCtrl.currentIndex, 0)

            richNavRailCtrl.forceActiveFocus()
            tc.tryCompare(richNavRailCtrl, "activeFocus", true)
            tc.keyClick(Qt.Key_Down)
            tc.compare(richNavRailCtrl.currentIndex, 2)
            tc.tryVerify(function() { return activeInd.y > initIndY + 20 })
            tc.tryCompare(richNavRailCtrl, "springRunning", false)

            tc.mouseClick(toggleBtn)
            tc.verify(!richNavRailCtrl.expanded)
            tc.tryCompare(richNavRailCtrl, "width", AU.Theme.metrics.railCollapsedWidth)
        }

        function test_navigation_rail_drag_to_switch_and_grab_bloom() {
            richNavRailCtrl.expanded = true
            tc.tryCompare(richNavRailCtrl, "width", AU.Theme.metrics.railExpandedWidth)
            richNavRailCtrl.currentIndex = 0
            tc.tryCompare(richNavRailCtrl, "springRunning", false)

            tc.verify(richNavRailCtrl.dragToSwitch)
            const activePill = tc.findChild(richNavRailCtrl, "navActivePill")
            tc.verify(activePill !== null)

            const overviewLbl = tc._findTextItem(richNavRailCtrl, "Overview")
            const settingsLbl = tc._findTextItem(richNavRailCtrl, "Settings")
            tc.verify(overviewLbl !== null && settingsLbl !== null)

            const p0 = overviewLbl.mapToItem(richNavRailCtrl, overviewLbl.width * 0.5, overviewLbl.height * 0.5)
            const p2 = settingsLbl.mapToItem(richNavRailCtrl, settingsLbl.width * 0.5, settingsLbl.height * 0.5)

            // Static press-and-hold on active item blooms pill immediately
            tc.mousePress(richNavRailCtrl, p0.x, p0.y)
            tc.verify(richNavRailCtrl._grabbedActive)
            tc.tryVerify(function() {
                return activePill.grabScaleY * activePill.height > activePill.height + 6.0
            })
            tc.mouseRelease(richNavRailCtrl, p0.x, p0.y)
            tc.verify(!richNavRailCtrl._grabbedActive)
            tc.tryVerify(function() {
                return Math.abs(activePill.grabScaleY - 1.0) < 0.02
            })

            // Vertical drag from item 0 down across disabled item 1 to item 2
            tc.mousePress(richNavRailCtrl, p0.x, p0.y)
            tc.mouseMove(richNavRailCtrl, p0.x, p0.y + (p2.y - p0.y) * 0.35)
            tc.mouseMove(richNavRailCtrl, p0.x, p0.y + (p2.y - p0.y) * 0.70)
            tc.mouseMove(richNavRailCtrl, p2.x, p2.y)
            tc.mouseRelease(richNavRailCtrl, p2.x, p2.y)
            tc.compare(richNavRailCtrl.currentIndex, 2)

            // Vertical drag back from item 2 up to item 0
            tc.mousePress(richNavRailCtrl, p2.x, p2.y)
            tc.mouseMove(richNavRailCtrl, p2.x, p2.y + (p0.y - p2.y) * 0.35)
            tc.mouseMove(richNavRailCtrl, p2.x, p2.y + (p0.y - p2.y) * 0.70)
            tc.mouseMove(richNavRailCtrl, p0.x, p0.y)
            tc.mouseRelease(richNavRailCtrl, p0.x, p0.y)
            tc.compare(richNavRailCtrl.currentIndex, 0)
            tc.tryCompare(richNavRailCtrl, "springRunning", false)
        }

        function test_drawer_open_and_close_button() {
            tc.compare(drawerCtrl.title, "Inspector")
            tc.compare(drawerCtrl.subtitle, "Node configuration")
            tc.verify(!drawerCtrl.visible)

            drawerCtrl.open()
            tc.tryCompare(drawerCtrl, "opened", true)
            tc.verify(drawerCtrl.visible)
            tc.compare(drawerCtrl.width, 340)
            tc.verify(drawerBodyText.visible)

            const closeBtn = tc.findChild(drawerCtrl.contentItem, "drawerCloseButton")
            tc.verify(closeBtn !== null)
            tc.mouseClick(closeBtn)
            tc.tryCompare(drawerCtrl, "opened", false)
            tc.verify(!drawerCtrl.visible)
        }

        function test_drawer_floating_and_resizable() {
            tc.verify(resizableDrawer.floating)
            tc.compare(resizableDrawer.padding, 12)
            resizableDrawer.open()
            tc.tryCompare(resizableDrawer, "opened", true)
            tc.verify(resizableDrawer.parent !== null && resizableDrawer.parent !== testRoot)

            const handle = tc.findChild(resizableDrawer.contentItem, "drawerResizeHandle")
            tc.verify(handle !== null && handle.visible)

            tc.mousePress(handle, 5, handle.height * 0.5)
            tc.mouseMove(handle, -45, handle.height * 0.5)
            tc.mouseRelease(handle, -45, handle.height * 0.5)

            tc.verify(resizableDrawer.width > 320 && resizableDrawer.width <= resizableDrawer.maxDrawerWidth)
            tc.verify(Math.abs(resizableDrawer.x - (resizableDrawer.parent.width - resizableDrawer.width)) <= 1)

            resizableDrawer.close()
            tc.tryCompare(resizableDrawer, "opened", false)
        }

        function test_splitview_multi_pane_sizing() {
            tc.compare(splitViewCtrl.orientation, Qt.Horizontal)
            tc.compare(splitPaneLeft.width, 110)
            tc.compare(splitPaneLeft.height, 100)
            tc.verify(splitPaneRight.width >= 190)
            tc.verify(splitPaneLeft.width + splitPaneRight.width < splitViewCtrl.width)
        }

        function test_splitview_vertical_handle_pill_and_handlesize() {
            tc.compare(vSplitCtrl.orientation, Qt.Vertical)
            tc.compare(vSplitTop.height, 60)
            tc.compare(vSplitBottom.height, 88)
            tc.compare(splitPaneRight.width, 200)

            const hPill = tc.findChild(splitViewCtrl, "splitHandlePill")
            const vPill = tc.findChild(vSplitCtrl, "splitHandlePill")
            tc.verify(hPill !== null && hPill.visible)
            tc.verify(vPill !== null && vPill.visible)

            vSplitCtrl.showGripPill = false
            tc.verify(!vPill.visible)
            vSplitCtrl.showGripPill = true
            tc.verify(vPill.visible)
        }

        function test_datatable_selection_sort_keyboard_empty_and_density() {
            tc.compare(tableCtrl._colCount(), 2)
            tc.compare(tableCtrl._rowCount(), 3)
            tc.compare(tableCtrl.currentRow, -1)

            tc.tryVerify(function() { return tc.findChild(tableCtrl, "dataTableRow_1") !== null })
            const row1 = tc.findChild(tableCtrl, "dataTableRow_1")
            tc.verify(row1 !== null)
            tc.mouseClick(row1)
            tc.compare(tableCtrl.currentRow, 1)
            tc.compare(tableRowClickSpy.count, 1)

            const row2 = tc.findChild(tableCtrl, "dataTableRow_2")
            tc.verify(row2 !== null)
            tc.mouseDoubleClickSequence(row2)
            tc.compare(tableCtrl.currentRow, 2)
            tc.compare(tableRowDblClickSpy.count, 1)

            tableCtrl.forceActiveFocus()
            tc.tryCompare(tableCtrl, "activeFocus", true)
            tc.keyClick(Qt.Key_Up)
            tc.compare(tableCtrl.currentRow, 1)
            tc.keyClick(Qt.Key_Down)
            tc.compare(tableCtrl.currentRow, 2)

            const hdr1 = tc.findChild(tableCtrl, "dataTableHeader_1")
            tc.verify(hdr1 !== null)
            tc.mouseClick(hdr1)
            tc.compare(tableCtrl.sortColumn, 1)
            tc.verify(tableCtrl.sortAscending)
            tc.compare(tableSortSpy.count, 1)

            tc.mouseClick(hdr1)
            tc.verify(!tableCtrl.sortAscending)
            tc.compare(tableSortSpy.count, 2)

            tableCtrl.rows = []
            tc.compare(tableCtrl._rowCount(), 0)
            const emptyLbl = tc.findChild(tableCtrl, "dataTableEmptyText")
            tc.verify(emptyLbl !== null)
            tc.verify(emptyLbl.visible)
            tc.compare(emptyLbl.text, "No data available")

            tc.tryVerify(function() { return tc.findChild(compactTableCtrl, "dataTableRow_0") !== null })
            const compactRow0 = tc.findChild(compactTableCtrl, "dataTableRow_0")
            tc.verify(compactRow0 !== null)
            tc.compare(compactRow0.height, 28)
        }

        function test_appshell_navigation_inspector_and_slots() {
            tc.verify(shellToolbarBtn.visible)
            tc.verify(shellBodyText.visible)

            const rail = tc.findChild(appShellCtrl, "appShellNavRail")
            tc.verify(rail !== null)
            const inspector = tc.findChild(appShellCtrl, "appShellInspector")
            tc.verify(inspector !== null)
            tc.verify(!inspector.visible)

            const nodesLabel = tc._findTextItem(rail, "Nodes")
            tc.verify(nodesLabel !== null)
            tc.mouseClick(nodesLabel)
            tc.compare(appShellCtrl.currentNavIndex, 1)
            tc.compare(shellNavSpy.count, 1)

            appShellCtrl.inspectorVisible = true
            tc.verify(inspector.visible)
            tc.tryVerify(function() { return inspector.width >= 180 })
            tc.verify(shellInspectorText.visible)

            appShellCtrl.navExpanded = false
            tc.tryCompare(rail, "width", AU.Theme.metrics.railCollapsedWidth)
        }

        function test_appshell_chrome_inspector_toggle_close_and_statusbar() {
            const badge = tc.findChild(richAppShellCtrl, "appShellPageBadge")
            const statusBar = tc.findChild(richAppShellCtrl, "appShellStatusBar")
            const toggleBtn = tc.findChild(richAppShellCtrl, "appShellInspectorToggle")
            const inspector = tc.findChild(richAppShellCtrl, "appShellInspector")
            const inspHeader = tc.findChild(richAppShellCtrl, "appShellInspectorHeader")
            const inspClose = tc.findChild(richAppShellCtrl, "appShellInspectorClose")

            tc.verify(badge !== null && badge.visible)
            tc.verify(statusBar !== null && statusBar.visible)
            tc.verify(richShellStatusText.visible)
            tc.verify(toggleBtn !== null && toggleBtn.visible)
            tc.verify(inspector !== null && !inspector.visible)

            tc.mouseClick(toggleBtn)
            tc.verify(richAppShellCtrl.inspectorVisible)
            tc.verify(inspector.visible)
            tc.tryVerify(function() { return inspector.width >= 180 })
            tc.verify(inspHeader !== null && inspHeader.visible)
            tc.verify(inspClose !== null && inspClose.visible)

            tc.mouseClick(inspClose)
            tc.verify(!richAppShellCtrl.inspectorVisible)
            tc.verify(!inspector.visible)
        }

        function test_datatable_resize_badges_loading_and_footer() {
            tc.tryVerify(function() { return tc.findChild(richTableCtrl, "dataTableRow_0") !== null })
            const accent = tc.findChild(richTableCtrl, "dataTableSelectedAccent")
            const tag0 = tc.findChild(richTableCtrl, "dataTableCellTag_0_1")
            const footer = tc.findChild(richTableCtrl, "dataTableFooter")
            const loadingBar = tc.findChild(richTableCtrl, "dataTableLoadingBar")
            const hdr0 = tc.findChild(richTableCtrl, "dataTableHeader_0")
            const hdr1 = tc.findChild(richTableCtrl, "dataTableHeader_1")
            const hdr2 = tc.findChild(richTableCtrl, "dataTableHeader_2")
            const resize1 = tc.findChild(richTableCtrl, "dataTableColResize_1")

            tc.verify(accent !== null && accent.visible)
            tc.verify(tag0 !== null && tag0.visible)
            tc.verify(footer !== null && footer.visible)
            tc.verify(loadingBar !== null && !loadingBar.visible)
            tc.verify(hdr0 !== null && hdr1 !== null && hdr2 !== null)
            tc.verify(resize1 !== null && resize1.visible)

            richTableCtrl.loading = true
            tc.verify(loadingBar.visible)
            richTableCtrl.loading = false
            tc.verify(!loadingBar.visible)

            const initW0 = hdr0.width
            const initX1 = hdr1.x
            const initW1 = hdr1.width
            const initW2 = hdr2.width

            // Dragging divider between col 1 and col 2 expands col 1 rightward & shrinks col 2, freezing fill col 0
            tc.mousePress(resize1, resize1.width * 0.5, resize1.height * 0.5)
            tc.mouseMove(resize1, resize1.width * 0.5 + 30, resize1.height * 0.5)
            tc.mouseRelease(resize1, resize1.width * 0.5 + 30, resize1.height * 0.5)

            tc.verify(Math.abs(hdr0.width - initW0) < 0.5)
            tc.verify(Math.abs(hdr1.x - initX1) < 0.5)
            tc.verify(hdr1.width > initW1 + 20)
            tc.verify(hdr2.width < initW2 - 20)

            tc.mouseDoubleClickSequence(resize1, resize1.width * 0.5, resize1.height * 0.5)
            tc.tryCompare(hdr0, "width", initW0)
            tc.tryCompare(hdr1, "width", initW1)
            tc.tryCompare(hdr2, "width", initW2)
        }

        function test_datatable_hover_animates_both_down_and_up() {
            AU.Theme.reduceMotion = false
            richTableCtrl.currentRow = -1
            const row0 = tc.findChild(richTableCtrl, "dataTableRow_0")
            const row1 = tc.findChild(richTableCtrl, "dataTableRow_1")
            const pill = tc.findChild(richTableCtrl, "dataTableHoverPill")
            tc.verify(row0 !== null && row1 !== null && pill !== null)

            tc.mouseMove(row0, row0.width * 0.4, row0.height * 0.5)
            tc.tryCompare(richTableCtrl, "_hoveredVisualRow", 0)
            tc.tryVerify(function() { return !richTableCtrl.springRunning }, 1000)

            // Moving DOWN triggers spring animation and settles at row 1
            tc.mouseMove(row1, row1.width * 0.4, row1.height * 0.5)
            tc.tryCompare(richTableCtrl, "_hoveredVisualRow", 1)
            tc.verify(richTableCtrl.springRunning)
            tc.tryVerify(function() { return !richTableCtrl.springRunning }, 1000)
            const row1PillY = pill.y
            tc.verify(row1PillY > row0.height * 0.5)

            // Moving UP back to row 0 MUST also trigger spring animation smoothly instead of snapping
            tc.mouseMove(row0, row0.width * 0.4, row0.height * 0.5)
            tc.tryCompare(richTableCtrl, "_hoveredVisualRow", 0)
            tc.verify(richTableCtrl.springRunning)
            tc.tryVerify(function() { return !richTableCtrl.springRunning }, 1000)
            tc.verify(pill.y < row1PillY - 10)

            tc.mouseMove(testRoot, 2, 2)
            richTableCtrl.currentRow = 0
        }

        function test_wave_v72_tabbar_empty_space_does_not_hover_last_tab() {
            const origEnabled = tab2.enabled
            try {
                AU.Theme.reduceMotion = false
                tabBarCtrl.currentIndex = 0
                tc.waitForRendering(testRoot)
                const hoverPill = tc.findChild(tabBarCtrl, "tabHoverPill")
                tc.verify(hoverPill !== null)

                // Out-of-bounds coordinates before first tab or past last tab must return -1
                tc.compare(tabBarCtrl._tabIndexAt(-12), -1)
                tc.compare(tabBarCtrl._tabIndexAt(tab2.x + tab2.width + 24), -1)

                // Hovering a disabled tab does not light up hover pill or clamp onto another tab
                tab2.enabled = false
                const p2 = tab2.mapToItem(tabBarCtrl, tab2.width * 0.5, tab2.height * 0.5)
                tc.mouseMove(tabBarCtrl, p2.x, p2.y)
                tc.wait(40)
                tc.compare(tabBarCtrl._hoveredIndex, -1)
                tc.compare(tabBarCtrl._showHoverPill, false)
            } finally {
                tab2.enabled = origEnabled
                tc.mouseMove(testRoot, 2, 2)
                AU.Theme.reduceMotion = true
            }
        }
    }
}
