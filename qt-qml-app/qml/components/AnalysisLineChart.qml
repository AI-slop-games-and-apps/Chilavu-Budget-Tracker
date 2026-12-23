import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property var points: BudgetController.analysisPointsModel
    property string period: BudgetController.analysisPeriod
    property string periodLabel: BudgetController.analysisPeriodLabel
    property real dailyLimit: BudgetController.dailyLimit

    property bool showTotal: true
    property bool showFood: true
    property bool showTravel: true
    property bool showOthers: true
    property string activeDate: ""
    property bool datePinned: false

    radius: 16
    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderColor
    border.width: 1
    implicitHeight: chartCol.implicitHeight + (width < 560 ? 32 : 40)

    readonly property var activePointObj: {
        var pts = root.points || []
        if (pts.length === 0) return null
        for (var i = 0; i < pts.length; ++i) {
            if (pts[i].date === root.activeDate) return pts[i]
        }
        for (var j = 0; j < pts.length; ++j) {
            if (pts[j].date === BudgetController.todayDateKey) return pts[j]
        }
        return pts[pts.length - 1]
    }

    function isSeriesVisible(key) {
        if (key === "total") return root.showTotal
        if (key === "food") return root.showFood
        if (key === "travel") return root.showTravel
        return root.showOthers
    }

    function toggleSeries(key) {
        var nextTotal = key === "total" ? !showTotal : showTotal
        var nextFood = key === "food" ? !showFood : showFood
        var nextTravel = key === "travel" ? !showTravel : showTravel
        var nextOthers = key === "others" ? !showOthers : showOthers
        if (!nextTotal && !nextFood && !nextTravel && !nextOthers) return
        showTotal = nextTotal
        showFood = nextFood
        showTravel = nextTravel
        showOthers = nextOthers
        lineCanvas.requestPaint()
    }

    function drawDashedLine(ctx, x1, y1, x2, y2, dashLen, gapLen) {
        var dx = x2 - x1
        var dy = y2 - y1
        var dist = Math.sqrt(dx * dx + dy * dy)
        if (dist <= 0) return
        var ux = dx / dist
        var uy = dy / dist
        var pos = 0
        ctx.beginPath()
        while (pos < dist) {
            var end = Math.min(pos + dashLen, dist)
            ctx.moveTo(x1 + ux * pos, y1 + uy * pos)
            ctx.lineTo(x1 + ux * end, y1 + uy * end)
            pos += dashLen + gapLen
        }
        ctx.stroke()
    }

    ColumnLayout {
        id: chartCol
        anchors.fill: parent
        anchors.margins: root.width < 560 ? 16 : 20
        spacing: 14

        // Header + Interactive Series Legend Toggles (matches Web AnalysisLineChart.tsx)
        Flow {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                width: root.width < 680 ? chartCol.width : Math.max(200, chartCol.width - 330)
                spacing: 2

                Label {
                    text: "Total & Category Spending Trends"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: root.width < 560 ? 16 : 17
                    font.weight: Font.Bold
                    font.letterSpacing: -0.2
                }

                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: ThemeManager.textSecondaryColor
                    font.pixelSize: root.width < 560 ? 12 : 13
                    text: root.periodLabel + " · Total spending curve on top with Food, Travel, and Others below"
                }
            }

            Flow {
                spacing: 6

                Repeater {
                    model: [
                        { key: "total", label: "Total" },
                        { key: "food", label: "Food" },
                        { key: "travel", label: "Travel" },
                        { key: "others", label: "Others" }
                    ]

                    delegate: AbstractButton {
                        id: seriesChipBtn
                        required property var modelData
                        readonly property bool isOn: root.isSeriesVisible(modelData.key)
                        readonly property color lineColor: modelData.key === "total" ? ThemeManager.textPrimaryColor
                                                         : (modelData.key === "food" ? ThemeManager.foodColor
                                                         : (modelData.key === "travel" ? ThemeManager.travelColor : ThemeManager.othersColor))

                        padding: 0
                        implicitHeight: 34
                        implicitWidth: toggleRow.implicitWidth + 20
                        opacity: isOn ? 1.0 : 0.55
                        onClicked: root.toggleSeries(modelData.key)

                        background: Rectangle {
                            radius: 8
                            color: seriesChipBtn.isOn
                                   ? ThemeManager.surfaceSubtleColor
                                   : (seriesChipBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                            border.color: seriesChipBtn.isOn ? ThemeManager.borderStrongColor : ThemeManager.borderColor
                            border.width: 1
                        }

                        contentItem: Item {
                            RowLayout {
                                id: toggleRow
                                anchors.centerIn: parent
                                spacing: 7

                                Rectangle {
                                    width: 14
                                    height: 3
                                    radius: 2
                                    color: seriesChipBtn.lineColor
                                }

                                Label {
                                    text: seriesChipBtn.modelData.label
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: seriesChipBtn.isOn ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor
                                }
                            }
                        }
                    }
                }
            }
        }

        // Inline inspected day readout (flat border-y strip matching Web, dimming hidden series)
        Item {
            visible: root.activePointObj !== null
            Layout.fillWidth: true
            implicitHeight: readoutWrap.implicitHeight + 20

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: ThemeManager.borderColor
            }

            Flow {
                id: readoutWrap
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                Label {
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: ThemeManager.textPrimaryColor
                    text: root.activePointObj
                          ? (root.activePointObj.fullLabel + (root.activePointObj.date === BudgetController.todayDateKey ? " · Today" : ""))
                          : ""
                }

                Repeater {
                    model: [
                        { key: "total", label: "Total" },
                        { key: "food", label: "Food" },
                        { key: "travel", label: "Travel" },
                        { key: "others", label: "Others" }
                    ]

                    delegate: RowLayout {
                        required property var modelData
                        readonly property bool isOn: root.isSeriesVisible(modelData.key)
                        readonly property color dotColor: modelData.key === "total" ? ThemeManager.textPrimaryColor
                                                        : (modelData.key === "food" ? ThemeManager.foodColor
                                                        : (modelData.key === "travel" ? ThemeManager.travelColor : ThemeManager.othersColor))
                        spacing: 5
                        opacity: isOn ? 1.0 : 0.45

                        Rectangle { width: 8; height: 8; radius: 4; color: dotColor }
                        Label {
                            text: modelData.label
                            font.pixelSize: 12
                            color: ThemeManager.textSecondaryColor
                        }
                        Label {
                            font.pixelSize: 12
                            font.family: "monospace"
                            font.weight: Font.DemiBold
                            color: isOn ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor
                            text: root.activePointObj ? BudgetController.formatMoney(root.activePointObj[modelData.key]) : ""
                        }
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: ThemeManager.borderColor
            }
        }

        // Responsive Unified Multi-Line Graph Canvas
        Item {
            Layout.fillWidth: true
            implicitHeight: width < 460 ? 250 : 300

            Canvas {
                id: lineCanvas
                anchors.fill: parent
                antialiasing: true

                property real leftPad: width < 460 ? 36 : 52
                property real rightPad: width < 460 ? 10 : 18
                property real topPad: 24
                property real bottomPad: width < 460 ? 34 : 38
                property real plotWidth: Math.max(160, width - leftPad - rightPad)
                property real plotHeight: Math.max(100, height - topPad - bottomPad)

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                Component.onCompleted: requestPaint()

                Connections {
                    target: BudgetController
                    function onStateChanged() { lineCanvas.requestPaint() }
                }
                Connections {
                    target: ThemeManager
                    function onThemeChanged() { lineCanvas.requestPaint() }
                }
                Connections {
                    target: root
                    function onActiveDateChanged() { lineCanvas.requestPaint() }
                }

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.clearRect(0, 0, width, height)

                    var pts = root.points || []
                    var count = pts.length
                    if (count === 0) return

                    var isCompact = width < 460

                    var maxObserved = 0
                    for (var i = 0; i < count; ++i) {
                        if (root.showTotal && pts[i].total > maxObserved) maxObserved = pts[i].total
                        if (root.showFood && pts[i].food > maxObserved) maxObserved = pts[i].food
                        if (root.showTravel && pts[i].travel > maxObserved) maxObserved = pts[i].travel
                        if (root.showOthers && pts[i].others > maxObserved) maxObserved = pts[i].others
                    }

                    var rawMax = Math.max(maxObserved * 1.12, root.dailyLimit > 0 ? root.dailyLimit * 1.1 : 0, 50)
                    var yAxisMax = Math.ceil(rawMax / 25.0) * 25.0

                    function xFor(idx) {
                        if (count <= 1) return leftPad + plotWidth / 2.0
                        return leftPad + (idx / (count - 1)) * plotWidth
                    }

                    function yFor(val) {
                        var ratio = Math.max(0, Math.min(1, val / yAxisMax))
                        return topPad + plotHeight * (1.0 - ratio)
                    }

                    // Horizontal Y grid lines & labels
                    var ticks = isCompact
                        ? [0, Math.round(yAxisMax * 0.5), yAxisMax]
                        : [0, Math.round(yAxisMax * 0.25), Math.round(yAxisMax * 0.5), Math.round(yAxisMax * 0.75), yAxisMax]

                    ctx.font = (isCompact ? "10px" : "11px") + " monospace"
                    ctx.textAlign = "right"
                    ctx.textBaseline = "middle"

                    for (var t = 0; t < ticks.length; ++t) {
                        var ty = yFor(ticks[t])
                        ctx.strokeStyle = ThemeManager.borderColor
                        ctx.lineWidth = 1
                        ctx.beginPath()
                        ctx.moveTo(leftPad, ty)
                        ctx.lineTo(width - rightPad, ty)
                        ctx.stroke()

                        ctx.fillStyle = ThemeManager.textMutedColor
                        ctx.fillText(String(ticks[t]), leftPad - 8, ty)
                    }

                    // Daily limit dashed guide
                    if (root.dailyLimit > 0 && root.dailyLimit <= yAxisMax) {
                        var ly = yFor(root.dailyLimit)
                        ctx.save()
                        ctx.globalAlpha = 0.8
                        ctx.strokeStyle = ThemeManager.warningColor
                        ctx.lineWidth = 1.5
                        root.drawDashedLine(ctx, leftPad, ly, width - rightPad, ly, 5, 4)
                        ctx.restore()

                        ctx.font = "600 " + (isCompact ? "9px" : "10px") + " monospace"
                        ctx.textAlign = "right"
                        ctx.textBaseline = "bottom"
                        ctx.fillStyle = ThemeManager.warningColor
                        ctx.fillText("Daily limit · " + BudgetController.formatMoney(root.dailyLimit, true),
                                     width - rightPad, Math.max(12, ly - 5))
                    }

                    // Soft vertical wash under Total curve
                    if (root.showTotal && count > 1) {
                        var grad = ctx.createLinearGradient(0, topPad, 0, topPad + plotHeight)
                        var accentCol = ThemeManager.accentColor
                        grad.addColorStop(0.0, Qt.rgba(accentCol.r, accentCol.g, accentCol.b, ThemeManager.effectiveDarkMode ? 0.18 : 0.12))
                        grad.addColorStop(1.0, Qt.rgba(accentCol.r, accentCol.g, accentCol.b, 0.0))

                        ctx.beginPath()
                        ctx.moveTo(xFor(0), yFor(pts[0].total))
                        for (var a = 1; a < count; ++a) {
                            ctx.lineTo(xFor(a), yFor(pts[a].total))
                        }
                        ctx.lineTo(xFor(count - 1), topPad + plotHeight)
                        ctx.lineTo(xFor(0), topPad + plotHeight)
                        ctx.closePath()
                        ctx.fillStyle = grad
                        ctx.fill()
                    }

                    // Active point vertical guide
                    var activeIdx = -1
                    if (root.activePointObj) {
                        for (var k = 0; k < count; ++k) {
                            if (pts[k].date === root.activePointObj.date) {
                                activeIdx = k
                                break
                            }
                        }
                    }
                    if (activeIdx >= 0) {
                        ctx.strokeStyle = ThemeManager.borderStrongColor
                        ctx.lineWidth = 1
                        root.drawDashedLine(ctx, xFor(activeIdx), topPad, xFor(activeIdx), topPad + plotHeight, 3, 3)
                    }

                    // Draw category lines first (underneath), then Total line on top
                    var order = [
                        { key: "others", visible: root.showOthers, color: ThemeManager.othersColor, width: 2.0 },
                        { key: "travel", visible: root.showTravel, color: ThemeManager.travelColor, width: 2.0 },
                        { key: "food", visible: root.showFood, color: ThemeManager.foodColor, width: 2.0 },
                        { key: "total", visible: root.showTotal, color: ThemeManager.textPrimaryColor, width: 2.75 }
                    ]

                    for (var s = 0; s < order.length; ++s) {
                        var ser = order[s]
                        if (!ser.visible) continue

                        ctx.beginPath()
                        for (var p = 0; p < count; ++p) {
                            var px = xFor(p)
                            var py = yFor(pts[p][ser.key])
                            if (p === 0) ctx.moveTo(px, py)
                            else ctx.lineTo(px, py)
                        }
                        ctx.strokeStyle = ser.color
                        ctx.lineWidth = ser.width
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.stroke()

                        // Data point markers
                        for (var m = 0; m < count; ++m) {
                            var isAct = (m === activeIdx)
                            var showDot = (root.period === "week") || isAct || (pts[m][ser.key] > 0 && !isCompact)
                            if (!showDot) continue
                            var rad = isAct ? (ser.key === "total" ? 5.0 : 4.2) : (ser.key === "total" ? 3.2 : 2.5)
                            ctx.beginPath()
                            ctx.arc(xFor(m), yFor(pts[m][ser.key]), rad, 0, Math.PI * 2)
                            ctx.fillStyle = ThemeManager.surfaceColor
                            ctx.fill()
                            ctx.strokeStyle = ser.color
                            ctx.lineWidth = isAct ? 2.5 : 1.8
                            ctx.stroke()
                        }
                    }

                    // X-axis labels with stride in month mode
                    var step = isCompact ? 6 : (width < 760 ? 4 : 3)
                    for (var x = 0; x < count; ++x) {
                        var showLabel = (root.period === "week") ||
                                        x === 0 || x === count - 1 ||
                                        (x % step === 0 && (count - 1 - x) >= Math.ceil(step * 0.6))
                        if (!showLabel) continue

                        var cx = xFor(x)
                        var isToday = pts[x].date === BudgetController.todayDateKey
                        var isActiveX = (x === activeIdx)
                        ctx.textAlign = (x === 0) ? "left" : (x === count - 1 ? "right" : "center")
                        ctx.textBaseline = "alphabetic"

                        if (root.period === "week") {
                            ctx.font = ((isToday || isActiveX) ? "700 " : "500 ") + (isCompact ? "10px" : "11px") + " sans-serif"
                            ctx.fillStyle = isToday ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            ctx.fillText(pts[x].shortLabel, cx, height - 16)

                            ctx.font = (isCompact ? "9px" : "10px") + " monospace"
                            ctx.fillStyle = isToday ? ThemeManager.accentColor : ThemeManager.textMutedColor
                            ctx.fillText(String(pts[x].dayOfMonth), cx, height - 3)
                        } else {
                            ctx.font = ((isToday || isActiveX) ? "700 " : "500 ") + (isCompact ? "10px" : "11px") + " monospace"
                            ctx.fillStyle = isToday ? ThemeManager.accentColor : ThemeManager.textMutedColor
                            ctx.fillText(String(pts[x].dayOfMonth), cx, height - 10)
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true

                function selectFromX(mx) {
                    var pts = root.points || []
                    if (pts.length === 0) return
                    var clamped = Math.max(lineCanvas.leftPad, Math.min(lineCanvas.width - lineCanvas.rightPad, mx))
                    var ratio = (clamped - lineCanvas.leftPad) / Math.max(1, lineCanvas.plotWidth)
                    var idx = Math.round(ratio * (pts.length - 1))
                    idx = Math.max(0, Math.min(pts.length - 1, idx))
                    root.activeDate = pts[idx].date
                }

                onClicked: function(mouse) {
                    root.datePinned = true
                    selectFromX(mouse.x)
                }
                onPositionChanged: function(mouse) {
                    if (pressed || containsMouse) {
                        root.datePinned = false
                        selectFromX(mouse.x)
                    }
                }
                onExited: {
                    if (!root.datePinned) {
                        root.activeDate = ""
                    }
                }
            }
        }
    }
}
