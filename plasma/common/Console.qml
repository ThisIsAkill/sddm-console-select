// SPDX-License-Identifier: GPL-3.0-or-later
//
// Console Select for Plasma: the same `ctx` that the SDDM theme's Greeter.qml
// hands to every style, fed by the Plasma lock screen or splash instead of
// SDDM. The host (LockScreen.qml or Splash.qml) fills in the user, the
// actions it offers and answers login(); everything a style draws stays the
// same as on the login screen.
import QtQuick
import QtQuick.Window
import QtCore
import "components"

FocusScope {
    id: root

    // ------------------------------------------------------------------
    // Filled in by the host
    property var conf: ({})                 // settings (kscreenlockerrc [Greeter][LnF][General])
    property bool formAllowed: true         // false: backdrop and clock only (splash)
    property bool lockMode: true
    property string userName: ""
    property string userIcon: ""
    property bool canSuspend: false
    property bool canSwitchUser: false
    property var layoutNames: []            // [{ shortName, longName }]
    property int layoutIndex: 0
    property bool capsLock: false
    signal loginRequested(string password)
    signal suspendRequested()
    signal switchUserRequested()
    signal layoutRequested(int index)
    signal activity()

    // ------------------------------------------------------------------
    // Interface unit, as in Greeter.qml
    function setting(key, fallback) {
        var v = conf ? conf[key] : undefined
        return (v === undefined || v === null || v.toString() === "") ? fallback : v.toString()
    }
    readonly property real uiScale: {
        var v = parseFloat(setting("uiScale", "1"))
        return isNaN(v) ? 1 : Math.max(0.5, Math.min(v, 2.5))
    }
    readonly property real u: Math.max(0.5, 0.68 * Math.min(width / 1920, height / 1080)) * uiScale

    // ------------------------------------------------------------------
    // Which screen carries the form: the one that has the keyboard. Until a
    // window is active, `formScreen` (default DP-2), else the first screen.
    readonly property string wantedScreen: setting("formScreen", "DP-2").trim()
    readonly property bool defaultForm: {
        var all = Qt.application.screens
        for (var i = 0; i < all.length; ++i)
            if (all[i].name === wantedScreen)
                return Screen.name === wantedScreen
        return all.length === 0 || all[0].name === Screen.name
    }
    readonly property bool form: formAllowed && (summoned || (Shared.activeScreen !== ""
                                                               ? Shared.activeScreen === Screen.name : defaultForm))
    property bool summoned: false
    property bool forceForm: false          // kept for the styles' API
    onFormChanged: if (form && !shelfOpen) focusPassword()
    Connections {
        target: root.Window.window
        function onActiveChanged() {
            if (root.formAllowed && root.Window.window && root.Window.window.active)
                Shared.activeScreen = root.Screen.name
        }
    }
    function summonForm(firstText) {
        if (form || !formAllowed)
            return
        summoned = true
        Shared.activeScreen = Screen.name
        if (firstText)
            password += firstText
        focusPassword()
    }
    focus: true
    Keys.onPressed: (e) => {
        activity()
        if (!form && formAllowed) {
            summonForm(e.text.length === 1 && e.text.charCodeAt(0) >= 32 ? e.text : "")
            e.accepted = true
        }
    }
    property bool demo: false

    // ------------------------------------------------------------------
    // Styles (same list as Greeter.qml)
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
    readonly property var styleInfo: styleList[styleIndex]

    function indexOfStyle(id) {
        for (var i = 0; i < styleList.length; ++i)
            if (styleList[i].id === id)
                return i
        return -1
    }
    // Called by the shelf (F1) and F2: every screen follows through Shared.
    function setStyle(id, immediate) {
        if (indexOfStyle(id) < 0)
            return
        if (Shared.style !== id) {
            Shared.style = id
            if (lockMode) {
                store.setValue("style", id)
                store.sync()
            }
        }
        showStyle(id, immediate)
    }
    function showStyle(id, immediate) {
        var i = indexOfStyle(id)
        if (i < 0 || (id === style && !swap.running))
            return
        style = id
        styleIndex = i
        if (immediate)
            loadStyle()
        else
            swap.restart()
    }
    Connections {
        target: Shared
        function onStyleChanged() { root.showStyle(Shared.style) }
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

    // The style the login screen showed, left in /tmp by the SDDM theme.
    Settings {
        id: handoff
        location: "file:///tmp/console-select-style.conf"
    }
    // Own state for shuffling between locks: ~/.config/console-select-lock.conf
    Settings {
        id: store
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/console-select-lock.conf"
    }
    // Lock screen: the login screen's style when it is known, else the next
    // shuffled one (each style once before any repeats). Splash: the login
    // screen's style, else the one the last lock showed.
    function firstStyle() {
        var fromLogin = (handoff.value("style", "") || "").toString()
        if (indexOfStyle(fromLogin) >= 0)
            return fromLogin
        var last = (store.value("style", "") || "").toString()
        if (lockMode && setting("shuffle", "true") !== "false") {
            var bag = (store.value("bag", "") || "").toString().split(",")
                .filter(function (id) { return indexOfStyle(id) >= 0 && id !== last })
            if (bag.length === 0)
                bag = styleList.map(function (s) { return s.id }).filter(function (id) { return id !== last })
            var r = (Math.random() + (Date.now() % 9973) / 9973) % 1
            var pick = bag[Math.floor(r * bag.length)]
            bag.splice(bag.indexOf(pick), 1)
            store.setValue("bag", bag.join(","))
            store.setValue("style", pick)
            store.sync()
            return pick
        }
        if (indexOfStyle(last) >= 0)
            return last
        var fallback = setting("defaultStyle", "ps3")
        return indexOfStyle(fallback) >= 0 ? fallback : "ps3"
    }

    // ------------------------------------------------------------------
    // The one user, and in place of sessions a way to switch user.
    readonly property var users: [{ name: userName, realName: userName, icon: userIcon }]
    property int userIndex: 0
    readonly property var user: users[0]
    readonly property string userLabel: userName
    readonly property var sessions: canSwitchUser ? [{ name: "Switch user", file: "" }] : []
    property int sessionIndex: 0
    readonly property string sessionLabel: lockMode ? "Locked" : ""
    function stepUser(d) { }
    function stepSession(d) { switchUser() }
    function pickSession(i) { switchUser() }
    function switchUser() { if (!demo) switchUserRequested() }

    readonly property string verb: "Unlock"
    readonly property string busyText: "Unlocking…"
    readonly property string sessionCaption: ""
    readonly property string sessionText: "Switch user"
    readonly property string sessionGlyph: "users"
    readonly property bool sessionsShown: canSwitchUser

    // ------------------------------------------------------------------
    // Password, unlock and failure
    property string password: ""
    property bool busy: false
    property bool failing: false
    property int failCount: 0
    signal failed()
    signal focusPassword()

    onPasswordChanged: {
        if (Shared.password !== password)
            Shared.password = password
        if (password.length > 0) {
            failing = false
            activity()
            if (!form)
                summonForm("")
        }
    }
    Connections {
        target: Shared
        function onPasswordChanged() { if (root.password !== Shared.password) root.password = Shared.password }
    }

    function login() {
        if (busy || demo)
            return
        busy = true
        failing = false
        busyGuard.restart()
        loginRequested(password)
    }
    function fail() {
        busy = false
        busyGuard.stop()
        password = ""
        failCount += 1
        failing = true
        failClear.restart()
        failed()
        if (form)
            focusPassword()
    }
    function settle() {          // the answer came back without a verdict
        busy = false
        busyGuard.stop()
        if (form)
            focusPassword()
    }
    Timer { id: busyGuard; interval: 10000; onTriggered: root.settle() }
    Timer { id: failClear; interval: 4000; onTriggered: root.failing = false }

    // ------------------------------------------------------------------
    // Clock
    property date now: new Date()
    readonly property bool clock24: setting("clock24", "true") !== "false"
    readonly property string timeText: Qt.formatTime(now, clock24 ? "HH:mm" : "h:mm")
    readonly property string ampm: clock24 ? "" : Qt.formatTime(now, "AP")
    readonly property string dateText: Qt.formatDate(now, "dddd, d MMMM")
    readonly property string dateShort: Qt.formatDate(now, "ddd d MMM")
    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.now = new Date() }

    // ------------------------------------------------------------------
    // Keyboard layouts and power
    readonly property bool hasKeyboard: true
    readonly property int layoutCount: layoutNames.length
    readonly property bool multiLayout: layoutCount > 1
    readonly property string layoutLabel: layoutCount > 0 && layoutNames[layoutIndex]
        ? (layoutNames[layoutIndex].shortName || "").toUpperCase() : ""
    function stepLayout() {
        if (multiLayout)
            layoutRequested((layoutIndex + 1) % layoutCount)
    }
    // Styles may read SDDM's `keyboard` object directly (PS3 does).
    QtObject {
        id: keyboard
        readonly property var layouts: root.layoutNames
        property int currentLayout: root.layoutIndex
        onCurrentLayoutChanged: {
            if (currentLayout !== root.layoutIndex) {
                root.layoutRequested(currentLayout)
                currentLayout = Qt.binding(function () { return root.layoutIndex })
            }
        }
    }
    // ... and SDDM's theme `config` (PS5 reads ps5Tone).
    QtObject {
        id: config
        readonly property string ps5Tone: root.setting("ps5Tone", "dark")
    }

    readonly property bool canReboot: false
    readonly property bool canPowerOff: false
    function suspend() { if (!demo) suspendRequested() }
    function reboot() { }
    function powerOff() { }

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
    // Keys (F3/F4 have nothing to do here: one user, no sessions)
    Shortcut { sequence: "F1"; enabled: root.form; onActivated: root.shelfOpen = !root.shelfOpen }
    Shortcut { sequence: "F2"; enabled: root.form; onActivated: root.stepStyle(1) }
    Shortcut { sequence: "Shift+F2"; enabled: root.form; onActivated: root.stepStyle(-1) }
    Shortcut { sequence: "F5"; enabled: root.form; onActivated: root.stepLayout() }

    onShelfOpenChanged: {
        if (shelfOpen)
            shelf.forceActiveFocus()
        else
            focusPassword()
    }

    // ------------------------------------------------------------------
    // Scene
    Rectangle { anchors.fill: parent; color: "black" }
    MouseArea {
        anchors.fill: parent
        enabled: root.formAllowed
        onClicked: root.form ? root.focusPassword() : root.summonForm("")
    }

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

    // Style change: the tube-television switch-off of Greeter.qml.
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

    Switcher {
        id: shelf
        ctx: root
        anchors.fill: parent
        visible: root.form
    }

    Component.onCompleted: {
        // The first style appears at once, without the switch-over animation.
        var first = Shared.style !== "" ? Shared.style : firstStyle()
        style = first
        styleIndex = indexOfStyle(first)
        Shared.style = first
        loadStyle()
        password = Shared.password
        if (form && Window.window)
            Window.window.requestActivate()
        forceActiveFocus()
        if (form)
            focusPassword()
    }
}
