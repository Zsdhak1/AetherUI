pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root

    property int orientation: Qt.Horizontal
    property real insetStart: 0
    property real insetEnd: 0
    property bool strong: false
    property int tone: AU.Tone.Neutral
    property real thickness: -1
    property bool fadeEdges: false
    property bool dashed: false
    property real dashLength: 5
    property real dashGap: 4
    property string label: ""
    property int iconName: AU.IconName.None
    property int labelAlignment: Qt.AlignHCenter
    property real labelGap: 10
    property color color: root._toneColor

    readonly property bool _horizontal: root.orientation === Qt.Horizontal
    readonly property real _effThickness: root.thickness > 0 ? root.thickness : AU.Theme.hairline
    readonly property bool _hasLabel: root._horizontal && (root.label.length > 0 || root.iconName !== AU.IconName.None)

    readonly property color _toneColor: {
        switch (root.tone) {
        case AU.Tone.Primary:
            return root.AU.ThemeScope.colors.primary
        case AU.Tone.Info:
            return root.AU.ThemeScope.colors.info
        case AU.Tone.Success:
            return root.AU.ThemeScope.colors.success
        case AU.Tone.Warning:
            return root.AU.ThemeScope.colors.warning
        case AU.Tone.Danger:
            return root.AU.ThemeScope.colors.danger
        case AU.Tone.Neutral:
        default:
            return root.strong
                ? root.AU.ThemeScope.colors.outline
                : root.AU.ThemeScope.colors.outlineVariant
        }
    }

    readonly property color _labelColor: root.tone === AU.Tone.Neutral
        ? (root.strong ? root.AU.ThemeScope.colors.onSurface : root.AU.ThemeScope.colors.onSurfaceVariant)
        : root.color

    implicitWidth: root._horizontal
        ? (root._hasLabel
            ? Math.max(120, Math.ceil(labelLoader.implicitWidth + root.insetStart + root.insetEnd))
            : 120)
        : root._effThickness
    implicitHeight: root._horizontal
        ? (root._hasLabel
            ? Math.max(root._effThickness, Math.ceil(labelLoader.implicitHeight))
            : root._effThickness)
        : 24

    component LineSegment: Item {
        id: seg

        required property bool fadeStart
        required property bool fadeEnd

        Rectangle {
            id: solidRect
            anchors.fill: seg
            visible: !root.fadeEdges && !root.dashed
            color: root.color

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 150 }
            }
        }

        Loader {
            id: fadeLoader
            active: seg.visible && root.fadeEdges && !root.dashed && seg.width > 0 && seg.height > 0
            anchors.fill: seg
            sourceComponent: Component {
                Rectangle {
                    gradient: Gradient {
                        orientation: root._horizontal ? Gradient.Horizontal : Gradient.Vertical
                        GradientStop {
                            position: 0.0
                            color: seg.fadeStart
                                ? AU.Theme.withAlpha(root.color, 0.0)
                                : root.color
                        }
                        GradientStop {
                            position: 0.18
                            color: root.color
                        }
                        GradientStop {
                            position: 0.82
                            color: root.color
                        }
                        GradientStop {
                            position: 1.0
                            color: seg.fadeEnd
                                ? AU.Theme.withAlpha(root.color, 0.0)
                                : root.color
                        }
                    }
                }
            }
        }

        Loader {
            id: dashLoader
            active: seg.visible && root.dashed && seg.width > 0 && seg.height > 0
            anchors.fill: seg
            sourceComponent: Component {
                Item {
                    id: dashWrap
                    clip: true
                    readonly property real _step: Math.max(2, root.dashLength + root.dashGap)
                    readonly property real _span: root._horizontal ? dashWrap.width : dashWrap.height
                    readonly property int _count: Math.max(0, Math.ceil((dashWrap._span + root.dashGap) / dashWrap._step))

                    Repeater {
                        model: dashWrap._count
                        Rectangle {
                            required property int index
                            x: root._horizontal ? index * dashWrap._step : 0
                            y: root._horizontal ? 0 : index * dashWrap._step
                            width: root._horizontal ? root.dashLength : root._effThickness
                            height: root._horizontal ? root._effThickness : root.dashLength
                            radius: Math.min(root._effThickness, root.dashLength) >= 2 ? root._effThickness * 0.5 : 0
                            color: root.color
                        }
                    }
                }
            }
        }
    }

    LineSegment {
        id: plainSeg
        visible: !root._hasLabel
        fadeStart: true
        fadeEnd: true
        x: root._horizontal ? root.insetStart : Math.round((root.width - root._effThickness) * 0.5)
        y: root._horizontal ? Math.round((root.height - root._effThickness) * 0.5) : root.insetStart
        width: root._horizontal
            ? Math.max(0, root.width - root.insetStart - root.insetEnd)
            : root._effThickness
        height: root._horizontal
            ? root._effThickness
            : Math.max(0, root.height - root.insetStart - root.insetEnd)
    }

    Loader {
        id: labelLoader
        active: root._hasLabel
        visible: root._hasLabel
        x: root.insetStart
        y: 0
        width: Math.max(0, root.width - root.insetStart - root.insetEnd)
        height: root.height

        sourceComponent: Component {
            RowLayout {
                id: labelRow
                spacing: root.labelGap

                LineSegment {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: root._effThickness
                    Layout.fillWidth: root.labelAlignment !== Qt.AlignLeft
                    Layout.preferredWidth: root.labelAlignment === Qt.AlignLeft ? 16 : 24
                    fadeStart: true
                    fadeEnd: false
                }

                RowLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 6

                    AU.Icon {
                        visible: root.iconName !== AU.IconName.None
                        Layout.alignment: Qt.AlignVCenter
                        name: root.iconName
                        size: 14
                        color: root._labelColor
                    }

                    AU.Text {
                        visible: root.label.length > 0
                        Layout.alignment: Qt.AlignVCenter
                        text: root.label
                        typescale: "labelSmall"
                        color: root._labelColor
                    }
                }

                LineSegment {
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: root._effThickness
                    Layout.fillWidth: root.labelAlignment !== Qt.AlignRight
                    Layout.preferredWidth: root.labelAlignment === Qt.AlignRight ? 16 : 24
                    fadeStart: false
                    fadeEnd: true
                }
            }
        }
    }
}
