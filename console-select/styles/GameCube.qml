// SPDX-License-Identifier: GPL-3.0-or-later
// GameCube — deep indigo and one slowly turning form of glass, lit from
// inside; the login rests beneath it in soft rounded type.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property color lilac: "#d6ccff"
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: "#150c45" }
    Fx { anchors.fill: parent; name: "gc"; detail: 0.75
        property point centre: Qt.point(0.5, s.ctx.form ? 0.34 : 0.5); property real alarm: s.alarm }

    component T: Text {
        color: "white"
        font.family: s.ctx.fonts.round
        font.pixelSize: 24 * s.u
    }
    component Word: Quiet { ink: "white"; dim: s.lilac; family: s.ctx.fonts.round; px: 23 * s.u; weight: Font.Normal }

    Row {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 68 * s.u
        spacing: 22 * s.u
        T { text: s.ctx.dateText; color: s.lilac; font.pixelSize: 20 * s.u; anchors.verticalCenter: parent.verticalCenter }
        T { text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 34 * s.u }
    }
    Rectangle { anchors.right: parent.right; y: 120 * s.u; width: 440 * s.u; height: Math.max(1, s.u)
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#00d6ccff" } GradientStop { position: 1; color: "#90d6ccff" } } }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Column {
            x: (parent.width - width) / 2 + s.shakeX
            y: parent.height * 0.64
            width: 460 * s.u
            spacing: 14 * s.u

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 24 * s.u
                Avatar { width: 92 * s.u; height: width; radius: 24 * s.u; anchors.verticalCenter: parent.verticalCenter
                    source: s.ctx.user.icon; name: s.ctx.userLabel; tile: "#5a4ad0"; ink: "white"; family: s.ctx.fonts.round }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    T { text: s.ctx.userLabel; font.pixelSize: 48 * s.u }
                }
            }
            Item { width: 1; height: 8 * s.u }
            Item {
                width: parent.width; height: 62 * s.u
                Rectangle {
                    anchors.fill: parent; radius: 20 * s.u
                    color: "#30100840"
                    border.color: s.ctx.failing ? "#ffb8c4" : (pass.activeFocus ? "white" : "#90d6ccff")
                    border.width: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                }
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent; anchors.leftMargin: 28 * s.u; anchors.rightMargin: 28 * s.u
                    horizontalAlignment: TextInput.AlignHCenter
                    color: "white"; hintColor: "#b8d6ccff"
                    font.family: s.ctx.fonts.round; font.pixelSize: 24 * s.u; font.letterSpacing: 4 * s.u
                    hint: "Password"
                }
            }
            T {
                anchors.horizontalCenter: parent.horizontalCenter
                height: 28 * s.u; font.pixelSize: 19 * s.u
                text: s.ctx.failing ? "That password isn’t right" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? "One moment…" : ""))
                color: s.ctx.failing ? "#ffc8d2" : s.lilac
            }
            Word { anchors.horizontalCenter: parent.horizontalCenter; caption: s.ctx.sessionCaption; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
        }

        Row {
            x: 80 * s.u + 260 * s.u
            y: parent.height - 92 * s.u
            spacing: 40 * s.u
            Word { caption: "Keyboard"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Word { label: "Next user"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 80 * s.u
            y: parent.height - 92 * s.u
            spacing: 44 * s.u
            Word { label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Word { label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Word { label: "Shut down"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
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
