// SPDX-License-Identifier: GPL-3.0-or-later
// A line of text that acts as a button: it brightens and gains a fading
// rule when hovered or focused. Styles set the type and colours.
import QtQuick

Btn {
    id: quiet
    property string label
    property string caption: ""
    property color ink: "white"
    property color dim: Qt.rgba(ink.r, ink.g, ink.b, 0.6)
    property string family
    property real px: 24
    property int weight: Font.Light
    width: line.width
    height: px * 1.7
    Row {
        id: line
        anchors.verticalCenter: parent.verticalCenter
        spacing: quiet.px * 0.55
        Text {
            visible: quiet.caption !== ""
            text: quiet.caption; color: quiet.dim
            font.family: quiet.family; font.weight: quiet.weight; font.pixelSize: quiet.px * 0.82
            anchors.baseline: main.baseline
        }
        Text {
            id: main
            text: quiet.label; color: quiet.ink
            opacity: quiet.hot ? 1 : 0.74
            font.family: quiet.family; font.weight: quiet.weight; font.pixelSize: quiet.px
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom; width: parent.width; height: Math.max(1, quiet.px / 22)
        opacity: quiet.hot ? 0.9 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: quiet.ink }
            GradientStop { position: 1; color: Qt.rgba(quiet.ink.r, quiet.ink.g, quiet.ink.b, 0) }
        }
    }
}
