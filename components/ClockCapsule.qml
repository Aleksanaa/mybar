import QtQuick
import QtQuick.Layouts

MyCapsule {
    id: clockCapsuleRoot

    property bool active: false
    signal activated()

    border.width: 0
    implicitHeight: clockColumn.implicitHeight + 8

    Column {
        id: clockColumn
        anchors.centerIn: parent
        spacing: Theme.clockLineSpacing

        Text {
            id: hours
            text: "00"
            font.pixelSize: Theme.fontSizeClock
            color: Theme.accent
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
            font.family: Theme.globalFont
        }

        Text {
            id: minutes
            text: "00"
            font.pixelSize: Theme.fontSizeClock
            color: Theme.fg
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
            font.family: Theme.globalFont
        }
    }

    TapHandler {
        onTapped: clockCapsuleRoot.activated()
    }

    MyPopup {
        id: clockDetailPopup
        target: clockCapsuleRoot
        active: clockCapsuleRoot.active

        // Reopening the popup always lands on the current month.
        onActiveChanged: if (clockDetailPopup.active)
            calendar.backToToday()

        MyCalendar {
            id: calendar
            width: parent.width
        }
    }

    Timer {
        interval: 1000 // update every second
        running: true
        repeat: true
        onTriggered: {
            var date = new Date();
            hours.text = Qt.formatDateTime(date, "hh");
            minutes.text = Qt.formatDateTime(date, "mm");
        }
    }
}
