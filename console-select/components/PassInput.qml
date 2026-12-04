// SPDX-License-Identifier: GPL-3.0-or-later
// Password entry bound to ctx.password. Styles set font and colours and draw
// their own frame around it.
import QtQuick

TextInput {
    id: field
    property var ctx
    property string hint: "Password"
    property color hintColor: Qt.rgba(color.r, color.g, color.b, 0.55)

    echoMode: TextInput.Password
    passwordCharacter: "●"
    clip: true
    focus: true
    activeFocusOnTab: true
    selectByMouse: false
    enabled: !ctx.busy
    verticalAlignment: TextInput.AlignVCenter
    inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText

    Component.onCompleted: {
        text = ctx.password
        if (ctx.form && !ctx.shelfOpen)
            forceActiveFocus()
    }
    onTextChanged: if (ctx.password !== text) ctx.password = text
    onAccepted: ctx.login()
    Keys.onUpPressed: ctx.stepUser(-1)
    Keys.onDownPressed: ctx.stepUser(1)
    Keys.onEscapePressed: text = ""

    Connections {
        target: field.ctx
        function onPasswordChanged() { if (field.text !== field.ctx.password) field.text = field.ctx.password }
        function onFocusPassword() { field.forceActiveFocus() }
    }

    Text {
        anchors.fill: parent
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: field.horizontalAlignment
        visible: field.text.length === 0
        text: field.hint
        font: field.font
        color: field.hintColor
        elide: Text.ElideRight
        renderType: field.renderType
        antialiasing: field.antialiasing
    }
}
