pragma ComponentBehavior: Bound
import QtQuick
import Aether.UI as AU

Text {
    id: root

    // Supported roles:
    // displayLarge, displayMedium, displaySmall, headlineLarge, headlineMedium, headlineSmall,
    // titleLarge, titleMedium, titleSmall, bodyLarge, bodyMedium, bodySmall,
    // labelLarge, labelMedium, labelSmall, monoBody
    property string typescale: "bodyMedium"
    property bool emphasized: false
    property bool tabularNumbers: false
    property bool monospace: typescale === "monoBody"
    property bool animatedTransform: false
    property bool selectable: false
    property bool copyable: false

    property bool _copiedRecently: false

    signal copied()

    readonly property real _scalePixelSize: {
        switch (typescale) {
        case "displayLarge": return 48
        case "displayMedium": return 40
        case "displaySmall": return 32
        case "headlineLarge": return 28
        case "headlineMedium": return 24
        case "headlineSmall": return 20
        case "titleLarge": return 19
        case "titleMedium": return 16
        case "titleSmall": return 14
        case "bodyLarge": return 15
        case "bodyMedium": return 14
        case "bodySmall": return 12
        case "labelLarge": return 13.5
        case "labelMedium": return 12
        case "labelSmall": return 11
        case "monoBody": return 12.5
        default: return 14
        }
    }

    readonly property real _scaleLineHeight: {
        switch (typescale) {
        case "displayLarge": return 56
        case "displayMedium": return 48
        case "displaySmall": return 40
        case "headlineLarge": return 36
        case "headlineMedium": return 32
        case "headlineSmall": return 28
        case "titleLarge": return 26
        case "titleMedium": return 22
        case "titleSmall": return 20
        case "bodyLarge": return 22
        case "bodyMedium": return 20
        case "bodySmall": return 18
        case "labelLarge": return 20
        case "labelMedium": return 16
        case "labelSmall": return 16
        case "monoBody": return 20
        default: return 20
        }
    }

    readonly property int _scaleWeight: {
        if (root.emphasized) {
            switch (typescale) {
            case "displayLarge":
            case "displayMedium":
            case "displaySmall":
            case "headlineLarge":
            case "headlineMedium":
            case "headlineSmall":
            case "titleLarge":
            case "titleMedium":
            case "titleSmall":
            case "labelLarge":
                return Font.DemiBold
            default:
                return Font.Medium
            }
        }
        switch (typescale) {
        case "titleMedium":
        case "titleSmall":
        case "labelLarge":
        case "labelMedium":
        case "labelSmall":
            return Font.Medium
        default:
            return Font.Normal
        }
    }

    readonly property real _scaleLetterSpacing: {
        switch (typescale) {
        case "displayLarge": return -0.6
        case "displayMedium": return -0.4
        case "displaySmall": return -0.25
        case "headlineLarge": return -0.2
        case "headlineMedium": return -0.1
        case "titleMedium": return 0.1
        case "labelLarge": return 0.1
        case "labelMedium": return 0.25
        case "labelSmall": return 0.35
        default: return 0.0
        }
    }

    color: root.AU.ThemeScope.colors.onSurface
    font.family: root.monospace ? AU.Theme.monoFontFamily : AU.Theme.uiFontFamily
    font.pixelSize: root._scalePixelSize
    font.weight: root._scaleWeight
    font.letterSpacing: root._scaleLetterSpacing
    font.preferTypoLineMetrics: true
    font.contextFontMerging: true
    font.features: root.tabularNumbers ? ({ "tnum": 1 }) : ({})
    lineHeightMode: root.selectable ? Text.ProportionalHeight : Text.FixedHeight
    lineHeight: root.selectable ? 1.0 : root._scaleLineHeight
    verticalAlignment: Text.AlignVCenter
    rightPadding: root.copyable ? 24 : 0
    renderType: (!root.animatedTransform && font.pixelSize <= 18) ? Text.NativeRendering : Text.CurveRendering

    Component {
        id: interactiveOverlayComponent

        Item {
            id: overlayRoot

            TextEdit {
                id: selectEdit
                objectName: "textSelectableEdit"
                x: root.leftPadding
                y: root.topPadding
                width: Math.max(0, overlayRoot.width - root.leftPadding - root.rightPadding)
                height: Math.max(0, overlayRoot.height - root.topPadding - root.bottomPadding)
                visible: root.selectable
                enabled: root.selectable
                readOnly: true
                selectByMouse: true
                text: root.text
                font: root.font
                color: "transparent"
                selectionColor: root.AU.ThemeScope.colors.primaryContainer
                selectedTextColor: root.AU.ThemeScope.colors.onPrimaryContainer
                wrapMode: root.wrapMode
                horizontalAlignment: root.horizontalAlignment
                verticalAlignment: root.verticalAlignment
                renderType: root.renderType === Text.NativeRendering
                    ? TextEdit.NativeRendering
                    : TextEdit.QtRendering
                padding: 0
                cursorVisible: false
            }

            Timer {
                id: copiedResetTimer
                interval: 1400
                repeat: false
                onTriggered: root._copiedRecently = false
            }

            Item {
                id: copyBtn
                objectName: "textCopyButton"
                visible: root.copyable
                width: 20
                height: 20
                anchors.right: overlayRoot.right
                anchors.verticalCenter: overlayRoot.verticalCenter

                AU.StateLayer {
                    hovered: copyMouse.containsMouse
                    pressed: copyMouse.pressed
                    radius: 4
                    stateColor: root.AU.ThemeScope.colors.onSurface
                }

                AU.Icon {
                    anchors.centerIn: copyBtn
                    name: root._copiedRecently ? AU.IconName.Check : AU.IconName.ContentCopy
                    size: 13
                    color: root._copiedRecently
                        ? root.AU.ThemeScope.colors.primary
                        : root.AU.ThemeScope.colors.onSurfaceVariant
                }

                MouseArea {
                    id: copyMouse
                    anchors.fill: copyBtn
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const prevStart = selectEdit.selectionStart
                        const prevEnd = selectEdit.selectionEnd
                        selectEdit.selectAll()
                        selectEdit.copy()
                        if (root.selectable && prevStart !== prevEnd)
                            selectEdit.select(prevStart, prevEnd)
                        else
                            selectEdit.deselect()
                        root._copiedRecently = true
                        copiedResetTimer.restart()
                        root.copied()
                    }
                }
            }
        }
    }

    Loader {
        id: interactiveLoader
        objectName: "textInteractiveLoader"
        active: root.selectable || root.copyable
        visible: interactiveLoader.active
        anchors.fill: root
        sourceComponent: interactiveOverlayComponent
    }
}
