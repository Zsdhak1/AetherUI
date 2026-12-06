pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property bool exclusive: true
    property real spacing: 8
    default property alias contentData: col.data

    property var _connectedExpanders: []
    property bool _collapsingOthers: false

    function _handleExpandedChanged(exp: Expander): void {
        if (!root.exclusive || root._collapsingOthers || !exp || !exp.expanded)
            return
        root._collapsingOthers = true
        const kids = col.children
        for (let i = 0; i < kids.length; ++i) {
            const sibling = kids[i] as Expander
            if (sibling && sibling !== exp && sibling.expanded)
                sibling.expanded = false
        }
        root._collapsingOthers = false
    }

    function _syncExpanders(): void {
        const kids = col.children
        let firstExpandedSeen = false
        const activeList = []
        for (let i = 0; i < kids.length; ++i) {
            const exp = kids[i] as Expander
            if (!exp)
                continue
            activeList.push(exp)
            if (root._connectedExpanders.indexOf(exp) === -1) {
                exp.expandedChanged.connect(function() {
                    root._handleExpandedChanged(exp)
                })
            }
            if (root.exclusive && exp.expanded) {
                if (firstExpandedSeen) {
                    root._collapsingOthers = true
                    exp.expanded = false
                    root._collapsingOthers = false
                } else {
                    firstExpandedSeen = true
                }
            }
        }
        root._connectedExpanders = activeList
    }

    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight

    Component.onCompleted: root._syncExpanders()

    Column {
        id: col
        anchors.left: root.left
        anchors.right: root.right
        spacing: root.spacing
        onChildrenChanged: root._syncExpanders()
    }
}
