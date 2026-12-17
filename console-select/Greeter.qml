// SPDX-License-Identifier: GPL-3.0-or-later
//
// Shared greeter logic. Every style receives this item as `ctx` and only
// draws: users, sessions, password, clock, power and failure state live here.
import QtQuick
import QtQuick.Window
import QtQml.Models
import QtCore
import "components"

FocusScope {
    id: root

    // ------------------------------------------------------------------
    // One unit for every style's interface (type, portraits, fields, spacing,
    // the switcher). It follows the screen's logical height, so Qt's device
    // pixel ratio is already accounted for: 0.68 on 1080 lines, 0.91 on 1440.
    // Backdrops are full-bleed and do not use it. `uiScale` in theme.conf
    // multiplies it.
    readonly property real uiScale: {
        var v = parseFloat((config.uiScale || "1").toString())
        return isNaN(v) ? 1 : Math.max(0.5, Math.min(v, 2.5))
    }
    readonly property real u: Math.max(0.5, 0.68 * Math.min(width / 1920, height / 1080)) * uiScale

    // ------------------------------------------------------------------
    // Which screen carries the login form. `formScreen` in theme.conf names
    // an output (e.g. DP-2); when no such output exists SDDM's primary is used.
    readonly property string wantedScreen: (config.formScreen || "").toString().trim()
    readonly property bool form: {
        if (forceForm || summoned)
            return true
        var all = Qt.application.screens
        for (var i = 0; i < all.length; ++i)
            if (wantedScreen !== "" && all[i].name === wantedScreen)
                return Screen.name === wantedScreen
        return typeof primaryScreen === "undefined" ? true : primaryScreen
    }
    property bool forceForm: false
    property bool summoned: false
    // Safety net: if the keyboard or pointer ends up on a backdrop screen,
    // the first key press or click brings the form up there too.
    function summonForm(firstText) {
        if (form)
            return
        summoned = true
        if (firstText)
            password += firstText
        focusPassword()
    }
    focus: true
    Keys.onPressed: (e) => {
        if (!form) {
            summonForm(e.text.length === 1 && e.text.charCodeAt(0) >= 32 ? e.text : "")
            e.accepted = true
        }
    }
    // Preview mode pretends every power action is available.
    property bool demo: false

    // ------------------------------------------------------------------
    // Styles
    readonly property var styleList: [
        { id: "ps1",  name: "PS1",            file: "Ps1.qml",      shell: "#b9b9b4", a: "#3c4a8c", b: "#e0a020" },
        { id: "ps2",  name: "PS2",            file: "Ps2.qml",      shell: "#15161c", a: "#0a1a5c", b: "#5fa8ff" },
        { id: "ps3",  name: "PS3",            file: "Ps3.qml",      shell: "#1b1b1f", a: "#3a5fb0", b: "#c8d8ff" },
        { id: "ps4",  name: "PS4",            file: "Ps4.qml",      shell: "#20232b", a: "#0b4fb3", b: "#58b4ff" },
        { id: "ps5",  name: "PS5",            file: "Ps5.qml",      shell: "#f2f2f0", a: "#e6ebf5", b: "#2f6fed" },
        { id: "n64",  name: "N64",            file: "N64.qml",      shell: "#3b3b40", a: "#e2231a", b: "#ffc400" },
        { id: "xbox", name: "Xbox",           file: "Xbox.qml",     shell: "#101410", a: "#061a04", b: "#8dff2a" },
        { id: "x360", name: "Xbox 360",       file: "Xbox360.qml",  shell: "#ececea", a: "#dfe6dc", b: "#6dbb1e" },
        { id: "gb",   name: "Game Boy",       file: "GameBoy.qml",  shell: "#c9c8c0", a: "#8bac0f", b: "#0f380f" },
        { id: "gbc",  name: "Game Boy Color", file: "GameBoyColor.qml", shell: "#6a4fb5", a: "#27c2b4", b: "#ffd23a" },
        { id: "nes",  name: "NES",            file: "Nes.qml",      shell: "#c4c4c0", a: "#2a2a2a", b: "#d82800" },
        { id: "gc",   name: "GameCube",       file: "GameCube.qml", shell: "#5a4fb0", a: "#2a1f6e", b: "#b9a8ff" }
    ]
    property string style: ""
    property int styleIndex: 0
    property bool shelfOpen: false
    readonly property alias switching: swap.running

    function indexOfStyle(id) {
        for (var i = 0; i < styleList.length; ++i)
            if (styleList[i].id === id)
                return i
        return -1
    }
    function setStyle(id, immediate) {
        var i = indexOfStyle(id)
        if (i < 0 || (id === style && !swap.running))
            return
        style = id
        styleIndex = i
        if (root.form && root.started && store.value("style", "") !== id) {
            store.setValue("style", id)
            store.sync()
            handOver(id)
        }
        if (immediate)
            loadStyle()
        else
            swap.restart()
    }
    // theme.conf shuffle=true: every start shows another style, each one once
    // before any repeats (the remaining ones are kept in the store's "bag").
    readonly property bool shuffle: (config.shuffle || "true").toString() !== "false"
    property bool shuffled: false
    // Which screen carries the form can be known only a moment after start.
    // A form summoned onto a backdrop screen (click or key press there) must
    // not draw a new style: it would switch the style on every screen.
    onFormChanged: {
        if (shuffle && form && started && !shuffled && !summoned && !forceForm) {
            shuffled = true
            setStyle(nextShuffled(style), true)
        }
    }
    function nextShuffled(last) {
        var bag = (store.value("bag", "") || "").toString().split(",")
            .filter(function (id) { return indexOfStyle(id) >= 0 && id !== last })
        if (bag.length === 0)
            bag = styleList.map(function (s) { return s.id }).filter(function (id) { return id !== last })
        // Math.random can start from the same seed at every greeter start,
        // so the clock is mixed in.
        var r = (Math.random() + (Date.now() % 9973) / 9973) % 1
        var pick = bag[Math.floor(r * bag.length)]
        bag.splice(bag.indexOf(pick), 1)
        store.setValue("bag", bag.join(","))
        store.setValue("style", pick)
        store.sync()
        handOver(pick)
        return pick
    }
    function stepStyle(d) {
        var n = styleList.length
        setStyle(styleList[(styleIndex + d + n) % n].id)
    }
    function loadStyle() {
        view.setSource(Qt.resolvedUrl("styles/" + styleList[styleIndex].file), { ctx: root })
        if (form && !shelfOpen)
            focusPassword()
    }

    // The greeter runs as the `sddm` user, so this lands in
    // /var/lib/sddm/.config/console-select.conf.
    Settings {
        id: store
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/console-select.conf"
    }
    property bool started: false
    // The style on screen is also left in /tmp (world-readable, gone at
    // reboot) so that the Plasma splash and lock screen of the session that
    // follows can carry it on. The store above is private to `sddm`.
    Settings {
        id: handoff
        location: "file:///tmp/console-select-style.conf"
    }
    function handOver(id) {
        handoff.setValue("style", id)
        handoff.sync()
    }
    // SDDM opens one view per screen, each with its own QML engine. The
    // views follow each other by re-reading the stored choice.
    Timer {
        interval: 400
        repeat: true
        running: true
        onTriggered: {
            store.sync()                       // re-reads the file
            var wanted = (store.value("style", "") || "").toString()
            if (wanted !== root.style && root.indexOfStyle(wanted) >= 0)
                root.setStyle(wanted)
        }
    }

    // ------------------------------------------------------------------
    // Users and sessions, copied out of SDDM's models so that styles can
    // index them freely.
    property var users: []
    property int userIndex: 0
    readonly property var user: users.length > 0
        ? users[Math.max(0, Math.min(userIndex, users.length - 1))]
        : ({ name: "", realName: "", icon: "" })
    readonly property string userLabel: user.realName !== "" ? user.realName : user.name
    property var sessions: []
    property int sessionIndex: 0
    readonly property string sessionLabel: sessions.length > 0
        ? sessions[Math.max(0, Math.min(sessionIndex, sessions.length - 1))].name : ""

    function stepUser(d) {
        if (users.length < 2)
            return
        userIndex = (userIndex + d + users.length) % users.length
        password = ""
        failing = false
    }
    function stepSession(d) {
        if (sessions.length > 1)
            sessionIndex = (sessionIndex + d + sessions.length) % sessions.length
    }
    function pickSession(i) { sessionIndex = i }

    // Words and controls that the Plasma lock screen (plasma/) words
    // differently; styles read them from here.
    readonly property string verb: "Sign in"
    readonly property string busyText: "Signing in…"
    readonly property string sessionCaption: "Session"
    readonly property string sessionText: sessionLabel
    readonly property string sessionGlyph: "screen"
    readonly property bool sessionsShown: true

    Instantiator {
        model: userModel
        delegate: QtObject {
            property string name: model.name
            property string realName: model.realName || ""
            property string icon: model.icon || ""
        }
        onObjectAdded: (index, o) => {
            var list = root.users.slice()
            var icon = o.icon
            if (icon.indexOf("/faces/.face.icon") >= 0)
                icon = ""          // SDDM's generic placeholder: use the style's own
            list.splice(index, 0, { name: o.name, realName: o.realName, icon: icon })
            root.users = list
            if (o.name === userModel.lastUser)
                root.userIndex = index
        }
    }
    Instantiator {
        model: sessionModel
        delegate: QtObject {
            property string name: model.name
            property string file: model.file || ""
        }
        onObjectAdded: (index, o) => {
            var list = root.sessions.slice()
            list.splice(index, 0, { name: o.name, file: o.file })
            root.sessions = list
            pickSession.restart()
        }
    }
    Timer {
        // Runs once after the session model has been copied.
        id: pickSession
        interval: 0
        onTriggered: {
            var i = sessionModel.lastIndex
            if (userModel.lastUser === "" || i < 0 || i >= root.sessions.length) {
                // First run: prefer the Plasma Wayland session.
                var wanted = (config.defaultSession || "plasma").toString()
                for (var k = 0; k < root.sessions.length; ++k) {
                    var f = root.sessions[k].file.replace(/^.*\//, "").replace(/\.desktop$/, "")
                    if (f === wanted) { i = k; break }
                }
            }
            root.sessionIndex = Math.max(0, Math.min(i, root.sessions.length - 1))
        }
    }

    // ------------------------------------------------------------------
    // Password, login and failure
    property string password: ""
    property bool busy: false
    property bool failing: false
    property int failCount: 0
    signal failed()
    signal focusPassword()

    onPasswordChanged: {
        if (password.length > 0) {
            failing = false
            if (!form)
                summoned = true     // typed on a backdrop screen: show the form there
        }
    }

    function login() {
        if (busy || user.name === "")
            return
        busy = true
        failing = false
        busyGuard.restart()
        sddm.login(user.name, password, sessionIndex)
    }
    function fail() {
        busy = false
        busyGuard.stop()
        password = ""
        failCount += 1
        failing = true
        failClear.restart()
        failed()
        focusPassword()
    }
    Timer { id: busyGuard; interval: 20000; onTriggered: root.busy = false }
    Timer { id: failClear; interval: 4000; onTriggered: root.failing = false }
    Connections {
        target: sddm
        function onLoginFailed() { root.fail() }
        function onLoginSucceeded() { busyGuard.stop() }
    }

    // ------------------------------------------------------------------
    // Clock
    property date now: new Date()
    readonly property bool clock24: (config.clock24 || "true").toString() !== "false"
    readonly property string timeText: Qt.formatTime(now, clock24 ? "HH:mm" : "h:mm")
    readonly property string ampm: clock24 ? "" : Qt.formatTime(now, "AP")
    readonly property string dateText: Qt.formatDate(now, "dddd, d MMMM")
    readonly property string dateShort: Qt.formatDate(now, "ddd d MMM")
    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.now = new Date() }

    // ------------------------------------------------------------------
    // Keyboard state and power
    readonly property bool hasKeyboard: typeof keyboard !== "undefined" && keyboard !== null
    readonly property bool capsLock: hasKeyboard && keyboard.capsLock
    readonly property int layoutCount: hasKeyboard && keyboard.layouts ? keyboard.layouts.length : 0
    readonly property bool multiLayout: layoutCount > 1
    readonly property string layoutLabel: layoutCount > 0 && keyboard.layouts[keyboard.currentLayout]
        ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
    function stepLayout() {
        if (multiLayout)
            keyboard.currentLayout = (keyboard.currentLayout + 1) % layoutCount
    }

    readonly property bool canSuspend: demo || sddm.canSuspend
    readonly property bool canReboot: demo || sddm.canReboot
    readonly property bool canPowerOff: demo || sddm.canPowerOff
    function suspend() { if (!demo) sddm.suspend() }
    function reboot() { if (!demo) sddm.reboot() }
    function powerOff() { if (!demo) sddm.powerOff() }

    // ------------------------------------------------------------------
    // Fonts (all SIL OFL 1.1, see fonts/)
    readonly property alias fonts: fontBook
    QtObject {
        id: fontBook
        readonly property string pixel: pixelFont.name
        readonly property string wide: wideFont.name
        readonly property string tech: techFont.name
        readonly property string sans: sansFont.name
        readonly property string chunky: chunkyFont.name
        readonly property string round: roundFont.name
    }
    FontLoader { id: pixelFont; source: "fonts/PressStart2P-Regular.ttf" }
    FontLoader { id: wideFont; source: "fonts/Michroma-Regular.ttf" }
    FontLoader { id: techFont; source: "fonts/Oxanium-400.ttf" }
    FontLoader { source: "fonts/Oxanium-700.ttf" }
    FontLoader { id: sansFont; source: "fonts/Outfit-400.ttf" }
    FontLoader { source: "fonts/Outfit-300.ttf" }
    FontLoader { source: "fonts/Outfit-600.ttf" }
    FontLoader { id: chunkyFont; source: "fonts/LilitaOne-Regular.ttf" }
    FontLoader { id: roundFont; source: "fonts/VarelaRound-Regular.ttf" }

    // ------------------------------------------------------------------
    // Global keys
    Shortcut { sequence: "F1"; context: Qt.ApplicationShortcut; enabled: root.form; onActivated: root.shelfOpen = !root.shelfOpen }
    Shortcut { sequence: "F2"; context: Qt.ApplicationShortcut; enabled: root.form; onActivated: root.stepStyle(1) }
    Shortcut { sequence: "Shift+F2"; context: Qt.ApplicationShortcut; enabled: root.form; onActivated: root.stepStyle(-1) }
    Shortcut { sequence: "F3"; context: Qt.ApplicationShortcut; enabled: root.form; onActivated: root.stepUser(1) }
    Shortcut { sequence: "F4"; context: Qt.ApplicationShortcut; enabled: root.form; onActivated: root.stepSession(1) }
    Shortcut { sequence: "F5"; context: Qt.ApplicationShortcut; enabled: root.form; onActivated: root.stepLayout() }

    onShelfOpenChanged: {
        if (shelfOpen)
            shelf.forceActiveFocus()
        else
            focusPassword()
    }

    // ------------------------------------------------------------------
    // Scene
    Rectangle { anchors.fill: parent; color: "black" }
    // A click on empty space returns the keyboard to the password field.
    MouseArea { anchors.fill: parent; onClicked: root.form ? root.focusPassword() : root.summonForm("") }

    Item {
        id: stage
        anchors.fill: parent
        property real sx: 1
        property real sy: 1
        transform: Scale {
            origin.x: stage.width / 2
            origin.y: stage.height / 2
            xScale: stage.sx
            yScale: stage.sy
        }
        Loader {
            id: view
            anchors.fill: parent
            focus: true
        }
        Rectangle { id: flash; anchors.fill: parent; color: "white"; opacity: 0 }
    }

    // Style change: the picture collapses to a line and a dot like a tube
    // television being switched off, then the next style fades up.
    SequentialAnimation {
        id: swap
        ParallelAnimation {
            NumberAnimation { target: stage; property: "sy"; to: 0.004; duration: 170; easing.type: Easing.InCubic }
            NumberAnimation { target: flash; property: "opacity"; to: 1; duration: 170; easing.type: Easing.InQuad }
        }
        NumberAnimation { target: stage; property: "sx"; to: 0; duration: 130; easing.type: Easing.InQuad }
        ScriptAction { script: root.loadStyle() }
        PauseAnimation { duration: 70 }
        PropertyAction { target: stage; property: "opacity"; value: 0 }
        PropertyAction { target: stage; property: "sx"; value: 1 }
        PropertyAction { target: stage; property: "sy"; value: 1 }
        PropertyAction { target: flash; property: "opacity"; value: 0 }
        NumberAnimation { target: stage; property: "opacity"; to: 1; duration: 380; easing.type: Easing.OutCubic }
    }

    // Start-up: the picture rises out of black, carrying on from the boot
    // splash (which hands over on a black screen).
    NumberAnimation { id: rise; target: stage; property: "opacity"; from: 0; to: 1; duration: 900; easing.type: Easing.OutCubic }

    Switcher {
        id: shelf
        ctx: root
        anchors.fill: parent
        visible: root.form
    }

    Component.onCompleted: {
        var wanted = (store.value("style", "") || "").toString()
        // The form screen draws the next style; the other screens follow it
        // through the store (see the Timer above).
        if (shuffle && form) {
            shuffled = true
            wanted = nextShuffled(wanted)
        }
        if (indexOfStyle(wanted) < 0)
            wanted = (config.defaultStyle || "").toString()
        if (indexOfStyle(wanted) < 0)
            wanted = "ps2"
        stage.opacity = 0
        setStyle(wanted, true)
        rise.start()
        started = true
        if (form && Window.window)
            Window.window.requestActivate()
        if (!form)
            forceActiveFocus()
        activateForm.start()
    }

    // Under X11 SDDM activates the primary output's view after the views are
    // shown, which can take the keyboard away from the form screen. Claim it
    // back once the windows are up so the password field is ready for typing.
    Timer {
        id: activateForm
        interval: 600
        onTriggered: {
            var win = root.Window.window     // a Timer is not an Item: ask the root
            if (!root.form || root.summoned || !win)
                return
            win.requestActivate()
            if (!root.shelfOpen)
                root.focusPassword()
        }
    }
}
