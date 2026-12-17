// SPDX-License-Identifier: GPL-3.0-or-later
// Small line icons drawn once on a canvas: power, sleep, restart, user,
// users, screen, keys.
import QtQuick

Canvas {
    id: g
    property string kind: "power"
    property color color: "white"
    property real stroke: Math.max(1.5, Math.min(width, height) * 0.09)
    onColorChanged: requestPaint()
    onKindChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        var c = getContext("2d")
        c.reset()
        var w = width, h = height, m = Math.min(w, h), tau = Math.PI * 2
        c.strokeStyle = color
        c.fillStyle = color
        c.lineWidth = stroke
        c.lineCap = "round"
        c.lineJoin = "round"
        if (kind === "power") {
            c.beginPath(); c.arc(w / 2, h * 0.54, m * 0.33, -Math.PI / 2 + 0.65, -Math.PI / 2 - 0.65 + tau); c.stroke()
            c.beginPath(); c.moveTo(w / 2, h * 0.12); c.lineTo(w / 2, h * 0.5); c.stroke()
        } else if (kind === "sleep") {
            c.beginPath(); c.arc(w * 0.48, h * 0.52, m * 0.36, 0, tau); c.fill()
            c.globalCompositeOperation = "destination-out"
            c.beginPath(); c.arc(w * 0.64, h * 0.38, m * 0.3, 0, tau); c.fill()
            c.globalCompositeOperation = "source-over"
        } else if (kind === "restart") {
            var r = m * 0.32, a0 = -Math.PI * 0.28, a1 = Math.PI * 1.42
            c.beginPath(); c.arc(w / 2, h / 2, r, a0, a1); c.stroke()
            var ex = w / 2 + Math.cos(a0) * r, ey = h / 2 + Math.sin(a0) * r, k = m * 0.17
            c.beginPath(); c.moveTo(ex + k * 0.25, ey - k * 1.05); c.lineTo(ex + k * 0.55, ey + k * 0.45); c.lineTo(ex - k * 0.95, ey + k * 0.05); c.closePath(); c.fill()
        } else if (kind === "user") {
            c.beginPath(); c.arc(w / 2, h * 0.32, m * 0.18, 0, tau); c.fill()
            c.beginPath(); c.arc(w / 2, h * 0.94, m * 0.36, Math.PI, tau); c.fill()
        } else if (kind === "users") {
            c.beginPath(); c.arc(w * 0.62, h * 0.3, m * 0.14, 0, tau); c.fill()
            c.beginPath(); c.arc(w * 0.62, h * 0.86, m * 0.27, Math.PI, tau); c.fill()
            c.globalCompositeOperation = "destination-out"
            c.beginPath(); c.arc(w * 0.38, h * 0.38, m * 0.2, 0, tau); c.fill()
            c.beginPath(); c.arc(w * 0.38, h * 0.98, m * 0.36, Math.PI, tau); c.fill()
            c.globalCompositeOperation = "source-over"
            c.beginPath(); c.arc(w * 0.38, h * 0.38, m * 0.15, 0, tau); c.fill()
            c.beginPath(); c.arc(w * 0.38, h * 0.98, m * 0.3, Math.PI, tau); c.fill()
        } else if (kind === "screen") {
            c.strokeRect(w * 0.14, h * 0.2, w * 0.72, h * 0.46)
            c.beginPath(); c.moveTo(w / 2, h * 0.66); c.lineTo(w / 2, h * 0.84)
            c.moveTo(w * 0.34, h * 0.84); c.lineTo(w * 0.66, h * 0.84); c.stroke()
        } else if (kind === "keys") {
            c.strokeRect(w * 0.1, h * 0.27, w * 0.8, h * 0.46)
            for (var i = 0; i < 4; ++i)
                c.fillRect(w * (0.2 + i * 0.17), h * 0.38, w * 0.08, h * 0.08)
            c.fillRect(w * 0.3, h * 0.56, w * 0.4, h * 0.07)
        }
    }
}
