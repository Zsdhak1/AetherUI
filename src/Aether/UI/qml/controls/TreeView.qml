pragma ComponentBehavior: Bound
import QtQuick
import QtQuick as QQ
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property alias model: innerTreeView.model
    property alias rootIndex: innerTreeView.rootIndex
    property real indentation: 18
    property bool showGuideLines: true
    property bool expandOnDoubleClick: true
    property alias selectionMode: innerTreeView.selectionMode
    property alias selectionBehavior: innerTreeView.selectionBehavior
    property alias currentRow: innerTreeView.currentRow
    property alias selectionModel: selModel
    property alias delegate: innerTreeView.delegate

    readonly property bool springRunning: focusExpandSpring.running
    readonly property bool _focused: control.visualFocus || control.activeFocus || innerTreeView.activeFocus

    signal rowClicked(int row)
    signal rowDoubleClicked(int row)

    function expandRow(row: int): void {
        innerTreeView.expand(row)
    }

    function collapseRow(row: int): void {
        innerTreeView.collapse(row)
    }

    function toggleRow(row: int): void {
        innerTreeView.toggleExpanded(row)
    }

    function expandAll(): void {
        innerTreeView.expandRecursively(-1, -1)
    }

    function collapseAll(): void {
        innerTreeView.collapseRecursively(-1)
    }

    AU.SpringBehavior {
        id: focusExpandSpring
        preset: "custom"
        stiffness: control._focused ? 520.0 : 560.0
        dampingRatio: control._focused ? 0.42 : 0.52
        targetValue: (control.enabled && control._focused) ? 1.0 : 0.0
    }

    readonly property real _focusExpand: focusExpandSpring.value * 2.0

    on_FocusedChanged: {
        if (control.enabled && control._focused && !AU.Theme.reduceMotion) {
            focusExpandSpring.solver.velocity = Math.max(focusExpandSpring.solver.velocity, 12.0)
        }
    }

    hoverEnabled: true
    activeFocusOnTab: true
    focusPolicy: Qt.TabFocus
    padding: AU.Theme.hairline
    implicitWidth: 280
    implicitHeight: 260

    background: Item {
        id: bgHost
        implicitWidth: 280
        implicitHeight: 260

        Rectangle {
            id: treeBg
            objectName: "treeViewBackground"
            x: -control._focusExpand
            y: -control._focusExpand
            width: Math.max(0.0, bgHost.width + control._focusExpand * 2.0)
            height: Math.max(0.0, bgHost.height + control._focusExpand * 2.0)
            radius: control.AU.ThemeScope.metrics.radiusMd + Math.max(0.0, control._focusExpand) * 0.5
            antialiasing: true
            color: control.AU.ThemeScope.effectiveDark
                ? control.AU.ThemeScope.colors.surfaceContainerLow
                : control.AU.ThemeScope.colors.surfaceContainerLowest
            border.width: (control._focused || AU.Theme.contrastLevel >= 0.8) ? AU.Theme.hairline : 0
            border.color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outlineVariant
                if (control._focused)
                    return control.AU.ThemeScope.colors.primary
                if (control.hovered)
                    return control.AU.ThemeScope.colors.outline
                return control.AU.ThemeScope.colors.outlineVariant
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Rectangle {
                id: focusHalo
                objectName: "treeViewFocusHalo"
                z: -1
                readonly property real _haloSpread: Math.max(0.0, focusExpandSpring.value)
                readonly property real _haloOpacity: Math.min(1.0, focusHalo._haloSpread)
                anchors.fill: treeBg
                anchors.margins: -3.0 * focusHalo._haloSpread
                radius: treeBg.radius + 3.0 * focusHalo._haloSpread
                color: "transparent"
                border.width: 4
                border.color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.primary, control.AU.ThemeScope.effectiveDark ? 0.26 : 0.18)
                opacity: focusHalo._haloOpacity
                visible: focusHalo.opacity > 0.005
                antialiasing: true
            }
        }
    }

    contentItem: QQ.TreeView {
        id: innerTreeView
        objectName: "treeViewInner"
        clip: true
        topMargin: 4
        bottomMargin: 4
        boundsBehavior: Flickable.StopAtBounds
        selectionMode: QQ.TableView.SingleSelection
        selectionBehavior: QQ.TableView.SelectRows
        editTriggers: control.expandOnDoubleClick
            ? QQ.TableView.EditKeyPressed
            : (QQ.TableView.EditKeyPressed | QQ.TableView.DoubleTapped)

        selectionModel: ItemSelectionModel {
            id: selModel
            model: innerTreeView.model
        }

        columnWidthProvider: function(column) {
            void column
            return Math.max(innerTreeView.width, 120)
        }

        onWidthChanged: innerTreeView.forceLayout()

        T.ScrollBar.vertical: AU.ScrollBar {}

        delegate: TreeViewDelegate {
            id: defaultDelegate
            indentation: control.indentation
            showGuideLines: control.showGuideLines
            expandOnDoubleClick: control.expandOnDoubleClick
            onClicked: control.rowClicked(defaultDelegate.row)
            onDoubleClicked: control.rowDoubleClicked(defaultDelegate.row)
        }
    }
}
