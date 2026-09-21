import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects

// A month view: a weekday header over a six-week grid.
//
// The cells are laid out by hand instead of with DayOfWeekRow/MonthGrid.
// Those size their columns independently -- the header is a Row of
// intrinsically sized labels, the grid is a Grid of fixed 25px cells -- so the
// weekday names never line up with the dates under them, and the grid is wider
// than the popup. Their model's `today` role also lands on the wrong day, so
// the highlight sat on yesterday; here today is worked out in plain JS.
Item {
    id: root

    /// Decides the weekday names, which day starts the week, and which days
    /// are the weekend. The month title and the footer follow the system
    /// locale, through Qt.formatDateTime.
    property var locale: Qt.locale("zh_CN")
    /// Height of a day cell. The width is a seventh of the calendar.
    property int cellHeight: 26

    property int month: root.today.getMonth()
    property int year: root.today.getFullYear()

    /// Re-read just after midnight, so a calendar left open does not go on
    /// highlighting yesterday. Deliberately a `var` and not a `date`: QML's
    /// date type round-trips through UTC, and days slip in the process.
    property var today: new Date()

    readonly property real cellWidth: root.width / 7
    readonly property int firstDayOfWeek: root.locale.firstDayOfWeek

    readonly property bool onToday: root.month === root.today.getMonth() && root.year === root.today.getFullYear()

    /// The first cell of the grid: the start of the week containing the 1st.
    readonly property var gridStart: {
        const first = new Date(root.year, root.month, 1);
        const lead = (first.getDay() - root.firstDayOfWeek + 7) % 7;
        return new Date(root.year, root.month, 1 - lead);
    }

    /// Whatever the locale does not count as a working day.
    readonly property var weekendDays: {
        const working = root.locale.weekDays;
        const weekend = [];
        for (let day = 0; day < 7; day++) {
            if (working.indexOf(day) === -1)
                weekend.push(day);
        }
        return weekend;
    }

    function step(months) {
        // Day 1 of an out-of-range month: the Date constructor rolls the year
        // over for us.
        const shown = new Date(root.year, root.month + months, 1);
        root.month = shown.getMonth();
        root.year = shown.getFullYear();
    }

    function backToToday() {
        root.month = root.today.getMonth();
        root.year = root.today.getFullYear();
    }

    function isToday(date) {
        return date.getDate() === root.today.getDate() && date.getMonth() === root.today.getMonth() && date.getFullYear() === root.today.getFullYear();
    }

    function isWeekend(dayOfWeek) {
        return root.weekendDays.indexOf(dayOfWeek) !== -1;
    }

    /// The narrow weekday name ("M", "一"), or the short one where the locale
    /// has no narrow form.
    function weekdayName(dayOfWeek) {
        const narrow = root.locale.dayName(dayOfWeek, Locale.NarrowFormat);
        return narrow !== "" ? narrow : root.locale.dayName(dayOfWeek, Locale.ShortFormat);
    }

    implicitWidth: 200
    implicitHeight: mainLayout.implicitHeight

    // Spinning the wheel anywhere over the calendar walks through the months.
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.step(event.angleDelta.y > 0 ? -1 : 1)
    }

    // One tick a day rather than a clock ticking in the background: the only
    // thing that changes is which cell is today.
    Timer {
        id: midnight

        function untilMidnight() {
            const now = new Date();
            const next = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 0, 0, 2);
            return Math.max(1000, next.getTime() - now.getTime());
        }

        interval: midnight.untilMidnight()
        running: true
        repeat: true
        onTriggered: {
            root.today = new Date();
            // Re-aim at the next midnight, or the tick drifts to whatever time
            // of day the bar happened to start.
            midnight.interval = midnight.untilMidnight();
        }
    }

    Column {
        id: mainLayout

        width: parent.width
        spacing: 6

        RowLayout {
            id: monthHeader

            width: parent.width

            Button {
                id: prevButton

                flat: true
                background: null
                onClicked: root.step(-1)

                contentItem: IconImage {
                    source: Quickshell.iconPath("go-previous-symbolic")
                    implicitSize: 16
                    layer.enabled: true
                    layer.effect: ColorOverlay {
                        color: prevButton.hovered ? Theme.accent : Theme.fg
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: Qt.formatDateTime(new Date(root.year, root.month, 1), "MMMM yyyy")
                color: Theme.fg
                font.pixelSize: 16
                font.family: Theme.globalFont
                horizontalAlignment: Text.AlignHCenter
            }

            Button {
                id: nextButton

                flat: true
                background: null
                onClicked: root.step(1)

                contentItem: IconImage {
                    source: Quickshell.iconPath("go-next-symbolic")
                    implicitSize: 16
                    layer.enabled: true
                    layer.effect: ColorOverlay {
                        color: nextButton.hovered ? Theme.accent : Theme.fg
                    }
                }
            }
        }

        // The weekday header. It shares the column geometry of the grid below,
        // which is the whole point of laying both out by hand.
        Item {
            width: parent.width
            height: 18

            Repeater {
                model: 7

                Text {
                    required property int index

                    readonly property int dayOfWeek: (root.firstDayOfWeek + index) % 7

                    x: Math.round(index * root.cellWidth)
                    width: Math.round((index + 1) * root.cellWidth) - x
                    height: parent.height
                    text: root.weekdayName(dayOfWeek)
                    color: root.isWeekend(dayOfWeek) ? Theme.peach : Theme.accent
                    font.bold: true
                    font.pixelSize: 14
                    font.family: Theme.globalFont
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.border
        }

        Item {
            width: parent.width
            height: 6 * root.cellHeight

            Repeater {
                // Six weeks is always enough, and a fixed row count keeps the
                // popup from resizing as you step through the months.
                model: 42

                Rectangle {
                    id: cell

                    required property int index

                    readonly property var date: new Date(root.gridStart.getFullYear(), root.gridStart.getMonth(), root.gridStart.getDate() + index)
                    readonly property bool inMonth: cell.date.getMonth() === root.month
                    readonly property bool isToday: root.isToday(cell.date)

                    x: Math.round((index % 7) * root.cellWidth)
                    y: Math.floor(index / 7) * root.cellHeight
                    width: Math.round((index % 7 + 1) * root.cellWidth) - x
                    height: root.cellHeight

                    radius: 4
                    color: cell.isToday ? Theme.accent : dayHover.hovered ? Theme.capsule : "transparent"
                    // Days spilling in from the neighbouring months are dimmed.
                    opacity: cell.inMonth ? 1.0 : 0.35

                    Text {
                        anchors.centerIn: parent
                        text: cell.date.getDate()
                        color: cell.isToday ? Theme.bg : root.isWeekend(cell.date.getDay()) ? Theme.peach : Theme.fg
                        font.bold: cell.isToday
                        font.pixelSize: 14
                        font.family: Theme.globalFont
                    }

                    HoverHandler {
                        id: dayHover
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.border
        }

        // Today's date in full, which doubles as the way back once you have
        // wandered off into another month. Always here, so the popup keeps a
        // steady height.
        Text {
            id: todayLabel

            width: parent.width
            text: Qt.formatDateTime(root.today, "dddd, d MMMM yyyy")
            color: root.onToday ? Theme.fg : backHover.hovered ? Theme.accent : Theme.fg
            opacity: root.onToday ? 0.5 : 1.0
            font.pixelSize: 12
            font.family: Theme.globalFont
            horizontalAlignment: Text.AlignHCenter

            HoverHandler {
                id: backHover

                enabled: !root.onToday
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                enabled: !root.onToday
                onTapped: root.backToToday()
            }
        }
    }
}
