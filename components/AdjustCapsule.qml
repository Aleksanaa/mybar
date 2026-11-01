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
        spacing: Theme.gap

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.gap

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.iconPath(`brightness-${root.sysStats.brightness.approx}-symbolic`)
                implicitSize: Theme.iconSmall
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.brightness.value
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
                source: Quickshell.iconPath(`audio-volume-${root.sysStats.volume.approx}-symbolic`)
                implicitSize: Theme.iconSmall
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            MyPillBar {
                anchors.verticalCenter: parent.verticalCenter
                progress: root.sysStats.volume.value
                vertical: true
                implicitHeight: Theme.pillLength
                implicitWidth: Theme.pillThickness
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
