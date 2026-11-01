import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

MyCapsule {
    id: adjustCapsuleRoot

    property bool active: false
    signal activated()

    implicitHeight: adjustColumn.implicitHeight + 8

    Column {
        id: adjustColumn
        anchors.centerIn: parent
        spacing: 4

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath(`brightness-${root.sysStats.brightness.approx}-symbolic`)
                implicitSize: 14
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.brightness.value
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
                source: Quickshell.iconPath(`audio-volume-${root.sysStats.volume.approx}-symbolic`)
                implicitSize: 14
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.volume.value
                vertical: true
                implicitHeight: 20
                implicitWidth: 6
            }
        }
    }

    TapHandler {
        onTapped: adjustCapsuleRoot.activated()
    }

    AdjustPopup {
        target: adjustCapsuleRoot
        active: adjustCapsuleRoot.active
    }
}
