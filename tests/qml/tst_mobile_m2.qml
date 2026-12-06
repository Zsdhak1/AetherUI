pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import Aether.UI as AU

Item {
    id: testRoot
    width: 1000
    height: 760

    AU.NavigationBar {
        id: navBarCtrl
        x: 16
        y: 16
        width: 360
        safeAreaBottom: 0
        model: [
            { icon: AU.IconName.Home, label: "Home" },
            { icon: AU.IconName.Widgets, label: "Browse", badge: 4 },
            { icon: AU.IconName.Notifications, label: "Alerts", enabled: false },
            { icon: AU.IconName.Person, label: "Profile", badgeDot: true }
        ]
    }

    SignalSpy {
        id: navActivatedSpy
        target: navBarCtrl
        signalName: "activated"
    }

    SignalSpy {
        id: navReselectedSpy
        target: navBarCtrl
        signalName: "reselected"
    }

    AU.TopAppBar {
        id: topBarCtrl
        x: 16
        y: 110
        width: 360
        title: "Overview"
        subtitle: "Workspace details"
        navigationIcon: AU.IconName.ArrowBack
        trailingContent: AU.IconButton {
            iconName: AU.IconName.Search
            controlSize: AU.ControlSize.Small
            variant: AU.ButtonVariant.Text
        }
    }

    SignalSpy {
        id: topNavClickSpy
        target: topBarCtrl
        signalName: "navigationClicked"
    }

    Component {
        id: rootPageComp
        Item {
            readonly property string title: "Root"
        }
    }

    Component {
        id: detailPageComp
        Item {
            readonly property string title: "Detail"
        }
    }

    Component {
        id: settingsPageComp
        Item {
            readonly property string title: "Settings"
        }
    }

    AU.PageStack {
        id: pageStackCtrl
        x: 410
        y: 16
        width: 340
        height: 300
        initialItem: rootPageComp
    }

    SignalSpy {
        id: pushedSpy
        target: pageStackCtrl
        signalName: "pushed"
    }

    SignalSpy {
        id: poppedSpy
        target: pageStackCtrl
        signalName: "popped"
    }

    AU.AppShell {
        id: adaptiveShellCtrl
        x: 16
        y: 340
        width: 880
        height: 390
        adaptiveNavigation: true
        autoCollapseRailOnMedium: true
        appTitle: "Workspace"
        pageTitle: "Main"
        showInspectorToggle: true
        navModel: [
            { icon: AU.IconName.Home, label: "Home" },
            { icon: AU.IconName.Folder, label: "Files" },
            { icon: AU.IconName.Settings, label: "Settings" }
        ]
    }

    SignalSpy {
        id: shellNavSpy
        target: adaptiveShellCtrl
        signalName: "navActivated"
    }

    TestCase {
        id: tc
        name: "MobileM2Tests"
        when: windowShown

        function cleanup() {
            AU.Theme.reduceMotion = true
            AU.Theme.resetResponsiveSimulation()
            AU.Haptics.enabled = true
            AU.Haptics.resetCounters()

            navBarCtrl.currentIndex = 0
            navBarCtrl.width = 360
            navBarCtrl.variant = AU.NavigationBarVariant.Docked
            navBarCtrl.labelBehavior = AU.NavigationBarLabelBehavior.AlwaysShow
            navBarCtrl.floating = false
            navBarCtrl.floatingBottomOffset = 16
            navBarCtrl.floatingMaxWidth = 460
            navActivatedSpy.clear()
            navReselectedSpy.clear()

            topBarCtrl.variant = AU.TopAppBarVariant.Small
            topBarCtrl.scrollProgress = 0.0
            topNavClickSpy.clear()

            pageStackCtrl.popToRoot()
            pushedSpy.clear()
            poppedSpy.clear()

            adaptiveShellCtrl.width = 880
            adaptiveShellCtrl.navExpanded = true
            adaptiveShellCtrl.currentNavIndex = 0
            adaptiveShellCtrl.inspectorVisible = false
            shellNavSpy.clear()
            waitForRendering(testRoot)
        }

        function test_navigation_bar_selection_reselect_disabled_and_keyboard() {
            AU.Theme.reduceMotion = true
            AU.Haptics.resetCounters()
            compare(navBarCtrl.currentIndex, 0)

            const item1 = findChild(navBarCtrl, "navBarItem_1")
            verify(item1 !== null)
            mouseClick(item1)
            compare(navBarCtrl.currentIndex, 1)
            compare(navActivatedSpy.count, 1)
            verify(AU.Haptics.triggerCount >= 1)

            // Reselect active item emits reselected
            mouseClick(item1)
            compare(navReselectedSpy.count, 1)
            compare(navActivatedSpy.count, 1)

            // Disabled item 2 must be ignored
            const item2 = findChild(navBarCtrl, "navBarItem_2")
            verify(item2 !== null)
            mouseClick(item2)
            compare(navBarCtrl.currentIndex, 1)
            compare(navActivatedSpy.count, 1)

            // Keyboard Right skips disabled tab 2 -> lands on tab 3
            navBarCtrl.forceActiveFocus()
            tryCompare(navBarCtrl, "activeFocus", true)
            keyClick(Qt.Key_Right)
            compare(navBarCtrl.currentIndex, 3)
            keyClick(Qt.Key_Left)
            compare(navBarCtrl.currentIndex, 1)

            // Label behaviors & floating mode
            const hAlways = navBarCtrl.implicitHeight
            navBarCtrl.labelBehavior = AU.NavigationBarLabelBehavior.Hide
            verify(navBarCtrl.implicitHeight < hAlways)
            navBarCtrl.floating = true
            verify(navBarCtrl.implicitHeight > 60)
        }

        function test_navigation_bar_floating_dock_variant() {
            AU.Theme.reduceMotion = true
            navBarCtrl.variant = AU.NavigationBarVariant.Floating
            navBarCtrl.floatingBottomOffset = 18
            navBarCtrl.floatingMaxWidth = 460
            waitForRendering(testRoot)

            const dock = findChild(navBarCtrl, "navBarFloatingDock")
            verify(dock !== null && dock.visible)

            // Dock must hover above bottom edge by floatingBottomOffset
            const bottomGap = navBarCtrl.height - (dock.y + dock.height)
            verify(Math.abs(bottomGap - 18) <= 1.5)

            // Expanding container width caps dock at floatingMaxWidth and centers it horizontally
            navBarCtrl.width = 680
            waitForRendering(testRoot)
            compare(dock.width, 460)
            verify(Math.abs(dock.x - (680 - 460) * 0.5) <= 1.5)

            const item1 = findChild(navBarCtrl, "navBarItem_1")
            verify(item1 !== null)
            mouseClick(item1)
            compare(navBarCtrl.currentIndex, 1)
            compare(navActivatedSpy.count, 1)
        }

        function test_top_app_bar_variants_and_scroll_collapse() {
            topBarCtrl.variant = AU.TopAppBarVariant.Small
            const hSmall = topBarCtrl.implicitHeight
            verify(hSmall >= 52)
            verify(!topBarCtrl.scrolled)

            topBarCtrl.variant = AU.TopAppBarVariant.CenterAligned
            compare(topBarCtrl.implicitHeight, hSmall)
            const centered = findChild(topBarCtrl, "topAppBarCenteredTitle")
            verify(centered !== null && centered.visible)

            topBarCtrl.variant = AU.TopAppBarVariant.Medium
            const hMedium = topBarCtrl.implicitHeight
            verify(hMedium > hSmall)

            topBarCtrl.variant = AU.TopAppBarVariant.Large
            const hLarge = topBarCtrl.implicitHeight
            verify(hLarge > hMedium)

            topBarCtrl.scrollProgress = 1.0
            verify(topBarCtrl.scrolled)
            compare(topBarCtrl.implicitHeight, hSmall)

            const navBtn = findChild(topBarCtrl, "topAppBarNavButton")
            verify(navBtn !== null)
            mouseClick(navBtn)
            compare(topNavClickSpy.count, 1)
        }

        function test_page_stack_push_pop_and_edge_swipe_back() {
            AU.Theme.reduceMotion = true
            compare(pageStackCtrl.depth, 1)
            verify(!pageStackCtrl.canGoBack)
            compare(pageStackCtrl.currentTitle, "Root")

            pageStackCtrl.push(detailPageComp)
            compare(pageStackCtrl.depth, 2)
            verify(pageStackCtrl.canGoBack)
            compare(pageStackCtrl.currentTitle, "Detail")
            compare(pushedSpy.count, 1)

            pageStackCtrl.push(settingsPageComp)
            compare(pageStackCtrl.depth, 3)
            compare(pageStackCtrl.currentTitle, "Settings")

            const edge = findChild(pageStackCtrl, "pageStackEdgeSwipe")
            verify(edge !== null && edge.visible)

            // Short swipe (< popThreshold) cancels and restores depth 3
            mousePress(edge, 6, 120)
            mouseMove(edge, 36, 120)
            wait(280) // ensure elapsed >= 260ms so slow short release cancels instead of flick-pop
            mouseRelease(edge, 36, 120)
            compare(pageStackCtrl.depth, 3)
            compare(pageStackCtrl.currentItem.x, 0)

            // Long swipe (> popThreshold) commits pop -> depth 2
            mousePress(edge, 6, 120)
            mouseMove(edge, 180, 120)
            verify(pageStackCtrl.draggingBack)
            verify(pageStackCtrl.swipeProgress > 0.35)
            mouseRelease(edge, 180, 120)
            compare(pageStackCtrl.depth, 2)
            compare(poppedSpy.count, 1)
            compare(pageStackCtrl.currentTitle, "Detail")

            pageStackCtrl.popToRoot()
            compare(pageStackCtrl.depth, 1)
            verify(!pageStackCtrl.canGoBack)
            compare(pageStackCtrl.currentTitle, "Root")
        }

        function test_responsive_appshell_compact_and_desktop() {
            const rail = findChild(adaptiveShellCtrl, "appShellNavRail")
            const bar = findChild(adaptiveShellCtrl, "appShellNavBar")
            const insp = findChild(adaptiveShellCtrl, "appShellInspector")
            verify(rail !== null && bar !== null && insp !== null)

            // Wide (>=840px): NavigationRail visible, NavigationBar hidden
            compare(adaptiveShellCtrl.sizeClass, AU.WindowSizeClass.Expanded)
            verify(!adaptiveShellCtrl.isCompactLayout)
            verify(rail.visible)
            verify(!bar.visible)

            // Medium (<840px with autoCollapseRailOnMedium): Rail collapses
            adaptiveShellCtrl.width = 660
            compare(adaptiveShellCtrl.sizeClass, AU.WindowSizeClass.Medium)
            verify(!adaptiveShellCtrl.navExpanded)
            verify(rail.visible)
            verify(!bar.visible)

            // Compact (<600px): NavigationRail hidden, NavigationBar active
            adaptiveShellCtrl.width = 390
            compare(adaptiveShellCtrl.sizeClass, AU.WindowSizeClass.Compact)
            verify(adaptiveShellCtrl.isCompactLayout)
            verify(!rail.visible)
            verify(bar.visible)

            const barItem1 = findChild(bar, "navBarItem_1")
            verify(barItem1 !== null)
            mouseClick(barItem1)
            compare(adaptiveShellCtrl.currentNavIndex, 1)
            compare(shellNavSpy.count, 1)

            // Expand inspector on compact layout
            adaptiveShellCtrl.inspectorVisible = true
            verify(insp.visible)
            adaptiveShellCtrl.inspectorVisible = false

            // Returning to wide preserves currentNavIndex and restores NavigationRail
            adaptiveShellCtrl.width = 880
            verify(!adaptiveShellCtrl.isCompactLayout)
            verify(rail.visible)
            verify(!bar.visible)
            compare(adaptiveShellCtrl.currentNavIndex, 1)
        }

        function test_top_app_bar_medium_no_clip_and_page_stack_animated_push() {
            topBarCtrl.variant = AU.TopAppBarVariant.Medium
            topBarCtrl.subtitle = "Depth 2"
            topBarCtrl.scrollProgress = 0.0
            verify(topBarCtrl.height >= 110)

            AU.Theme.reduceMotion = false
            const underItem = pageStackCtrl.currentItem
            verify(underItem !== null)

            pageStackCtrl.push(detailPageComp)
            compare(pageStackCtrl.depth, 2)
            tryVerify(function() {
                return !pageStackCtrl.springRunning
                    && pageStackCtrl.currentItem !== null
                    && Math.abs(pageStackCtrl.currentItem.x) < 0.5
            }, 1500)
            verify(!underItem.visible)
        }

        function test_navigation_bar_drag_to_switch_and_hover_pill() {
            AU.Theme.reduceMotion = false
            navBarCtrl.variant = AU.NavigationBarVariant.Floating
            navBarCtrl.currentIndex = 0
            waitForRendering(testRoot)

            const item0 = findChild(navBarCtrl, "navBarItem_0")
            const item1 = findChild(navBarCtrl, "navBarItem_1")
            const item3 = findChild(navBarCtrl, "navBarItem_3")
            const hoverPill = findChild(navBarCtrl, "navBarHoverPill")
            verify(item0 !== null && item1 !== null && item3 !== null && hoverPill !== null)

            // Hovering unselected enabled tab reveals sliding rounded hover pill
            mouseMove(item1, item1.width * 0.5, item1.height * 0.5)
            tryVerify(function() { return hoverPill.visible && hoverPill.opacity > 0.02 }, 1000)
            const hoverX1 = hoverPill.x

            // Moving hover to tab 3 smoothly slides hoverPill rightward
            mouseMove(item3, item3.width * 0.5, item3.height * 0.5)
            tryVerify(function() { return hoverPill.x > hoverX1 + 40 }, 1000)

            // Drag-to-switch from tab 0 to tab 3 (skipping disabled tab 2 on drop)
            const p0 = item0.mapToItem(navBarCtrl, item0.width * 0.5, item0.height * 0.5)
            const p3 = item3.mapToItem(navBarCtrl, item3.width * 0.5, item3.height * 0.5)
            mousePress(navBarCtrl, p0.x, p0.y)
            mouseMove(navBarCtrl, p0.x + 25, p0.y)
            mouseMove(navBarCtrl, p3.x, p3.y)
            mouseRelease(navBarCtrl, p3.x, p3.y)
            compare(navBarCtrl.currentIndex, 3)
            compare(navActivatedSpy.count, 1)
            mouseMove(testRoot, 2, 2)
        }

        function test_wave_v72_navigation_bar_docked_alignment() {
            try {
                AU.Theme.reduceMotion = false
                navBarCtrl.variant = AU.NavigationBarVariant.Docked
                navBarCtrl.labelBehavior = AU.NavigationBarLabelBehavior.AlwaysShow
                navBarCtrl.currentIndex = 0
                waitForRendering(testRoot)

                const item1 = findChild(navBarCtrl, "navBarItem_1")
                const iconZone1 = item1 ? findChild(item1, "navBarIconZone") : null
                const hoverPill = findChild(navBarCtrl, "navBarHoverPill")
                const activeInd = findChild(navBarCtrl, "navBarActiveIndicator")
                verify(item1 !== null && iconZone1 !== null && hoverPill !== null && activeInd !== null)

                mouseMove(item1, item1.width * 0.5, item1.height * 0.5)
                tryVerify(function() { return hoverPill.visible && hoverPill.opacity > 0.02 }, 1000)
                compare(hoverPill.y, activeInd.y)
                compare(hoverPill.y, iconZone1.y)
                compare(hoverPill.height, iconZone1.height)
            } finally {
                mouseMove(testRoot, 2, 2)
                AU.Theme.reduceMotion = true
            }
        }
    }
}
