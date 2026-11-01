import QtQuick

Rectangle {
    implicitWidth: Theme.capsuleWidth
    implicitHeight: childrenRect.height + Theme.gapLarge
    radius: Theme.radiusCapsule
    color: Theme.bg
    border.color: Theme.capsule
    border.width: 2
    opacity: 1
}
