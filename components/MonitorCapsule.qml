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
        spacing: Theme.gap

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.gap

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath("cpu-symbolic")
                implicitSize: Theme.iconSmall
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.cpu
                vertical: true
                implicitHeight: Theme.pillLength
                implicitWidth: Theme.pillThickness
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.gap

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath("memory-symbolic")
                implicitSize: Theme.iconSmall
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.mem
                vertical: true
                implicitHeight: Theme.pillLength
                implicitWidth: Theme.pillThickness
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.gap

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath("sensors-temperature-symbolic")
                implicitSize: Theme.iconSmall
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.temp
                vertical: true
                implicitHeight: Theme.pillLength
                implicitWidth: Theme.pillThickness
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
