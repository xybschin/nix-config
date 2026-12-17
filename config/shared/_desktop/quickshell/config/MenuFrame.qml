import QtQuick

Rectangle {
    color: Theme.bgWash
    radius: Theme.radiusLg
    border.width: 1
    border.color: Theme.border

    // Swallow clicks so only clicks outside the frame dismiss the menu.
    MouseArea {
        anchors.fill: parent
    }
}
