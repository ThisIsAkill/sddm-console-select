// SPDX-License-Identifier: GPL-3.0-or-later
// NES — the console itself, close up: matte light and dark grey, a black
// ribbed band, one red line. Thin dark type on the light plastic.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property color ink: "#1b1b1e"
    readonly property color dim: "#5a5a5e"
    readonly property color red: "#cf2a1e"
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: "#c4c2bc" }
    Fx { anchors.fill: parent; name: "nes"; property real alarm: s.alarm }

    component T: Text {
        color: s.ink
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 24 * s.u
    }

    Row {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 104 * s.u
        spacing: 22 * s.u
        T { text: s.ctx.dateText; color: s.dim; font.pixelSize: 20 * s.u; anchors.verticalCenter: parent.verticalCenter }
        T { text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 40 * s.u }
    }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Column {
            x: parent.width * 0.09 + s.shakeX
            y: parent.height * 0.135
            spacing: 10 * s.u

            Row {
                spacing: 28 * s.u
                Item {
                    width: 118 * s.u; height: width
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle { anchors.centerIn: parent; width: parent.width + 10 * s.u; height: width; radius: width / 2; color: "transparent"; border.color: "#801b1b1e"; border.width: Math.max(1, s.u) }
                    Avatar { anchors.fill: parent; source: s.ctx.user.icon; name: s.ctx.userLabel; tile: "#a8a6a0"; ink: s.ink; family: s.ctx.fonts.sans }
                }
                T { text: s.ctx.userLabel; font.pixelSize: 64 * s.u; anchors.verticalCenter: parent.verticalCenter }
            }
            Item { width: 1; height: 26 * s.u }
            T { text: "Password"; color: s.dim; font.pixelSize: 19 * s.u }
            Item {
                width: 480 * s.u; height: 52 * s.u
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent
                    color: s.ink
                    font.family: s.ctx.fonts.sans; font.weight: Font.Light
                    font.pixelSize: 26 * s.u; font.letterSpacing: 5 * s.u
                    hint: ""
                }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: Math.max(1, s.u); color: "#901b1b1e" }
                Rectangle {
                    anchors.bottom: parent.bottom; height: Math.max(2, 2 * s.u); color: s.red
                    width: pass.activeFocus ? parent.width : 0
                    Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                }
            }
            T {
                height: 28 * s.u; font.pixelSize: 19 * s.u
                text: s.ctx.failing ? "Incorrect password" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? "Loading…" : ""))
                color: s.ctx.failing ? "#a31d14" : s.dim
            }
            Row {
                spacing: 40 * s.u
                Quiet { ink: s.ink; dim: s.dim; family: s.ctx.fonts.sans; px: 23 * s.u; caption: s.ctx.sessionCaption; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
                Quiet { ink: s.ink; dim: s.dim; family: s.ctx.fonts.sans; px: 23 * s.u; caption: "Keyboard"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
                Quiet { ink: s.ink; dim: s.dim; family: s.ctx.fonts.sans; px: 23 * s.u; label: "Next user"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
            }
        }

        // on the dark plastic below the red line
        Row {
            anchors.right: parent.right; anchors.rightMargin: 80 * s.u
            y: parent.height * 0.835 - height / 2
            spacing: 44 * s.u
            Quiet { ink: "#e6e4de"; family: s.ctx.fonts.sans; px: 23 * s.u; label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Quiet { ink: "#e6e4de"; family: s.ctx.fonts.sans; px: 23 * s.u; label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Quiet { ink: "#e6e4de"; family: s.ctx.fonts.sans; px: 23 * s.u; label: "Power off"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
        }
    }

    Connections { target: s.ctx; function onFailed() { shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 10 * s.u; beat: 70 }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 1; duration: 200 }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1500; easing.type: Easing.OutCubic }
    }
}
