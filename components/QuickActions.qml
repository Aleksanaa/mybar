import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

ColumnLayout {
    id: quickActionsRoot

    signal actionRequested(string action)

    MyCapsule {
        implicitHeight: 42
        border.color: th1.pressed ? "#f38ba8" : Theme.capsule
        IconImage {
            anchors.centerIn: parent
            source: Quickshell.iconPath("window-close")
            implicitSize: 32
            layer.enabled: true
            layer.effect: ColorOverlay {
                color: "#f38ba8"
            }
        }
        TapHandler {
            id: th1
            onTapped: quickActionsRoot.actionRequested("close-window")
        }
    }
    MyCapsule {
        implicitHeight: 42
        border.color: th2.pressed ? "#f9e2af" : Theme.capsule
        IconImage {
            anchors.centerIn: parent
            source: Quickshell.iconPath("window-maximize")
            implicitSize: 32
            layer.enabled: true
            layer.effect: ColorOverlay {
                color: "#f9e2af"
            }
        }
        TapHandler {
            id: th2
            onTapped: quickActionsRoot.actionRequested("maximize-column")
        }
    }
    MyCapsule {
        implicitHeight: 42
        border.color: th3.pressed ? "#a6e3a1" : Theme.capsule
        IconImage {
            anchors.centerIn: parent
            source: Quickshell.iconPath("view-fullscreen")
            implicitSize: 28
            layer.enabled: true
            layer.effect: ColorOverlay {
                color: "#a6e3a1"
            }
        }
        TapHandler {
            id: th3
            onTapped: quickActionsRoot.actionRequested("toggle-fullscreen")
        }
    }
    MyCapsule {
        implicitHeight: 42
        border.color: th4.pressed ? "#94e2d5" : Theme.capsule
        IconImage {
            anchors.centerIn: parent
            source: Quickshell.iconPath("hand-grab-symbolic")
            implicitSize: 26
            layer.enabled: true
            layer.effect: ColorOverlay {
                color: "#94e2d5"
            }
        }
        TapHandler {
            id: th4
            onTapped: quickActionsRoot.actionRequested("toggle_super")
        }
    }
}
