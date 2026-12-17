// SPDX-License-Identifier: GPL-3.0-or-later
//
// Console Select start-up splash: the login screen's style carries on while
// Plasma starts. The backdrop rises out of black, the clock stays where it
// was, and a hairline in the style's colour fills as each start-up stage
// arrives. ksplashqml closes the window at the last stage; KWin fades it.
import QtQuick

Item {
    id: root
    property int stage: 0      // set by ksplashqml: 1..6 (3 arrives at once)

    Rectangle { anchors.fill: parent; color: "black" }

    // Backdrop and clock only, as on the login screen's other monitors.
    Console {
        id: cs
        anchors.fill: parent
        formAllowed: false
        lockMode: false
        opacity: 0
        NumberAnimation on opacity { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
    }

    // Progress: 0 at the first stage ksplash reports, full at the desktop.
    readonly property real progress: Math.max(0, Math.min(1, (stage - 3) / 2.6))
    property real shown: 0
    Behavior on shown { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    onProgressChanged: shown = 0.12 + 0.88 * progress
    Component.onCompleted: shown = 0.12

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * 0.78)
        width: Math.round(Math.min(parent.width * 0.22, 520 * cs.u))
        height: Math.max(2, Math.round(2 * cs.u))
        opacity: 0.85
        Rectangle { anchors.fill: parent; radius: height / 2; color: "white"; opacity: 0.16 }
        Rectangle {
            width: parent.width * root.shown
            height: parent.height
            radius: height / 2
            color: Qt.lighter(cs.styleInfo.b, 1.25)
            // a soft glow that breathes while waiting
            Rectangle {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: parent.height * 8; height: parent.height * 3; radius: height / 2
                color: parent.color
                opacity: 0.35
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.08; duration: 650; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.35; duration: 650; easing.type: Easing.InOutSine }
                }
            }
        }
    }
}
