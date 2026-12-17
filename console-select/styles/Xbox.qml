// SPDX-License-Identifier: GPL-3.0-or-later
// Xbox — a dark room with a living green core; the menu is a few lines of
// pale type curving round it.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property color pale: "#e4ffd0"
    readonly property color lime: "#9dff3a"
    property real alarm: 0
    property real shakeX: 0
    readonly property real cx: ctx.form ? 0.33 : 0.5
    // Entries sit on an arc around the core.
    readonly property real arcR: 400 * u
    function arcX(deg) { return width * cx + Math.cos(deg * Math.PI / 180) * arcR + 70 * u }
    function arcY(deg) { return height * 0.5 + Math.sin(deg * Math.PI / 180) * arcR }

    Rectangle { anchors.fill: parent; color: "#010501" }
    Fx { anchors.fill: parent; name: "xbox"; detail: 0.75; property point centre: Qt.point(s.cx, 0.5); property real alarm: s.alarm }

    component T: Text {
        color: s.pale
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 24 * s.u
    }
    component Word: Quiet { ink: s.pale; dim: "#8ad060"; family: s.ctx.fonts.sans; px: 24 * s.u }

    Column {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 60 * s.u
        T { anchors.right: parent.right; text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 64 * s.u; color: s.lime }
        T { anchors.right: parent.right; text: s.ctx.dateText; font.pixelSize: 20 * s.u; color: "#8ad060" }
    }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Item {
            x: s.width * s.cx - width / 2; y: s.height / 2 - height / 2
            width: 180 * s.u; height: width
            Rectangle { anchors.centerIn: parent; width: parent.width + 12 * s.u; height: width; radius: width / 2; color: "#a0020a01"
                border.color: s.alarm > 0.05 ? "#ffcf8a" : "#c0d8ffb0"; border.width: Math.max(1, 1.5 * s.u) }
            Avatar { anchors.fill: parent; source: s.ctx.user.icon; name: s.ctx.userLabel; tile: "#0c2a05"; ink: s.lime; family: s.ctx.fonts.sans }
        }

        T { x: s.arcX(-30) + s.shakeX; y: s.arcY(-30) - height / 2; text: s.ctx.userLabel; font.pixelSize: 60 * s.u; color: "white" }
        Item {
            x: s.arcX(-10) + s.shakeX; y: s.arcY(-10) - 30 * s.u
            width: 440 * s.u; height: 56 * s.u
            PassInput {
                id: pass
                ctx: s.ctx
                anchors.fill: parent
                color: "white"; hintColor: "#8ad060"
                font.family: s.ctx.fonts.sans; font.weight: Font.Light
                font.pixelSize: 25 * s.u; font.letterSpacing: 5 * s.u
                hint: "Password"
            }
            Rectangle {
                anchors.bottom: parent.bottom; width: parent.width; height: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: s.ctx.failing ? "#ffcf8a" : s.lime }
                    GradientStop { position: 1; color: "#009dff3a" } }
            }
            T {
                y: parent.height + 8 * s.u; font.pixelSize: 19 * s.u
                text: s.ctx.failing ? "Incorrect password" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? s.ctx.busyText : ""))
                color: s.ctx.failing ? "#ffcf8a" : "#8ad060"
            }
        }
        Word { x: s.arcX(10); y: s.arcY(10) - height / 2; caption: s.ctx.sessionCaption; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
        Row {
            x: s.arcX(24); y: s.arcY(24) - height / 2
            spacing: 36 * s.u
            Word { label: "Next user"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
            Word { caption: "Keyboard"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
        }
        Row {
            x: s.arcX(38); y: s.arcY(38) - height / 2
            spacing: 40 * s.u
            Word { label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Word { label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Word { label: "Turn off"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
        }
    }

    Connections { target: s.ctx; function onFailed() { shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 10 * s.u; beat: 70 }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 0.7; duration: 200 }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1600; easing.type: Easing.OutCubic }
    }
}
