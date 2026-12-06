import QtQuick

// Concave corner where the dock meets the screen edge, in the theme's background colour.
Canvas {
    property bool flip: false
    property color fill: Theme.ink
    onFillChanged: requestPaint()
    onPaint: {
        const g = getContext("2d"), r = width
        g.reset()
        g.fillStyle = fill
        g.beginPath()
        if (!flip) { g.moveTo(0, 0); g.lineTo(r, 0); g.lineTo(r, r); g.arc(0, r, r, 0, -Math.PI / 2, true) }
        else { g.moveTo(r, 0); g.lineTo(0, 0); g.lineTo(0, r); g.arc(r, r, r, Math.PI, Math.PI * 1.5, false) }
        g.closePath()
        g.fill()
    }
}
