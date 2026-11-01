import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets

MyCapsule {
    id: notificationCapsuleRoot

    property bool dnd: false

    signal activated()
    signal dndToggleRequested()

    implicitHeight: Theme.capsuleCompact

    IconImage {
        anchors.centerIn: parent
        source: Quickshell.iconPath(`notifications${notificationCapsuleRoot.dnd ? "-disabled" : ""}-symbolic`)
        implicitSize: Theme.iconBase
        layer.enabled: true
        layer.effect: ColorOverlay {
            color: "#b4befe"
        }
    }

    TapHandler {
        onTapped: notificationCapsuleRoot.activated()
        onLongPressed: notificationCapsuleRoot.dndToggleRequested()
    }
}
