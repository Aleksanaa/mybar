import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

MyCapsule {
    id: networkCapsuleRoot

    property bool active: false
    signal activated()

    implicitHeight: 40

    Column {
        anchors.centerIn: parent

        Row {
            anchors.horizontalCenter: parent.horizontalCenter

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 8
                source: Quickshell.iconPath("go-up-symbolic")
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            Column {
                spacing: -4

                Text {
                    text: root.sysStats.net.up
                    font.pixelSize: 8
                    color: Theme.fg
                    font.bold: true
                    font.family: Theme.globalFont
                }
                Text {
                    text: root.sysStats.net.up_unit
                    font.pixelSize: 8
                    color: Theme.fg
                    font.bold: true
                    font.family: Theme.globalFont
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 8
                source: Quickshell.iconPath("go-down-symbolic")
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            Column {
                spacing: -4

                Text {
                    text: root.sysStats.net.down
                    font.pixelSize: 8
                    color: Theme.fg
                    font.bold: true
                    font.family: Theme.globalFont
                }
                Text {
                    text: root.sysStats.net.down_unit
                    font.pixelSize: 8
                    color: Theme.fg
                    font.bold: true
                    font.family: Theme.globalFont
                }
            }
        }
    }

    TapHandler {
        onTapped: networkCapsuleRoot.activated()
    }

    NetworkPopup {
        target: networkCapsuleRoot
        active: networkCapsuleRoot.active
    }
}
