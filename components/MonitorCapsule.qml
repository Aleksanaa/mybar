import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

MyCapsule {
    id: monitorCapsuleRoot

    property bool active: false
    signal activated()

    implicitHeight: monitorColumn.implicitHeight + 8

    Column {
        id: monitorColumn
        anchors.centerIn: parent
        spacing: 4

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath("cpu-symbolic")
                implicitSize: 14
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.cpu
                vertical: true
                implicitHeight: 20
                implicitWidth: 6
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath("memory-symbolic")
                implicitSize: 14
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.mem
                vertical: true
                implicitHeight: 20
                implicitWidth: 6
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath("sensors-temperature-symbolic")
                implicitSize: 14
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.temp
                vertical: true
                implicitHeight: 20
                implicitWidth: 6
            }
        }
    }

    TapHandler {
        onTapped: monitorCapsuleRoot.activated()
    }

    MonitorPopup {
        target: monitorCapsuleRoot
        active: monitorCapsuleRoot.active
    }
}
