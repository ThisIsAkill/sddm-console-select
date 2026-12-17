// SPDX-License-Identifier: GPL-3.0-or-later
// Xbox 360 — glossy blades of colour: the open blade fills the screen, the
// next two wait at the right edge. A four-part ring glows round the player.
import QtQuick
import QtQuick.Effects
import "../components"

Item {
    id: s
    property var ctx
    readonly property real u: ctx.u
    readonly property var blades: [
        { label: "profile", tone: "#4f9f12" },
        { label: (ctx.sessionCaption || ctx.sessionText).toLowerCase(), tone: "#d9760c" },
        { label: "system",  tone: "#4f7896" }
    ]
    property int blade: 0
    property real alarm: 0
    property real shakeX: 0
    property real slide: 0          // content offset while a blade turns
    function tone(k) { return blades[(blade + k) % blades.length].tone }
    function label(k) { return blades[(blade + k) % blades.length].label }
    function setBlade(b) {
        var n = (b + blades.length) % blades.length
        if (n === blade) return
        blade = n
        turn.restart()
        if (blade === 0) ctx.focusPassword()
    }
    readonly property var systemItems: {
        var p = []
        if (ctx.canSuspend) p.push({ label: "Sleep", glyph: "sleep", run: "suspend" })
        if (ctx.canReboot) p.push({ label: "Restart", glyph: "restart", run: "reboot" })
        if (ctx.canPowerOff) p.push({ label: "Turn off", glyph: "power", run: "powerOff" })
        if (ctx.multiLayout) p.push({ label: "Keyboard  " + ctx.layoutLabel, glyph: "keys", run: "stepLayout" })
        return p
    }

    Rectangle { anchors.fill: parent; color: s.tone(0) }
    Fx {
        anchors.fill: parent; name: "x360"
        property color tone: s.tone(0)
        property color tone1: s.tone(1)
        property color tone2: s.tone(2)
        property real alarm: s.alarm
        Behavior on tone { ColorAnimation { duration: 420; easing.type: Easing.OutCubic } }
        Behavior on tone1 { ColorAnimation { duration: 420; easing.type: Easing.OutCubic } }
        Behavior on tone2 { ColorAnimation { duration: 420; easing.type: Easing.OutCubic } }
    }

    component T: Text {
        color: "white"
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 24 * s.u
        style: Text.Raised
        styleColor: "#40000000"
    }
    // A row that gains a soft glossy bar when chosen or hot.
    component Line: Btn {
        id: line
        property string label
        property string glyph: ""
        property bool chosen: false
        width: 520 * s.u; height: 58 * s.u
        Rectangle {
            anchors.fill: parent; radius: height / 2
            opacity: line.chosen ? 1 : (line.hot ? 0.6 : 0)
            Behavior on opacity { NumberAnimation { duration: 160 } }
            border.color: "#70ffffff"; border.width: Math.max(1, s.u)
            gradient: Gradient {
                GradientStop { position: 0; color: "#50ffffff" }
                GradientStop { position: 0.5; color: "#18ffffff" }
                GradientStop { position: 1; color: "#28ffffff" }
            }
        }
        Glyph { visible: line.glyph !== ""; x: 24 * s.u; anchors.verticalCenter: parent.verticalCenter; width: 26 * s.u; height: width; kind: line.glyph }
        T { x: (line.glyph !== "" ? 70 : 28) * s.u; anchors.verticalCenter: parent.verticalCenter; text: line.label; opacity: line.chosen || line.hot ? 1 : 0.8
            width: parent.width - x - 20 * s.u; elide: Text.ElideRight }
    }

    // waiting blades at the right edge. Their leading edges at mid-height are
    // at 0.870 and 0.927 of the width (see x360.frag); both labels start at the
    // same height, read top to bottom and sit the same distance inside the edge.
    Repeater {
        model: 2
        Btn {
            id: wait
            required property int index
            readonly property real edge: s.width * (index === 0 ? 0.870 : 0.927)
            visible: s.ctx.form
            x: edge; y: 0
            width: index === 0 ? s.width * 0.057 : s.width - edge; height: s.height
            onClicked: s.setBlade(s.blade + index + 1)
            T {
                id: waitLabel
                transformOrigin: Item.TopLeft
                rotation: 90
                x: 26 * s.u + height
                y: s.height / 2 - 52 * s.u
                text: s.label(wait.index + 1)
                font.pixelSize: 26 * s.u
                opacity: wait.hot ? 1 : 0.72
            }
        }
    }

    // blade name and clock
    T { x: s.width * 0.09; y: 70 * s.u; text: s.label(0); font.pixelSize: 64 * s.u; opacity: 0.95; visible: s.ctx.form }
    Column {
        x: s.width * 0.875 - width
        y: 76 * s.u
        T { anchors.right: parent.right; text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 40 * s.u }
        T { anchors.right: parent.right; text: s.ctx.dateText; font.pixelSize: 19 * s.u; opacity: 0.8 }
    }

    Item {
        id: content
        visible: s.ctx.form
        x: s.slide; width: parent.width; height: parent.height
        opacity: 1 - Math.min(1, Math.abs(s.slide) / (160 * s.u))

        // ---- profile
        Row {
            visible: s.blade === 0
            x: s.width * 0.11 + s.shakeX
            y: s.height * 0.5 - height / 2 + 20 * s.u
            spacing: 70 * s.u
            Item {
                id: ringBox
                width: 300 * s.u; height: width
                anchors.verticalCenter: parent.verticalCenter
                Canvas {
                    id: ring
                    anchors.fill: parent
                    visible: false
                    onPaint: {
                        var c = getContext("2d"); c.reset()
                        c.lineWidth = width * 0.035; c.strokeStyle = "#ffffff"; c.lineCap = "round"
                        for (var q = 0; q < 4; ++q) {
                            c.beginPath()
                            c.arc(width / 2, height / 2, width * 0.45, q * Math.PI / 2 + 0.12 - Math.PI, (q + 1) * Math.PI / 2 - 0.12 - Math.PI)
                            c.stroke()
                        }
                    }
                    onWidthChanged: requestPaint()
                }
                // the ring as a glow, breathing; three quarters warm to red on a bad password
                MultiEffect {
                    anchors.fill: parent; source: ring
                    blurEnabled: true; blur: 1; blurMax: 40; autoPaddingEnabled: true
                    colorization: 1; colorizationColor: "#d8ffb0"
                    opacity: 0.55 + 0.25 * Math.sin(breath.v)
                    Item { id: breath; property real v: 0; NumberAnimation on v { from: 0; to: Math.PI * 2; duration: 4200; loops: Animation.Infinite } }
                }
                MultiEffect { anchors.fill: parent; source: ring; colorization: 1; colorizationColor: "#f4ffe8"; opacity: 0.9 }
                Canvas {
                    anchors.fill: parent
                    opacity: s.alarm
                    onPaint: {
                        var c = getContext("2d"); c.reset()
                        c.lineWidth = width * 0.035; c.strokeStyle = "#ff5a4a"; c.lineCap = "round"
                        for (var q = 0; q < 3; ++q) {
                            c.beginPath()
                            c.arc(width / 2, height / 2, width * 0.45, q * Math.PI / 2 + 0.12 - Math.PI, (q + 1) * Math.PI / 2 - 0.12 - Math.PI)
                            c.stroke()
                        }
                    }
                    onWidthChanged: requestPaint()
                }
                Avatar { anchors.centerIn: parent; width: parent.width * 0.76; height: width; source: s.ctx.user.icon; name: s.ctx.userLabel; tile: "#30ffffff"; ink: "white"; family: s.ctx.fonts.sans }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12 * s.u
                T { text: s.ctx.userLabel; font.pixelSize: 62 * s.u }
                T { text: s.ctx.sessionLabel; opacity: 0.8; font.pixelSize: 21 * s.u }
                Item { width: 1; height: 10 * s.u }
                Item {
                    width: 460 * s.u; height: 60 * s.u
                    Rectangle {
                        anchors.fill: parent; radius: height / 2
                        color: "#30000000"
                        border.color: s.ctx.failing ? "#ffc0b8" : (pass.activeFocus ? "white" : "#90ffffff")
                        border.width: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
                    }
                    PassInput {
                        id: pass
                        ctx: s.ctx
                        anchors.fill: parent; anchors.leftMargin: 28 * s.u; anchors.rightMargin: 28 * s.u
                        color: "white"; hintColor: "#c0ffffff"
                        font.family: s.ctx.fonts.sans; font.weight: Font.Light
                        font.pixelSize: 24 * s.u; font.letterSpacing: 4 * s.u
                        hint: "Password"
                        Keys.onLeftPressed: (e) => { if (text === "") s.setBlade(s.blade - 1); else e.accepted = false }
                        Keys.onRightPressed: (e) => { if (text === "") s.setBlade(s.blade + 1); else e.accepted = false }
                    }
                }
                T {
                    height: 28 * s.u; font.pixelSize: 20 * s.u
                    text: s.ctx.failing ? "That password isn’t right" : (s.ctx.capsLock ? "Caps Lock is on" : (s.ctx.busy ? s.ctx.busyText : ""))
                    opacity: 0.9
                }
                Line { visible: s.ctx.users.length > 1; width: 260 * s.u; label: "Switch profile"; glyph: "user"; onClicked: s.ctx.stepUser(1) }
            }
        }
        // ---- session
        Column {
            visible: s.blade === 1
            x: s.width * 0.11; y: s.height * 0.5 - height / 2 + 20 * s.u
            spacing: 8 * s.u
            Repeater {
                model: s.blade === 1 ? Math.min(s.ctx.sessions.length, 9) : 0
                Line {
                    required property int index
                    readonly property int first: Math.max(0, Math.min(s.ctx.sessionIndex - 4, s.ctx.sessions.length - 9))
                    glyph: "screen"
                    chosen: s.ctx.sessionIndex === first + index
                    label: s.ctx.sessions[first + index].name
                    onClicked: s.ctx.pickSession(first + index)
                }
            }
        }
        // ---- system
        Column {
            visible: s.blade === 2
            x: s.width * 0.11; y: s.height * 0.5 - height / 2 + 20 * s.u
            spacing: 8 * s.u
            Repeater {
                model: s.blade === 2 ? s.systemItems : []
                Line {
                    required property var modelData
                    glyph: modelData.glyph; label: modelData.label
                    onClicked: s.ctx[modelData.run](1)
                }
            }
        }
    }

    T {
        visible: s.ctx.form
        x: s.width * 0.875 - width; y: s.height - 84 * s.u
        font.pixelSize: 18 * s.u; opacity: 0.75
        text: "← →  Blades      Enter  " + s.ctx.verb
    }

    SequentialAnimation {
        id: turn
        PropertyAction { target: s; property: "slide"; value: 160 * s.u }
        NumberAnimation { target: s; property: "slide"; to: 0; duration: 380; easing.type: Easing.OutCubic }
    }
    Connections { target: s.ctx; function onFailed() { if (s.blade !== 0) s.setBlade(0); shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 10 * s.u; beat: 70 }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 1; duration: 220 }
        PauseAnimation { duration: 900 }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1200; easing.type: Easing.OutCubic }
    }
}
