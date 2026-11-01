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
    implicitSize: Theme.iconLarge

    TapHandler {
        onTapped: appMenuButtonRoot.activated()
        onLongPressed: appMenuButtonRoot.menuRequested()
    }

    MyPopup {
        id: appMenuPopup
        target: appMenuButtonRoot
        active: appMenuButtonRoot.active

        Column {
            spacing: Theme.gap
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
            width: Theme.menuItemWidth
            height: Theme.menuItemHeight
                    color: itemHover.hovered ? Theme.border : "transparent"
                    radius: Theme.radiusSmall
                    Process {
                        id: itemRunner
                        command: modelData.cmd
                    }
                    Row {
                        anchors.fill: parent
                anchors.margins: Theme.gapLarge
                spacing: Theme.gapLarge
                        IconImage {
                            source: Quickshell.iconPath(modelData.icon)
                            implicitSize: Theme.iconBase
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
                            font.pixelSize: Theme.fontSizeMedium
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
