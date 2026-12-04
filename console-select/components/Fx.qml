// SPDX-License-Identifier: GPL-3.0-or-later
// Animated full-area fragment shader. `t` is seconds since creation and
// `res` the pixel size. `detail` < 1 renders into a smaller texture.
import QtQuick

ShaderEffect {
    id: fx
    property string name: ""
    property real t: 0
    property real detail: 1
    property bool crisp: false
    readonly property size res: Qt.size(width * detail, height * detail)
    fragmentShader: name === "" ? "" : Qt.resolvedUrl("../shaders/" + name + ".frag.qsb")
    layer.enabled: detail < 1
    layer.textureSize: Qt.size(Math.max(1, Math.round(width * detail)), Math.max(1, Math.round(height * detail)))
    layer.smooth: !crisp
    FrameAnimation { running: fx.visible; onTriggered: fx.t = elapsedTime }
}
