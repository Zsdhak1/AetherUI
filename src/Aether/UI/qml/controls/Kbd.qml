pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Item {
    id: root

    property string text: ""
    property bool compact: false
    property bool active: false
    property bool split: false
    property string separator: "+"

    readonly property list<string> _tokens: root._splitTokens()

    function _splitTokens(): list<string> {
        if (root.text.length === 0)
            return []
        if (!root.split || root.text === root.separator)
            return [root.text]
        const parts = root.text.split(root.separator)
        const out = []
        for (let i = 0; i < parts.length; ++i) {
            const part = parts[i].trim()
            if (part.length > 0)
                out.push(part)
        }
        return out.length > 0 ? out : [root.text]
    }

    readonly property int _capHeight: root.compact ? 18 : 22
    readonly property int _capMinWidth: root.compact ? 18 : 22
    readonly property int _capPadH: root.compact ? 5 : 6

    objectName: "kbdRoot"
    implicitWidth: root._tokens.length > 0 ? capRow.implicitWidth : 0
    implicitHeight: root._tokens.length > 0 ? root._capHeight : 0

    Accessible.role: Accessible.StaticText
    Accessible.name: root.text

    component KeyCap: Item {
        id: cap

        required property string token

        implicitWidth: Math.max(root._capMinWidth, capLabel.implicitWidth + root._capPadH * 2)
        implicitHeight: root._capHeight
        width: implicitWidth
        height: implicitHeight

        readonly property color _inactiveBevelColor: root.AU.ThemeScope.effectiveDark
            ? "#66000000"
            : root.AU.ThemeScope.colors.outline
        readonly property color _inactiveLipColor: root.AU.ThemeScope.effectiveDark ? "#40000000" : "#1C000000"

        Rectangle {
            id: bevelBase
            objectName: "kbdBevel"
            anchors.left: cap.left
            anchors.right: cap.right
            anchors.bottom: cap.bottom
            height: Math.max(4, cap.height - 1)
            radius: root.AU.ThemeScope.metrics.radiusXs
            antialiasing: true
            color: root.active ? root.AU.ThemeScope.colors.primary : cap._inactiveBevelColor
            opacity: root.active
                ? (root.AU.ThemeScope.effectiveDark ? 0.47 : 0.36)
                : (root.AU.ThemeScope.effectiveDark ? 0.72 : 0.35)
        }

        Rectangle {
            id: capFace
            objectName: "kbdKeycap"
            x: 0
            y: root.active ? 1 : 0
            width: cap.width
            height: Math.max(4, cap.height - 1)
            radius: root.AU.ThemeScope.metrics.radiusXs
            antialiasing: true
            color: root.active
                ? root.AU.ThemeScope.colors.primaryContainer
                : root.AU.ThemeScope.colors.surfaceContainerHighest
            border.width: AU.Theme.hairline
            border.color: root.active
                ? root.AU.ThemeScope.colors.primary
                : root.AU.ThemeScope.colors.outlineVariant

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 110; easing.type: Easing.OutCubic }
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 110; easing.type: Easing.OutCubic }
            }

            Rectangle {
                id: topSpecular
                visible: root.AU.ThemeScope.effectiveDark && !root.active
                anchors.left: capFace.left
                anchors.right: capFace.right
                anchors.top: capFace.top
                anchors.topMargin: AU.Theme.hairline
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                height: AU.Theme.hairline
                color: "#20FFFFFF"
            }

            Rectangle {
                id: bottomBevelHairline
                anchors.left: capFace.left
                anchors.right: capFace.right
                anchors.bottom: capFace.bottom
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                anchors.bottomMargin: AU.Theme.hairline
                height: AU.Theme.hairline
                color: root.active ? root.AU.ThemeScope.colors.primary : cap._inactiveLipColor
                opacity: root.active ? 0.30 : 1.0
            }

            AU.Text {
                id: capLabel
                anchors.centerIn: capFace
                text: cap.token
                typescale: "labelSmall"
                monospace: true
                tabularNumbers: true
                color: root.active
                    ? root.AU.ThemeScope.colors.onPrimaryContainer
                    : root.AU.ThemeScope.colors.onSurface
            }
        }
    }

    Row {
        id: capRow
        spacing: root.compact ? 2 : 3

        Repeater {
            model: root._tokens

            delegate: KeyCap {
                required property string modelData
                token: modelData
            }
        }
    }
}
