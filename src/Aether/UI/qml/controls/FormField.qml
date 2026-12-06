pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Aether.UI as AU

Item {
    id: root

    property string label: ""
    property string helperText: ""
    property string errorText: ""
    property string warningText: ""
    property string successText: ""
    property bool requiredField: false
    property bool optionalField: false
    property int labelIcon: AU.IconName.None
    property string trailingMeta: ""
    property int orientation: Qt.Vertical
    property int labelWidth: 136
    property bool reserveFooterSpace: false
    property bool shakeOnError: true

    default property alias contentData: controlHost.data

    readonly property bool hasError: root.errorText.length > 0
    readonly property bool hasWarning: !root.hasError && root.warningText.length > 0
    readonly property bool hasSuccess: !root.hasError && !root.hasWarning && root.successText.length > 0
    readonly property int _statusKind: root.hasError ? 3 : (root.hasWarning ? 2 : (root.hasSuccess ? 1 : 0))
    readonly property string _footerText: root.hasError
        ? root.errorText
        : (root.hasWarning ? root.warningText : (root.hasSuccess ? root.successText : root.helperText))
    readonly property bool _hasFooter: root._footerText.length > 0
    readonly property int _statusIconName: root.hasError
        ? AU.IconName.Error
        : (root.hasWarning ? AU.IconName.Warning : (root.hasSuccess ? AU.IconName.CheckCircle : AU.IconName.None))
    readonly property color _statusColor: {
        if (root.hasError)
            return root.AU.ThemeScope.colors.danger
        if (root.hasWarning)
            return root.AU.ThemeScope.colors.warning
        if (root.hasSuccess)
            return root.AU.ThemeScope.colors.success
        return root.AU.ThemeScope.colors.onSurfaceVariant
    }
    readonly property bool _isHorizontal: root.orientation === Qt.Horizontal

    property real _shakeX: 0.0
    property bool _initialized: false
    readonly property bool springRunning: statusSpring.running || shakeAnim.running

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            root._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    AU.SpringBehavior {
        id: statusSpring
        preset: "custom"
        stiffness: 820.0
        dampingRatio: 0.52
        targetValue: 1.0
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: root; property: "_shakeX"; to: -7; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "_shakeX"; to: 6; duration: 56; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "_shakeX"; to: -4; duration: 52; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "_shakeX"; to: 2; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: root; property: "_shakeX"; to: 0; duration: 46; easing.type: Easing.OutQuad }
    }

    transform: Translate {
        x: root._shakeX
    }

    Component.onCompleted: root._initialized = true

    on_StatusKindChanged: {
        if (root._initialized && !AU.Theme.reduceMotion && root._statusKind > 0) {
            statusSpring.snapTo(0.45)
            statusSpring.solver.target = 1.0
            if (root._statusKind === 3 && root.shakeOnError) {
                root.shake()
            }
        }
    }

    implicitWidth: layoutGrid.implicitWidth
    implicitHeight: layoutGrid.implicitHeight

    GridLayout {
        id: layoutGrid
        anchors.fill: root
        columns: root._isHorizontal ? 2 : 1
        columnSpacing: 12
        rowSpacing: 5

        RowLayout {
            id: headerRow
            objectName: "formFieldHeader"
            Layout.fillWidth: !root._isHorizontal
            Layout.preferredWidth: root._isHorizontal ? root.labelWidth : -1
            Layout.minimumWidth: root._isHorizontal ? root.labelWidth : 0
            Layout.alignment: root._isHorizontal ? Qt.AlignVCenter : Qt.AlignLeft
            visible: root.label.length > 0 || root.trailingMeta.length > 0 || root.labelIcon !== AU.IconName.None
            spacing: 4

            AU.Icon {
                id: labelIconItem
                visible: root.labelIcon !== AU.IconName.None
                name: root.labelIcon
                size: 14
                color: (root.hasError || root.hasWarning)
                    ? root._statusColor
                    : root.AU.ThemeScope.colors.onSurfaceVariant
                Layout.alignment: Qt.AlignVCenter
            }

            AU.Text {
                id: labelTxt
                objectName: "formFieldLabel"
                visible: root.label.length > 0
                text: root.label
                typescale: "labelMedium"
                color: {
                    if (root.hasError)
                        return root.AU.ThemeScope.colors.danger
                    if (root.hasWarning)
                        return root.AU.ThemeScope.colors.warning
                    return root.AU.ThemeScope.colors.onSurface
                }
                elide: root._isHorizontal ? Text.ElideRight : Text.ElideNone
                Layout.fillWidth: root._isHorizontal && root.trailingMeta.length === 0 && !root.requiredField && !root.optionalField
                Layout.alignment: Qt.AlignVCenter

                Behavior on color {
                    enabled: !AU.Theme.reduceMotion
                    ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
                }
            }

            AU.Text {
                id: requiredMark
                objectName: "formFieldRequired"
                visible: root.label.length > 0 && root.requiredField
                text: "*"
                typescale: "labelMedium"
                color: root.AU.ThemeScope.colors.danger
                Layout.alignment: Qt.AlignVCenter
            }

            AU.Text {
                id: optionalMark
                objectName: "formFieldOptional"
                visible: root.label.length > 0 && !root.requiredField && root.optionalField
                text: "Optional"
                typescale: "labelSmall"
                color: root.AU.ThemeScope.colors.onSurfaceVariant
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                Layout.fillWidth: true
            }

            AU.Text {
                id: metaTxt
                objectName: "formFieldMeta"
                visible: root.trailingMeta.length > 0
                text: root.trailingMeta
                typescale: "labelSmall"
                tabularNumbers: true
                color: root.AU.ThemeScope.colors.onSurfaceVariant
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Item {
            id: controlHost
            objectName: "formFieldControlHost"
            Layout.fillWidth: true
            implicitWidth: controlHost.childrenRect.width
            implicitHeight: controlHost.childrenRect.height
        }

        Item {
            visible: root._isHorizontal && footerRow.visible
            Layout.preferredWidth: root.labelWidth
            Layout.minimumWidth: root.labelWidth
            Layout.preferredHeight: 1
        }

        RowLayout {
            id: footerRow
            objectName: "formFieldFooter"
            Layout.fillWidth: true
            visible: root._hasFooter || root.reserveFooterSpace
            Layout.minimumHeight: root.reserveFooterSpace ? 18 : 0
            spacing: 5

            AU.Icon {
                id: statusIcon
                objectName: "formFieldStatusIcon"
                visible: root._statusIconName !== AU.IconName.None
                name: root._statusIconName
                size: 14
                color: root._statusColor
                scale: Math.max(0.0, statusSpring.value)
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: 2
            }

            AU.Text {
                id: footerTxt
                objectName: "formFieldFooterText"
                Layout.fillWidth: true
                text: root._footerText
                typescale: "bodySmall"
                color: root._statusColor
                wrapMode: Text.WordWrap
                opacity: root._hasFooter ? Math.max(0.0, Math.min(1.0, statusSpring.value)) : 0.0
                transform: Translate {
                    y: (1.0 - Math.min(1.0, statusSpring.value)) * 4.0
                }
            }
        }
    }
}
