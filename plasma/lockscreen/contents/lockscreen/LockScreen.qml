// SPDX-License-Identifier: GPL-3.0-or-later
//
// Console Select lock screen. kscreenlocker_greet opens one view per screen
// in a single QML engine; each view draws the shared Console (the login
// screen's styles) and this file connects it to the screen locker: the PAM
// `authenticator`, sleep, switch user and keyboard layouts.
import QtQuick
import org.kde.plasma.private.sessions
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.workspace.keyboardlayout as Keyboards

Item {
    id: root

    // Set by kscreenlocker_greet.
    property bool viewVisible: false
    property bool locked: false

    implicitWidth: 800
    implicitHeight: 600

    SessionManagement { id: sessions }
    KeyboardIndicator.KeyState { id: caps; key: Qt.Key_CapsLock }
    Keyboards.KeyboardLayout { id: layouts }

    // A password typed while PAM is still in its delay after a failure is
    // answered as soon as the delay ends.
    property string pending: ""
    property bool pendingSet: false

    function answer(password) {
        if (authenticator.inPasswordDelay) {
            pending = password
            pendingSet = true
        } else {
            authenticator.respond(password)
        }
    }

    Console {
        id: cs
        anchors.fill: parent
        conf: typeof config !== "undefined" && config ? config : ({})
        lockMode: true
        userName: kscreenlocker_userName
        userIcon: kscreenlocker_userImage !== ""
                  ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""
        canSuspend: sessions.canSuspend
        canSwitchUser: sessions.canSwitchUser
        capsLock: caps.locked
        layoutNames: {
            var out = [], list = layouts.layoutsList
            for (var i = 0; i < list.length; ++i)
                out.push({ shortName: list[i].shortName, longName: list[i].longName || list[i].displayName })
            return out
        }
        layoutIndex: layouts.layout

        onLoginRequested: (password) => {
            if (root.unlockWithoutPrompt) {
                Qt.quit()
                return
            }
            root.answer(password)
        }
        onSuspendRequested: sessions.suspend()
        onSwitchUserRequested: sessions.switchUser()
        onLayoutRequested: (index) => { layouts.layout = index }
        onActivity: beat.awake()
    }

    // Accounts without a password (or a fingerprint) unlock without a prompt;
    // then Enter in the empty field opens the session.
    property bool unlockWithoutPrompt: false

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0)          // fingerprint or smartcard: keep waiting
                return
            cs.fail()
            authenticator.startAuthenticating()
        }
        function onSucceeded() {
            authenticator.stopAuthenticating()
            if (authenticator.hadPrompt) {
                Qt.quit()
            } else {
                root.unlockWithoutPrompt = true
                cs.settle()
            }
        }
        function onInPasswordDelayChanged() {
            if (!authenticator.inPasswordDelay && root.pendingSet) {
                root.pendingSet = false
                authenticator.respond(root.pending)
                root.pending = ""
            }
        }
    }
    Connections {
        target: sessions
        function onAboutToSuspend() { cs.password = "" }
    }

    // Keeps the PAM conversation ready while someone is at the keyboard,
    // the way the stock lock screen does.
    Timer {
        id: beat
        property int left: 10
        function awake() { left = 10; if (!running) start() }
        interval: 1000
        repeat: true
        onTriggered: {
            if (authenticator.unlocked || --left <= 0)
                stop()
            else
                authenticator.startAuthenticating()
        }
    }

    Component.onCompleted: {
        authenticator.startAuthenticating()
        beat.awake()
    }
}
