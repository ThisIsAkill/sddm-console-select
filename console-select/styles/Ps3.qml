// SPDX-License-Identifier: GPL-3.0-or-later
// PS3 — a rolling wave under a cross-shaped menu: categories run left to
// right, the open category's entries run top to bottom.
import QtQuick
import "../components"

FocusScope {
    id: s
    property var ctx
    readonly property real u: ctx.u
    property real alarm: 0
    property real shakeX: 0

    // The backdrop takes its colour from the month and dims at night.
    readonly property var monthTints: ["#8a8f9c", "#b08a2a", "#5f9a2c", "#c05a86", "#2f8f4a", "#7a4fb0",
                                       "#1f8fa8", "#2a5fc0", "#8a3fa0", "#c08a1a", "#7a5a3a", "#b03030"]
    readonly property color tint: {
        var c = Qt.color(monthTints[ctx.now.getMonth()])
        var h = ctx.now.getHours() + ctx.now.getMinutes() / 60
        var day = 0.55 + 0.45 * Math.max(0, Math.sin((h - 6) / 12 * Math.PI))
        return Qt.rgba(c.r * day, c.g * day, c.b * day, 1)
    }

    readonly property var cats: {
        var list = [{ k: "user", label: "Users", glyph: "user" }]
        if (ctx.sessionsShown) list.push({ k: "session", label: ctx.sessionCaption || ctx.sessionText, glyph: ctx.sessionGlyph })
        if (ctx.multiLayout) list.push({ k: "keys", label: "Keyboard", glyph: "keys" })
        list.push({ k: "power", label: "Power", glyph: "power" })
        return list
    }
    property int cat: 0
    readonly property string kind: cats[Math.min(cat, cats.length - 1)].k
    property int powerSel: 0
    readonly property var powerItems: {
        var p = []
        if (ctx.canSuspend) p.push({ label: "Sleep", run: "suspend" })
        if (ctx.canReboot) p.push({ label: "Restart", run: "reboot" })
        if (ctx.canPowerOff) p.push({ label: "Shut Down", run: "powerOff" })
        return p
    }
    readonly property var entries: {
        var out = [], i
        if (kind === "user") for (i = 0; i < ctx.users.length; ++i) out.push(ctx.users[i].realName || ctx.users[i].name)
        else if (kind === "session") for (i = 0; i < ctx.sessions.length; ++i) out.push(ctx.sessions[i].name)
        else if (kind === "keys") for (i = 0; i < ctx.layoutCount; ++i) out.push(keyboard.layouts[i].longName || keyboard.layouts[i].shortName)
        else for (i = 0; i < powerItems.length; ++i) out.push(powerItems[i].label)
        return out
    }
    readonly property int current: kind === "user" ? ctx.userIndex : kind === "session" ? ctx.sessionIndex
                                 : kind === "keys" ? keyboard.currentLayout : powerSel

    function move(d) {
        if (kind === "user") ctx.stepUser(d)
        else if (kind === "session") ctx.stepSession(d)
        else if (kind === "keys") ctx.stepLayout()
        else if (powerItems.length) powerSel = (powerSel + d + powerItems.length) % powerItems.length
    }
    function pick(i) {
        if (kind === "user") { ctx.userIndex = i; ctx.focusPassword() }
        else if (kind === "session") { ctx.pickSession(i); setCat(0) }
        else if (kind === "keys") { keyboard.currentLayout = i; setCat(0) }
        else { powerSel = i; ctx[powerItems[i].run]() }
    }
    function setCat(c) {
        cat = (c + cats.length) % cats.length
        if (kind === "user") ctx.focusPassword()
        else list.forceActiveFocus()
    }

    Rectangle { anchors.fill: parent; color: s.tint }
    Fx { anchors.fill: parent; name: "ps3"; property color tint: s.tint; property real alarm: s.alarm }

    component T: Text {
        color: "white"
        font.family: s.ctx.fonts.sans
        font.weight: Font.Light
        font.pixelSize: 26 * s.u
        style: Text.Raised
        styleColor: "#50000000"
    }

    // clock, top right, with a hairline
    Row {
        anchors.right: parent.right; anchors.rightMargin: 70 * s.u
        y: 70 * s.u
        spacing: 18 * s.u
        T { text: Qt.formatDate(s.ctx.now, "d/M"); font.pixelSize: 28 * s.u }
        T { text: s.ctx.timeText + (s.ctx.ampm ? " " + s.ctx.ampm : ""); font.pixelSize: 28 * s.u }
    }
    Rectangle { anchors.right: parent.right; y: 112 * s.u; width: 420 * s.u; height: Math.max(1, s.u)
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#00ffffff" } GradientStop { position: 1; color: "#b0ffffff" } } }

    Item {
        id: cross
        anchors.fill: parent
        visible: s.ctx.form
        readonly property real ax: Math.round(s.width * 0.24)     // where the open category sits
        readonly property real ay: Math.round(s.height * 0.3)
        readonly property real step: 200 * s.u

        // categories
        Repeater {
            model: s.cats
            Btn {
                id: head
                required property var modelData
                required property int index
                readonly property bool open: s.cat === index
                width: 120 * s.u; height: 130 * s.u
                x: cross.ax + (index - s.cat) * cross.step - width / 2
                y: cross.ay - 50 * s.u
                opacity: open ? 1 : 0.55
                scale: open ? 1.15 : 0.9
                Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 260 } }
                onClicked: s.setCat(index)
                Glyph { anchors.horizontalCenter: parent.horizontalCenter; width: 84 * s.u; height: width; kind: head.modelData.glyph }
                T { anchors.horizontalCenter: parent.horizontalCenter; y: 92 * s.u; text: head.modelData.label; font.pixelSize: 20 * s.u; visible: head.open || head.hot }
            }
        }

        // entries of the open category
        FocusScope {
            id: list
            anchors.fill: parent
            Keys.onUpPressed: s.move(-1)
            Keys.onDownPressed: s.move(1)
            Keys.onLeftPressed: s.setCat(s.cat - 1)
            Keys.onRightPressed: s.setCat(s.cat + 1)
            Keys.onReturnPressed: s.pick(s.current)
            Keys.onEnterPressed: s.pick(s.current)
            Keys.onEscapePressed: s.setCat(0)

            Repeater {
                model: s.entries
                Btn {
                    id: entry
                    required property string modelData
                    required property int index
                    readonly property int off: index - s.current
                    readonly property bool sel: off === 0
                    activeFocusOnTab: false
                    width: 620 * s.u; height: sel ? 110 * s.u : 64 * s.u
                    x: cross.ax - 60 * s.u + (sel ? s.shakeX : 0)
                    y: off < 0 ? cross.ay - 150 * s.u + (off + 1) * 70 * s.u - height
                               : cross.ay + 130 * s.u + (off > 0 ? 130 * s.u + (off - 1) * 70 * s.u : 0)
                    opacity: sel ? 1 : 0.6
                    Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    onClicked: s.pick(index)

                    Avatar {
                        visible: s.kind === "user"
                        width: entry.sel ? 100 * s.u : 54 * s.u; height: width
                        x: 60 * s.u - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        radius: 10 * s.u
                        source: s.kind === "user" && s.ctx.users[entry.index] ? s.ctx.users[entry.index].icon : ""
                        name: entry.modelData; tile: "#40ffffff"; ink: "white"; family: s.ctx.fonts.sans
                    }
                    Rectangle {
                        visible: s.kind !== "user"
                        x: 60 * s.u - width / 2; anchors.verticalCenter: parent.verticalCenter
                        width: entry.sel ? 22 * s.u : 12 * s.u; height: width; radius: width / 2
                        color: "white"
                    }
                    T {
                        x: 140 * s.u
                        y: entry.sel && s.kind === "user" ? 8 * s.u : (parent.height - height) / 2
                        text: entry.modelData
                        font.pixelSize: entry.sel ? 38 * s.u : 26 * s.u
                    }
                    T {
                        visible: entry.sel && s.kind === "user"
                        x: 142 * s.u; y: 62 * s.u
                        font.pixelSize: 20 * s.u
                        opacity: 0.85
                        text: s.ctx.failing ? "Incorrect password." : (s.ctx.capsLock ? "Caps Lock is on." : (s.ctx.busy ? s.ctx.busyText : s.ctx.sessionLabel))
                        color: s.ctx.failing ? "#ffd0d0" : (s.ctx.capsLock ? "#fff0b0" : "white")
                    }
                }
            }
        }

        // password, to the right of the open user
        Item {
            visible: s.kind === "user"
            x: cross.ax + 560 * s.u + s.shakeX
            y: cross.ay + 130 * s.u + 22 * s.u
            width: Math.min(520 * s.u, s.width - x - 60 * s.u); height: 66 * s.u
            Rectangle {
                anchors.fill: parent; radius: 6 * s.u
                color: "#38000000"
                border.color: s.ctx.failing ? "#ffb0b0" : (pass.activeFocus ? "white" : "#80ffffff")
                border.width: Math.max(1, (pass.activeFocus ? 2 : 1) * s.u)
            }
            PassInput {
                id: pass
                ctx: s.ctx
                anchors.fill: parent; anchors.leftMargin: 22 * s.u; anchors.rightMargin: 22 * s.u
                color: "white"
                font.family: s.ctx.fonts.sans; font.weight: Font.Light
                font.pixelSize: 26 * s.u; font.letterSpacing: 3 * s.u
                hint: "Password"
                Keys.onLeftPressed: (e) => { if (text === "") s.setCat(s.cat - 1); else e.accepted = false }
                Keys.onRightPressed: (e) => { if (text === "") s.setCat(s.cat + 1); else e.accepted = false }
            }
        }

        T {
            anchors.right: parent.right; anchors.rightMargin: 70 * s.u
            y: parent.height - 80 * s.u
            font.pixelSize: 19 * s.u; opacity: 0.8
            text: "← →  Category      ↑ ↓  Select      Enter  Confirm"
        }
    }

    Connections { target: s.ctx; function onFailed() { s.cat = 0; shake.restart(); flare.restart() } }
    Shake { id: shake; target: s; amount: 20 * s.u }
    SequentialAnimation {
        id: flare
        NumberAnimation { target: s; property: "alarm"; to: 1; duration: 120; easing.type: Easing.OutQuad }
        NumberAnimation { target: s; property: "alarm"; to: 0; duration: 1300; easing.type: Easing.OutCubic }
    }
}
