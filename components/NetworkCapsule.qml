import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

MyCapsule {
    id: networkCapsuleRoot

    property bool active: false
    signal activated()

    implicitHeight: Theme.capsuleBase

    Column {
        anchors.centerIn: parent

        Row {
            anchors.horizontalCenter: parent.horizontalCenter

            IconImage {
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: Theme.iconTiny
                source: Quickshell.iconPath("go-up-symbolic")
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            Column {
                spacing: Theme.gapOverlap

                Text {
                    text: root.sysStats.net.up
                    font.pixelSize: Theme.fontSizeTiny
                    color: Theme.fg
                    font.bold: true
                    font.family: Theme.globalFont
                }
                Text {
                    text: root.sysStats.net.up_unit
                    font.pixelSize: Theme.fontSizeTiny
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
                implicitSize: Theme.iconTiny
                source: Quickshell.iconPath("go-down-symbolic")
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: Theme.accent
                }
            }

            Column {
                spacing: Theme.gapOverlap

                Text {
                    text: root.sysStats.net.down
                    font.pixelSize: Theme.fontSizeTiny
                    color: Theme.fg
                    font.bold: true
                    font.family: Theme.globalFont
                }
                Text {
                    text: root.sysStats.net.down_unit
                    font.pixelSize: Theme.fontSizeTiny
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
