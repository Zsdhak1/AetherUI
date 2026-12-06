pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Aether.UI as AU

T.Control {
    id: control

    property int mode: AU.PickerMode.DateTime
    property int controlSize: AU.ControlSize.Standard
    property bool invalid: false
    property bool pill: false
    property bool clearable: false
    property bool morphEnabled: true
    property bool showSeconds: false
    property bool use24Hour: true
    property int minuteStep: 1
    property int firstDayOfWeek: 1
    property int minYear: 1970
    property int maxYear: 2099
    property string placeholderText: ""

    property bool hasValue: true
    property int year: 2026
    property int month: 12
    property int day: 4
    property int hour: 14
    property int minute: 30
    property int second: 0

    property int _viewYear: 2026
    property int _viewMonth: 12
    property int _calendarView: 0
    property int _todayYear: 2026
    property int _todayMonth: 12
    property int _todayDay: 4

    property real _shakeX: 0.0
    property bool _popupLoaded: false
    property real _popupMorphTarget: 0.0
    property bool _openAbove: false
    property bool _alignRight: false
    property bool _hadSelectedDay: false
    property bool _hadTimePillInit: false

    property int _hoveredDayIdx: -1
    property real _dayHoverTargetX: 0.0
    property real _dayHoverTargetY: 0.0
    property bool _dayDragging: false
    property real _dayDragX: 0.0
    property real _dayDragY: 0.0
    property int _dayDragCandidateIdx: -1

    property int _hoveredMonthIdx: -1
    property real _monthHoverTargetX: 0.0
    property real _monthHoverTargetY: 0.0
    property bool _monthDragging: false

    property int _hoveredHourRow: -1
    property real _hourHoverTargetY: 0.0
    property bool _hourDragging: false
    property real _hourDragY: 0.0
    property real _hourPointerY: 0.0

    property int _hoveredMinuteRow: -1
    property real _minuteHoverTargetY: 0.0
    property bool _minuteDragging: false
    property real _minuteDragY: 0.0
    property real _minutePointerY: 0.0

    property int _hoveredSecondRow: -1
    property real _secondHoverTargetY: 0.0
    property bool _secondDragging: false
    property real _secondDragY: 0.0
    property real _secondPointerY: 0.0

    property int _hoveredAmPmIdx: -1
    property real _amPmHoverTargetY: 0.0
    property bool _amPmDragging: false
    property real _amPmDragY: 0.0

    on_HoveredDayIdxChanged: {
        if (control._hoveredDayIdx >= 0) {
            control._dayHoverTargetX = (control._hoveredDayIdx % 7) * 34.0
            control._dayHoverTargetY = Math.floor(control._hoveredDayIdx / 7) * 34.0
        }
    }
    on_HoveredMonthIdxChanged: {
        if (control._hoveredMonthIdx >= 0) {
            control._monthHoverTargetX = (control._hoveredMonthIdx % 3) * 80.0
            control._monthHoverTargetY = Math.floor(control._hoveredMonthIdx / 3) * 50.0
        }
    }
    on_HoveredHourRowChanged: {
        if (control._hoveredHourRow >= 0)
            control._hourHoverTargetY = control._hoveredHourRow * 28.0
    }
    on_HoveredMinuteRowChanged: {
        if (control._hoveredMinuteRow >= 0)
            control._minuteHoverTargetY = control._hoveredMinuteRow * 28.0
    }
    on_HoveredSecondRowChanged: {
        if (control._hoveredSecondRow >= 0)
            control._secondHoverTargetY = control._hoveredSecondRow * 28.0
    }
    on_HoveredAmPmIdxChanged: {
        if (control._hoveredAmPmIdx >= 0)
            control._amPmHoverTargetY = control._hoveredAmPmIdx * 31.0
    }

    signal accepted()
    signal cleared()

    readonly property int _step: Math.max(1, Math.min(30, control.minuteStep))
    readonly property int _minuteRowCount: Math.ceil(60 / control._step)
    readonly property int _hourRowCount: control.use24Hour ? 24 : 12
    readonly property int _selectedHourRow: control.use24Hour
        ? Math.max(0, Math.min(23, control.hour))
        : ((control.hour % 12 + 12) % 12)
    readonly property int _selectedMinuteRow: Math.max(0, Math.min(control._minuteRowCount - 1, Math.floor(control.minute / control._step)))
    readonly property int _selectedSecondRow: Math.max(0, Math.min(59, control.second))
    readonly property int _selectedAmPmIdx: control.hour >= 12 ? 1 : 0

    readonly property string _effectivePlaceholder: {
        if (control.placeholderText.length > 0)
            return control.placeholderText
        if (control.mode === AU.PickerMode.Date)
            return "Select date..."
        if (control.mode === AU.PickerMode.Time)
            return "Select time..."
        return "Select date & time..."
    }

    readonly property string formattedText: {
        if (!control.hasValue)
            return ""
        const dateStr = control._pad4(control.year) + "-" + control._pad2(control.month) + "-" + control._pad2(control.day)
        let timeStr = ""
        if (control.use24Hour) {
            timeStr = control._pad2(control.hour) + ":" + control._pad2(control.minute)
                + (control.showSeconds ? (":" + control._pad2(control.second)) : "")
        } else {
            const h12 = (control.hour % 12 === 0) ? 12 : (control.hour % 12)
            const ampm = control.hour < 12 ? "AM" : "PM"
            timeStr = control._pad2(h12) + ":" + control._pad2(control.minute)
                + (control.showSeconds ? (":" + control._pad2(control.second)) : "")
                + " " + ampm
        }
        if (control.mode === AU.PickerMode.Date)
            return dateStr
        if (control.mode === AU.PickerMode.Time)
            return timeStr
        return dateStr + " " + timeStr
    }

    readonly property alias popup: pickerPopup
    readonly property bool popupOpened: pickerPopup.visible
    readonly property bool _focused: control.activeFocus || pickerPopup.visible
    readonly property bool _showClear: control.clearable && control.enabled && control.hasValue

    readonly property int _targetHeight: {
        if (control.controlSize === AU.ControlSize.Small)
            return control.AU.ThemeScope.metrics.smallControlHeight
        if (control.controlSize === AU.ControlSize.Large)
            return control.AU.ThemeScope.metrics.controlHeight + 6
        return control.AU.ThemeScope.metrics.controlHeight
    }

    readonly property int _iconSize: control.controlSize === AU.ControlSize.Small
        ? 14
        : control.AU.ThemeScope.metrics.iconSizeButton
    readonly property int _clearBtnSize: Math.max(20, control._iconSize + 4)
    readonly property string _textTypescale: control.controlSize === AU.ControlSize.Small
        ? "bodySmall"
        : (control.controlSize === AU.ControlSize.Large ? "bodyLarge" : "bodyMedium")

    readonly property DateTimePopupBody _popupBody: pickerPopup.body
    readonly property real _popupWP: control._popupBody ? control._popupBody.wp : 1.0
    readonly property real _popupHP: control._popupBody ? control._popupBody.hp : 1.0

    readonly property int _leadingOffset: (control._dayOfWeek(control._viewYear, control._viewMonth, 1) - (control.firstDayOfWeek === 0 ? 0 : 1) + 7) % 7
    readonly property int _curDays: control._daysInMonth(control._viewYear, control._viewMonth)
    readonly property int _prevMonth: control._viewMonth === 1 ? 12 : (control._viewMonth - 1)
    readonly property int _prevYear: control._viewMonth === 1 ? (control._viewYear - 1) : control._viewYear
    readonly property int _prevDays: control._daysInMonth(control._prevYear, control._prevMonth)
    readonly property int _nextMonth: control._viewMonth === 12 ? 1 : (control._viewMonth + 1)
    readonly property int _nextYear: control._viewMonth === 12 ? (control._viewYear + 1) : control._viewYear

    readonly property int _selectedCellIndex: {
        if (!control.hasValue)
            return -1
        if (control.year === control._viewYear && control.month === control._viewMonth) {
            const idx = control._leadingOffset + control.day - 1
            return (idx >= 0 && idx < 42) ? idx : -1
        }
        if (control.year === control._prevYear && control.month === control._prevMonth) {
            const idx = control.day - 1 - control._prevDays + control._leadingOffset
            return (idx >= 0 && idx < control._leadingOffset) ? idx : -1
        }
        if (control.year === control._nextYear && control.month === control._nextMonth) {
            const idx = control._leadingOffset + control._curDays + control.day - 1
            return (idx >= control._leadingOffset + control._curDays && idx < 42) ? idx : -1
        }
        return -1
    }

    readonly property real _selectedPillTargetX: control._selectedCellIndex >= 0
        ? ((control._selectedCellIndex % 7) * 34.0)
        : 0.0
    readonly property real _selectedPillTargetY: control._selectedCellIndex >= 0
        ? (Math.floor(control._selectedCellIndex / 7) * 34.0)
        : 0.0

    readonly property bool springRunning: focusExpandSpring.running
        || chevronSpring.running
        || clearSpring.running
        || shakeAnim.running
        || (control._popupBody !== null && control._popupBody.springsRunning)

    function _pad2(n: int): string {
        const c = Math.max(0, n)
        return c < 10 ? ("0" + c) : ("" + c)
    }

    function _pad4(n: int): string {
        const c = Math.max(0, n)
        if (c < 10)
            return "000" + c
        if (c < 100)
            return "00" + c
        if (c < 1000)
            return "0" + c
        return "" + c
    }

    function _isLeapYear(y: int): bool {
        return (y % 4 === 0 && y % 100 !== 0) || (y % 400 === 0)
    }

    function _daysInMonth(y: int, m: int): int {
        if (m === 2)
            return control._isLeapYear(y) ? 29 : 28
        if (m === 4 || m === 6 || m === 9 || m === 11)
            return 30
        return 31
    }

    function _dayOfWeek(y: int, m: int, d: int): int {
        let yy = y
        if (m < 3)
            yy -= 1
        let t = 0
        if (m === 2) t = 3
        else if (m === 3) t = 2
        else if (m === 4) t = 5
        else if (m === 5) t = 0
        else if (m === 6) t = 3
        else if (m === 7) t = 5
        else if (m === 8) t = 1
        else if (m === 9) t = 4
        else if (m === 10) t = 6
        else if (m === 11) t = 2
        else if (m === 12) t = 4
        return (yy + Math.floor(yy / 4) - Math.floor(yy / 100) + Math.floor(yy / 400) + t + d) % 7
    }

    function _cellYear(idx: int): int {
        const offset = idx - control._leadingOffset
        if (offset < 0)
            return control._prevYear
        if (offset >= control._curDays)
            return control._nextYear
        return control._viewYear
    }

    function _cellMonth(idx: int): int {
        const offset = idx - control._leadingOffset
        if (offset < 0)
            return control._prevMonth
        if (offset >= control._curDays)
            return control._nextMonth
        return control._viewMonth
    }

    function _cellDay(idx: int): int {
        const offset = idx - control._leadingOffset
        if (offset < 0)
            return control._prevDays + offset + 1
        if (offset >= control._curDays)
            return offset - control._curDays + 1
        return offset + 1
    }

    function _weekdayLabel(col: int): string {
        const dow = (col + (control.firstDayOfWeek === 0 ? 0 : 1)) % 7
        switch (dow) {
        case 0: return "Su"
        case 1: return "Mo"
        case 2: return "Tu"
        case 3: return "We"
        case 4: return "Th"
        case 5: return "Fr"
        default: return "Sa"
        }
    }

    function _monthShortName(m: int): string {
        switch (m) {
        case 1: return "Jan"
        case 2: return "Feb"
        case 3: return "Mar"
        case 4: return "Apr"
        case 5: return "May"
        case 6: return "Jun"
        case 7: return "Jul"
        case 8: return "Aug"
        case 9: return "Sep"
        case 10: return "Oct"
        case 11: return "Nov"
        default: return "Dec"
        }
    }

    function _stepMonth(delta: int): void {
        const oldY = control._viewYear
        const oldM = control._viewMonth
        let m = control._viewMonth + delta
        let y = control._viewYear
        if (m < 1) {
            m = 12
            y -= 1
        } else if (m > 12) {
            m = 1
            y += 1
        }
        if (y < control.minYear) {
            y = control.minYear
            m = 1
        } else if (y > control.maxYear) {
            y = control.maxYear
            m = 12
        }
        if (y === oldY && m === oldM)
            return
        control._hoveredDayIdx = -1
        control._viewYear = y
        control._viewMonth = m
        if (control._popupBody)
            control._popupBody.stepMonthSprings(delta)
    }

    function _stepYear(delta: int): void {
        const oldY = control._viewYear
        const y = Math.max(control.minYear, Math.min(control.maxYear, control._viewYear + delta))
        if (y === oldY)
            return
        control._hoveredMonthIdx = -1
        control._viewYear = y
        if (control._popupBody)
            control._popupBody.stepYearSprings(delta)
    }

    function _centerTimeLists(): void {
        if (control._popupBody)
            control._popupBody.centerTimeLists()
    }

    function _dayOutOfRange(idx: int): bool {
        if (idx < 0 || idx >= 42)
            return true
        const cy = control._cellYear(idx)
        return cy < control.minYear || cy > control.maxYear
    }

    function _dayIdxAt(mx: real, my: real): int {
        const col = Math.max(0, Math.min(6, Math.floor(mx / 34.0)))
        const row = Math.max(0, Math.min(5, Math.floor(my / 34.0)))
        return row * 7 + col
    }

    function _updateDayHover(idx: int): void {
        const prev = control._hoveredDayIdx
        control._hoveredDayIdx = idx
        if (idx >= 0 && prev < 0 && control._popupBody)
            control._popupBody.snapDayHover(idx)
    }

    function _monthIdxAt(mx: real, my: real): int {
        const col = Math.max(0, Math.min(2, Math.floor(mx / 80.0)))
        const row = Math.max(0, Math.min(3, Math.floor(my / 50.0)))
        return row * 3 + col
    }

    function _updateMonthHover(idx: int): void {
        const prev = control._hoveredMonthIdx
        control._hoveredMonthIdx = idx
        if (idx >= 0 && prev < 0 && control._popupBody)
            control._popupBody.snapMonthHover(idx)
    }

    function _rowAtY(contentYVal: real, originYVal: real, py: real, count: int): int {
        if (count <= 0)
            return 0
        const row = Math.floor((py + contentYVal - originYVal) / 28.0)
        return Math.max(0, Math.min(count - 1, row))
    }

    function _selectHourRow(row: int): void {
        const clampedRow = Math.max(0, Math.min(control._hourRowCount - 1, row))
        let newH = clampedRow
        if (!control.use24Hour) {
            const isPm = control.hour >= 12
            newH = clampedRow + (isPm ? 12 : 0)
        }
        control.setTime(newH, control.minute, control.second)
    }

    function _selectMinuteRow(row: int): void {
        const clampedRow = Math.max(0, Math.min(control._minuteRowCount - 1, row))
        const val = Math.min(59, clampedRow * control._step)
        control.setTime(control.hour, val, control.second)
    }

    function _selectSecondRow(row: int): void {
        const clampedRow = Math.max(0, Math.min(59, row))
        control.setTime(control.hour, control.minute, clampedRow)
    }

    function _resetInteractionStates(): void {
        control._hoveredDayIdx = -1
        control._dayDragging = false
        control._dayDragCandidateIdx = -1
        control._hoveredMonthIdx = -1
        control._monthDragging = false
        control._hoveredHourRow = -1
        control._hourDragging = false
        control._hoveredMinuteRow = -1
        control._minuteDragging = false
        control._hoveredSecondRow = -1
        control._secondDragging = false
        control._hoveredAmPmIdx = -1
        control._amPmDragging = false
        if (control._popupBody)
            control._popupBody.resetPopupSprings()
    }

    function openPopup(): void {
        if (!control.enabled)
            return
        control._popupLoaded = true
        pickerPopup.open()
    }

    function closePopup(): void {
        pickerPopup.close()
    }

    function togglePopup(): void {
        if (pickerPopup.visible)
            control.closePopup()
        else
            control.openPopup()
    }

    function setDate(y: int, m: int, d: int): void {
        const cy = Math.max(control.minYear, Math.min(control.maxYear, y))
        const cm = Math.max(1, Math.min(12, m))
        const maxD = control._daysInMonth(cy, cm)
        const cd = Math.max(1, Math.min(maxD, d))
        control.year = cy
        control.month = cm
        control.day = cd
        control.hasValue = true
        control._viewYear = cy
        control._viewMonth = cm
    }

    function setTime(h: int, min: int, sec: int): void {
        control.hour = Math.max(0, Math.min(23, h))
        control.minute = Math.max(0, Math.min(59, min))
        control.second = Math.max(0, Math.min(59, sec))
        control.hasValue = true
    }

    function setNow(): void {
        const now = new Date()
        control.setDate(now.getFullYear(), now.getMonth() + 1, now.getDate())
        control.setTime(now.getHours(), now.getMinutes(), now.getSeconds())
    }

    function clear(): void {
        control.hasValue = false
        control.cleared()
    }

    function shake(): void {
        if (AU.Theme.reduceMotion) {
            shakeAnim.stop()
            control._shakeX = 0.0
            return
        }
        shakeAnim.restart()
    }

    Component.onCompleted: {
        const now = new Date()
        control._todayYear = now.getFullYear()
        control._todayMonth = now.getMonth() + 1
        control._todayDay = now.getDate()
        control._viewYear = Math.max(control.minYear, Math.min(control.maxYear, control.year))
        control._viewMonth = Math.max(1, Math.min(12, control.month))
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

    AU.SpringBehavior {
        id: chevronSpring
        preset: "custom"
        stiffness: 560.0
        dampingRatio: 0.56
        targetValue: pickerPopup.visible ? 180.0 : 0.0
    }

    AU.SpringBehavior {
        id: clearSpring
        preset: "custom"
        stiffness: 900.0
        dampingRatio: 0.56
        targetValue: control._showClear ? 1.0 : 0.0
    }

    on_SelectedCellIndexChanged: {
        if (control._selectedCellIndex >= 0) {
            if (control._popupBody && !control._dayDragging && (!control._hadSelectedDay || AU.Theme.reduceMotion))
                control._popupBody.snapSelectedDayPill()
            control._hadSelectedDay = true
        } else {
            control._hadSelectedDay = false
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: control; property: "_shakeX"; to: -7; duration: 48; easing.type: Easing.OutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 6; duration: 56; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: -4; duration: 52; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 2; duration: 48; easing.type: Easing.InOutQuad }
        NumberAnimation { target: control; property: "_shakeX"; to: 0; duration: 46; easing.type: Easing.OutQuad }
    }

    transform: Translate {
        x: control._shakeX
    }

    hoverEnabled: true
    activeFocusOnTab: true
    topPadding: 0
    bottomPadding: 0
    leftPadding: control.AU.ThemeScope.metrics.formPaddingH
    rightPadding: control.AU.ThemeScope.metrics.formPaddingH + 22
        + (control._showClear ? control._clearBtnSize + 4 : 0)

    implicitWidth: Math.max(
        control.mode === AU.PickerMode.DateTime ? 224 : 172,
        Math.ceil(contentRow.implicitWidth) + control.leftPadding + control.rightPadding
    )
    implicitHeight: control._targetHeight

    Keys.onSpacePressed: (event) => {
        if (control.enabled) {
            control.openPopup()
            event.accepted = true
        }
    }

    Keys.onReturnPressed: (event) => {
        if (control.enabled) {
            control.openPopup()
            event.accepted = true
        }
    }

    Keys.onEnterPressed: (event) => {
        if (control.enabled) {
            control.openPopup()
            event.accepted = true
        }
    }

    Keys.onDownPressed: (event) => {
        if (control.enabled) {
            control.openPopup()
            event.accepted = true
        }
    }

    Keys.onEscapePressed: (event) => {
        if (pickerPopup.visible) {
            control.closePopup()
            event.accepted = true
        } else if (control.enabled && control.clearable && control.hasValue) {
            control.clear()
            event.accepted = true
        }
    }

    background: Item {
        id: bgHost
        implicitWidth: 180
        implicitHeight: control._targetHeight

        Rectangle {
            id: bgRect
            objectName: "dateTimeBackground"
            x: -control._focusExpand
            y: -control._focusExpand
            width: Math.max(0.0, bgHost.width + control._focusExpand * 2.0)
            height: Math.max(0.0, bgHost.height + control._focusExpand * 2.0)
            radius: control.pill
                ? bgRect.height * 0.5
                : (control.AU.ThemeScope.metrics.radiusSm + Math.max(0.0, control._focusExpand) * 0.5)
            antialiasing: true
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.surfaceContainer
                return control.AU.ThemeScope.effectiveDark
                    ? control.AU.ThemeScope.colors.surfaceContainerLow
                    : control.AU.ThemeScope.colors.surfaceContainerLowest
            }
            border.width: AU.Theme.hairline
            border.color: {
                if (control.invalid)
                    return control.AU.ThemeScope.colors.danger
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outlineVariant
                if (control._focused)
                    return control.AU.ThemeScope.colors.primary
                if (control.hovered)
                    return control.AU.ThemeScope.colors.outline
                return control.AU.ThemeScope.colors.outline
            }

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            Behavior on border.color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            AU.StateLayer {
                hovered: control.enabled && control.hovered && !pickerPopup.visible
                pressed: control.enabled && triggerMouse.pressed
                radius: bgRect.radius
                stateColor: control.AU.ThemeScope.colors.onSurface
            }

            Rectangle {
                id: focusHalo
                objectName: "dateTimeFocusHalo"
                z: -1
                readonly property real _haloSpread: Math.max(0.0, focusExpandSpring.value)
                readonly property real _haloOpacity: Math.min(1.0, _haloSpread)
                anchors.fill: bgRect
                anchors.margins: -3.0 * _haloSpread
                radius: bgRect.radius + 3.0 * _haloSpread
                color: "transparent"
                readonly property color haloAccent: control.invalid
                    ? control.AU.ThemeScope.colors.danger
                    : control.AU.ThemeScope.colors.primary
                border.width: 4
                border.color: Qt.rgba(haloAccent.r, haloAccent.g, haloAccent.b,
                                      control.AU.ThemeScope.effectiveDark ? 0.26 : 0.18)
                opacity: _haloOpacity
                visible: opacity > 0.005
                antialiasing: true
            }
        }
    }

    contentItem: RowLayout {
        id: contentRow
        spacing: 6

        AU.Icon {
            name: control.mode === AU.PickerMode.Time
                ? AU.IconName.Timer
                : AU.IconName.CalendarToday
            size: control._iconSize
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outline
                if (control.invalid)
                    return control.AU.ThemeScope.colors.danger
                if (control._focused)
                    return control.AU.ThemeScope.colors.primary
                return control.AU.ThemeScope.colors.onSurfaceVariant
            }
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
                enabled: !AU.Theme.reduceMotion
                ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
            }
        }

        AU.Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: control.hasValue ? control.formattedText : control._effectivePlaceholder
            typescale: control._textTypescale
            tabularNumbers: true
            color: {
                if (!control.enabled)
                    return control.AU.ThemeScope.colors.outline
                if (control.hasValue)
                    return control.AU.ThemeScope.colors.onSurface
                return control.AU.ThemeScope.colors.onSurfaceVariant
            }
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: triggerMouse
        anchors.fill: parent
        z: 1
        enabled: control.enabled
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            control.forceActiveFocus()
            control.togglePopup()
        }
    }

    Item {
        id: clearButton
        objectName: "dateTimeClearButton"
        z: 3
        visible: control._showClear || clearSpring.value > 0.02
        enabled: control._showClear
        width: control._clearBtnSize
        height: control._clearBtnSize
        x: indicatorItem.x - control._clearBtnSize - 4
        y: Math.round((control.height - clearButton.height) * 0.5)
        scale: Math.max(0.0, clearSpring.value)
        opacity: Math.max(0.0, Math.min(1.0, clearSpring.value))

        Rectangle {
            id: clearBg
            anchors.fill: clearButton
            radius: clearBg.width * 0.5
            color: "transparent"

            AU.StateLayer {
                hovered: clearMouse.containsMouse && clearButton.enabled
                pressed: clearMouse.pressed && clearButton.enabled
                radius: clearBg.radius
                stateColor: control.AU.ThemeScope.colors.onSurface
            }
        }

        AU.Icon {
            anchors.centerIn: clearButton
            name: AU.IconName.Close
            size: Math.max(12, control._iconSize - 2)
            color: control.AU.ThemeScope.colors.onSurfaceVariant
        }

        MouseArea {
            id: clearMouse
            anchors.fill: clearButton
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            cursorShape: Qt.PointingHandCursor
            onClicked: (mouse) => {
                mouse.accepted = true
                control.clear()
            }
        }
    }

    Item {
        id: indicatorItem
        x: control.width - indicatorItem.width - control.AU.ThemeScope.metrics.formPaddingH
        y: Math.round((control.height - indicatorItem.height) * 0.5)
        width: 18
        height: 18
        z: 2

        AU.Icon {
            id: chevronGlyph
            objectName: "dateTimeChevron"
            anchors.centerIn: indicatorItem
            name: AU.IconName.ExpandMore
            size: 18
            color: control.invalid
                ? control.AU.ThemeScope.colors.danger
                : (control.enabled
                    ? control.AU.ThemeScope.colors.onSurfaceVariant
                    : control.AU.ThemeScope.colors.outline)
            rotation: chevronSpring.value
        }
    }

    T.Popup {
        id: pickerPopup

        readonly property DateTimePopupBody body: popupBodyLoader.item as DateTimePopupBody
        readonly property real _wClamped: Math.max(0.0, Math.min(1.0, control._popupWP))
        readonly property real _hClamped: Math.max(0.0, Math.min(1.0, control._popupHP))
        readonly property real _startW: Math.max(48, Math.min(pickerPopup.width * 0.72, control.width))
        readonly property real _startH: Math.max(24, Math.min(pickerPopup.height * 0.20, control.height))
        readonly property real _morphW: Math.max(16, pickerPopup._startW + (pickerPopup.width - pickerPopup._startW) * control._popupWP)
        readonly property real _morphH: Math.max(16, pickerPopup._startH + (pickerPopup.height - pickerPopup._startH) * control._popupHP)
        readonly property real _morphX: control._alignRight
            ? (pickerPopup.width - pickerPopup._morphW)
            : 0.0
        readonly property real _morphY: control._openAbove
            ? (pickerPopup.height - pickerPopup._morphH)
            : 0.0
        readonly property real _morphRadius: Math.max(
            4,
            control.AU.ThemeScope.metrics.radiusSm
                + (control.AU.ThemeScope.metrics.radiusLg - control.AU.ThemeScope.metrics.radiusSm)
                * Math.min(pickerPopup._wClamped, pickerPopup._hClamped)
        )
        readonly property real _surfaceOpacity: control.morphEnabled
            ? Math.max(0.0, Math.min(1.0, Math.max(control._popupWP, control._popupHP) / 0.24))
            : 1.0
        readonly property real _contentOpacity: control.morphEnabled
            ? Math.max(0.0, Math.min(1.0, (control._popupWP * 0.55 + control._popupHP * 0.45 - 0.10) / 0.40))
            : 1.0
        readonly property real _contentUniformScale: control.morphEnabled
            ? (0.95 + 0.05 * Math.max(0.0, Math.min(1.02, control._popupHP)))
            : 1.0
        readonly property real _contentDriftY: control.morphEnabled
            ? (control._openAbove ? (1.0 - pickerPopup._hClamped) * 6.0 : -(1.0 - pickerPopup._hClamped) * 6.0)
            : 0.0

        focus: true
        modal: false
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent
        padding: 10
        x: control._alignRight ? (control.width - pickerPopup.width) : 0
        y: control._openAbove ? (-pickerPopup.height - 6) : (control.height + 6)
        implicitWidth: Math.max(
            control.mode === AU.PickerMode.Time ? 168 : 256,
            (pickerPopup.body ? pickerPopup.body.implicitWidth : 0) + pickerPopup.leftPadding + pickerPopup.rightPadding
        )
        implicitHeight: (pickerPopup.body ? pickerPopup.body.implicitHeight : 220)
            + pickerPopup.topPadding + pickerPopup.bottomPadding

        onAboutToShow: {
            control._popupLoaded = true
            control._resetInteractionStates()
            control._calendarView = 0
            if (control.hasValue) {
                control._viewYear = Math.max(control.minYear, Math.min(control.maxYear, control.year))
                control._viewMonth = Math.max(1, Math.min(12, control.month))
            } else {
                control._viewYear = Math.max(control.minYear, Math.min(control.maxYear, control._todayYear))
                control._viewMonth = control._todayMonth
            }

            if (pickerPopup.body)
                pickerPopup.body.prepareShowSprings()

            const popW = pickerPopup.implicitWidth
            const popH = pickerPopup.implicitHeight
            const scenePos = control.mapToItem(null, 0, 0)
            const winW = control.Window.width > 0 ? control.Window.width : 1280
            const winH = control.Window.height > 0 ? control.Window.height : 800
            const spaceBelow = winH - (scenePos.y + control.height + 6)
            const spaceAbove = scenePos.y - 6
            control._openAbove = spaceBelow < popH && spaceAbove > spaceBelow
            const spaceRight = winW - scenePos.x
            control._alignRight = spaceRight < popW && (scenePos.x + control.width) >= popW

            if (pickerPopup.body)
                pickerPopup.body.startMorphEnter()
        }

        onOpened: Qt.callLater(control._centerTimeLists)

        onAboutToHide: {
            control._popupMorphTarget = 0.0
            if (pickerPopup.body && (AU.Theme.reduceMotion || !control.morphEnabled))
                pickerPopup.body.snapMorphClosed()
        }

        onClosed: {
            control._resetInteractionStates()
            control._calendarView = 0
        }

        enter: Transition {
            PauseAnimation { duration: 0 }
        }

        exit: Transition {
            PauseAnimation {
                duration: (AU.Theme.reduceMotion || !control.morphEnabled) ? 0 : 180
            }
        }

        contentItem: Item {
            id: popupContentHost
            implicitWidth: pickerPopup.body ? pickerPopup.body.implicitWidth : (control.mode === AU.PickerMode.Time ? 148 : 236)
            implicitHeight: pickerPopup.body ? pickerPopup.body.implicitHeight : 220

            Loader {
                id: popupBodyLoader
                anchors.fill: popupContentHost
                active: control._popupLoaded
                sourceComponent: Component {
                    DateTimePopupBody {}
                }
            }
        }

        background: Item {
            id: popupBgRoot

            AU.ElevationShadow {
                anchors.fill: popupBgRect
                elevation: 3
                radius: popupBgRect.radius
                opacity: pickerPopup._surfaceOpacity
            }

            Rectangle {
                id: popupBgRect
                objectName: "dateTimePopupBackground"
                x: pickerPopup._morphX
                y: pickerPopup._morphY
                width: pickerPopup._morphW
                height: pickerPopup._morphH
                radius: pickerPopup._morphRadius
                opacity: pickerPopup._surfaceOpacity
                antialiasing: true
                color: control.AU.ThemeScope.colors.surfaceContainerHigh
                border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                border.color: control.AU.ThemeScope.colors.outlineVariant
            }
        }
    }

    component DateTimePopupBody: Item {
        id: popupBody
        implicitWidth: popupInner.implicitWidth
        implicitHeight: popupInner.implicitHeight

        readonly property real wp: control.morphEnabled ? popupWidthSpring.value : 1.0
        readonly property real hp: control.morphEnabled ? popupHeightSpring.value : 1.0
        readonly property bool springsRunning: popupWidthSpring.running
            || popupHeightSpring.running
            || dayPillXSpring.running
            || dayPillYSpring.running
            || dayGrabSpring.running
            || dayHoverXSpring.running
            || dayHoverYSpring.running
            || dayHoverOpacitySpring.running
            || monthSlideSpring.running
            || monthOpacitySpring.running
            || yearSlideSpring.running
            || yearOpacitySpring.running
            || monthHoverXSpring.running
            || monthHoverYSpring.running
            || monthHoverOpacitySpring.running
            || hourPillYSpring.running
            || hourGrabSpring.running
            || hourHoverYSpring.running
            || hourHoverOpacitySpring.running
            || minutePillYSpring.running
            || minuteGrabSpring.running
            || minuteHoverYSpring.running
            || minuteHoverOpacitySpring.running
            || secondPillYSpring.running
            || secondGrabSpring.running
            || secondHoverYSpring.running
            || secondHoverOpacitySpring.running
            || amPmPillYSpring.running
            || amPmGrabSpring.running
            || amPmHoverYSpring.running
            || amPmHoverOpacitySpring.running

        function snapSelectedDayPill(): void {
            dayPillXSpring.snapTo(control._selectedPillTargetX)
            dayPillYSpring.snapTo(control._selectedPillTargetY)
        }

        function snapDayHover(idx: int): void {
            dayHoverXSpring.snapTo((idx % 7) * 34.0)
            dayHoverYSpring.snapTo(Math.floor(idx / 7) * 34.0)
        }

        function snapMonthHover(idx: int): void {
            monthHoverXSpring.snapTo((idx % 3) * 80.0)
            monthHoverYSpring.snapTo(Math.floor(idx / 3) * 50.0)
        }

        function stepMonthSprings(delta: int): void {
            if (!AU.Theme.reduceMotion) {
                monthSlideSpring.snapTo(delta > 0 ? 22.0 : -22.0)
                monthSlideSpring.solver.target = 0.0
                monthOpacitySpring.snapTo(0.35)
                monthOpacitySpring.solver.target = 1.0
            } else {
                monthSlideSpring.snapTo(0.0)
                monthOpacitySpring.snapTo(1.0)
            }
        }

        function stepYearSprings(delta: int): void {
            if (!AU.Theme.reduceMotion) {
                yearSlideSpring.snapTo(delta > 0 ? 22.0 : -22.0)
                yearSlideSpring.solver.target = 0.0
                yearOpacitySpring.snapTo(0.35)
                yearOpacitySpring.solver.target = 1.0
            } else {
                yearSlideSpring.snapTo(0.0)
                yearOpacitySpring.snapTo(1.0)
            }
        }

        function centerTimeLists(): void {
            if (control.mode === AU.PickerMode.Date)
                return
            if (hourList.height > 0)
                hourList.positionViewAtIndex(control._selectedHourRow, ListView.Center)
            if (minuteList.height > 0)
                minuteList.positionViewAtIndex(control._selectedMinuteRow, ListView.Center)
            if (control.showSeconds && secondList.height > 0)
                secondList.positionViewAtIndex(control._selectedSecondRow, ListView.Center)
        }

        function resetPopupSprings(): void {
            monthSlideSpring.snapTo(0.0)
            monthOpacitySpring.snapTo(1.0)
            yearSlideSpring.snapTo(0.0)
            yearOpacitySpring.snapTo(1.0)
        }

        function prepareShowSprings(): void {
            if (control._selectedCellIndex >= 0) {
                dayPillXSpring.snapTo(control._selectedPillTargetX)
                dayPillYSpring.snapTo(control._selectedPillTargetY)
                control._hadSelectedDay = true
            } else {
                control._hadSelectedDay = false
            }
            hourPillYSpring.snapTo(control._selectedHourRow * 28.0)
            minutePillYSpring.snapTo(control._selectedMinuteRow * 28.0)
            secondPillYSpring.snapTo(control._selectedSecondRow * 28.0)
            amPmPillYSpring.snapTo(control._selectedAmPmIdx * 31.0)
            control._hadTimePillInit = true
        }

        function startMorphEnter(): void {
            if (control.morphEnabled && !AU.Theme.reduceMotion) {
                control._popupMorphTarget = 0.0
                popupWidthSpring.snapTo(0.0)
                popupHeightSpring.snapTo(0.0)
                control._popupMorphTarget = 1.0
            } else {
                control._popupMorphTarget = 1.0
                popupWidthSpring.snapTo(1.0)
                popupHeightSpring.snapTo(1.0)
            }
        }

        function snapMorphClosed(): void {
            popupWidthSpring.snapTo(0.0)
            popupHeightSpring.snapTo(0.0)
        }

        // Apple non-uniform morph: width expands quickly first on open, height unfolds elastically behind it
        AU.SpringBehavior {
            id: popupWidthSpring
            preset: "custom"
            stiffness: control._popupMorphTarget > 0.5 ? 640.0 : 760.0
            dampingRatio: control._popupMorphTarget > 0.5 ? 0.74 : 0.92
            targetValue: control._popupMorphTarget
        }

        AU.SpringBehavior {
            id: popupHeightSpring
            preset: "custom"
            stiffness: control._popupMorphTarget > 0.5 ? 320.0 : 1220.0
            dampingRatio: control._popupMorphTarget > 0.5 ? 0.68 : 0.94
            targetValue: control._popupMorphTarget
        }

        AU.SpringBehavior {
            id: dayPillXSpring
            preset: "custom"
            stiffness: control._dayDragging ? 1800.0 : 780.0
            dampingRatio: control._dayDragging ? 0.92 : 0.66
            targetValue: control._dayDragging ? control._dayDragX : control._selectedPillTargetX
        }

        AU.SpringBehavior {
            id: dayPillYSpring
            preset: "custom"
            stiffness: control._dayDragging ? 1800.0 : 780.0
            dampingRatio: control._dayDragging ? 0.92 : 0.66
            targetValue: control._dayDragging ? control._dayDragY : control._selectedPillTargetY
        }

        AU.SpringBehavior {
            id: dayGrabSpring
            preset: "custom"
            stiffness: control._dayDragging ? 1600.0 : 950.0
            dampingRatio: control._dayDragging ? 0.66 : 0.64
            targetValue: control._dayDragging ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: dayHoverXSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._dayHoverTargetX
        }

        AU.SpringBehavior {
            id: dayHoverYSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._dayHoverTargetY
        }

        AU.SpringBehavior {
            id: dayHoverOpacitySpring
            preset: "custom"
            stiffness: 1400.0
            dampingRatio: 0.90
            targetValue: (!control._dayDragging
                && control._hoveredDayIdx >= 0
                && control._hoveredDayIdx !== control._selectedCellIndex
                && !control._dayOutOfRange(control._hoveredDayIdx)) ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: monthSlideSpring
            preset: "custom"
            stiffness: 520.0
            dampingRatio: 0.72
            targetValue: 0.0
        }

        AU.SpringBehavior {
            id: monthOpacitySpring
            preset: "custom"
            stiffness: 620.0
            dampingRatio: 0.90
            targetValue: 1.0
        }

        AU.SpringBehavior {
            id: yearSlideSpring
            preset: "custom"
            stiffness: 520.0
            dampingRatio: 0.72
            targetValue: 0.0
        }

        AU.SpringBehavior {
            id: yearOpacitySpring
            preset: "custom"
            stiffness: 620.0
            dampingRatio: 0.90
            targetValue: 1.0
        }

        AU.SpringBehavior {
            id: monthHoverXSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._monthHoverTargetX
        }

        AU.SpringBehavior {
            id: monthHoverYSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._monthHoverTargetY
        }

        AU.SpringBehavior {
            id: monthHoverOpacitySpring
            preset: "custom"
            stiffness: 1400.0
            dampingRatio: 0.90
            targetValue: (!control._monthDragging
                && control._hoveredMonthIdx >= 0
                && (control._hoveredMonthIdx + 1) !== control._viewMonth) ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: hourPillYSpring
            preset: "custom"
            stiffness: control._hourDragging ? 1800.0 : 780.0
            dampingRatio: control._hourDragging ? 0.92 : 0.68
            targetValue: control._hourDragging ? control._hourDragY : (control._selectedHourRow * 28.0)
        }

        AU.SpringBehavior {
            id: hourGrabSpring
            preset: "custom"
            stiffness: control._hourDragging ? 1600.0 : 950.0
            dampingRatio: control._hourDragging ? 0.66 : 0.64
            targetValue: control._hourDragging ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: hourHoverYSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._hourHoverTargetY
        }

        AU.SpringBehavior {
            id: hourHoverOpacitySpring
            preset: "custom"
            stiffness: 1400.0
            dampingRatio: 0.90
            targetValue: (!control._hourDragging
                && control._hoveredHourRow >= 0
                && (!control.hasValue || control._hoveredHourRow !== control._selectedHourRow)) ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: minutePillYSpring
            preset: "custom"
            stiffness: control._minuteDragging ? 1800.0 : 780.0
            dampingRatio: control._minuteDragging ? 0.92 : 0.68
            targetValue: control._minuteDragging ? control._minuteDragY : (control._selectedMinuteRow * 28.0)
        }

        AU.SpringBehavior {
            id: minuteGrabSpring
            preset: "custom"
            stiffness: control._minuteDragging ? 1600.0 : 950.0
            dampingRatio: control._minuteDragging ? 0.66 : 0.64
            targetValue: control._minuteDragging ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: minuteHoverYSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._minuteHoverTargetY
        }

        AU.SpringBehavior {
            id: minuteHoverOpacitySpring
            preset: "custom"
            stiffness: 1400.0
            dampingRatio: 0.90
            targetValue: (!control._minuteDragging
                && control._hoveredMinuteRow >= 0
                && (!control.hasValue || control._hoveredMinuteRow !== control._selectedMinuteRow)) ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: secondPillYSpring
            preset: "custom"
            stiffness: control._secondDragging ? 1800.0 : 780.0
            dampingRatio: control._secondDragging ? 0.92 : 0.68
            targetValue: control._secondDragging ? control._secondDragY : (control._selectedSecondRow * 28.0)
        }

        AU.SpringBehavior {
            id: secondGrabSpring
            preset: "custom"
            stiffness: control._secondDragging ? 1600.0 : 950.0
            dampingRatio: control._secondDragging ? 0.66 : 0.64
            targetValue: control._secondDragging ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: secondHoverYSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._secondHoverTargetY
        }

        AU.SpringBehavior {
            id: secondHoverOpacitySpring
            preset: "custom"
            stiffness: 1400.0
            dampingRatio: 0.90
            targetValue: (!control._secondDragging
                && control._hoveredSecondRow >= 0
                && (!control.hasValue || control._hoveredSecondRow !== control._selectedSecondRow)) ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: amPmPillYSpring
            preset: "custom"
            stiffness: control._amPmDragging ? 1800.0 : 780.0
            dampingRatio: control._amPmDragging ? 0.92 : 0.68
            targetValue: control._amPmDragging ? control._amPmDragY : (control._selectedAmPmIdx * 31.0)
        }

        AU.SpringBehavior {
            id: amPmGrabSpring
            preset: "custom"
            stiffness: control._amPmDragging ? 1600.0 : 950.0
            dampingRatio: control._amPmDragging ? 0.66 : 0.64
            targetValue: control._amPmDragging ? 1.0 : 0.0
        }

        AU.SpringBehavior {
            id: amPmHoverYSpring
            preset: "custom"
            stiffness: 680.0
            dampingRatio: 0.72
            targetValue: control._amPmHoverTargetY
        }

        AU.SpringBehavior {
            id: amPmHoverOpacitySpring
            preset: "custom"
            stiffness: 1400.0
            dampingRatio: 0.90
            targetValue: (!control._amPmDragging
                && control._hoveredAmPmIdx >= 0
                && (!control.hasValue || control._hoveredAmPmIdx !== control._selectedAmPmIdx)) ? 1.0 : 0.0
        }

        Timer {
            id: timeEdgeScrollTimer
            interval: 28
            repeat: true
            running: pickerPopup.visible && (control._hourDragging || control._minuteDragging || control._secondDragging)
            onTriggered: {
                if (control._hourDragging) {
                    let delta = 0.0
                    if (control._hourPointerY < 24.0)
                        delta = -Math.max(2.0, (24.0 - control._hourPointerY) * 0.35)
                    else if (control._hourPointerY > hourList.height - 24.0)
                        delta = Math.max(2.0, (control._hourPointerY - (hourList.height - 24.0)) * 0.35)
                    if (delta !== 0.0) {
                        const minCY = hourList.originY
                        const maxCY = hourList.originY + Math.max(0.0, hourList.contentHeight - hourList.height)
                        hourList.contentY = Math.max(minCY, Math.min(maxCY, hourList.contentY + delta))
                        const maxDrag = Math.max(0.0, (control._hourRowCount - 1) * 28.0)
                        control._hourDragY = Math.max(0.0, Math.min(maxDrag, control._hourPointerY + hourList.contentY - hourList.originY - 14.0))
                        control._selectHourRow(control._rowAtY(hourList.contentY, hourList.originY, control._hourPointerY, control._hourRowCount))
                    }
                }
                if (control._minuteDragging) {
                    let delta = 0.0
                    if (control._minutePointerY < 24.0)
                        delta = -Math.max(2.0, (24.0 - control._minutePointerY) * 0.35)
                    else if (control._minutePointerY > minuteList.height - 24.0)
                        delta = Math.max(2.0, (control._minutePointerY - (minuteList.height - 24.0)) * 0.35)
                    if (delta !== 0.0) {
                        const minCY = minuteList.originY
                        const maxCY = minuteList.originY + Math.max(0.0, minuteList.contentHeight - minuteList.height)
                        minuteList.contentY = Math.max(minCY, Math.min(maxCY, minuteList.contentY + delta))
                        const maxDrag = Math.max(0.0, (control._minuteRowCount - 1) * 28.0)
                        control._minuteDragY = Math.max(0.0, Math.min(maxDrag, control._minutePointerY + minuteList.contentY - minuteList.originY - 14.0))
                        control._selectMinuteRow(control._rowAtY(minuteList.contentY, minuteList.originY, control._minutePointerY, control._minuteRowCount))
                    }
                }
                if (control._secondDragging) {
                    let delta = 0.0
                    if (control._secondPointerY < 24.0)
                        delta = -Math.max(2.0, (24.0 - control._secondPointerY) * 0.35)
                    else if (control._secondPointerY > secondList.height - 24.0)
                        delta = Math.max(2.0, (control._secondPointerY - (secondList.height - 24.0)) * 0.35)
                    if (delta !== 0.0) {
                        const minCY = secondList.originY
                        const maxCY = secondList.originY + Math.max(0.0, secondList.contentHeight - secondList.height)
                        secondList.contentY = Math.max(minCY, Math.min(maxCY, secondList.contentY + delta))
                        const maxDrag = 59.0 * 28.0
                        control._secondDragY = Math.max(0.0, Math.min(maxDrag, control._secondPointerY + secondList.contentY - secondList.originY - 14.0))
                        control._selectSecondRow(control._rowAtY(secondList.contentY, secondList.originY, control._secondPointerY, 60))
                    }
                }
            }
        }

        Item {
            id: clipViewport
            objectName: "dateTimeClipViewport"
            x: pickerPopup._morphX - pickerPopup.leftPadding
            y: pickerPopup._morphY - pickerPopup.topPadding
            width: pickerPopup._morphW
            height: pickerPopup._morphH
            clip: true

            ColumnLayout {
                id: popupInner
                x: -clipViewport.x
                y: -clipViewport.y + pickerPopup._contentDriftY
                width: popupBody.width
                    spacing: 8
                    opacity: pickerPopup._contentOpacity

                    transform: Scale {
                        origin.x: control._alignRight ? popupInner.width : 0.0
                        origin.y: control._openAbove ? popupInner.height : 0.0
                        xScale: pickerPopup._contentUniformScale
                        yScale: pickerPopup._contentUniformScale
                    }

                    RowLayout {
                        id: panelsRow
                        Layout.fillWidth: true
                        spacing: 10

                        // =====================================================
                        // Calendar Panel
                        // =====================================================
                        ColumnLayout {
                            id: calendarPanel
                            visible: control.mode !== AU.PickerMode.Time
                            Layout.preferredWidth: 236
                            Layout.alignment: Qt.AlignTop
                            spacing: 6

                            // Month / Year Header
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30
                                spacing: 4

                                Item {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        color: "transparent"

                                        AU.StateLayer {
                                            hovered: prevMonthMouse.containsMouse
                                            pressed: prevMonthMouse.pressed
                                            radius: control.AU.ThemeScope.metrics.radiusSm
                                            stateColor: control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    AU.Icon {
                                        anchors.centerIn: parent
                                        name: AU.IconName.ChevronLeft
                                        size: 18
                                        color: control.AU.ThemeScope.colors.onSurface
                                    }

                                    MouseArea {
                                        id: prevMonthMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (control._calendarView === 1)
                                                control._stepYear(-1)
                                            else
                                                control._stepMonth(-1)
                                        }
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    id: ymPill
                                    Layout.preferredWidth: Math.ceil(ymRow.implicitWidth) + 16
                                    Layout.preferredHeight: 28
                                    radius: control.AU.ThemeScope.metrics.radiusSm
                                    color: control._calendarView === 1
                                        ? control.AU.ThemeScope.colors.primaryContainer
                                        : "transparent"

                                    AU.StateLayer {
                                        hovered: ymMouse.containsMouse
                                        pressed: ymMouse.pressed
                                        radius: ymPill.radius
                                        stateColor: control._calendarView === 1
                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                            : control.AU.ThemeScope.colors.onSurface
                                    }

                                    RowLayout {
                                        id: ymRow
                                        anchors.centerIn: parent
                                        spacing: 4

                                        AU.Text {
                                            text: control._pad4(control._viewYear) + "-" + control._pad2(control._viewMonth)
                                            typescale: "titleSmall"
                                            tabularNumbers: true
                                            color: control._calendarView === 1
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurface
                                        }

                                        AU.Icon {
                                            name: AU.IconName.ExpandMore
                                            size: 14
                                            rotation: control._calendarView === 1 ? 180 : 0
                                            color: control._calendarView === 1
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurfaceVariant
                                        }
                                    }

                                    MouseArea {
                                        id: ymMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            control._calendarView = control._calendarView === 0 ? 1 : 0
                                        }
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                Item {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        color: "transparent"

                                        AU.StateLayer {
                                            hovered: nextMonthMouse.containsMouse
                                            pressed: nextMonthMouse.pressed
                                            radius: control.AU.ThemeScope.metrics.radiusSm
                                            stateColor: control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    AU.Icon {
                                        anchors.centerIn: parent
                                        name: AU.IconName.ChevronRight
                                        size: 18
                                        color: control.AU.ThemeScope.colors.onSurface
                                    }

                                    MouseArea {
                                        id: nextMonthMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (control._calendarView === 1)
                                                control._stepYear(1)
                                            else
                                                control._stepMonth(1)
                                        }
                                    }
                                }
                            }

                            // Day Grid View (_calendarView === 0)
                            ColumnLayout {
                                visible: control._calendarView === 0
                                Layout.fillWidth: true
                                spacing: 4

                                Row {
                                    spacing: 2

                                    Repeater {
                                        model: 7

                                        Item {
                                            id: weekdayHeader
                                            required property int index
                                            width: 32
                                            height: 22

                                            AU.Text {
                                                anchors.centerIn: parent
                                                text: control._weekdayLabel(weekdayHeader.index)
                                                typescale: "labelSmall"
                                                color: control.AU.ThemeScope.colors.onSurfaceVariant
                                            }
                                        }
                                    }
                                }

                                Item {
                                    id: daysViewport
                                    Layout.preferredWidth: 236
                                    Layout.preferredHeight: 202
                                    clip: true

                                    Item {
                                        id: daysSlideHost
                                        objectName: "dateTimeDaysSlideHost"
                                        x: monthSlideSpring.value
                                        y: 0
                                        width: 236
                                        height: 202
                                        opacity: Math.max(0.0, Math.min(1.0, monthOpacitySpring.value))

                                        Rectangle {
                                            id: dayHoverPill
                                            objectName: "dateTimeDayHoverPill"
                                            z: 0
                                            x: dayHoverXSpring.value
                                            y: dayHoverYSpring.value
                                            width: 32
                                            height: 32
                                            radius: control.AU.ThemeScope.metrics.radiusSm
                                            antialiasing: true
                                            color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                                            opacity: Math.max(0.0, Math.min(1.0, dayHoverOpacitySpring.value))
                                            visible: opacity > 0.005
                                        }

                                        Rectangle {
                                            id: selectedDayPill
                                            objectName: "dateTimeSelectedDayPill"
                                            z: 1
                                            visible: control.hasValue && (control._dayDragging || control._selectedCellIndex >= 0)
                                            x: dayPillXSpring.value
                                            y: dayPillYSpring.value
                                            width: 32
                                            height: 32
                                            radius: control.AU.ThemeScope.metrics.radiusSm
                                            antialiasing: true
                                            color: control.AU.ThemeScope.colors.primary

                                            readonly property real _velX: AU.Theme.reduceMotion ? 0.0 : Math.min(0.08, Math.abs(dayPillXSpring.velocity) / 4500.0)
                                            readonly property real _velY: AU.Theme.reduceMotion ? 0.0 : Math.min(0.08, Math.abs(dayPillYSpring.velocity) / 4500.0)
                                            readonly property real _grabScale: 1.0 + dayGrabSpring.value * 0.14

                                            transform: Scale {
                                                origin.x: 16
                                                origin.y: 16
                                                xScale: selectedDayPill._grabScale + selectedDayPill._velX - selectedDayPill._velY * 0.5
                                                yScale: selectedDayPill._grabScale + selectedDayPill._velY - selectedDayPill._velX * 0.5
                                            }
                                        }

                                        Grid {
                                            id: daysGrid
                                            z: 2
                                            columns: 7
                                            columnSpacing: 2
                                            rowSpacing: 2

                                            Repeater {
                                                model: 42

                                                Item {
                                                    id: dayCell
                                                    required property int index
                                                    readonly property int cYear: control._cellYear(dayCell.index)
                                                    readonly property int cMonth: control._cellMonth(dayCell.index)
                                                    readonly property int cDay: control._cellDay(dayCell.index)
                                                    readonly property bool inCurrentMonth: dayCell.cYear === control._viewYear && dayCell.cMonth === control._viewMonth
                                                    readonly property bool isToday: dayCell.cYear === control._todayYear
                                                        && dayCell.cMonth === control._todayMonth
                                                        && dayCell.cDay === control._todayDay
                                                    readonly property bool isSelected: control.hasValue
                                                        && dayCell.cYear === control.year
                                                        && dayCell.cMonth === control.month
                                                        && dayCell.cDay === control.day
                                                    readonly property bool outOfRange: dayCell.cYear < control.minYear || dayCell.cYear > control.maxYear

                                                    width: 32
                                                    height: 32

                                                    Rectangle {
                                                        anchors.fill: dayCell
                                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                                        color: "transparent"
                                                        border.width: (dayCell.isToday && !dayCell.isSelected) ? AU.Theme.hairline : 0
                                                        border.color: control.AU.ThemeScope.colors.primary
                                                    }

                                                    AU.Text {
                                                        anchors.centerIn: dayCell
                                                        text: "" + dayCell.cDay
                                                        typescale: dayCell.isSelected ? "labelLarge" : "bodySmall"
                                                        tabularNumbers: true
                                                        color: {
                                                            if (dayCell.isSelected)
                                                                return control.AU.ThemeScope.colors.onPrimary
                                                            if (dayCell.outOfRange)
                                                                return control.AU.ThemeScope.colors.outline
                                                            if (dayCell.isToday && dayCell.inCurrentMonth)
                                                                return control.AU.ThemeScope.colors.primary
                                                            return dayCell.inCurrentMonth
                                                                ? control.AU.ThemeScope.colors.onSurface
                                                                : control.AU.ThemeScope.colors.onSurfaceVariant
                                                        }
                                                        opacity: dayCell.outOfRange ? 0.35 : (dayCell.inCurrentMonth ? 1.0 : 0.48)
                                                    }
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: daysPointerArea
                                            objectName: "dateTimeDaysMouseArea"
                                            anchors.fill: daysGrid
                                            z: 3
                                            hoverEnabled: true
                                            preventStealing: true
                                            acceptedButtons: Qt.LeftButton
                                            cursorShape: Qt.PointingHandCursor

                                            onPressed: (mouse) => {
                                                const idx = control._dayIdxAt(mouse.x, mouse.y)
                                                control._updateDayHover(idx)
                                                if (control._dayOutOfRange(idx))
                                                    return
                                                control._dayDragging = true
                                                control._dayDragX = Math.max(0.0, Math.min(204.0, mouse.x - 16.0))
                                                control._dayDragY = Math.max(0.0, Math.min(170.0, mouse.y - 16.0))
                                                control._dayDragCandidateIdx = idx
                                                const cy = control._cellYear(idx)
                                                const cm = control._cellMonth(idx)
                                                const cd = control._cellDay(idx)
                                                if (cy === control._viewYear && cm === control._viewMonth) {
                                                    control.year = cy
                                                    control.month = cm
                                                    control.day = cd
                                                    control.hasValue = true
                                                }
                                            }

                                            onPositionChanged: (mouse) => {
                                                const idx = control._dayIdxAt(mouse.x, mouse.y)
                                                control._updateDayHover(idx)
                                                if (control._dayDragging) {
                                                    control._dayDragX = Math.max(0.0, Math.min(204.0, mouse.x - 16.0))
                                                    control._dayDragY = Math.max(0.0, Math.min(170.0, mouse.y - 16.0))
                                                    if (!control._dayOutOfRange(idx)) {
                                                        control._dayDragCandidateIdx = idx
                                                        const cy = control._cellYear(idx)
                                                        const cm = control._cellMonth(idx)
                                                        const cd = control._cellDay(idx)
                                                        if (cy === control._viewYear && cm === control._viewMonth) {
                                                            control.year = cy
                                                            control.month = cm
                                                            control.day = cd
                                                            control.hasValue = true
                                                        }
                                                    }
                                                }
                                            }

                                            onReleased: (mouse) => {
                                                if (!control._dayDragging)
                                                    return
                                                control._dayDragging = false
                                                const idx = control._dayIdxAt(mouse.x, mouse.y)
                                                const finalIdx = !control._dayOutOfRange(idx) ? idx : control._dayDragCandidateIdx
                                                control._dayDragCandidateIdx = -1
                                                if (finalIdx >= 0 && !control._dayOutOfRange(finalIdx)) {
                                                    control.setDate(control._cellYear(finalIdx), control._cellMonth(finalIdx), control._cellDay(finalIdx))
                                                    if (control.mode === AU.PickerMode.Date) {
                                                        control.accepted()
                                                        control.closePopup()
                                                    }
                                                }
                                            }

                                            onCanceled: {
                                                control._dayDragging = false
                                                control._dayDragCandidateIdx = -1
                                            }

                                            onExited: {
                                                if (!control._dayDragging)
                                                    control._hoveredDayIdx = -1
                                            }
                                        }
                                    }
                                }
                            }

                            // Month/Year Quick-Picker View (_calendarView === 1)
                            ColumnLayout {
                                visible: control._calendarView === 1
                                Layout.fillWidth: true
                                Layout.preferredHeight: 228
                                spacing: 10

                                AU.Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Select Month (" + control._pad4(control._viewYear) + ")"
                                    typescale: "labelSmall"
                                    tabularNumbers: true
                                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                                }

                                Item {
                                    id: monthsViewport
                                    Layout.alignment: Qt.AlignHCenter
                                    Layout.preferredWidth: 232
                                    Layout.preferredHeight: 192
                                    clip: true

                                    Item {
                                        id: monthsHost
                                        objectName: "dateTimeMonthsSlideHost"
                                        x: yearSlideSpring.value
                                        y: 0
                                        width: 232
                                        height: 192
                                        opacity: Math.max(0.0, Math.min(1.0, yearOpacitySpring.value))

                                    Rectangle {
                                        id: monthHoverPill
                                        objectName: "dateTimeMonthHoverPill"
                                        z: 0
                                        x: monthHoverXSpring.value
                                        y: monthHoverYSpring.value
                                        width: 72
                                        height: 42
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                                        opacity: Math.max(0.0, Math.min(1.0, monthHoverOpacitySpring.value))
                                        visible: opacity > 0.005
                                    }

                                    Grid {
                                        id: monthsGrid
                                        z: 1
                                        columns: 3
                                        columnSpacing: 8
                                        rowSpacing: 8

                                        Repeater {
                                            model: 12

                                            Rectangle {
                                                id: monthCell
                                                required property int index
                                                readonly property int monthNum: monthCell.index + 1
                                                readonly property bool isActiveMonth: monthCell.monthNum === control._viewMonth
                                                readonly property bool isSelectedMonth: control.hasValue
                                                    && control.year === control._viewYear
                                                    && control.month === monthCell.monthNum

                                                width: 72
                                                height: 42
                                                radius: control.AU.ThemeScope.metrics.radiusSm
                                                color: monthCell.isSelectedMonth
                                                    ? control.AU.ThemeScope.colors.primary
                                                    : (monthCell.isActiveMonth
                                                        ? control.AU.ThemeScope.colors.primaryContainer
                                                        : "transparent")
                                                border.width: AU.Theme.hairline
                                                border.color: (monthCell.isSelectedMonth || monthCell.isActiveMonth)
                                                    ? control.AU.ThemeScope.colors.primary
                                                    : control.AU.ThemeScope.colors.outlineVariant

                                                AU.Text {
                                                    anchors.centerIn: monthCell
                                                    text: control._monthShortName(monthCell.monthNum)
                                                    typescale: (monthCell.isSelectedMonth || monthCell.isActiveMonth) ? "labelLarge" : "bodyMedium"
                                                    color: monthCell.isSelectedMonth
                                                        ? control.AU.ThemeScope.colors.onPrimary
                                                        : (monthCell.isActiveMonth
                                                            ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                            : control.AU.ThemeScope.colors.onSurface)
                                                }
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: monthsPointerArea
                                        objectName: "dateTimeMonthsMouseArea"
                                        anchors.fill: monthsGrid
                                        z: 2
                                        hoverEnabled: true
                                        preventStealing: true
                                        acceptedButtons: Qt.LeftButton
                                        cursorShape: Qt.PointingHandCursor

                                        onPressed: (mouse) => {
                                            const idx = control._monthIdxAt(mouse.x, mouse.y)
                                            control._updateMonthHover(idx)
                                            control._monthDragging = true
                                            control._viewMonth = idx + 1
                                        }

                                        onPositionChanged: (mouse) => {
                                            const idx = control._monthIdxAt(mouse.x, mouse.y)
                                            control._updateMonthHover(idx)
                                            if (control._monthDragging)
                                                control._viewMonth = idx + 1
                                        }

                                        onReleased: (mouse) => {
                                            if (!control._monthDragging)
                                                return
                                            const idx = control._monthIdxAt(mouse.x, mouse.y)
                                            control._monthDragging = false
                                            control._viewMonth = idx + 1
                                            control._calendarView = 0
                                            control._hoveredMonthIdx = -1
                                        }

                                        onCanceled: {
                                            control._monthDragging = false
                                        }

                                        onExited: {
                                            if (!control._monthDragging)
                                                control._hoveredMonthIdx = -1
                                        }
                                    }
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        // Divider between Calendar and Time in DateTime mode
                        AU.Divider {
                            visible: control.mode === AU.PickerMode.DateTime
                            orientation: Qt.Vertical
                            Layout.fillHeight: true
                        }

                        // =====================================================
                        // Time Panel
                        // =====================================================
                        RowLayout {
                            id: timePanel
                            visible: control.mode !== AU.PickerMode.Date
                            Layout.alignment: Qt.AlignTop | Qt.AlignHCenter
                            spacing: 4

                            // HR Column
                            ColumnLayout {
                                spacing: 4

                                AU.Text {
                                    Layout.preferredWidth: 50
                                    horizontalAlignment: Text.AlignHCenter
                                    text: "HR"
                                    typescale: "labelSmall"
                                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                                }

                                ListView {
                                    id: hourList
                                    Layout.preferredWidth: 50
                                    Layout.preferredHeight: 204
                                    clip: true
                                    interactive: false
                                    boundsBehavior: Flickable.StopAtBounds
                                    model: control._hourRowCount
                                    onHeightChanged: {
                                        if (pickerPopup.visible && hourList.height > 0)
                                            hourList.positionViewAtIndex(control._selectedHourRow, ListView.Center)
                                    }
                                    onContentHeightChanged: {
                                        if (pickerPopup.visible && hourList.height > 0 && hourList.contentHeight > hourList.height)
                                            hourList.positionViewAtIndex(control._selectedHourRow, ListView.Center)
                                    }

                                    Rectangle {
                                        id: hourHoverPill
                                        objectName: "dateTimeHourHoverPill"
                                        z: -2
                                        x: 3
                                        width: 44
                                        height: 28
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        y: hourList.originY + hourHoverYSpring.value - hourList.contentY
                                        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                                        opacity: Math.max(0.0, Math.min(1.0, hourHoverOpacitySpring.value))
                                        visible: opacity > 0.005
                                    }

                                    Rectangle {
                                        id: hourPill
                                        z: -1
                                        x: 3
                                        width: 44
                                        height: 28
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        visible: control.hasValue || control._hourDragging
                                        y: hourList.originY + hourPillYSpring.value - hourList.contentY
                                        color: control.AU.ThemeScope.colors.primaryContainer

                                        transform: Scale {
                                            origin.x: 22
                                            origin.y: 14
                                            xScale: 1.0 + hourGrabSpring.value * 0.10
                                            yScale: 1.0 + hourGrabSpring.value * 0.10
                                        }
                                    }

                                    delegate: Item {
                                        id: hourRow
                                        required property int index
                                        readonly property int displayHour: control.use24Hour
                                            ? hourRow.index
                                            : (hourRow.index === 0 ? 12 : hourRow.index)
                                        readonly property bool isSelected: control.hasValue && hourRow.index === control._selectedHourRow

                                        width: 50
                                        height: 28

                                        AU.Text {
                                            anchors.centerIn: hourRow
                                            text: control._pad2(hourRow.displayHour)
                                            typescale: hourRow.isSelected ? "labelLarge" : "bodySmall"
                                            tabularNumbers: true
                                            color: hourRow.isSelected
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    MouseArea {
                                        id: hourPointerArea
                                        objectName: "dateTimeHourMouseArea"
                                        anchors.fill: hourList
                                        z: 3
                                        hoverEnabled: true
                                        preventStealing: true
                                        acceptedButtons: Qt.LeftButton
                                        cursorShape: Qt.PointingHandCursor

                                        onPressed: (mouse) => {
                                            control._hourDragging = true
                                            control._hourPointerY = mouse.y
                                            const maxY = Math.max(0.0, (control._hourRowCount - 1) * 28.0)
                                            control._hourDragY = Math.max(0.0, Math.min(maxY, mouse.y + hourList.contentY - hourList.originY - 14.0))
                                            const row = control._rowAtY(hourList.contentY, hourList.originY, mouse.y, control._hourRowCount)
                                            control._hoveredHourRow = row
                                            control._selectHourRow(row)
                                        }

                                        onPositionChanged: (mouse) => {
                                            control._hourPointerY = mouse.y
                                            const row = control._rowAtY(hourList.contentY, hourList.originY, mouse.y, control._hourRowCount)
                                            const prev = control._hoveredHourRow
                                            control._hoveredHourRow = row
                                            if (row >= 0 && prev < 0)
                                                hourHoverYSpring.snapTo(row * 28.0)
                                            if (control._hourDragging) {
                                                const maxY = Math.max(0.0, (control._hourRowCount - 1) * 28.0)
                                                control._hourDragY = Math.max(0.0, Math.min(maxY, mouse.y + hourList.contentY - hourList.originY - 14.0))
                                                control._selectHourRow(row)
                                            }
                                        }

                                        onReleased: (mouse) => {
                                            if (!control._hourDragging)
                                                return
                                            control._hourDragging = false
                                            const row = control._rowAtY(hourList.contentY, hourList.originY, mouse.y, control._hourRowCount)
                                            control._selectHourRow(row)
                                        }

                                        onCanceled: {
                                            control._hourDragging = false
                                        }

                                        onExited: {
                                            if (!control._hourDragging)
                                                control._hoveredHourRow = -1
                                        }

                                        onWheel: (wheel) => {
                                            const minCY = hourList.originY
                                            const maxCY = hourList.originY + Math.max(0.0, hourList.contentHeight - hourList.height)
                                            hourList.contentY = Math.max(minCY, Math.min(maxCY, hourList.contentY - (wheel.angleDelta.y / 120.0) * 42.0))
                                            const row = control._rowAtY(hourList.contentY, hourList.originY, wheel.y, control._hourRowCount)
                                            const prev = control._hoveredHourRow
                                            control._hoveredHourRow = row
                                            if (row >= 0 && prev < 0)
                                                hourHoverYSpring.snapTo(row * 28.0)
                                            wheel.accepted = true
                                        }
                                    }
                                }
                            }

                            // MIN Column
                            ColumnLayout {
                                spacing: 4

                                AU.Text {
                                    Layout.preferredWidth: 50
                                    horizontalAlignment: Text.AlignHCenter
                                    text: "MIN"
                                    typescale: "labelSmall"
                                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                                }

                                ListView {
                                    id: minuteList
                                    Layout.preferredWidth: 50
                                    Layout.preferredHeight: 204
                                    clip: true
                                    interactive: false
                                    boundsBehavior: Flickable.StopAtBounds
                                    model: control._minuteRowCount
                                    onHeightChanged: {
                                        if (pickerPopup.visible && minuteList.height > 0)
                                            minuteList.positionViewAtIndex(control._selectedMinuteRow, ListView.Center)
                                    }
                                    onContentHeightChanged: {
                                        if (pickerPopup.visible && minuteList.height > 0 && minuteList.contentHeight > minuteList.height)
                                            minuteList.positionViewAtIndex(control._selectedMinuteRow, ListView.Center)
                                    }

                                    Rectangle {
                                        id: minuteHoverPill
                                        objectName: "dateTimeMinuteHoverPill"
                                        z: -2
                                        x: 3
                                        width: 44
                                        height: 28
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        y: minuteList.originY + minuteHoverYSpring.value - minuteList.contentY
                                        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                                        opacity: Math.max(0.0, Math.min(1.0, minuteHoverOpacitySpring.value))
                                        visible: opacity > 0.005
                                    }

                                    Rectangle {
                                        id: minutePill
                                        z: -1
                                        x: 3
                                        width: 44
                                        height: 28
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        visible: control.hasValue || control._minuteDragging
                                        y: minuteList.originY + minutePillYSpring.value - minuteList.contentY
                                        color: control.AU.ThemeScope.colors.primaryContainer

                                        transform: Scale {
                                            origin.x: 22
                                            origin.y: 14
                                            xScale: 1.0 + minuteGrabSpring.value * 0.10
                                            yScale: 1.0 + minuteGrabSpring.value * 0.10
                                        }
                                    }

                                    delegate: Item {
                                        id: minuteRow
                                        required property int index
                                        readonly property int val: Math.min(59, minuteRow.index * control._step)
                                        readonly property bool isSelected: control.hasValue && minuteRow.index === control._selectedMinuteRow

                                        width: 50
                                        height: 28

                                        AU.Text {
                                            anchors.centerIn: minuteRow
                                            text: control._pad2(minuteRow.val)
                                            typescale: minuteRow.isSelected ? "labelLarge" : "bodySmall"
                                            tabularNumbers: true
                                            color: minuteRow.isSelected
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    MouseArea {
                                        id: minutePointerArea
                                        objectName: "dateTimeMinuteMouseArea"
                                        anchors.fill: minuteList
                                        z: 3
                                        hoverEnabled: true
                                        preventStealing: true
                                        acceptedButtons: Qt.LeftButton
                                        cursorShape: Qt.PointingHandCursor

                                        onPressed: (mouse) => {
                                            control._minuteDragging = true
                                            control._minutePointerY = mouse.y
                                            const maxY = Math.max(0.0, (control._minuteRowCount - 1) * 28.0)
                                            control._minuteDragY = Math.max(0.0, Math.min(maxY, mouse.y + minuteList.contentY - minuteList.originY - 14.0))
                                            const row = control._rowAtY(minuteList.contentY, minuteList.originY, mouse.y, control._minuteRowCount)
                                            control._hoveredMinuteRow = row
                                            control._selectMinuteRow(row)
                                        }

                                        onPositionChanged: (mouse) => {
                                            control._minutePointerY = mouse.y
                                            const row = control._rowAtY(minuteList.contentY, minuteList.originY, mouse.y, control._minuteRowCount)
                                            const prev = control._hoveredMinuteRow
                                            control._hoveredMinuteRow = row
                                            if (row >= 0 && prev < 0)
                                                minuteHoverYSpring.snapTo(row * 28.0)
                                            if (control._minuteDragging) {
                                                const maxY = Math.max(0.0, (control._minuteRowCount - 1) * 28.0)
                                                control._minuteDragY = Math.max(0.0, Math.min(maxY, mouse.y + minuteList.contentY - minuteList.originY - 14.0))
                                                control._selectMinuteRow(row)
                                            }
                                        }

                                        onReleased: (mouse) => {
                                            if (!control._minuteDragging)
                                                return
                                            control._minuteDragging = false
                                            const row = control._rowAtY(minuteList.contentY, minuteList.originY, mouse.y, control._minuteRowCount)
                                            control._selectMinuteRow(row)
                                        }

                                        onCanceled: {
                                            control._minuteDragging = false
                                        }

                                        onExited: {
                                            if (!control._minuteDragging)
                                                control._hoveredMinuteRow = -1
                                        }

                                        onWheel: (wheel) => {
                                            const minCY = minuteList.originY
                                            const maxCY = minuteList.originY + Math.max(0.0, minuteList.contentHeight - minuteList.height)
                                            minuteList.contentY = Math.max(minCY, Math.min(maxCY, minuteList.contentY - (wheel.angleDelta.y / 120.0) * 42.0))
                                            const row = control._rowAtY(minuteList.contentY, minuteList.originY, wheel.y, control._minuteRowCount)
                                            const prev = control._hoveredMinuteRow
                                            control._hoveredMinuteRow = row
                                            if (row >= 0 && prev < 0)
                                                minuteHoverYSpring.snapTo(row * 28.0)
                                            wheel.accepted = true
                                        }
                                    }
                                }
                            }

                            // Optional SEC Column
                            ColumnLayout {
                                visible: control.showSeconds
                                spacing: 4

                                AU.Text {
                                    Layout.preferredWidth: 50
                                    horizontalAlignment: Text.AlignHCenter
                                    text: "SEC"
                                    typescale: "labelSmall"
                                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                                }

                                ListView {
                                    id: secondList
                                    Layout.preferredWidth: 50
                                    Layout.preferredHeight: 204
                                    clip: true
                                    interactive: false
                                    boundsBehavior: Flickable.StopAtBounds
                                    model: 60
                                    onHeightChanged: {
                                        if (pickerPopup.visible && control.showSeconds && secondList.height > 0)
                                            secondList.positionViewAtIndex(control._selectedSecondRow, ListView.Center)
                                    }
                                    onContentHeightChanged: {
                                        if (pickerPopup.visible && control.showSeconds && secondList.height > 0 && secondList.contentHeight > secondList.height)
                                            secondList.positionViewAtIndex(control._selectedSecondRow, ListView.Center)
                                    }

                                    Rectangle {
                                        id: secondHoverPill
                                        objectName: "dateTimeSecondHoverPill"
                                        z: -2
                                        x: 3
                                        width: 44
                                        height: 28
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        y: secondList.originY + secondHoverYSpring.value - secondList.contentY
                                        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                                        opacity: Math.max(0.0, Math.min(1.0, secondHoverOpacitySpring.value))
                                        visible: opacity > 0.005
                                    }

                                    Rectangle {
                                        id: secondPill
                                        z: -1
                                        x: 3
                                        width: 44
                                        height: 28
                                        radius: control.AU.ThemeScope.metrics.radiusSm
                                        antialiasing: true
                                        visible: control.hasValue || control._secondDragging
                                        y: secondList.originY + secondPillYSpring.value - secondList.contentY
                                        color: control.AU.ThemeScope.colors.primaryContainer

                                        transform: Scale {
                                            origin.x: 22
                                            origin.y: 14
                                            xScale: 1.0 + secondGrabSpring.value * 0.10
                                            yScale: 1.0 + secondGrabSpring.value * 0.10
                                        }
                                    }

                                    delegate: Item {
                                        id: secondRow
                                        required property int index
                                        readonly property bool isSelected: control.hasValue && secondRow.index === control._selectedSecondRow

                                        width: 50
                                        height: 28

                                        AU.Text {
                                            anchors.centerIn: secondRow
                                            text: control._pad2(secondRow.index)
                                            typescale: secondRow.isSelected ? "labelLarge" : "bodySmall"
                                            tabularNumbers: true
                                            color: secondRow.isSelected
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    MouseArea {
                                        id: secondPointerArea
                                        objectName: "dateTimeSecondMouseArea"
                                        anchors.fill: secondList
                                        z: 3
                                        hoverEnabled: true
                                        preventStealing: true
                                        acceptedButtons: Qt.LeftButton
                                        cursorShape: Qt.PointingHandCursor

                                        onPressed: (mouse) => {
                                            control._secondDragging = true
                                            control._secondPointerY = mouse.y
                                            control._secondDragY = Math.max(0.0, Math.min(59.0 * 28.0, mouse.y + secondList.contentY - secondList.originY - 14.0))
                                            const row = control._rowAtY(secondList.contentY, secondList.originY, mouse.y, 60)
                                            control._hoveredSecondRow = row
                                            control._selectSecondRow(row)
                                        }

                                        onPositionChanged: (mouse) => {
                                            control._secondPointerY = mouse.y
                                            const row = control._rowAtY(secondList.contentY, secondList.originY, mouse.y, 60)
                                            const prev = control._hoveredSecondRow
                                            control._hoveredSecondRow = row
                                            if (row >= 0 && prev < 0)
                                                secondHoverYSpring.snapTo(row * 28.0)
                                            if (control._secondDragging) {
                                                control._secondDragY = Math.max(0.0, Math.min(59.0 * 28.0, mouse.y + secondList.contentY - secondList.originY - 14.0))
                                                control._selectSecondRow(row)
                                            }
                                        }

                                        onReleased: (mouse) => {
                                            if (!control._secondDragging)
                                                return
                                            control._secondDragging = false
                                            const row = control._rowAtY(secondList.contentY, secondList.originY, mouse.y, 60)
                                            control._selectSecondRow(row)
                                        }

                                        onCanceled: {
                                            control._secondDragging = false
                                        }

                                        onExited: {
                                            if (!control._secondDragging)
                                                control._hoveredSecondRow = -1
                                        }

                                        onWheel: (wheel) => {
                                            const minCY = secondList.originY
                                            const maxCY = secondList.originY + Math.max(0.0, secondList.contentHeight - secondList.height)
                                            secondList.contentY = Math.max(minCY, Math.min(maxCY, secondList.contentY - (wheel.angleDelta.y / 120.0) * 42.0))
                                            const row = control._rowAtY(secondList.contentY, secondList.originY, wheel.y, 60)
                                            const prev = control._hoveredSecondRow
                                            control._hoveredSecondRow = row
                                            if (row >= 0 && prev < 0)
                                                secondHoverYSpring.snapTo(row * 28.0)
                                            wheel.accepted = true
                                        }
                                    }
                                }
                            }

                            // Optional AM/PM Column
                            ColumnLayout {
                                visible: !control.use24Hour
                                Layout.alignment: Qt.AlignTop
                                spacing: 4

                                AU.Text {
                                    Layout.preferredWidth: 50
                                    horizontalAlignment: Text.AlignHCenter
                                    text: "AM/PM"
                                    typescale: "labelSmall"
                                    color: control.AU.ThemeScope.colors.onSurfaceVariant
                                }

                                Rectangle {
                                    id: amPmTrack
                                    objectName: "dateTimeAmPmTrack"
                                    Layout.preferredWidth: 48
                                    Layout.preferredHeight: 68
                                    Layout.alignment: Qt.AlignHCenter
                                    radius: control.AU.ThemeScope.metrics.radiusSm
                                    color: !control.enabled
                                        ? control.AU.ThemeScope.colors.surfaceContainer
                                        : (control.AU.ThemeScope.effectiveDark
                                            ? control.AU.ThemeScope.colors.surfaceContainerLowest
                                            : control.AU.ThemeScope.colors.surfaceContainerHigh)
                                    border.width: AU.Theme.contrastLevel >= 0.8 ? AU.Theme.hairline : 0
                                    border.color: control.AU.ThemeScope.colors.outlineVariant

                                    Rectangle {
                                        id: amPmHoverPill
                                        z: 0
                                        x: 3
                                        y: 3 + amPmHoverYSpring.value
                                        width: 42
                                        height: 31
                                        radius: Math.max(3, control.AU.ThemeScope.metrics.radiusSm - 2)
                                        antialiasing: true
                                        color: AU.Theme.withAlpha(control.AU.ThemeScope.colors.onSurface, 0.08)
                                        opacity: Math.max(0.0, Math.min(1.0, amPmHoverOpacitySpring.value))
                                        visible: opacity > 0.005
                                    }

                                    Rectangle {
                                        id: amPmActivePill
                                        z: 1
                                        x: 3
                                        y: 3 + amPmPillYSpring.value
                                        width: 42
                                        height: 31
                                        radius: Math.max(3, control.AU.ThemeScope.metrics.radiusSm - 2)
                                        antialiasing: true
                                        visible: control.hasValue || control._amPmDragging
                                        color: control.AU.ThemeScope.colors.primaryContainer
                                        border.width: AU.Theme.hairline
                                        border.color: control.AU.ThemeScope.colors.primary

                                        transform: Scale {
                                            origin.x: 21
                                            origin.y: 15.5
                                            xScale: 1.0 + amPmGrabSpring.value * 0.10
                                            yScale: 1.0 + amPmGrabSpring.value * 0.10
                                        }
                                    }

                                    Item {
                                        x: 3
                                        y: 3
                                        width: 42
                                        height: 31
                                        z: 2

                                        AU.Text {
                                            anchors.centerIn: parent
                                            text: "AM"
                                            typescale: (control.hasValue && control._selectedAmPmIdx === 0) ? "labelLarge" : "bodySmall"
                                            color: (control.hasValue && control._selectedAmPmIdx === 0)
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    Item {
                                        x: 3
                                        y: 34
                                        width: 42
                                        height: 31
                                        z: 2

                                        AU.Text {
                                            anchors.centerIn: parent
                                            text: "PM"
                                            typescale: (control.hasValue && control._selectedAmPmIdx === 1) ? "labelLarge" : "bodySmall"
                                            color: (control.hasValue && control._selectedAmPmIdx === 1)
                                                ? control.AU.ThemeScope.colors.onPrimaryContainer
                                                : control.AU.ThemeScope.colors.onSurface
                                        }
                                    }

                                    MouseArea {
                                        id: amPmPointerArea
                                        objectName: "dateTimeAmPmMouseArea"
                                        anchors.fill: amPmTrack
                                        z: 3
                                        hoverEnabled: true
                                        preventStealing: true
                                        acceptedButtons: Qt.LeftButton
                                        cursorShape: Qt.PointingHandCursor

                                        onPressed: (mouse) => {
                                            control._amPmDragging = true
                                            control._amPmDragY = Math.max(0.0, Math.min(31.0, mouse.y - 18.5))
                                            const idx = mouse.y < amPmTrack.height * 0.5 ? 0 : 1
                                            control._hoveredAmPmIdx = idx
                                            control.setTime((control.hour % 12) + (idx * 12), control.minute, control.second)
                                        }

                                        onPositionChanged: (mouse) => {
                                            const idx = mouse.y < amPmTrack.height * 0.5 ? 0 : 1
                                            const prev = control._hoveredAmPmIdx
                                            control._hoveredAmPmIdx = idx
                                            if (prev < 0)
                                                amPmHoverYSpring.snapTo(idx * 31.0)
                                            if (control._amPmDragging) {
                                                control._amPmDragY = Math.max(0.0, Math.min(31.0, mouse.y - 18.5))
                                                control.setTime((control.hour % 12) + (idx * 12), control.minute, control.second)
                                            }
                                        }

                                        onReleased: (mouse) => {
                                            if (!control._amPmDragging)
                                                return
                                            control._amPmDragging = false
                                            const idx = mouse.y < amPmTrack.height * 0.5 ? 0 : 1
                                            control.setTime((control.hour % 12) + (idx * 12), control.minute, control.second)
                                        }

                                        onCanceled: {
                                            control._amPmDragging = false
                                        }

                                        onExited: {
                                            if (!control._amPmDragging)
                                                control._hoveredAmPmIdx = -1
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Footer Divider & Action Bar
                    AU.Divider {
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        AU.Button {
                            text: control.mode === AU.PickerMode.Date ? "Today" : "Now"
                            variant: AU.ButtonVariant.Text
                            tone: AU.Tone.Primary
                            controlSize: AU.ControlSize.Small
                            onClicked: {
                                if (control.mode === AU.PickerMode.Date) {
                                    const now = new Date()
                                    control.setDate(now.getFullYear(), now.getMonth() + 1, now.getDate())
                                    control.accepted()
                                    control.closePopup()
                                } else {
                                    control.setNow()
                                }
                            }
                        }

                        AU.Text {
                            visible: control.mode === AU.PickerMode.DateTime
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: control.hasValue ? control.formattedText : control._effectivePlaceholder
                            typescale: "labelSmall"
                            tabularNumbers: true
                            color: control.AU.ThemeScope.colors.onSurfaceVariant
                            elide: Text.ElideRight
                        }

                        Item {
                            visible: control.mode !== AU.PickerMode.DateTime
                            Layout.fillWidth: true
                        }

                        AU.Button {
                            visible: control.mode === AU.PickerMode.Date && control.clearable
                            text: "Clear"
                            variant: AU.ButtonVariant.Text
                            tone: AU.Tone.Neutral
                            controlSize: AU.ControlSize.Small
                            onClicked: {
                                control.clear()
                                control.closePopup()
                            }
                        }

                        AU.Button {
                            visible: control.mode !== AU.PickerMode.Date
                            text: "Done"
                            variant: AU.ButtonVariant.Filled
                            tone: AU.Tone.Primary
                            controlSize: AU.ControlSize.Small
                            onClicked: {
                                control.accepted()
                                control.closePopup()
                            }
                        }
                    }
                }
            }
        }
    }
