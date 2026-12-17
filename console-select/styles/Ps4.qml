// SPDX-License-Identifier: GPL-3.0-or-later
// PS4 — deep blue light rolling slowly behind a single row of large rounded
// tiles; the chosen one lifts and glows, with its details in thin type below.
import QtQuick
import QtQuick.Effects
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    property real alarm: 0
    property real shakeX: 0
    readonly property real edgeX: Math.round(width * 0.1)

    Rectangle { anchors.fill: parent; color: "#031a55" }
    Fx { anchors.fill: parent; name: "ps4"; property real alarm: s.alarm }

    component T: Text {
        color: "white"
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 22 * s.u
    }
    // Rounded tile: lifts and gains a soft halo when chosen or hot.
    component Tile: Btn {
        id: tile
        property bool chosen: false
        property string label: ""
        property string glyph: ""
        readonly property bool up: chosen || hot
        width: (chosen ? 250 : 176) * s.u
        height: width
        anchors.bottom: parent ? parent.bottom : undefined
        anchors.bottomMargin: up ? 16 * s.u : 0
        Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Rectangle {
            id: halo
            anchors.fill: parent; anchors.margins: -6 * s.u
            radius: 30 * s.u; color: "#9fd0ff"
            visible: false
        }
        MultiEffect {
            anchors.fill: halo; source: halo
            blurEnabled: true; blur: 1; blurMax: 48; autoPaddingEnabled: true
            opacity: tile.up ? 0.55 : 0
            Behavior on opacity { NumberAnimation { duration: 240 } }
        }
        Rectangle {
            anchors.fill: parent; radius: 26 * s.u
            color: tile.down ? "#5a8fc8ff" : "#2e8fc8ff"
            border.color: tile.up ? "#ffffff" : "#409fd0ff"
            border.width: Math.max(1, (tile.up ? 2.5 : 1) * s.u)
        }
        Glyph { visible: tile.glyph !== ""; anchors.centerIn: parent; width: 56 * s.u; height: width; kind: tile.glyph; stroke: Math.max(1.5, 3 * s.u) }
        T {
            visible: tile.glyph !== ""
            anchors.horizontalCenter: parent.horizontalCenter; y: parent.height + 14 * s.u
            text: tile.label; font.pixelSize: 19 * s.u
            opacity: tile.hot ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 160 } }
        }
    }

    Row {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 66 * s.u
        spacing: 22 * s.u
        T { text: s.ctx.dateText; opacity: 0.75; font.pixelSize: 20 * s.u; anchors.verticalCenter: parent.verticalCenter }
        T { text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 32 * s.u }
    }
    Rectangle { anchors.right: parent.right; y: 116 * s.u; width: 440 * s.u; height: Math.max(1, s.u)
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#00ffffff" } GradientStop { position: 1; color: "#90ffffff" } } }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Row {
            id: tiles
            x: s.edgeX
            y: s.height * 0.5 - 300 * s.u
            height: 270 * s.u
            spacing: 22 * s.u
            Repeater {
                model: s.ctx.users
                Tile {
                    id: ut
                    required property var modelData
                    required property int index
                    chosen: s.ctx.userIndex === index
                    onClicked: { s.ctx.userIndex = index; s.ctx.focusPassword() }
                    Avatar {
                        anchors.fill: parent; anchors.margins: 3 * s.u
                        radius: 24 * s.u
                        source: ut.modelData.icon; name: ut.modelData.realName || ut.modelData.name
                        tile: "#2a6fd0"; ink: "white"; family: s.ctx.fonts.sans
                    }
                }
            }
            Tile { glyph: s.ctx.sessionGlyph; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
            Tile { glyph: "keys"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Tile { glyph: "sleep"; label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Tile { glyph: "restart"; label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Tile { glyph: "power"; label: "Power off"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
        }

        Column {
            x: s.edgeX + s.shakeX
            y: tiles.y + tiles.height + 64 * s.u
            spacing: 8 * s.u
            T { text: s.ctx.userLabel; font.pixelSize: 54 * s.u }
            T { text: s.ctx.sessionLabel; opacity: 0.7; font.pixelSize: 20 * s.u }
            Item { width: 1; height: 16 * s.u }
            Item {
                width: 460 * s.u; height: 60 * s.u
                Rectangle {
                    anchors.fill: parent; radius: 14 * s.u
                    color: "#30001040"
                    border.color: s.ctx.failing ? "#ffb0b8" : (pass.activeFocus ? "white" : "#70ffffff")
                    border.width: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                }
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent; anchors.leftMargin: 24 * s.u; anchors.rightMargin: 24 * s.u
                    color: "white"
                    font.family: s.ctx.fonts.sans; font.weight: Font.Light
                    font.pixelSize: 24 * s.u; font.letterSpacing: 4 * s.u
                    hint: "Password"
                    Keys.onLeftPressed: (e) => { if (text === "") s.ctx.stepUser(-1); else e.accepted = false }
                    Keys.onRightPressed: (e) => { if (text === "") s.ctx.stepUser(1); else e.accepted = false }
                }
            }
            T {
                height: 28 * s.u; font.pixelSize: 19 * s.u
                text: s.ctx.failing ? "Incorrect password" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? s.ctx.busyText : ""))
                color: s.ctx.failing ? "#ffd0d4" : "white"; opacity: 0.9
            }
        }

        T {
            anchors.right: parent.right; anchors.rightMargin: 80 * s.u
            y: parent.height - 84 * s.u
            opacity: 0.7; font.pixelSize: 18 * s.u
            text: "Enter  " + s.ctx.verb + "      ← →  User      Tab  Move"
        }
    }

    Connections { target: s.ctx; function onFailed() { shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 10 * s.u; beat: 70 }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 1; duration: 160 }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1300; easing.type: Easing.OutCubic }
    }
}
