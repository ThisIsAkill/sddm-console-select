// SPDX-License-Identifier: GPL-3.0-or-later
// Behaviour-only button: styles place their own visuals inside and react to
// `hot` (hovered or keyboard-focused) and `down`.
import QtQuick

Item {
    id: b
    signal clicked()
    readonly property bool hot: area.containsMouse || activeFocus
    readonly property bool down: area.pressed
    activeFocusOnTab: true
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: b.clicked()
    }
}
