// SPDX-License-Identifier: GPL-3.0-or-later
// The style shelf: a drawer of twelve cartridges along the bottom edge.
// F1 opens it; arrows choose, Enter inserts, Esc closes. Mouse works too.
import QtQuick

FocusScope {
    id: shelf
    property var ctx
    readonly property real u: ctx.u
    readonly property bool open: ctx.shelfOpen
    property int cursor: ctx.styleIndex
    readonly property int count: ctx.styleList.length

    onOpenChanged: if (open) cursor = ctx.styleIndex

    Keys.onLeftPressed: cursor = (cursor + count - 1) % count
    Keys.onRightPressed: cursor = (cursor + 1) % count
    Keys.onReturnPressed: choose(cursor)
    Keys.onEnterPressed: choose(cursor)
    Keys.onEscapePressed: ctx.shelfOpen = false
    Keys.onPressed: (e) => { e.accepted = true }   // nothing leaks to the form

    function choose(i) {
        cursor = i
        ctx.setStyle(ctx.styleList[i].id)
        ctx.shelfOpen = false
    }

    // Click outside closes.
    MouseArea {
        anchors.fill: parent
        enabled: shelf.open
        onClicked: shelf.ctx.shelfOpen = false
    }

    // Handle, always visible in the bottom-left corner.
    Item {
        id: handle
        x: 24 * u
        y: shelf.height - height - 22 * u
        width: handleRow.width + 28 * u
        height: 40 * u
        opacity: shelf.open ? 0 : (handleArea.containsMouse ? 1 : 0.62)
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: "#d0101216"
            border.color: "#55ffffff"
            border.width: Math.max(1, u)
        }
        Row {
            id: handleRow
            anchors.centerIn: parent
            spacing: 10 * u
            // Tiny cartridge glyph
            Item {
                width: 18 * u; height: 20 * u
                anchors.verticalCenter: parent.verticalCenter
                Rectangle { anchors.fill: parent; radius: 3 * u; color: "#e8e8ea" }
                Rectangle { x: 3 * u; y: 3 * u; width: parent.width - 6 * u; height: 9 * u; radius: 1.5 * u; color: shelf.ctx.styleList[shelf.ctx.styleIndex].b }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: shelf.ctx.styleList[shelf.ctx.styleIndex].name + "   F1"
                color: "white"
                font.family: shelf.ctx.fonts.sans
                font.pixelSize: 16 * u
                font.letterSpacing: 0.5 * u
            }
        }
        MouseArea {
            id: handleArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: shelf.ctx.shelfOpen = true
        }
    }

    // Drawer
    Item {
        id: drawer
        width: shelf.width
        height: 330 * u
        y: shelf.open ? shelf.height - height : shelf.height + 10 * u
        visible: y < shelf.height
        Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#f0181a20" }
                GradientStop { position: 1; color: "#fa0a0b0e" }
            }
        }
        Rectangle { width: parent.width; height: Math.max(1, 2 * u); color: "#40ffffff" }
        MouseArea { anchors.fill: parent }   // swallow clicks on the drawer body

        Text {
            x: 40 * u; y: 22 * u
            text: "SELECT A CONSOLE"
            color: "#ffffff"
            font.family: shelf.ctx.fonts.sans
            font.weight: Font.DemiBold
            font.pixelSize: 20 * u
            font.letterSpacing: 4 * u
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 40 * u
            y: 24 * u
            text: "← →  choose      Enter  insert      Esc  close      F2  next style"
            color: "#b8ffffff"
            font.family: shelf.ctx.fonts.sans
            font.pixelSize: 16 * u
        }

        Row {
            id: rack
            anchors.horizontalCenter: parent.horizontalCenter
            y: 84 * u
            spacing: Math.min(22 * u, (shelf.width - 80 * u - shelf.count * 124 * u) / (shelf.count - 1))
            Repeater {
                model: shelf.ctx.styleList
                Item {
                    id: cart
                    required property var modelData
                    required property int index
                    readonly property bool picked: shelf.cursor === index
                    readonly property bool current: shelf.ctx.styleIndex === index
                    width: 124 * u
                    height: 210 * u

                    Item {
                        id: body
                        width: parent.width
                        height: 150 * u
                        y: cart.picked ? 0 : 22 * u
                        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                        // cartridge shell
                        Rectangle {
                            anchors.fill: parent
                            radius: 10 * u
                            color: cart.modelData.shell
                            border.width: Math.max(2, 3 * u)
                            border.color: cart.picked ? "white" : "#30000000"
                        }
                        // grip ridges
                        Column {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 10 * u
                            spacing: 4 * u
                            Repeater {
                                model: 3
                                Rectangle { width: body.width - 44 * u; height: 3 * u; radius: 1.5 * u; color: "#28000000" }
                            }
                        }
                        // label
                        Rectangle {
                            x: 12 * u; y: 36 * u
                            width: parent.width - 24 * u
                            height: 86 * u
                            radius: 5 * u
                            gradient: Gradient {
                                GradientStop { position: 0; color: cart.modelData.a }
                                GradientStop { position: 1; color: Qt.darker(cart.modelData.a, 1.5) }
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: 34 * u; height: 34 * u
                                radius: (cart.index % 3 === 0) ? 0 : (cart.index % 3 === 1 ? width / 2 : 8 * u)
                                rotation: (cart.index % 3 === 0) ? 45 : 0
                                color: cart.modelData.b
                            }
                        }
                        // contact notch
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom; anchors.bottomMargin: 8 * u
                            width: parent.width - 50 * u; height: 8 * u; radius: 2 * u
                            color: "#38000000"
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 182 * u
                        width: parent.width + 16 * u
                        horizontalAlignment: Text.AlignHCenter
                        text: cart.modelData.name
                        color: cart.picked ? "white" : "#c8ffffff"
                        font.family: shelf.ctx.fonts.sans
                        font.weight: cart.picked ? Font.DemiBold : Font.Normal
                        font.pixelSize: 15 * u
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 9
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 206 * u
                        width: 8 * u; height: 8 * u; radius: 4 * u
                        color: "#7dff5a"
                        visible: cart.current
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: shelf.cursor = cart.index
                        onClicked: shelf.choose(cart.index)
                    }
                }
            }
        }
    }
}
