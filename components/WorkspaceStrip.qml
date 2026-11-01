import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

Column {
    id: workspaceStripRoot

    property var workspaces: []
    property int revision: 0
    property var currentPopup: null

    signal actionRequested(var event)
    signal popupRequested(var popup)

    function workspaceList(workspaces) {
        if (!workspaces)
            return [];
        var list = [];
        for (var key in workspaces) {
            if (workspaces[key] === null)
                continue;
            list.push(workspaces[key]);
        }
        return list.sort(function (a, b) {
            return a.idx - b.idx;
        });
    }

    function windowList(windows) {
        if (!windows)
            return [];
        var list = [];
        for (var key in windows) {
            var win = windows[key];
            if (win === null)
                continue;

            // Create a new object manually to avoid modifying the input data
            // and avoid compatibility issues with the spread operator.
            var newWin = {};
            for (var prop in win) {
                newWin[prop] = win[prop];
            }
            newWin.id = key;
            list.push(newWin);
        }
        return list;
    }

    spacing: 4

    Repeater {
        model: {
            workspaceStripRoot.revision;
            return workspaceStripRoot.workspaceList(workspaceStripRoot.workspaces);
        }
        delegate: MyCapsule {
            id: wsCapsule
            height: modelData.is_focused ? 32 : 20
            border.width: modelData.is_focused ? 2 : 0
            Text {
                text: modelData.idx
                anchors.centerIn: parent
                font.family: Theme.globalFont
                color: Theme.fg
                font.pixelSize: 16
            }

            TapHandler {
                onTapped: workspaceStripRoot.actionRequested({
                    "action": "focus-workspace",
                    "index": modelData.idx
                })
                onLongPressed: workspaceStripRoot.popupRequested(wsPopup)
            }

            MyPopup {
                id: wsPopup
                target: wsCapsule
                active: workspaceStripRoot.currentPopup === wsPopup

                Column {
                    spacing: 4
                    Text {
                        text: "Workspace " + modelData.idx
                        font.bold: true
                        color: Theme.fg
                        font.family: Theme.globalFont
                    }

                    Repeater {
                        model: modelData.windows ? workspaceStripRoot.windowList(modelData.windows) : []
                        delegate: Rectangle {
                            width: 200
                            height: 32
                            color: modelData.is_focused ? Theme.border : "transparent"
                            radius: 4

                            Row {
                                anchors.fill: parent
                                anchors.margins: 4
                                spacing: 4

                                // Focus area: Icon and Title
                                Item {
                                    height: parent.height
                                    width: 160 // Reserve space for close button

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: 4
                                        spacing: 8
                                        IconImage {
                                            source: Theme.resolveAppIcon(modelData.app_id, "", "image-missing")
                                            implicitSize: 20
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Text {
                                            text: modelData.title || "Unknown"
                                            color: Theme.fg
                                            anchors.verticalCenter: parent.verticalCenter
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                            width: 120
                                        }
                                    }

                                    TapHandler {
                                        onTapped: {
                                            workspaceStripRoot.actionRequested({
                                                "action": "focus-window",
                                                "id": parseInt(modelData.id)
                                            });
                                            workspaceStripRoot.popupRequested(null);
                                        }
                                    }
                                }

                                // Close button area
                                Item {
                                    width: 32
                                    height: 32
                                    anchors.verticalCenter: parent.verticalCenter

                                    IconImage {
                                        anchors.centerIn: parent
                                        source: Quickshell.iconPath("window-close-symbolic")
                                        implicitSize: 20
                                        layer.enabled: true
                                        layer.effect: ColorOverlay {
                                            color: closeHover.hovered ? "#f38ba8" : Theme.capsule
                                        }
                                    }

                                    HoverHandler {
                                        id: closeHover
                                    }

                                    TapHandler {
                                        onTapped: workspaceStripRoot.actionRequested({
                                            "action": "close-window-by-id",
                                            "id": parseInt(modelData.id)
                                        })
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
