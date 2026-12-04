// SPDX-License-Identifier: GPL-3.0-or-later
// Preview harness: replaces Main.qml in a scratch copy of the theme and plays
// the `script` key of theme.conf.user: "ms|action|argument" joined by "~".
import QtQuick
import QtQuick.Window
import QtTest

Item {
    id: h
    Greeter { id: g; anchors.fill: parent; forceForm: (config.harnessForm || "auto") === "all"; demo: true }
    property var steps: []
    property int at: 0
    property real started: 0
    property int frames: 0
    FrameAnimation { running: true; onTriggered: h.frames++ }
    TestEvent { id: input }
    readonly property var keyNames: ({ F1: Qt.Key_F1, F2: Qt.Key_F2, F3: Qt.Key_F3, F4: Qt.Key_F4, Left: Qt.Key_Left, Right: Qt.Key_Right,
        Up: Qt.Key_Up, Down: Qt.Key_Down, Enter: Qt.Key_Return, Esc: Qt.Key_Escape, Tab: Qt.Key_Tab })
    function act(a, arg) {
        if (a === "grab") { var path = g.form ? arg : arg.replace(/\.png$/, "-" + Screen.name + ".png"); g.grabToImage(function (r) { r.saveToFile(path) }); return }
        if (a === "bkey") { if (!g.form && Screen.name === "Virtual-2") input.keyClick(arg.toUpperCase().charCodeAt(0), 0, 0); return }
        if (a === "blog") { if (Screen.name === "Virtual-2") console.log("Virtual-2 form", g.form, "pw", g.password.length, "style", g.style); return }
        if (!g.form) return        // backdrop screens only follow
        if (a === "key") { if (keyNames[arg] !== undefined) input.keyClick(keyNames[arg], 0, 0); else for (var i = 0; i < arg.length; ++i) input.keyClick(arg.toUpperCase().charCodeAt(i), 0, 0) }
        else if (a === "click") { var xy = arg.split(","); input.mouseClick(g, parseFloat(xy[0]) * g.width, parseFloat(xy[1]) * g.height, Qt.LeftButton, 0, 0) }
        else if (a === "log") console.log(arg, "style", g.style, "user", g.userIndex, "session", g.sessionLabel, "pw", g.password.length, "shelf", g.shelfOpen, "busy", g.busy)
        else if (a === "style") g.setStyle(arg)
        else if (a === "now") g.setStyle(arg, true)
        else if (a === "fail") g.fail()
        else if (a === "type") g.password = arg
        else if (a === "shelf") g.shelfOpen = arg === "1"
        else if (a === "user") g.stepUser(parseInt(arg))
        // Placeholder account for public screenshots (no real name or photo).
        else if (a === "demouser") { g.users = [{ name: "player", realName: arg || "Player One", icon: "" }]; g.userIndex = 0 }
        else if (a === "busy") g.busy = arg === "1"
        else if (a === "fps") { console.log("frames", h.frames, "ms", Date.now() - h.started); h.frames = 0; h.started = Date.now() }
        else if (a === "quit") Qt.quit()
    }
    Timer {
        interval: 8; repeat: true; running: true
        onTriggered: {
            var el = Date.now() - h.started
            while (h.at < h.steps.length && h.steps[h.at][0] <= el) {
                var step = h.steps[h.at]
                h.at++            // first: key events can re-enter this timer
                h.act(step[1], step[2])
            }
        }
    }
    Component.onCompleted: {
        var raw = (config.script || "").toString().split("~")
        var out = []
        for (var i = 0; i < raw.length; ++i) {
            var p = raw[i].split("|")
            if (p.length >= 2) out.push([parseInt(p[0]), p[1], p.length > 2 ? p[2] : ""])
        }
        steps = out
        started = Date.now()
    }
}
