import QtQuick 2.0

Canvas {
    id: root

    property string source: ""
    property color tintColor: "#9EB8FF"

    antialiasing: true
    smooth: true

    onSourceChanged: {
        if (source !== "") {
            loadImage(source)
        }
        requestPaint()
    }
    onTintColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onImageLoaded: requestPaint()

    Component.onCompleted: {
        if (source !== "") {
            loadImage(source)
        }
    }

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        if (source === "" || !isImageLoaded(source) || width <= 0 || height <= 0) {
            return
        }
        ctx.save()
        ctx.drawImage(source, 0, 0, width, height)
        ctx.globalCompositeOperation = "source-in"
        ctx.fillStyle = tintColor
        ctx.fillRect(0, 0, width, height)
        ctx.restore()
    }
}
