// SPDX-License-Identifier: GPL-3.0-or-later
// PS2 — a deep-blue void of light towers and fog. No window: a sparse
// clock and a few lines of thin type resting on the dark.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property color ice: "#cfe0ff"
    readonly property color dim: "#7f9ad8"
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: "#00020a" }
    Fx { anchors.fill: parent; name: "ps2"; detail: 0.75; property real alarm: s.alarm }

    component T: Text {
        color: s.ice
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 24 * s.u
        font.letterSpacing: 1.5 * s.u
    }
    // A line of text that brightens under the pointer or the Tab focus.
    component Quiet: Btn {
        id: quiet
        property string label
        property string caption: ""
        width: line.width
        height: 40 * s.u
        Row {
            id: line
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14 * s.u
            T { visible: quiet.caption !== ""; text: quiet.caption; color: s.dim; font.pixelSize: 20 * s.u; anchors.baseline: main.baseline }
            T { id: main; text: quiet.label; color: quiet.hot ? "white" : s.ice; opacity: quiet.hot ? 1 : 0.75 }
        }
        Rectangle {
            anchors.bottom: parent.bottom; width: parent.width; height: Math.max(1, s.u)
            opacity: quiet.hot ? 0.9 : 0
            Behavior on opacity { NumberAnimation { duration: 160 } }
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#ffffff" } GradientStop { position: 1; color: "#00ffffff" } }
        }
    }

    // clock
    Column {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 64 * s.u
        spacing: 2 * s.u
        T { anchors.right: parent.right; text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); color: "white"; font.pixelSize: 68 * s.u; font.letterSpacing: 3 * s.u }
        T { anchors.right: parent.right; text: s.ctx.dateText; color: s.dim; font.pixelSize: 21 * s.u }
    }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Column {
            x: parent.width * 0.13 + s.shakeX
            y: parent.height * 0.36 - 90 * s.u
            spacing: 10 * s.u

            Row {
                spacing: 26 * s.u
                Item {
                    width: 92 * s.u; height: width
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle { anchors.centerIn: parent; width: parent.width + 10 * s.u; height: width; radius: width / 2; color: "transparent"; border.color: "#805fa8ff"; border.width: Math.max(1, 1.5 * s.u) }
                    Avatar { anchors.fill: parent; source: s.ctx.user.icon; name: s.ctx.userLabel; tile: "#0a1a5c"; ink: s.ice; family: s.ctx.fonts.sans }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    T { text: "User"; color: s.dim; font.pixelSize: 20 * s.u }
                    T { text: s.ctx.userLabel; color: "white"; font.pixelSize: 58 * s.u }
                }
            }
            Item { width: 1; height: 26 * s.u }
            T { text: "Password"; color: s.dim; font.pixelSize: 20 * s.u }
            Item {
                width: 480 * s.u; height: 52 * s.u
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent
                    color: "white"
                    font.family: s.ctx.fonts.sans; font.weight: Font.Light
                    font.pixelSize: 26 * s.u; font.letterSpacing: 5 * s.u
                    hint: ""
                }
                Rectangle {
                    anchors.bottom: parent.bottom; width: parent.width; height: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                    gradient: Gradient { orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: s.alarm > 0.05 || s.ctx.failing ? "#ff8f9a" : "#e0ecff" }
                        GradientStop { position: 1; color: "#005fa8ff" } }
                }
            }
            T {
                height: 30 * s.u
                font.pixelSize: 20 * s.u
                text: s.ctx.failing ? "Incorrect password" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? "Loading…" : ""))
                color: s.ctx.failing ? "#ffb0b8" : s.dim
            }
            Item { width: 1; height: 8 * s.u }
            Quiet { caption: s.ctx.sessionCaption; label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
            Quiet { caption: "Keyboard"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Quiet { caption: "User"; label: "Next"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 80 * s.u
            y: parent.height - 92 * s.u
            spacing: 44 * s.u
            Quiet { label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Quiet { label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Quiet { label: "Shut Down"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
        }
    }

    Connections { target: s.ctx; function onFailed() { shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 10 * s.u; beat: 70 }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 1; duration: 160; easing.type: Easing.OutQuad }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1400; easing.type: Easing.OutCubic }
    }
}
