import QtQuick
import Chilavu

Canvas {
    id: root

    property string iconName: ""
    property color color: ThemeManager.textPrimaryColor
    property real strokeWidth: 2.0

    implicitWidth: 20
    implicitHeight: 20
    antialiasing: true

    onIconNameChanged: requestPaint()
    onColorChanged: requestPaint()
    onStrokeWidthChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    Component.onCompleted: requestPaint()

    Connections {
        target: ThemeManager
        function onThemeChanged() {
            root.requestPaint()
        }
    }

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.clearRect(0, 0, width, height)

        var s = Math.min(width, height) / 24.0
        var ox = (width - 24.0 * s) / 2.0
        var oy = (height - 24.0 * s) / 2.0

        ctx.save()
        ctx.translate(ox, oy)
        ctx.scale(s, s)

        ctx.strokeStyle = root.color
        ctx.fillStyle = root.color
        ctx.lineWidth = root.strokeWidth
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        if (iconName === "logo") {
            ctx.globalAlpha = 0.72
            ctx.fillRect(4.5, 13.0, 3.4, 7.0)
            ctx.globalAlpha = 1.0
            ctx.fillRect(10.3, 8.8, 3.4, 11.2)
            ctx.globalAlpha = 0.88
            ctx.fillRect(16.1, 4.8, 3.4, 15.2)
            ctx.globalAlpha = 0.65
            ctx.lineWidth = 1.6
            ctx.beginPath()
            ctx.moveTo(3.0, 10.5)
            ctx.lineTo(7.0, 10.5)
            ctx.moveTo(9.5, 10.5)
            ctx.lineTo(14.5, 10.5)
            ctx.moveTo(17.0, 10.5)
            ctx.lineTo(21.0, 10.5)
            ctx.stroke()
        } else if (iconName === "overview") {
            ctx.beginPath()
            ctx.moveTo(4, 20); ctx.lineTo(20, 20)
            ctx.stroke()
            ctx.fillRect(6, 12, 3, 6)
            ctx.fillRect(10.5, 7, 3, 11)
            ctx.fillRect(15, 10, 3, 8)
        } else if (iconName === "calendar") {
            ctx.beginPath()
            var rx = 3, ry = 5, rw = 18, rh = 16, rr = 2.5
            ctx.moveTo(rx + rr, ry)
            ctx.lineTo(rx + rw - rr, ry)
            ctx.arcTo(rx + rw, ry, rx + rw, ry + rr, rr)
            ctx.lineTo(rx + rw, ry + rh - rr)
            ctx.arcTo(rx + rw, ry + rh, rx + rw - rr, ry + rh, rr)
            ctx.lineTo(rx + rr, ry + rh)
            ctx.arcTo(rx, ry + rh, rx, ry + rh - rr, rr)
            ctx.lineTo(rx, ry + rr)
            ctx.arcTo(rx, ry, rx + rr, ry, rr)
            ctx.closePath()
            ctx.moveTo(3, 10); ctx.lineTo(21, 10)
            ctx.moveTo(8, 3); ctx.lineTo(8, 7)
            ctx.moveTo(16, 3); ctx.lineTo(16, 7)
            ctx.stroke()
        } else if (iconName === "analysis") {
            ctx.beginPath()
            ctx.moveTo(3, 17)
            ctx.lineTo(9, 11)
            ctx.lineTo(13, 15)
            ctx.lineTo(21, 7)
            ctx.moveTo(16, 7); ctx.lineTo(21, 7); ctx.lineTo(21, 12)
            ctx.stroke()
        } else if (iconName === "sun") {
            ctx.beginPath()
            ctx.arc(12, 12, 4, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            var rays = [
                [12, 2, 12, 4.5], [12, 19.5, 12, 22],
                [2, 12, 4.5, 12], [19.5, 12, 22, 12],
                [4.9, 4.9, 6.7, 6.7], [17.3, 17.3, 19.1, 19.1],
                [19.1, 4.9, 17.3, 6.7], [6.7, 17.3, 4.9, 19.1]
            ]
            for (var i = 0; i < rays.length; ++i) {
                ctx.moveTo(rays[i][0], rays[i][1])
                ctx.lineTo(rays[i][2], rays[i][3])
            }
            ctx.stroke()
        } else if (iconName === "moon") {
            ctx.beginPath()
            ctx.moveTo(19.5, 14.5)
            ctx.arc(12, 12, 8, 0.35, Math.PI * 1.48, false)
            ctx.bezierCurveTo(11, 9, 15, 13, 19.5, 14.5)
            ctx.stroke()
        } else if (iconName === "settings") {
            ctx.beginPath()
            ctx.arc(12, 12, 3.2, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(12, 12, 7.2, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            for (var t = 0; t < 8; ++t) {
                var a = t * Math.PI / 4.0
                ctx.moveTo(12 + Math.cos(a) * 7.2, 12 + Math.sin(a) * 7.2)
                ctx.lineTo(12 + Math.cos(a) * 9.8, 12 + Math.sin(a) * 9.8)
            }
            ctx.stroke()
        } else if (iconName === "plus") {
            ctx.beginPath()
            ctx.moveTo(12, 5); ctx.lineTo(12, 19)
            ctx.moveTo(5, 12); ctx.lineTo(19, 12)
            ctx.stroke()
        } else if (iconName === "chevron-left") {
            ctx.beginPath()
            ctx.moveTo(15, 6); ctx.lineTo(9, 12); ctx.lineTo(15, 18)
            ctx.stroke()
        } else if (iconName === "chevron-right") {
            ctx.beginPath()
            ctx.moveTo(9, 6); ctx.lineTo(15, 12); ctx.lineTo(9, 18)
            ctx.stroke()
        } else if (iconName === "chevron-down") {
            ctx.beginPath()
            ctx.moveTo(6, 9); ctx.lineTo(12, 15); ctx.lineTo(18, 9)
            ctx.stroke()
        } else if (iconName === "chevron-up") {
            ctx.beginPath()
            ctx.moveTo(6, 15); ctx.lineTo(12, 9); ctx.lineTo(18, 15)
            ctx.stroke()
        } else if (iconName === "back") {
            ctx.beginPath()
            ctx.moveTo(19, 12); ctx.lineTo(5, 12)
            ctx.moveTo(11, 6); ctx.lineTo(5, 12); ctx.lineTo(11, 18)
            ctx.stroke()
        } else if (iconName === "close") {
            ctx.beginPath()
            ctx.moveTo(6, 6); ctx.lineTo(18, 18)
            ctx.moveTo(18, 6); ctx.lineTo(6, 18)
            ctx.stroke()
        } else if (iconName === "trash") {
            ctx.beginPath()
            ctx.moveTo(4, 7); ctx.lineTo(20, 7)
            ctx.moveTo(9, 7); ctx.lineTo(9, 4.5); ctx.lineTo(15, 4.5); ctx.lineTo(15, 7)
            ctx.moveTo(6.5, 7); ctx.lineTo(7.5, 19.5); ctx.lineTo(16.5, 19.5); ctx.lineTo(17.5, 7)
            ctx.moveTo(10, 11); ctx.lineTo(10, 16)
            ctx.moveTo(14, 11); ctx.lineTo(14, 16)
            ctx.stroke()
        } else if (iconName === "backspace") {
            ctx.beginPath()
            ctx.moveTo(9, 6); ctx.lineTo(20, 6); ctx.lineTo(20, 18); ctx.lineTo(9, 18); ctx.lineTo(4, 12); ctx.closePath()
            ctx.moveTo(12.5, 9.5); ctx.lineTo(16.5, 14.5)
            ctx.moveTo(16.5, 9.5); ctx.lineTo(12.5, 14.5)
            ctx.stroke()
        } else if (iconName === "download") {
            ctx.beginPath()
            ctx.moveTo(12, 4); ctx.lineTo(12, 15)
            ctx.moveTo(8, 11); ctx.lineTo(12, 15); ctx.lineTo(16, 11)
            ctx.moveTo(4, 19); ctx.lineTo(20, 19)
            ctx.stroke()
        } else if (iconName === "refresh") {
            ctx.beginPath()
            ctx.arc(12, 12, 7, 0.3, Math.PI * 1.75)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(16, 5); ctx.lineTo(19, 8); ctx.lineTo(15, 9.5)
            ctx.stroke()
        } else if (iconName === "check") {
            ctx.beginPath()
            ctx.moveTo(5, 12.5); ctx.lineTo(10, 17.5); ctx.lineTo(19, 7)
            ctx.stroke()
        }

        ctx.restore()
    }
}
