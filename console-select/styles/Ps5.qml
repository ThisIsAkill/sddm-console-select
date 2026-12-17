// SPDX-License-Identifier: GPL-3.0-or-later
// PS5 — a dark room with soft shafts of light and drifting golden dust;
// large rounded portraits and thin, refined type. `ps5Tone=light` in
// theme.conf switches to the pearl version.
import QtQuick
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property bool light: (config.ps5Tone || "dark").toString() === "light"
    readonly property color ink: light ? "#16181d" : "#ffffff"
    readonly property color soft: light ? "#5a606c" : "#a8b0c4"
    property real alarm: 0
    property real shakeX: 0

    Rectangle { anchors.fill: parent; color: s.light ? "#eceef2" : "#04050a" }
    Fx { anchors.fill: parent; name: "ps5"; property real alarm: s.alarm; property real light: s.light ? 1 : 0 }

    component T: Text {
        color: s.ink
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 22 * s.u
    }
    // Round icon; its label fades in underneath when hot.
    component Dot: Btn {
        id: dot
        property string glyph
        property string label
        width: 60 * s.u; height: width
        Rectangle {
            anchors.fill: parent; radius: width / 2
            color: dot.down ? Qt.rgba(s.ink.r, s.ink.g, s.ink.b, 0.3) : Qt.rgba(s.ink.r, s.ink.g, s.ink.b, dot.hot ? 0.16 : 0.07)
            border.color: Qt.rgba(s.ink.r, s.ink.g, s.ink.b, dot.hot ? 0.9 : 0.22)
            border.width: Math.max(1, (dot.hot ? 2 : 1) * s.u)
            Behavior on color { ColorAnimation { duration: 140 } }
        }
        Glyph { anchors.centerIn: parent; width: 26 * s.u; height: width; kind: dot.glyph; color: s.ink; stroke: Math.max(1.5, 2 * s.u) }
        T {
            anchors.horizontalCenter: parent.horizontalCenter; y: parent.height + 10 * s.u
            text: dot.label; font.pixelSize: 17 * s.u; color: s.soft
            opacity: dot.hot ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 140 } }
        }
    }

    Column {
        anchors.right: parent.right; anchors.rightMargin: 80 * s.u
        y: 60 * s.u
        T { anchors.right: parent.right; text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 36 * s.u }
        T { anchors.right: parent.right; text: s.ctx.dateText; color: s.soft; font.pixelSize: 19 * s.u }
    }

    Item {
        anchors.fill: parent
        visible: s.ctx.form

        T {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.5 - 360 * s.u
            text: "Welcome back"
            font.pixelSize: 44 * s.u
            opacity: 0.92
        }

        Row {
            id: faces
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.5 - 235 * s.u
            height: 250 * s.u
            spacing: 40 * s.u
            Repeater {
                model: s.ctx.users
                Btn {
                    id: face
                    required property var modelData
                    required property int index
                    readonly property bool chosen: s.ctx.userIndex === index
                    width: (chosen ? 236 : 150) * s.u; height: width
                    anchors.verticalCenter: parent.verticalCenter
                    opacity: chosen ? 1 : (hot ? 0.85 : 0.5)
                    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    onClicked: { s.ctx.userIndex = index; s.ctx.focusPassword() }
                    Rectangle {
                        anchors.centerIn: parent; width: parent.width + 18 * s.u; height: width; radius: width * 0.24
                        color: "transparent"
                        border.color: Qt.rgba(s.ink.r, s.ink.g, s.ink.b, face.chosen ? 0.9 : 0)
                        border.width: Math.max(1, 2.5 * s.u)
                    }
                    Avatar { anchors.fill: parent; radius: width * 0.2; source: face.modelData.icon; name: face.modelData.realName || face.modelData.name
                        tile: s.light ? "#dfe3ec" : "#1a2238"; ink: s.ink; family: s.ctx.fonts.sans }
                }
            }
        }
        T {
            anchors.horizontalCenter: parent.horizontalCenter
            y: faces.y + faces.height + 22 * s.u
            text: s.ctx.userLabel
            font.pixelSize: 32 * s.u; font.weight: Font.Normal
        }

        Item {
            id: entry
            width: 440 * s.u; height: 60 * s.u
            x: (parent.width - width) / 2 + s.shakeX
            y: faces.y + faces.height + 92 * s.u
            Rectangle {
                anchors.fill: parent; radius: height / 2
                color: Qt.rgba(s.ink.r, s.ink.g, s.ink.b, 0.08)
                border.color: s.alarm > 0.05 || s.ctx.failing ? "#ff8f8f" : Qt.rgba(s.ink.r, s.ink.g, s.ink.b, pass.activeFocus ? 0.85 : 0.3)
                border.width: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
            }
            PassInput {
                id: pass
                ctx: s.ctx
                anchors.fill: parent; anchors.leftMargin: 30 * s.u; anchors.rightMargin: 30 * s.u
                horizontalAlignment: TextInput.AlignHCenter
                color: s.ink; hintColor: s.soft
                font.family: s.ctx.fonts.sans; font.weight: Font.Light
                font.pixelSize: 23 * s.u; font.letterSpacing: 4 * s.u
                hint: "Password"
            }
        }
        T {
            anchors.horizontalCenter: parent.horizontalCenter
            y: entry.y + entry.height + 18 * s.u
            font.pixelSize: 18 * s.u
            text: s.ctx.failing ? "That password didn’t match" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? s.ctx.busyText : s.ctx.sessionLabel))
            color: s.ctx.failing ? (s.light ? "#b02a2a" : "#ffb0b0") : s.soft
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - 150 * s.u
            spacing: 26 * s.u
            Dot { glyph: s.ctx.sessionGlyph; label: s.ctx.sessionCaption || s.ctx.sessionText; visible: s.ctx.sessionsShown; onClicked: s.ctx.stepSession(1) }
            Dot { glyph: "keys"; label: s.ctx.layoutLabel; visible: s.ctx.multiLayout; onClicked: s.ctx.stepLayout() }
            Dot { glyph: "sleep"; label: "Rest"; visible: s.ctx.canSuspend; onClicked: s.ctx.suspend() }
            Dot { glyph: "restart"; label: "Restart"; visible: s.ctx.canReboot; onClicked: s.ctx.reboot() }
            Dot { glyph: "power"; label: "Turn off"; visible: s.ctx.canPowerOff; onClicked: s.ctx.powerOff() }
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
