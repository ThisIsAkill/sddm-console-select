// SPDX-License-Identifier: GPL-3.0-or-later
// Decaying side-to-side shake applied to `target.<property>`.
import QtQuick

SequentialAnimation {
    id: s
    property Item target
    property string property: "shakeX"
    property real amount: 20
    property int beat: 55
    NumberAnimation { target: s.target; property: s.property; to: -s.amount; duration: s.beat; easing.type: Easing.OutQuad }
    NumberAnimation { target: s.target; property: s.property; to: s.amount; duration: s.beat * 1.6; easing.type: Easing.InOutQuad }
    NumberAnimation { target: s.target; property: s.property; to: -s.amount * 0.6; duration: s.beat * 1.4; easing.type: Easing.InOutQuad }
    NumberAnimation { target: s.target; property: s.property; to: s.amount * 0.35; duration: s.beat * 1.2; easing.type: Easing.InOutQuad }
    NumberAnimation { target: s.target; property: s.property; to: 0; duration: s.beat; easing.type: Easing.OutQuad }
}
