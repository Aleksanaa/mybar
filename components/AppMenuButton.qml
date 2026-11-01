import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

IconImage {
    id: appMenuButtonRoot

    property bool active: false

    signal activated()
    signal menuRequested()
    signal commandRequested(var command)
    signal dismissed()

    source: Qt.resolvedUrl("../nix-snowflake-colours.svg")
    implicitSize: 28

    TapHandler {
        onTapped: appMenuButtonRoot.activated()
        onLongPressed: appMenuButtonRoot.menuRequested()
    }

    MyPopup {
        id: appMenuPopup
        target: appMenuButtonRoot
        active: appMenuButtonRoot.active

        Column {
            spacing: 4
            Repeater {
                model: [
                    {
                        text: "Applications",
                        icon: "applications-all-symbolic",
                        cmd: ["vicinae", "vicinae://extensions/vicinae/system/browse-apps"]
                    },
                    {
                        text: "Clipboard",
                        icon: "edit-paste-symbolic",
                        cmd: ["vicinae", "vicinae://extensions/vicinae/clipboard/history"]
                    },
                    {
                        text: "Switch Windows",
                        icon: "focus-windows-symbolic",
                        cmd: ["vicinae", "vicinae://extensions/vicinae/wm/switch-windows"]
                    },
                    {
                        text: "Select Emojis",
                        icon: "emoji-people-symbolic",
                        cmd: ["vicinae", "vicinae://extensions/vicinae/core/search-emojis"]
                    },
                    {
                        text: "Terminal",
                        icon: "utilities-terminal-symbolic",
                        cmd: ["alacritty", "msg", "create-window"]
                    },
                    {
                        text: "File Manager",
                        icon: "system-file-manager-symbolic",
                        cmd: ["nautilus", "--new-window"]
                    }
                ]
                Rectangle {
                    width: 200
                    height: 32
                    color: itemHover.hovered ? Theme.border : "transparent"
                    radius: 4
                    Process {
                        id: itemRunner
                        command: modelData.cmd
                    }
                    Row {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 8
                        IconImage {
                            source: Quickshell.iconPath(modelData.icon)
                            implicitSize: 20
                            anchors.verticalCenter: parent.verticalCenter
                            layer.enabled: true
                            layer.effect: ColorOverlay {
                                color: Theme.accent
                            }
                        }
                        Text {
                            text: modelData.text
                            color: Theme.fg
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 14
                        }
                    }

                    HoverHandler {
                        id: itemHover
                    }

                    TapHandler {
                        onTapped: {
                            itemRunner.running = true;
                            if (modelData.cmd && modelData.cmd[0] === "vicinae") {
                                appMenuButtonRoot.commandRequested(modelData.cmd);
                            } else {
                                appMenuButtonRoot.dismissed();
                            }
                        }
                    }
                }
            }
        }
    }
}
