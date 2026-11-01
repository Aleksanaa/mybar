//@ pragma IconTheme Papirus-Dark
//@ pragma UseQApplication

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects
import "components"

ShellRoot {
    id: root

    property real lastBrightness: 0.5
    property real lastVolume: 0.5
    property string lastVolumeApprox: ""

    // Incremented after every stats update so child components can invalidate
    // bindings even when a nested object was mutated in place.
    property int statsRevision: 0

    property var sysStats: ({
            "cpu": 0.01,
            "cpus": [],
            "cpu_freq": {
                "current": 0.0,
                "max": 0.0
            },
            "mem": 0.01,
            "swap": 0.01,
            "temp": 0.01,
            "temp_c": 0,
            "bat": {
                "value": "XX",
                "approx": "050",
                "charging": true,
                "time_to_empty": 0,
                "time_to_full": 0,
                "state": 0,
                "energy_rate": 0.0,
                "voltage": 0.0,
                "capacity": 100.0
            },
            "bat_history": [],
            "net": {
                "up": "X.XX",
                "up_unit": "B/s",
                "up_raw": 0.0,
                "down": "X.XX",
                "down_unit": "B/s",
                "down_raw": 0.0
            },
            "power_profile": "balanced",
            "brightness": {
                "value": 0.01,
                "approx": "low"
            },
            "volume": {
                "value": 0.01,
                "approx": "low",
                "sinks": [],
                "current_sink": 0
            },
            "visualizer": new Array(24).fill(0),
            "mpris": null,
            "swayidle": {
                "active": true
            },
            "notifications": {
                "list": [],
                "dnd": false
            }
        })

    function recursiveUpdate(target, source) {
        function update(t, s) {
            for (var key in s) {
                if (s[key] === null) {
                    delete t[key];
                    continue;
                }
                // if target is missing this key or is null, create an empty object first
                if (typeof s[key] === 'object' && !Array.isArray(s[key])) {
                    if (t[key] === undefined || t[key] === null || typeof t[key] !== 'object') {
                        t[key] = {};
                    }
                    update(t[key], s[key]);
                } else {
                    t[key] = s[key];
                }
            }
        }

        update(target, source);

        // Explicitly trigger signals for top-level keys updated
        for (var key in source) {
            if (target.hasOwnProperty(key + "Changed")) {
                target[key + "Changed"]();
            }
        }

        // Force trigger UI update signal
        root.sysStatsChanged();
        root.statsRevision++;
    }

    Process {
        id: pyMonitor
        command: ["python3", "main.py"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                if (!data)
                    return;

                try {
                    let cleanData = data.trim();
                    let jsonObject = JSON.parse(cleanData);

                    root.recursiveUpdate(root.sysStats, jsonObject);

                    if (jsonObject.notifications !== undefined) {
                        notificationPanel.updateTrigger++;
                    }

                    // Check for OSD updates after full packet update
                    if (jsonObject.brightness !== undefined) {
                        if (Math.abs(root.sysStats.brightness.value - lastBrightness) > 0.005) {
                            if (!adjustCapsule.active) {
                                osd.show("brightness", root.sysStats.brightness.value, root.sysStats.brightness.approx);
                            }
                            lastBrightness = root.sysStats.brightness.value;
                        }
                    }

                    if (jsonObject.volume !== undefined) {
                        let volumeChanged = Math.abs(root.sysStats.volume.value - lastVolume) > 0.005;
                        let muteChanged = root.sysStats.volume.approx !== lastVolumeApprox;

                        if (volumeChanged || muteChanged) {
                            if (!adjustCapsule.active) {
                                osd.show("volume", root.sysStats.volume.value, root.sysStats.volume.approx);
                            }
                            lastVolume = root.sysStats.volume.value;
                            lastVolumeApprox = root.sysStats.volume.approx;
                        }
                    }

                    if (jsonObject.notification_popup !== undefined) {
                        if (panel.currentPopup !== notificationPanel) {
                            notificationPopup.show(jsonObject.notification_popup);
                        }
                    }

                    if (jsonObject.close_notification_popup !== undefined) {
                        notificationPopup.hideIfIdMatches(jsonObject.close_notification_popup);
                    }

                    if (jsonObject.clear_notification_popup !== undefined) {
                        notificationPopup.visible = false;
                    }
                } catch (e) {
                    console.log("JSON: ", e, "content: ", data);
                }
            }
        }
    }

    Process {
        id: vicinae
        function open() {
            command = ["vicinae", "open"];
            running = true;
        }
        function closeAll() {
            command = ["vicinae", "close"];
            running = true;
        }
    }

    function writeOutput(event) {
        pyMonitor.write(JSON.stringify(event) + "\n");
    }

    PanelWindow {
        id: panel

        anchors {
            right: true
            top: true
            bottom: true
        }

        color: "transparent"

        implicitWidth: Theme.barWidth

        exclusionMode: ExclusionMode.Exclusive

        // Holds the currently visible popup object. null means none are open.
        property QtObject currentPopup: null

        MouseArea {
            anchors.fill: parent
            enabled: panel.currentPopup !== null
            z: 998
            onPressed: {
                if (panel.currentPopup) {
                    if (typeof panel.currentPopup.closeAll === "function") {
                        panel.currentPopup.closeAll();
                    }
                    panel.currentPopup = null;
                }
            } // Clearing this closes the popup
        }

        // RectangularShadow {
        //     anchors.fill: contentRect
        //     radius: contentRect.radius
        //     blur: 5
        //     spread: 0.1
        //     color: "#B811111b"
        //     z: -1
        // }

        TrayMenu {
            id: globalTrayMenu
            backgroundColor: Theme.bg
            borderColor: Theme.border
            textColor: Theme.fg
            highlightColor: Theme.border
            borderRadius: 8
            visible: panel.currentPopup === globalTrayMenu
        }

        Rectangle {
            id: contentRect
            anchors {
                fill: parent
                // topMargin: 8
                // bottomMargin: 8
                // leftMargin: 4
                // rightMargin: 8
            }
            radius: 0

            color: "#ef1e1e2e"
            border.color: Theme.border
            border.width: 1

            WheelHandler {
                id: workspaceWheel
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

                property real accumulated: 0
                property double lastActionAt: 0

                onWheel: event => {
                    const now = Date.now();
                    if (now - lastActionAt < Theme.wheelCooldown)
                        return;

                    const hasAngle = event.angleDelta.y !== 0;
                    const delta = hasAngle ? event.angleDelta.y : event.pixelDelta.y;
                    const step = hasAngle ? Theme.wheelStep : Theme.wheelPixelStep;

                    accumulated += delta;
                    if (Math.abs(accumulated) < step)
                        return;

                    root.writeOutput({
                        "action": accumulated > 0 ? "focus-workspace-up" : "focus-workspace-down"
                    });
                    accumulated = 0;
                    lastActionAt = now;
                }
            }

            DragHandler {
                id: workspaceSwipe
                property real lastTriggerY: 0

                grabPermissions: PointerHandler.CanTakeOverFromAnything
                xAxis.enabled: false
                yAxis.enabled: true

                onActiveChanged: {
                    if (active)
                        lastTriggerY = 0;
                }

                onTranslationChanged: {
                    if (!active)
                        return;

                    const delta = translation.y - lastTriggerY;
                    if (Math.abs(delta) < Theme.swipeThreshold)
                        return;

                    root.writeOutput({
                        "action": delta < 0 ? "focus-workspace-down" : "focus-workspace-up"
                    });
                    lastTriggerY = translation.y;
                }
            }

            ColumnLayout {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.topMargin: Theme.margin
                AppMenuButton {
                    id: nixLogo
                    Layout.alignment: Qt.AlignHCenter
                    active: panel.currentPopup === nixLogo
                    onActivated: {
                        vicinae.open();
                        panel.currentPopup = vicinae;
                    }
                    onMenuRequested: panel.currentPopup = nixLogo
                    onCommandRequested: command => panel.currentPopup = vicinae
                    onDismissed: panel.currentPopup = null
                }

                WorkspaceStrip {
                    workspaces: root.sysStats.workspaces
                    revision: root.statsRevision
                    currentPopup: panel.currentPopup
                    onActionRequested: event => root.writeOutput(event)
                    onPopupRequested: popup => panel.currentPopup = popup
                }

                Rectangle {
                    Layout.preferredWidth: Theme.pillThickness
                    Layout.fillHeight: true
                    color: "#33FFFFFF" // 20% transparent white track
                    radius: Theme.pillThickness / 2

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        implicitHeight: parent.height * Math.min(Math.max(0.5, 0), 1)
                        color: "white"
                        radius: parent.radius

                        Behavior on height {
                            NumberAnimation {
                                duration: 500
                            }
                        }
                    }
                }

                MonitorCapsule {
                    id: monitorCapsule
                    active: panel.currentPopup === monitorCapsule
                    onActivated: panel.currentPopup = monitorCapsule
                }

                NetworkCapsule {
                    id: netCapsule
                    active: panel.currentPopup === netCapsule
                    onActivated: panel.currentPopup = netCapsule
                }
            }

            QuickActions {
                anchors.centerIn: parent
                onActionRequested: action => root.writeOutput({
                    "action": action
                })
            }

            ColumnLayout {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin: Theme.margin

                NotificationCapsule {
                    id: notificationCapsule
                    dnd: root.sysStats.notifications.dnd
                    onActivated: panel.currentPopup = notificationPanel
                    onDndToggleRequested: root.writeOutput({
                        "action": "toggle-dnd"
                    })
                }

                BatteryCapsule {
                    id: batCapsule
                    active: panel.currentPopup === batCapsule
                    onActivated: panel.currentPopup = batCapsule
                }

                AdjustCapsule {
                    id: adjustCapsule
                    active: panel.currentPopup === adjustCapsule
                    onActivated: panel.currentPopup = adjustCapsule
                }

                TrayCapsule {
                    id: trayCapsule
                    onMenuRequested: (menuHandle, target) => {
                        panel.currentPopup = globalTrayMenu;
                        globalTrayMenu.menuHandle = menuHandle;
                        globalTrayMenu.showAt(target, panel.screen);
                    }
                }

                ClockCapsule {
                    id: clockCapsule
                    active: panel.currentPopup === clockCapsule
                    onActivated: panel.currentPopup = clockCapsule
                }
            }
        }
    }

    NotificationPopup {
        id: notificationPopup
    }

    NotificationPanel {
        id: notificationPanel
        target: notificationCapsule
        active: panel.currentPopup === notificationPanel
    }

    OSDPopup {
        id: osd
        onMoved: (type, value) => {
            if (type === "brightness") {
                writeOutput({
                    "action": "set_brightness",
                    "value": value
                });
            } else {
                writeOutput({
                    "action": "set_volume",
                    "value": value
                });
            }
        }
    }
}
