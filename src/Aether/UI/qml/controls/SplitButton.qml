pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

Item {
    id: splitRoot
    objectName: "splitButton"

    property string text: ""
    property int iconName: AU.IconName.None
    property int variant: AU.ButtonVariant.Filled
    property int tone: AU.Tone.Primary
    property int controlSize: AU.ControlSize.Standard
    property bool loading: false
    property real cornerRadius: -1
    property bool pill: true
    property int iconSize: -1
    property AU.Menu menu: null

    default property alias menuData: internalMenu.contentData

    readonly property bool springRunning: pressSpring.running
        || scaleSpring.running
        || chevronSpring.running

    signal clicked()
    signal menuOpened()

    readonly property AU.Menu _effectiveMenu: splitRoot.menu !== null ? splitRoot.menu : internalMenu
    readonly property bool _menuVisible: splitRoot._effectiveMenu !== null && splitRoot._effectiveMenu.visible

    readonly property int _targetHeight: splitRoot.controlSize === AU.ControlSize.Small
        ? splitRoot.AU.ThemeScope.metrics.smallControlHeight
        : (splitRoot.controlSize === AU.ControlSize.Large
            ? splitRoot.AU.ThemeScope.metrics.controlHeight + 6
            : splitRoot.AU.ThemeScope.metrics.controlHeight)

    readonly property int _hPadding: splitRoot.controlSize === AU.ControlSize.Small
        ? Math.max(8, Math.round(splitRoot.AU.ThemeScope.metrics.formPaddingH * 0.85))
        : (splitRoot.controlSize === AU.ControlSize.Large
            ? splitRoot.AU.ThemeScope.metrics.formPaddingH + 5
            : splitRoot.AU.ThemeScope.metrics.formPaddingH + 1)

    readonly property int _dropdownWidth: splitRoot.controlSize === AU.ControlSize.Small
        ? Math.max(24, Math.round(splitRoot._targetHeight * 0.88))
        : (splitRoot.controlSize === AU.ControlSize.Large
            ? Math.max(32, Math.round(splitRoot._targetHeight * 0.84))
            : Math.max(28, Math.round(splitRoot._targetHeight * 0.86)))

    readonly property int _iconSize: splitRoot.iconSize > 0
        ? splitRoot.iconSize
        : (splitRoot.controlSize === AU.ControlSize.Small
            ? Math.max(14, splitRoot.AU.ThemeScope.metrics.iconSizeButton - 2)
            : (splitRoot.controlSize === AU.ControlSize.Large
                ? splitRoot.AU.ThemeScope.metrics.iconSizeButton + 2
                : splitRoot.AU.ThemeScope.metrics.iconSizeButton))

    readonly property bool _primaryPressed: primaryBtn.down && splitRoot.enabled && !splitRoot.loading
    readonly property bool _dropdownPressed: dropdownBtn.down && splitRoot.enabled && !splitRoot.loading
    readonly property bool _anyPressed: splitRoot._primaryPressed || splitRoot._dropdownPressed
    readonly property bool _anyHovered: (primaryBtn.hovered || dropdownBtn.hovered) && splitRoot.enabled && !splitRoot.loading

    readonly property color _toneBase: splitRoot.tone === AU.Tone.Info
        ? splitRoot.AU.ThemeScope.colors.info
        : (splitRoot.tone === AU.Tone.Success ? splitRoot.AU.ThemeScope.colors.success
        : (splitRoot.tone === AU.Tone.Warning ? splitRoot.AU.ThemeScope.colors.warning
        : (splitRoot.tone === AU.Tone.Danger ? splitRoot.AU.ThemeScope.colors.danger
        : (splitRoot.tone === AU.Tone.Neutral ? splitRoot.AU.ThemeScope.colors.inverseSurface
        : splitRoot.AU.ThemeScope.colors.primary))))

    readonly property color _toneOnBase: splitRoot.tone === AU.Tone.Info
        ? splitRoot.AU.ThemeScope.colors.onInfo
        : (splitRoot.tone === AU.Tone.Success ? splitRoot.AU.ThemeScope.colors.onSuccess
        : (splitRoot.tone === AU.Tone.Warning ? splitRoot.AU.ThemeScope.colors.onWarning
        : (splitRoot.tone === AU.Tone.Danger ? splitRoot.AU.ThemeScope.colors.onDanger
        : (splitRoot.tone === AU.Tone.Neutral ? splitRoot.AU.ThemeScope.colors.inverseOnSurface
        : splitRoot.AU.ThemeScope.colors.onPrimary))))

    readonly property color _toneContainer: splitRoot.tone === AU.Tone.Info
        ? splitRoot.AU.ThemeScope.colors.infoContainer
        : (splitRoot.tone === AU.Tone.Success ? splitRoot.AU.ThemeScope.colors.successContainer
        : (splitRoot.tone === AU.Tone.Warning ? splitRoot.AU.ThemeScope.colors.warningContainer
        : (splitRoot.tone === AU.Tone.Danger ? splitRoot.AU.ThemeScope.colors.dangerContainer
        : (splitRoot.tone === AU.Tone.Neutral ? splitRoot.AU.ThemeScope.colors.surfaceContainerHigh
        : splitRoot.AU.ThemeScope.colors.secondaryContainer))))

    readonly property color _toneOnContainer: splitRoot.tone === AU.Tone.Info
        ? splitRoot.AU.ThemeScope.colors.onInfoContainer
        : (splitRoot.tone === AU.Tone.Success ? splitRoot.AU.ThemeScope.colors.onSuccessContainer
        : (splitRoot.tone === AU.Tone.Warning ? splitRoot.AU.ThemeScope.colors.onWarningContainer
        : (splitRoot.tone === AU.Tone.Danger ? splitRoot.AU.ThemeScope.colors.onDangerContainer
        : (splitRoot.tone === AU.Tone.Neutral ? splitRoot.AU.ThemeScope.colors.onSurface
        : splitRoot.AU.ThemeScope.colors.onSecondaryContainer))))

    readonly property color _toneTextFg: splitRoot.tone === AU.Tone.Neutral
        ? splitRoot.AU.ThemeScope.colors.onSurface
        : splitRoot._toneBase

    readonly property color _bgColor: !splitRoot.enabled
        ? ((splitRoot.variant === AU.ButtonVariant.Outlined || splitRoot.variant === AU.ButtonVariant.Text)
            ? "transparent"
            : splitRoot.AU.ThemeScope.colors.surfaceContainerHighest)
        : (splitRoot.variant === AU.ButtonVariant.Filled ? splitRoot._toneBase
        : (splitRoot.variant === AU.ButtonVariant.Tonal ? splitRoot._toneContainer
        : (splitRoot.variant === AU.ButtonVariant.Elevated ? splitRoot.AU.ThemeScope.colors.surfaceContainerLow
        : "transparent")))

    readonly property color _fgColor: !splitRoot.enabled
        ? splitRoot.AU.ThemeScope.colors.onSurfaceVariant
        : (splitRoot.variant === AU.ButtonVariant.Filled ? splitRoot._toneOnBase
        : (splitRoot.variant === AU.ButtonVariant.Tonal ? splitRoot._toneOnContainer
        : splitRoot._toneTextFg))

    readonly property color _borderColor: splitRoot.variant !== AU.ButtonVariant.Outlined
        ? "transparent"
        : (!splitRoot.enabled
            ? splitRoot.AU.ThemeScope.colors.outlineVariant
            : (splitRoot._anyHovered || splitRoot._anyPressed
                ? (splitRoot.tone === AU.Tone.Neutral ? splitRoot.AU.ThemeScope.colors.onSurfaceVariant : splitRoot._toneBase)
                : (splitRoot.tone === AU.Tone.Neutral ? splitRoot.AU.ThemeScope.colors.outline : splitRoot._toneBase)))

    readonly property color _dividerColor: !splitRoot.enabled
        ? splitRoot.AU.ThemeScope.colors.outlineVariant
        : (splitRoot.variant === AU.ButtonVariant.Filled
            ? Qt.rgba(splitRoot._toneOnBase.r, splitRoot._toneOnBase.g, splitRoot._toneOnBase.b, 0.24)
            : (splitRoot.variant === AU.ButtonVariant.Outlined
                ? splitRoot._borderColor
                : Qt.rgba(splitRoot._fgColor.r, splitRoot._fgColor.g, splitRoot._fgColor.b, 0.22)))

    readonly property real _effectiveHeight: splitRoot.height > 0 ? splitRoot.height : splitRoot._targetHeight
    readonly property real _rawOuterRadius: splitRoot.cornerRadius >= 0
        ? splitRoot.cornerRadius
        : (splitRoot.pill ? (splitRoot._effectiveHeight * 0.5) : splitRoot.AU.ThemeScope.metrics.radiusSm)
    readonly property real _restOuterRadius: Math.min(splitRoot._rawOuterRadius, splitRoot._effectiveHeight * 0.5)
    readonly property real _restInnerRadius: 4.0
    readonly property real _pressedOuterRadius: Math.max(4.0, Math.min(splitRoot._restOuterRadius - 3.0, splitRoot._restOuterRadius * 0.65))
    readonly property real _pressedInnerRadius: 2.0

    readonly property real _pressP: AU.Theme.reduceMotion
        ? (splitRoot._anyPressed ? 1.0 : 0.0)
        : Math.max(0.0, Math.min(1.2, pressSpring.value))
    readonly property real _outerRadius: Math.max(2.0,
        splitRoot._restOuterRadius + (splitRoot._pressedOuterRadius - splitRoot._restOuterRadius) * splitRoot._pressP)
    readonly property real _innerRadius: Math.max(1.5,
        splitRoot._restInnerRadius + (splitRoot._pressedInnerRadius - splitRoot._restInnerRadius) * splitRoot._pressP)

    AU.SpringBehavior {
        id: pressSpring
        preset: "custom"
        stiffness: splitRoot._anyPressed ? 11000.0 : 950.0
        dampingRatio: splitRoot._anyPressed ? 1.0 : 0.66
        targetValue: splitRoot._anyPressed ? 1.0 : 0.0
    }

    AU.SpringBehavior {
        id: scaleSpring
        preset: "custom"
        stiffness: splitRoot._anyPressed ? 11000.0 : (splitRoot._anyHovered ? 1100.0 : 950.0)
        dampingRatio: splitRoot._anyPressed ? 1.0 : (splitRoot._anyHovered ? 0.72 : 0.62)
        targetValue: splitRoot._anyPressed ? 0.96 : (splitRoot._anyHovered ? 1.015 : 1.0)
    }

    AU.SpringBehavior {
        id: chevronSpring
        preset: "custom"
        stiffness: 620.0
        dampingRatio: 0.68
        targetValue: splitRoot._menuVisible ? 180.0 : 0.0
    }

    AU.Menu {
        id: internalMenu
        objectName: "splitButtonMenu"
    }

    implicitWidth: primaryBtn.implicitWidth + dividerRect.width + dropdownBtn.implicitWidth + 2
    implicitHeight: splitRoot._targetHeight

    Item {
        id: visualContainer
        anchors.fill: splitRoot
        scale: AU.Theme.reduceMotion
            ? (splitRoot._anyPressed ? 0.96 : 1.0)
            : scaleSpring.value

        AU.ElevationShadow {
            anchors.fill: outerSurface
            elevation: !splitRoot.enabled ? 0
                : (splitRoot.variant === AU.ButtonVariant.Elevated
                    ? (splitRoot._anyPressed ? 0 : (splitRoot._anyHovered ? 2 : 1))
                    : (splitRoot.variant === AU.ButtonVariant.Filled
                        ? (splitRoot._anyHovered && !splitRoot._anyPressed ? 1 : 0)
                        : 0))
            radius: splitRoot._outerRadius
        }

        Rectangle {
            id: outerSurface
            anchors.fill: visualContainer
            radius: splitRoot._outerRadius
            color: splitRoot._bgColor
            border.width: splitRoot.variant === AU.ButtonVariant.Outlined ? AU.Theme.hairline : 0
            border.color: splitRoot._borderColor
            antialiasing: true
        }

        RowLayout {
            id: splitRow
            anchors.fill: visualContainer
            spacing: 0

            T.AbstractButton {
                id: primaryBtn
                objectName: "splitButtonPrimary"
                Layout.fillWidth: true
                Layout.fillHeight: true
                enabled: splitRoot.enabled
                hoverEnabled: true
                activeFocusOnTab: true
                focusPolicy: Qt.TabFocus
                leftPadding: splitRoot._hPadding
                rightPadding: splitRoot._hPadding
                topPadding: 0
                bottomPadding: 0
                implicitWidth: Math.max(splitRoot._targetHeight, primaryRow.implicitWidth + leftPadding + rightPadding)
                implicitHeight: splitRoot._targetHeight

                onClicked: {
                    if (!splitRoot.loading)
                        splitRoot.clicked()
                }

                Keys.onSpacePressed: (event) => {
                    if (splitRoot.loading)
                        event.accepted = true
                }
                Keys.onReturnPressed: (event) => {
                    if (splitRoot.loading)
                        event.accepted = true
                }
                Keys.onEnterPressed: (event) => {
                    if (splitRoot.loading)
                        event.accepted = true
                }

                HoverHandler {
                    cursorShape: (splitRoot.enabled && !splitRoot.loading) ? Qt.PointingHandCursor : Qt.ArrowCursor
                }

                background: Rectangle {
                    id: primaryBg
                    topLeftRadius: splitRoot._outerRadius
                    bottomLeftRadius: splitRoot._outerRadius
                    topRightRadius: splitRoot._primaryPressed ? splitRoot._innerRadius : 0
                    bottomRightRadius: splitRoot._primaryPressed ? splitRoot._innerRadius : 0
                    color: "transparent"
                    antialiasing: true

                    Rectangle {
                        anchors.fill: primaryBg
                        topLeftRadius: primaryBg.topLeftRadius
                        bottomLeftRadius: primaryBg.bottomLeftRadius
                        topRightRadius: primaryBg.topRightRadius
                        bottomRightRadius: primaryBg.bottomRightRadius
                        visible: splitRoot.enabled && !splitRoot.loading
                        color: splitRoot._fgColor
                        opacity: splitRoot._primaryPressed ? 0.0 : (primaryBtn.hovered ? (splitRoot.variant === AU.ButtonVariant.Filled ? 0.10 : 0.08) : 0.0)
                    }

                    Rectangle {
                        anchors.fill: primaryBg
                        topLeftRadius: primaryBg.topLeftRadius
                        bottomLeftRadius: primaryBg.bottomLeftRadius
                        topRightRadius: primaryBg.topRightRadius
                        bottomRightRadius: primaryBg.bottomRightRadius
                        color: splitRoot.AU.ThemeScope.colors.scrim
                        opacity: splitRoot._primaryPressed
                            ? ((splitRoot.variant === AU.ButtonVariant.Outlined || splitRoot.variant === AU.ButtonVariant.Text) ? 0.12 : 0.18)
                            : 0.0
                    }

                    AU.FocusRing {
                        active: primaryBtn.visualFocus
                        tone: splitRoot.tone === AU.Tone.Danger ? AU.Tone.Danger : AU.Tone.Primary
                        targetRadius: splitRoot._outerRadius
                    }
                }

                contentItem: Item {
                    id: primaryContentHost
                    implicitWidth: primaryRow.implicitWidth
                    implicitHeight: primaryRow.implicitHeight

                    RowLayout {
                        id: primaryRow
                        width: Math.min(primaryRow.implicitWidth, Math.max(0.0, primaryContentHost.width))
                        anchors.centerIn: primaryContentHost
                        spacing: 6
                        opacity: splitRoot.loading ? 0.0 : (splitRoot._primaryPressed ? 0.82 : 1.0)

                        AU.Icon {
                            visible: splitRoot.iconName !== AU.IconName.None
                            Layout.alignment: Qt.AlignVCenter
                            name: splitRoot.iconName
                            size: splitRoot._iconSize
                            color: splitRoot._fgColor
                        }

                        AU.Text {
                            visible: splitRoot.text.length > 0
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignVCenter
                            text: splitRoot.text
                            typescale: splitRoot.controlSize === AU.ControlSize.Small ? "labelMedium" : "labelLarge"
                            color: splitRoot._fgColor
                            elide: Text.ElideRight
                        }
                    }

                    AU.BusyIndicator {
                        anchors.centerIn: primaryContentHost
                        visible: splitRoot.loading
                        running: splitRoot.loading
                        indicatorColor: splitRoot._fgColor
                        indicatorSize: splitRoot.controlSize === AU.ControlSize.Small ? 14 : (splitRoot.controlSize === AU.ControlSize.Large ? 18 : 16)
                    }
                }
            }

            Rectangle {
                id: dividerRect
                objectName: "splitButtonDivider"
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: AU.Theme.hairline
                Layout.preferredHeight: splitRoot.variant === AU.ButtonVariant.Outlined
                    ? splitRoot._effectiveHeight
                    : Math.round(splitRoot._effectiveHeight * 0.54)
                color: splitRoot._dividerColor
            }

            T.AbstractButton {
                id: dropdownBtn
                objectName: "splitButtonDropdown"
                Layout.preferredWidth: splitRoot._dropdownWidth
                Layout.fillHeight: true
                enabled: splitRoot.enabled
                hoverEnabled: true
                activeFocusOnTab: true
                focusPolicy: Qt.TabFocus
                padding: 0
                implicitWidth: splitRoot._dropdownWidth
                implicitHeight: splitRoot._targetHeight

                onClicked: {
                    if (splitRoot.loading)
                        return
                    const targetMenu = splitRoot._effectiveMenu
                    if (!targetMenu)
                        return
                    if (targetMenu.visible) {
                        targetMenu.close()
                    } else {
                        targetMenu.popupFrom(splitRoot)
                        splitRoot.menuOpened()
                    }
                }

                Keys.onSpacePressed: (event) => {
                    if (splitRoot.loading)
                        event.accepted = true
                }
                Keys.onReturnPressed: (event) => {
                    if (splitRoot.loading)
                        event.accepted = true
                }
                Keys.onEnterPressed: (event) => {
                    if (splitRoot.loading)
                        event.accepted = true
                }

                HoverHandler {
                    cursorShape: (splitRoot.enabled && !splitRoot.loading) ? Qt.PointingHandCursor : Qt.ArrowCursor
                }

                background: Rectangle {
                    id: dropdownBg
                    topLeftRadius: splitRoot._dropdownPressed ? splitRoot._innerRadius : 0
                    bottomLeftRadius: splitRoot._dropdownPressed ? splitRoot._innerRadius : 0
                    topRightRadius: splitRoot._outerRadius
                    bottomRightRadius: splitRoot._outerRadius
                    color: "transparent"
                    antialiasing: true

                    Rectangle {
                        anchors.fill: dropdownBg
                        topLeftRadius: dropdownBg.topLeftRadius
                        bottomLeftRadius: dropdownBg.bottomLeftRadius
                        topRightRadius: dropdownBg.topRightRadius
                        bottomRightRadius: dropdownBg.bottomRightRadius
                        visible: splitRoot.enabled && !splitRoot.loading
                        color: splitRoot._fgColor
                        opacity: splitRoot._dropdownPressed ? 0.0 : ((dropdownBtn.hovered || splitRoot._menuVisible) ? (splitRoot.variant === AU.ButtonVariant.Filled ? 0.10 : 0.08) : 0.0)
                    }

                    Rectangle {
                        anchors.fill: dropdownBg
                        topLeftRadius: dropdownBg.topLeftRadius
                        bottomLeftRadius: dropdownBg.bottomLeftRadius
                        topRightRadius: dropdownBg.topRightRadius
                        bottomRightRadius: dropdownBg.bottomRightRadius
                        color: splitRoot.AU.ThemeScope.colors.scrim
                        opacity: splitRoot._dropdownPressed
                            ? ((splitRoot.variant === AU.ButtonVariant.Outlined || splitRoot.variant === AU.ButtonVariant.Text) ? 0.12 : 0.18)
                            : 0.0
                    }

                    AU.FocusRing {
                        active: dropdownBtn.visualFocus
                        tone: splitRoot.tone === AU.Tone.Danger ? AU.Tone.Danger : AU.Tone.Primary
                        targetRadius: splitRoot._outerRadius
                    }
                }

                contentItem: Item {
                    AU.Icon {
                        id: chevronIcon
                        objectName: "splitButtonChevron"
                        anchors.centerIn: parent
                        name: AU.IconName.ExpandMore
                        size: splitRoot._iconSize
                        color: splitRoot._fgColor
                        rotation: AU.Theme.reduceMotion
                            ? (splitRoot._menuVisible ? 180.0 : 0.0)
                            : chevronSpring.value
                        opacity: splitRoot.loading ? 0.45 : (splitRoot._dropdownPressed ? 0.80 : 1.0)
                    }
                }
            }
        }
    }
}
