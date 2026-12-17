// SPDX-License-Identifier: GPL-3.0-or-later
// State shared by every screen's view (they run in one QML engine): the
// style on show, the password being typed and the screen with the keyboard.
pragma Singleton
import QtQuick

QtObject {
    property string style: ""
    property string password: ""
    property string activeScreen: ""
}
