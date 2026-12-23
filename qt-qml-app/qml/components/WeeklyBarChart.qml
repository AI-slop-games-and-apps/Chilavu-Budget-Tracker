import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property var days: BudgetController.weeklyDaysModel
    property real dailyLimit: BudgetController.dailyLimit
    property real weeklyLimit: BudgetController.weeklyLimit
    property string selectedDate: ""

    radius: 20
    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderColor
    border.width: 1
    implicitHeight: mainCol.implicitHeight + 40

    readonly property bool weekOverLimit: root.weeklyLimit > 0 && BudgetController.weeklyChartTotal > root.weeklyLimit

    readonly property var activeDayObj: {
        for (var i = 0; i < days.length; ++i) {
            if (days[i].date === root.selectedDate) return days[i]
        }
        return null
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

    function roundedRectPath(ctx, x, y, w, h, r) {
        var rad = Math.min(r, w / 2, h / 2)
        ctx.beginPath()
        ctx.moveTo(x + rad, y)
        ctx.lineTo(x + w - rad, y)
        ctx.arcTo(x + w, y, x + w, y + rad, rad)
        ctx.lineTo(x + w, y + h - rad)
        ctx.arcTo(x + w, y + h, x + w - rad, y + h, rad)
        ctx.lineTo(x + rad, y + h)
        ctx.arcTo(x, y + h, x, y + h - rad, rad)
        ctx.lineTo(x, y + rad)
        ctx.arcTo(x, y, x + rad, y, rad)
        ctx.closePath()
    }

    ColumnLayout {
        id: mainCol
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        // Header + Material 3 Week stepper
        Flow {
            Layout.fillWidth: true
            spacing: 10

            ColumnLayout {
                width: Math.max(200, mainCol.width - 196)
                spacing: 4

                Label {
                    text: "Daily Spending This Week"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    font.letterSpacing: -0.2
                }

                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: ThemeManager.textSecondaryColor
                    font.pixelSize: 13
                    text: BudgetController.weeklyRangeLabel + " · " +
                          BudgetController.formatMoney(BudgetController.weeklyChartTotal) + " of " +
                          BudgetController.formatMoney(root.weeklyLimit) + " weekly limit" +
                          (root.weekOverLimit ? " · Over weekly limit" : "")
                }
            }

            RowLayout {
                spacing: 6

                AppButton {
                    compact: true
                    variant: "secondary"
                    iconName: "chevron-left"
                    Accessible.name: "Previous week"
                    onClicked: BudgetController.stepWeek(-1)
                }

                AppButton {
                    compact: true
                    variant: "tonal"
                    text: "This Week"
                    enabled: BudgetController.weekOffset !== 0
                    onClicked: BudgetController.resetWeek()
                }

                AppButton {
                    compact: true
                    variant: "secondary"
                    iconName: "chevron-right"
                    Accessible.name: "Next week"
                    onClicked: BudgetController.stepWeek(1)
                }
            }
        }

        // Inline legend & tapped-day readout
        Flow {
            Layout.fillWidth: true
            spacing: 14

            RowLayout {
                spacing: 6
                Rectangle { width: 10; height: 10; radius: 5; color: ThemeManager.accentColor }
                Label { text: "Within limit"; font.pixelSize: 12; color: ThemeManager.textMutedColor }
            }

            RowLayout {
                spacing: 6
                Rectangle { width: 10; height: 10; radius: 5; color: ThemeManager.dangerColor }
                Label { text: "Over daily limit"; font.pixelSize: 12; color: ThemeManager.textMutedColor }
            }

            RowLayout {
                spacing: 6
                Rectangle { width: 14; height: 2; radius: 1; color: ThemeManager.warningColor }
                Label {
                    text: "Daily limit (" + BudgetController.formatMoney(root.dailyLimit) + ")"
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                }
            }

            Label {
                font.pixelSize: 12
                font.weight: root.activeDayObj ? Font.DemiBold : Font.Normal
                color: root.activeDayObj
                       ? (root.activeDayObj.overLimit ? ThemeManager.dangerColor : ThemeManager.textPrimaryColor)
                       : ThemeManager.textMutedColor
                text: root.activeDayObj
                      ? (root.activeDayObj.weekdayShort + ", " +
                         BudgetController.formatShortDateLabel(root.activeDayObj.date) + ": " +
                         BudgetController.formatMoney(root.activeDayObj.total) + " (" +
                         (root.activeDayObj.overLimit ? "Over limit" : (root.activeDayObj.percentOfLimit + "% of limit")) + ")")
                      : "Tap a bar for daily detail"
            }
        }

        // Responsive Material 3 Bar Chart Canvas — dynamically fits all 7 days to container width
        Item {
            Layout.fillWidth: true
            implicitHeight: width < 430 ? 214 : 242

            Canvas {
                id: chartCanvas
                anchors.fill: parent
                antialiasing: true

                property real leftPad: width < 430 ? 34 : 50
                property real rightPad: width < 430 ? 6 : 14
                property real topPad: width < 430 ? 24 : 26
                property real bottomPad: width < 430 ? 36 : 40
                property real plotWidth: Math.max(160, width - leftPad - rightPad)
                property real plotHeight: Math.max(80, height - topPad - bottomPad)

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                Component.onCompleted: requestPaint()

                Connections {
                    target: BudgetController
                    function onStateChanged() { chartCanvas.requestPaint() }
                }
                Connections {
                    target: ThemeManager
                    function onThemeChanged() { chartCanvas.requestPaint() }
                }
                Connections {
                    target: root
                    function onSelectedDateChanged() { chartCanvas.requestPaint() }
                }

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.clearRect(0, 0, width, height)

                    var items = root.days || []
                    var count = items.length
                    if (count === 0) return

                    var isCompact = width < 430
                    var isMedium = width >= 430 && width < 680

                    var maxSpent = 0
                    for (var i = 0; i < count; ++i) {
                        if (items[i].total > maxSpent) maxSpent = items[i].total
                    }
                    var rawMax = Math.max(maxSpent, root.dailyLimit * 1.18, 50)
                    var yAxisMax = Math.ceil(rawMax / 25.0) * 25.0

                    function yFor(v) {
                        var ratio = Math.max(0, Math.min(1, v / yAxisMax))
                        return topPad + plotHeight * (1.0 - ratio)
                    }

                    // Horizontal grid lines + Y-axis labels
                    var ticks = [0, Math.round(yAxisMax * 0.5), yAxisMax]
                    ctx.font = (isCompact ? "10px" : "11px") + " sans-serif"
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

                    // Dynamically sized bar slots so all 7 days fit cleanly
                    var slotWidth = plotWidth / count
                    var ratioW = isCompact ? 0.54 : (isMedium ? 0.48 : 0.42)
                    var barWidth = Math.max(16, Math.min(56, Math.floor(slotWidth * ratioW)))
                    var barRadius = isCompact ? 6 : 9

                    for (var d = 0; d < count; ++d) {
                        var day = items[d]
                        var centerX = leftPad + slotWidth * d + slotWidth / 2.0
                        var barX = centerX - barWidth / 2.0
                        var barY = yFor(day.total)
                        var barH = day.total > 0 ? Math.max(6, topPad + plotHeight - barY) : 0
                        var isToday = day.date === BudgetController.todayDateKey
                        var isSelected = day.date === root.selectedDate

                        // Selected column highlight
                        if (isSelected) {
                            root.roundedRectPath(ctx, leftPad + slotWidth * d + 2, topPad, slotWidth - 4, plotHeight + bottomPad - 2, 10)
                            ctx.fillStyle = ThemeManager.surfaceSubtleColor
                            ctx.fill()
                        }

                        // Subtle Material bar track
                        root.roundedRectPath(ctx, barX, topPad, barWidth, plotHeight, barRadius)
                        ctx.save()
                        ctx.globalAlpha = 0.55
                        ctx.fillStyle = ThemeManager.surfaceSubtleColor
                        ctx.fill()
                        ctx.restore()

                        // Filled Material bar
                        if (barH > 0) {
                            root.roundedRectPath(ctx, barX, barY, barWidth, barH, barRadius)
                            if (day.overLimit) {
                                ctx.fillStyle = ThemeManager.dangerColor
                            } else if (isToday || isSelected) {
                                ctx.fillStyle = ThemeManager.accentColor
                            } else {
                                ctx.save()
                                ctx.globalAlpha = 0.78
                                ctx.fillStyle = ThemeManager.accentColor
                                ctx.fill()
                                ctx.restore()
                            }
                            if (day.overLimit || isToday || isSelected) {
                                ctx.fill()
                            }

                            // Value label above bar
                            var valText = (Math.abs(day.total - Math.round(day.total)) < 0.005)
                                ? String(Math.round(day.total))
                                : (isCompact && day.total >= 100 ? String(Math.round(day.total)) : day.total.toFixed(1))
                            ctx.font = "600 " + (isCompact ? "10px" : "11px") + " sans-serif"
                            ctx.textAlign = "center"
                            ctx.textBaseline = "bottom"
                            ctx.fillStyle = day.overLimit ? ThemeManager.dangerColor : ThemeManager.textPrimaryColor
                            ctx.fillText(valText, centerX, Math.max(14, barY - 6))
                        }

                        // Weekday & day number labels
                        ctx.font = (isToday ? "700 " : "500 ") + (isCompact ? "10px" : "12px") + " sans-serif"
                        ctx.textAlign = "center"
                        ctx.textBaseline = "alphabetic"
                        ctx.fillStyle = isToday ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                        ctx.fillText(day.weekdayShort, centerX, height - (isCompact ? 16 : 17))

                        ctx.font = (isToday ? "600 " : "500 ") + (isCompact ? "10px" : "11px") + " sans-serif"
                        ctx.fillStyle = isToday ? ThemeManager.accentColor : ThemeManager.textMutedColor
                        ctx.fillText(String(day.dayOfMonth), centerX, height - 3)
                    }

                    // Dashed daily spending limit reference line + Material pill badge
                    if (root.dailyLimit > 0) {
                        var limitY = yFor(root.dailyLimit)
                        ctx.strokeStyle = ThemeManager.warningColor
                        ctx.lineWidth = 2
                        root.drawDashedLine(ctx, leftPad, limitY, width - rightPad, limitY, 6, 4)

                        var badgeText = (isCompact ? "Limit " : "Limit · ") + BudgetController.formatMoney(root.dailyLimit, true)
                        ctx.font = "600 " + (isCompact ? "10px" : "11px") + " sans-serif"
                        var tw = ctx.measureText(badgeText).width
                        var badgeW = Math.min(plotWidth * 0.58, Math.max(86, tw + 18))
                        var badgeX = width - rightPad - badgeW
                        var badgeY = Math.max(3, limitY - 23)

                        root.roundedRectPath(ctx, badgeX, badgeY, badgeW, 20, 10)
                        ctx.fillStyle = ThemeManager.surfaceColor
                        ctx.fill()
                        ctx.strokeStyle = ThemeManager.borderColor
                        ctx.lineWidth = 1
                        ctx.stroke()

                        ctx.fillStyle = ThemeManager.warningColor
                        ctx.textAlign = "center"
                        ctx.textBaseline = "middle"
                        ctx.fillText(badgeText, badgeX + badgeW / 2.0, badgeY + 10)
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: function(mouse) {
                    var items = root.days || []
                    if (items.length === 0) return
                    var relX = mouse.x - chartCanvas.leftPad
                    if (relX < 0 || relX > chartCanvas.plotWidth) return
                    var idx = Math.floor((relX / chartCanvas.plotWidth) * items.length)
                    idx = Math.max(0, Math.min(items.length - 1, idx))
                    var picked = items[idx].date
                    root.selectedDate = (root.selectedDate === picked) ? "" : picked
                }
            }
        }
    }
}
