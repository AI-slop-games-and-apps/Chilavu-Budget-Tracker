import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    readonly property bool isSmallScreen: width < 560
    readonly property bool showDailyAvgCol: width >= 560
    readonly property bool showPeakDayCol: width >= 740
    readonly property bool fourColStats: width >= 760

    readonly property real activeLimit: BudgetController.analysisPeriod === "week"
                                        ? BudgetController.weeklyLimit
                                        : BudgetController.monthlyLimit
    readonly property bool overActiveLimit: activeLimit > 0 && BudgetController.analysisTotal > activeLimit
    readonly property int limitPct: activeLimit > 0
                                    ? Math.round((BudgetController.analysisTotal / activeLimit) * 100)
                                    : 0

    // Determine top spending category for the active period (matches Web AnalysisView.tsx)
    readonly property var topCategoryInfo: {
        var entries = [
            { key: "food", label: "Food", total: BudgetController.analysisFoodTotal, share: BudgetController.analysisFoodShare },
            { key: "travel", label: "Travel", total: BudgetController.analysisTravelTotal, share: BudgetController.analysisTravelShare },
            { key: "others", label: "Others", total: BudgetController.analysisOthersTotal, share: BudgetController.analysisOthersShare }
        ]
        entries.sort(function(a, b) { return b.total - a.total })
        return entries[0].total > 0 ? entries[0] : null
    }

    function computePeakForSeries(seriesKey) {
        var pts = BudgetController.analysisPointsModel || []
        var maxVal = 0.0
        var peakDate = ""
        for (var i = 0; i < pts.length; ++i) {
            var v = Number(pts[i][seriesKey] || 0)
            if (v > maxVal) {
                maxVal = v
                peakDate = pts[i].date
            }
        }
        return {
            amount: maxVal,
            label: peakDate.length > 0 ? BudgetController.formatShortDateLabel(peakDate) : "—"
        }
    }

    readonly property var comparisonRows: {
        var totalPeak = computePeakForSeries("total")
        var foodPeak = computePeakForSeries("food")
        var travelPeak = computePeakForSeries("travel")
        var othersPeak = computePeakForSeries("others")
        return [
            {
                key: "total",
                label: "Total Spending",
                share: BudgetController.analysisTotal > 0 ? "100%" : "0%",
                avg: BudgetController.analysisDailyAvg,
                peakAmount: totalPeak.amount,
                peakLabel: totalPeak.label,
                total: BudgetController.analysisTotal
            },
            {
                key: "food",
                label: "Food",
                share: BudgetController.analysisFoodShare + "%",
                avg: BudgetController.analysisFoodAvg,
                peakAmount: foodPeak.amount,
                peakLabel: foodPeak.label,
                total: BudgetController.analysisFoodTotal
            },
            {
                key: "travel",
                label: "Travel",
                share: BudgetController.analysisTravelShare + "%",
                avg: BudgetController.analysisTravelAvg,
                peakAmount: travelPeak.amount,
                peakLabel: travelPeak.label,
                total: BudgetController.analysisTravelTotal
            },
            {
                key: "others",
                label: "Others",
                share: BudgetController.analysisOthersShare + "%",
                avg: BudgetController.analysisOthersAvg,
                peakAmount: othersPeak.amount,
                peakLabel: othersPeak.label,
                total: BudgetController.analysisOthersTotal
            }
        ]
    }

    spacing: 20

    // 1. Top Bar: Heading + Week/Month Segmented Switcher + Period Navigation Stepper
    Flow {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            width: root.width < 720 ? root.width : Math.max(200, root.width - 420)
            spacing: 2

            Label {
                text: "Spending Analysis"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: root.isSmallScreen ? 22 : 26
                font.weight: Font.Bold
                font.letterSpacing: -0.3
            }

            Label {
                text: BudgetController.analysisPeriodLabel
                color: ThemeManager.textSecondaryColor
                font.pixelSize: 13
            }
        }

        // Week / Month Segmented Switcher (Web style)
        Rectangle {
            implicitHeight: 40
            implicitWidth: periodSwitchRow.implicitWidth + 8
            radius: 10
            color: ThemeManager.surfaceSubtleColor
            border.color: ThemeManager.borderColor
            border.width: 1

            RowLayout {
                id: periodSwitchRow
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                AbstractButton {
                    id: weekPeriodBtn
                    readonly property bool isSel: BudgetController.analysisPeriod === "week"
                    padding: 0
                    Layout.fillHeight: true
                    implicitWidth: weekPeriodLbl.implicitWidth + 28
                    onClicked: BudgetController.analysisPeriod = "week"

                    background: Rectangle {
                        radius: 7
                        color: weekPeriodBtn.isSel
                               ? ThemeManager.accentColor
                               : (weekPeriodBtn.hovered ? ThemeManager.surfaceMutedColor : "transparent")
                    }

                    contentItem: Item {
                        Label {
                            id: weekPeriodLbl
                            anchors.centerIn: parent
                            text: "Week"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: weekPeriodBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                        }
                    }
                }

                AbstractButton {
                    id: monthPeriodBtn
                    readonly property bool isSel: BudgetController.analysisPeriod === "month"
                    padding: 0
                    Layout.fillHeight: true
                    implicitWidth: monthPeriodLbl.implicitWidth + 28
                    onClicked: BudgetController.analysisPeriod = "month"

                    background: Rectangle {
                        radius: 7
                        color: monthPeriodBtn.isSel
                               ? ThemeManager.accentColor
                               : (monthPeriodBtn.hovered ? ThemeManager.surfaceMutedColor : "transparent")
                    }

                    contentItem: Item {
                        Label {
                            id: monthPeriodLbl
                            anchors.centerIn: parent
                            text: "Month"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: monthPeriodBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                        }
                    }
                }
            }
        }

        // Period Navigation Stepper
        RowLayout {
            spacing: 4

            AppButton {
                compact: true
                variant: "secondary"
                iconName: "chevron-left"
                Accessible.name: BudgetController.analysisPeriod === "week" ? "Previous week" : "Previous month"
                onClicked: BudgetController.stepAnalysisPeriod(-1)
            }

            AppButton {
                compact: true
                variant: "secondary"
                text: BudgetController.analysisPeriod === "week" ? "This Week" : "This Month"
                enabled: !BudgetController.isCurrentAnalysisPeriod
                onClicked: BudgetController.resetAnalysisPeriod()
            }

            AppButton {
                compact: true
                variant: "secondary"
                iconName: "chevron-right"
                Accessible.name: BudgetController.analysisPeriod === "week" ? "Next week" : "Next month"
                onClicked: BudgetController.stepAnalysisPeriod(1)
            }
        }
    }

    // 2. Top 4-Column Unified Summary Strip (Matches Web grid-cols-2 lg:grid-cols-4 rounded-2xl hairline strip)
    Rectangle {
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: statsGrid.implicitHeight + 2

        GridLayout {
            id: statsGrid
            anchors.fill: parent
            anchors.margins: 1
            columns: root.fourColStats ? 4 : 2
            columnSpacing: 0
            rowSpacing: 0

            // Cell 1: Week Total / Month Total
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: s1.implicitHeight + (root.isSmallScreen ? 28 : 36)

                ColumnLayout {
                    id: s1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: BudgetController.analysisPeriod === "week" ? "Week Total" : "Month Total"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: BudgetController.formatMoney(BudgetController.analysisTotal)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: root.overActiveLimit ? ThemeManager.dangerColor : ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: root.limitPct + "% of " + BudgetController.formatMoney(root.activeLimit, true) + " limit"
                        font.pixelSize: 12
                        font.family: "monospace"
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Cell 2: Daily Average
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: s2.implicitHeight + (root.isSmallScreen ? 28 : 36)

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: ThemeManager.borderColor
                }

                ColumnLayout {
                    id: s2
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: "Daily Average"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: BudgetController.formatMoney(BudgetController.analysisDailyAvg)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: "Across " + (BudgetController.analysisPointsModel ? BudgetController.analysisPointsModel.length : 0) + " days"
                        font.pixelSize: 12
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Cell 3: Peak Day
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: s3.implicitHeight + (root.isSmallScreen ? 28 : 36)

                Rectangle {
                    visible: !root.fourColStats
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: ThemeManager.borderColor
                }

                Rectangle {
                    visible: root.fourColStats
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: ThemeManager.borderColor
                }

                ColumnLayout {
                    id: s3
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: "Peak Day"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: BudgetController.formatMoney(BudgetController.analysisPeakAmount)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: BudgetController.analysisPeakLabel
                        font.pixelSize: 12
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Cell 4: Top Category
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: s4.implicitHeight + (root.isSmallScreen ? 28 : 36)

                Rectangle {
                    visible: !root.fourColStats
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: ThemeManager.borderColor
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: ThemeManager.borderColor
                }

                ColumnLayout {
                    id: s4
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: "Top Category"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: root.topCategoryInfo ? root.topCategoryInfo.label : "None"
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: root.topCategoryInfo
                              ? (BudgetController.formatMoney(root.topCategoryInfo.total) + " (" + root.topCategoryInfo.share + "%)")
                              : "No entries in range"
                        font.pixelSize: 12
                        font.family: root.topCategoryInfo ? "monospace" : ""
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }

    // 3. Unified Multi-Line Graph (Total at top, Food/Travel/Others below)
    AnalysisLineChart {
        Layout.fillWidth: true
    }

    // 4. Category Comparison Table Card (Matches Web AnalysisView breakdown section)
    Rectangle {
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: compCol.implicitHeight + (root.isSmallScreen ? 32 : 40)

        ColumnLayout {
            id: compCol
            anchors.fill: parent
            anchors.margins: root.isSmallScreen ? 16 : 20
            spacing: 0

            Label {
                text: "Category Comparison"
                font.pixelSize: root.isSmallScreen ? 16 : 17
                font.weight: Font.Bold
                font.letterSpacing: -0.2
                color: ThemeManager.textPrimaryColor
            }

            Label {
                Layout.fillWidth: true
                Layout.topMargin: 2
                Layout.bottomMargin: 14
                wrapMode: Text.WordWrap
                text: "Period totals, daily averages, and highest single-day spend per line"
                font.pixelSize: 12
                color: ThemeManager.textMutedColor
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 10
                Layout.bottomMargin: 10
                spacing: 8

                Label {
                    Layout.fillWidth: true
                    text: "Series"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }
                Label {
                    Layout.preferredWidth: 52
                    horizontalAlignment: Text.AlignRight
                    text: "Share"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }
                Label {
                    visible: root.showDailyAvgCol
                    Layout.preferredWidth: 96
                    horizontalAlignment: Text.AlignRight
                    text: "Daily Avg"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }
                Label {
                    visible: root.showPeakDayCol
                    Layout.preferredWidth: 164
                    horizontalAlignment: Text.AlignRight
                    text: "Peak Day"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }
                Label {
                    Layout.preferredWidth: 104
                    horizontalAlignment: Text.AlignRight
                    text: "Total"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
            }

            Repeater {
                model: root.comparisonRows

                delegate: ColumnLayout {
                    required property var modelData
                    required property int index
                    readonly property color lineCol: modelData.key === "total" ? ThemeManager.textPrimaryColor
                                                   : (modelData.key === "food" ? ThemeManager.foodColor
                                                   : (modelData.key === "travel" ? ThemeManager.travelColor : ThemeManager.othersColor))

                    Layout.fillWidth: true
                    spacing: 0

                    Rectangle {
                        visible: index > 0
                        Layout.fillWidth: true
                        height: 1
                        color: ThemeManager.borderColor
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 12
                        Layout.bottomMargin: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 16
                                height: 3
                                radius: 2
                                color: lineCol
                            }

                            Label {
                                text: modelData.label
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                color: ThemeManager.textPrimaryColor
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Label {
                            Layout.preferredWidth: 52
                            horizontalAlignment: Text.AlignRight
                            text: modelData.share
                            font.pixelSize: root.isSmallScreen ? 12 : 13
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                        }

                        Label {
                            visible: root.showDailyAvgCol
                            Layout.preferredWidth: 96
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.avg)
                            font.pixelSize: 13
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                        }

                        Label {
                            visible: root.showPeakDayCol
                            Layout.preferredWidth: 164
                            horizontalAlignment: Text.AlignRight
                            text: modelData.peakAmount > 0
                                  ? (BudgetController.formatMoney(modelData.peakAmount) + " · " + modelData.peakLabel)
                                  : "—"
                            font.pixelSize: 12
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.preferredWidth: 104
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.total)
                            font.pixelSize: 14
                            font.family: "monospace"
                            font.weight: Font.DemiBold
                            color: ThemeManager.textPrimaryColor
                        }
                    }
                }
            }
        }
    }
}
