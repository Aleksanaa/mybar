import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

MyCapsule {
    id: trayCapsuleRoot

    signal menuRequested(var menuHandle, var target)

    implicitHeight: Math.max(trayColumn.implicitHeight + Theme.gapLarge, 10)

    Column {
        id: trayColumn
        anchors.centerIn: parent
        Repeater {
            model: SystemTray.items

            delegate: MouseArea {
                implicitWidth: Theme.iconBase
                implicitHeight: Theme.iconBase
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                visible: modelData.status !== 0

                IconImage {
                    implicitWidth: modelData.id.includes("Telegram") ? Theme.iconCompact : Theme.iconBase
                    implicitHeight: Theme.iconBase
                    anchors.centerIn: parent
                    source: modelData.icon || Quickshell.iconPath("image-missing")
                    layer.enabled: true
                    layer.effect: ColorOverlay {
                        color: "#bac2de"
                    }
                }

                function showMenu(mouse) {
                    trayCapsuleRoot.menuRequested(modelData.menu, parent);
                }

                // Handle interaction
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        modelData.activate(); // Left-click to activate (usually opens the main interface)
                    } else if (mouse.button === Qt.RightButton) {
                        showMenu(mouse);
                    }
                }

                onPressAndHold: mouse => showMenu(mouse)
            }
        }
    }
}
