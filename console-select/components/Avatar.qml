// SPDX-License-Identifier: GPL-3.0-or-later
// User picture from SDDM's user model, or the user's initial on a styled tile.
import QtQuick
import QtQuick.Effects

Item {
    id: a
    property string source: ""
    property string name: ""
    property real radius: width / 2
    property color tile: "#333"
    property color ink: "white"
    property string family: ""
    property bool pixelated: false
    readonly property bool hasPicture: picture.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        radius: a.radius
        color: a.tile
        visible: !a.hasPicture
        Text {
            anchors.centerIn: parent
            text: a.name.length > 0 ? a.name.charAt(0).toUpperCase() : "?"
            color: a.ink
            font.family: a.family
            font.pixelSize: Math.round(a.height * 0.5)
            antialiasing: !a.pixelated
            renderType: a.pixelated ? Text.NativeRendering : Text.QtRendering
        }
    }
    Image {
        id: picture
        anchors.fill: parent
        source: a.source
        sourceSize: Qt.size(Math.max(64, a.width * 2), Math.max(64, a.height * 2))
        fillMode: Image.PreserveAspectCrop
        smooth: !a.pixelated
        asynchronous: true
        visible: a.hasPicture && a.radius < 1
    }
    Rectangle {
        id: shape
        anchors.fill: parent
        radius: a.radius
        visible: false
        layer.enabled: a.radius >= 1
    }
    MultiEffect {
        anchors.fill: parent
        source: picture
        maskEnabled: true
        maskSource: shape
        visible: a.hasPicture && a.radius >= 1
    }
}
