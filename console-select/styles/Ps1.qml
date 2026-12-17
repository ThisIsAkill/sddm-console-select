// SPDX-License-Identifier: GPL-3.0-or-later
// PS1 — the stillness of a boot screen: pale grey, large soft diamonds of
// colour drifting, a little dark type in the middle.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property color ink: "#24262d"
    readonly property color dim: "#666a76"
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: "#e4e4e8" }
    Fx { anchors.fill: parent; name: "ps1"; property real alarm: s.alarm }

    component T: Text {
        color: s.ink
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 24 * s.u
    }
    component Caps: T {
        color: s.dim
        font.pixelSize: 15 * s.u
        font.weight: Font.Normal
        font.letterSpacing: 5 * s.u
        font.capitalization: Font.AllUppercase
    }
    component Word: Quiet { ink: s.ink; dim: s.dim; family: s.ctx.fonts.sans; px: 23 * s.u }

    Row {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 68 * s.u
        spacing: 22 * s.u
        Caps { text: s.ctx.dateShort; anchors.verticalCenter: parent.verticalCenter }
        T { text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 34 * s.u }
    }
    Rectangle { anchors.right: parent.right; y: 120 * s.u; width: 420 * s.u; height: Math.max(1, s.u)
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#0024262d" } GradientStop { position: 1; color: "#9024262d" } } }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Column {
            x: (parent.width - width) / 2 + s.shakeX
            y: parent.height * 0.5 - 250 * s.u
            width: 460 * s.u
            spacing: 14 * s.u

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 150 * s.u; height: width
                Rectangle { anchors.centerIn: parent; width: parent.width + 14 * s.u; height: width; radius: width / 2; color: "#50ffffff"; border.color: "#7024262d"; border.width: Math.max(1, s.u) }
                Avatar { anchors.fill: parent; source: s.ctx.user.icon; name: s.ctx.userLabel; tile: "#d2d4dc"; ink: s.ink; family: s.ctx.fonts.sans }
            }
            Item { width: 1; height: 8 * s.u }
            T { anchors.horizontalCenter: parent.horizontalCenter; text: s.ctx.userLabel; font.pixelSize: 56 * s.u }
            Item { width: 1; height: 18 * s.u }
            Caps { anchors.horizontalCenter: parent.horizontalCenter; text: "Password" }
            Item {
                width: parent.width; height: 54 * s.u
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent
                    horizontalAlignment: TextInput.AlignHCenter
                    color: s.ink
                    font.family: s.ctx.fonts.sans; font.weight: Font.Light
                    font.pixelSize: 26 * s.u; font.letterSpacing: 6 * s.u
                    hint: ""
                }
                Rectangle {
                    anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width; height: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                    gradient: Gradient { orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#0024262d" }
                        GradientStop { position: 0.5; color: s.ctx.failing ? "#c23030" : "#d024262d" }
                        GradientStop { position: 1; color: "#0024262d" } }
                }
            }
            T {
                anchors.horizontalCenter: parent.horizontalCenter
                height: 30 * s.u; font.pixelSize: 19 * s.u
                text: s.ctx.failing ? "Incorrect password" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? "Loading…" : ""))
                color: s.ctx.failing ? "#a02626" : s.dim
            }
            Word { anchors.horizontalCenter: parent.horizontalCenter; caption: s.ctx.sessionCaption; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
            Word { anchors.horizontalCenter: parent.horizontalCenter; caption: "Keyboard"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Word { anchors.horizontalCenter: parent.horizontalCenter; label: "Next user"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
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
