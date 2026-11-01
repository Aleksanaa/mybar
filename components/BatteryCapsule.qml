import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

MyCapsule {
    id: batteryCapsuleRoot

    property bool active: false
    signal activated()

    implicitHeight: batteryColumn.implicitHeight + 8

    Column {
        id: batteryColumn
        anchors.centerIn: parent
        spacing: Theme.gap

        Row {
            IconImage {
                source: Quickshell.iconPath(`battery-${root.sysStats.bat.approx}${root.sysStats.bat.charging ? "-charging" : ""}-symbolic`)
                implicitSize: Theme.iconMedium
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.sysStats.bat.value
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.fg
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
                font.family: Theme.globalFont
                visible: root.sysStats.bat.value != 100
            }
        }

        IconImage {
            anchors.horizontalCenter: parent.horizontalCenter
            source: Quickshell.iconPath(`power-profile-${root.sysStats.power_profile}-symbolic`)
            implicitSize: Theme.iconMedium
            layer.enabled: true
            layer.effect: ColorOverlay {
                color: Theme.accent
            }
        }

        IconImage {
            anchors.horizontalCenter: parent.horizontalCenter
            source: Quickshell.iconPath(`my-caffeine-${root.sysStats.swayidle.active ? "off" : "on"}-symbolic`)
            implicitSize: Theme.iconMedium
            layer.enabled: true
            layer.effect: ColorOverlay {
                color: Theme.accent
            }
        }
    }

    TapHandler {
        onTapped: batteryCapsuleRoot.activated()
    }

    BatteryPopup {
        target: batteryCapsuleRoot
        active: batteryCapsuleRoot.active
    }
}
