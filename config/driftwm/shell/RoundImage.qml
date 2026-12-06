import QtQuick

// Image cropped to fill and clipped to rounded corners (works on the software renderer)
Canvas {
    id: c
    property string source: ""
    property real radius: 8
    renderTarget: Canvas.Image
    renderStrategy: Canvas.Immediate
    property bool ready: false
    onSourceChanged: { if (source && !isImageLoaded(source)) loadImage(source); requestPaint() }
    Component.onCompleted: { if (source) loadImage(source) }
    onImageLoaded: requestPaint()
    onAvailableChanged: if (available) requestPaint()   // a picture that loaded before the canvas was ready
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ready = false
        if (!source || !isImageLoaded(source)) return
        const d = ctx.createImageData(source), iw = d.width, ih = d.height
        if (!iw || !ih) return
        const s = Math.max(width / iw, height / ih), sw = width / s, sh = height / s
        ctx.beginPath()
        ctx.roundedRect(0, 0, width, height, radius, radius)
        ctx.clip()
        ctx.drawImage(source, (iw - sw) / 2, (ih - sh) / 2, sw, sh, 0, 0, width, height)
        ready = true
    }
}
