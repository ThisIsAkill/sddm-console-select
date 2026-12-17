// SPDX-License-Identifier: GPL-3.0-or-later
// N64 — charcoal plastic with a soft sheen and four colours of light moving
// slowly inside it; friendly rounded type, nothing boxed.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property var four: ["#e6332a", "#29a34d", "#2e5ce0", "#ffc71f"]
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: "#0d0d10" }
    Fx { anchors.fill: parent; name: "n64"; property real alarm: s.alarm }

    component T: Text {
        color: "white"
        font.family: s.ctx.fonts.round
        font.pixelSize: 24 * s.u
        style: Text.Raised
        styleColor: "#60000000"
    }
    component Word: Quiet { ink: "white"; dim: "#e8ffffff"; family: s.ctx.fonts.round; px: 24 * s.u; weight: Font.Normal }

    Column {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 56 * s.u
        T { anchors.right: parent.right; text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 72 * s.u }
        T { anchors.right: parent.right; text: s.ctx.dateText; font.pixelSize: 22 * s.u; opacity: 0.9 }
    }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Column {
            x: parent.width * 0.11 + s.shakeX
            y: parent.height * 0.5 - 250 * s.u
            spacing: 14 * s.u

            Item {
                width: 156 * s.u; height: width
                Rectangle { anchors.centerIn: parent; width: parent.width + 12 * s.u; height: width; radius: width / 2; color: "transparent"; border.color: "#c0ffffff"; border.width: Math.max(1, 2 * s.u) }
                Avatar { anchors.fill: parent; source: s.ctx.user.icon; name: s.ctx.userLabel; tile: s.four[2]; ink: "white"; family: s.ctx.fonts.round }
            }
            Item { width: 1; height: 6 * s.u }
            T { text: s.ctx.userLabel; font.pixelSize: 64 * s.u }
            // four small beads, one per colour
            Row {
                spacing: 10 * s.u
                Repeater { model: 4; Rectangle { required property int index; width: 12 * s.u; height: width; radius: width / 2; color: s.four[index]; border.color: "#90ffffff"; border.width: Math.max(1, s.u) } }
            }
            Item { width: 1; height: 14 * s.u }
            Item {
                width: 460 * s.u; height: 64 * s.u
                Rectangle {
                    anchors.fill: parent; radius: height / 2
                    color: "#1effffff"
                    border.color: s.ctx.failing ? "#ffb0a8" : (pass.activeFocus ? "white" : "#80ffffff")
                    border.width: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                }
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent; anchors.leftMargin: 30 * s.u; anchors.rightMargin: 30 * s.u
                    color: "white"; hintColor: "#d8ffffff"
                    font.family: s.ctx.fonts.round; font.pixelSize: 25 * s.u; font.letterSpacing: 4 * s.u
                    hint: "Password"
                }
            }
            T {
                height: 30 * s.u; font.pixelSize: 20 * s.u
                text: s.ctx.failing ? "That password didn’t match" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? "Loading…" : ""))
            }
            Word { caption: s.ctx.sessionCaption; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
            Word { caption: "Keyboard"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Word { label: "Next player"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 80 * s.u
            y: parent.height - 92 * s.u
            spacing: 44 * s.u
            Word { label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Word { label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Word { label: "Power off"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
        }
    }

    Connections { target: s.ctx; function onFailed() { shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 12 * s.u; beat: 70 }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 1; duration: 200 }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1400; easing.type: Easing.OutCubic }
    }
}
