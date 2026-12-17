// SPDX-License-Identifier: GPL-3.0-or-later
// Game Boy — four shades of olive and a lot of empty space: the lightest
// as the field, the darkest for thin type, the middle two barely used.
import QtQuick
import QtQuick.Effects
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property color paper: "#9bbc0f"
    readonly property color mid: "#8bac0f"
    readonly property color leaf: "#306230"
    readonly property color ink: "#0f380f"
    readonly property bool tinted: true
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: s.paper }
    Fx {
        anchors.fill: parent; name: "field"
        property color base: s.paper
        property color drift: Qt.rgba(s.mid.r, s.mid.g, s.mid.b, 0.75)
        property color dots: Qt.rgba(s.mid.r, s.mid.g, s.mid.b, 0.55)
        property real alarm: s.alarm
    }

    component T: Text {
        color: s.ink
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 24 * s.u
    }
    component Word: Quiet { ink: s.ink; dim: s.leaf; family: s.ctx.fonts.sans; px: 22 * s.u }

    Column {
        x: 120 * s.u; y: 104 * s.u
        T { text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 132 * s.u; font.letterSpacing: -2 * s.u }
        T { text: s.ctx.dateText; color: s.leaf; font.pixelSize: 22 * s.u; leftPadding: 6 * s.u }
    }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        Column {
            x: 126 * s.u + s.shakeX
            y: parent.height - height - 150 * s.u
            spacing: 12 * s.u

            Row {
                spacing: 20 * s.u
                Avatar {
                    width: 64 * s.u; height: width
                    anchors.verticalCenter: parent.verticalCenter
                    source: s.ctx.user.icon; name: s.ctx.userLabel; tile: s.leaf; ink: s.paper; family: s.ctx.fonts.sans
                    layer.enabled: s.tinted
                    layer.effect: MultiEffect { saturation: -1; colorization: 0.85; colorizationColor: s.mid; contrast: 0.2 }
                }
                T { text: s.ctx.userLabel; font.pixelSize: 40 * s.u; anchors.verticalCenter: parent.verticalCenter }
            }
            Item { width: 1; height: 10 * s.u }
            Item {
                width: 400 * s.u; height: 46 * s.u
                PassInput {
                    id: pass
                    ctx: s.ctx
                    anchors.fill: parent
                    color: s.ink; hintColor: s.leaf
                    font.family: s.ctx.fonts.sans; font.weight: Font.Light
                    font.pixelSize: 23 * s.u; font.letterSpacing: 5 * s.u
                    hint: "Password"
                }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u); color: s.ink }
            }
            T {
                height: 26 * s.u; font.pixelSize: 18 * s.u
                text: s.ctx.failing ? "Incorrect password" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? "Loading…" : ""))
                color: s.ctx.failing ? s.ink : s.leaf
            }
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 120 * s.u
            y: parent.height - 150 * s.u - height
            spacing: 40 * s.u
            Word { label: s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
            Word { label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Word { label: "Next user"; visible: s.ctx.users.length > 1; onClicked: s.ctx.stepUser(1) }
            Word { label: "Sleep"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Word { label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Word { label: "Power off"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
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
