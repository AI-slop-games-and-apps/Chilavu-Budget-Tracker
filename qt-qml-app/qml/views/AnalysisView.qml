import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    spacing: 16

    // Top bar: Title + Week/Month Switch + Period Stepper
    Flow {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            width: Math.max(200, root.width - 420)
            spacing: 2

            Label {
                text: "Spending Analysis"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 22
                font.weight: Font.Bold
            }

            Label {
                text: BudgetController.analysisPeriodLabel
                color: ThemeManager.textSecondaryColor
                font.pixelSize: 13
            }
        }

        // Top Week / Month toggle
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
                    Layout.fillHeight: true
                    implicitWidth: 76
                    onClicked: BudgetController.analysisPeriod = "week"
                    background: Rectangle {
                        radius: 7
                        color: BudgetController.analysisPeriod === "week" ? ThemeManager.accentColor : "transparent"
                    }
                    contentItem: Label {
                        text: "Week"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: BudgetController.analysisPeriod === "week" ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                    }
                }

                AbstractButton {
                    Layout.fillHeight: true
                    implicitWidth: 78
                    onClicked: BudgetController.analysisPeriod = "month"
                    background: Rectangle {
                        radius: 7
                        color: BudgetController.analysisPeriod === "month" ? ThemeManager.accentColor : "transparent"
                    }
                    contentItem: Label {
                        text: "Month"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: BudgetController.analysisPeriod === "month" ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                    }
                }
            }
        }

        RowLayout {
            spacing: 6

            AppButton {
                compact: true
                iconName: "chevron-left"
                Accessible.name: "Previous period"
                onClicked: BudgetController.stepAnalysisPeriod(-1)
            }

            AppButton {
                compact: true
                text: BudgetController.analysisPeriod === "week" ? "This Week" : "This Month"
                enabled: !BudgetController.isCurrentAnalysisPeriod
                onClicked: BudgetController.resetAnalysisPeriod()
            }

            AppButton {
                compact: true
                iconName: "chevron-right"
                Accessible.name: "Next period"
                onClicked: BudgetController.stepAnalysisPeriod(1)
            }
        }
    }

    // Unified Multi-Line Graph (Total at top, Food/Travel/Others below)
    AnalysisLineChart {
        Layout.fillWidth: true
    }

    // Period Summary KPIs
    GridLayout {
        Layout.fillWidth: true
        columns: root.width < 580 ? 1 : 3
        columnSpacing: 12
        rowSpacing: 12

        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: a1.implicitHeight + 28

            ColumnLayout {
                id: a1
                anchors.fill: parent
                anchors.margins: 14
                spacing: 3
                Label {
                    text: BudgetController.analysisPeriod === "week" ? "Week Total" : "Month Total"
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                }
                Label {
                    text: BudgetController.formatMoney(BudgetController.analysisTotal)
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: BudgetController.analysisPeriod === "week"
                          ? ("of " + BudgetController.formatMoney(BudgetController.weeklyLimit) + " weekly limit")
                          : ("of " + BudgetController.formatMoney(BudgetController.monthlyLimit) + " monthly limit")
                    font.pixelSize: 11.5
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: a2.implicitHeight + 28

            ColumnLayout {
                id: a2
                anchors.fill: parent
                anchors.margins: 14
                spacing: 3
                Label { text: "Daily Average"; font.pixelSize: 12; color: ThemeManager.textMutedColor }
                Label {
                    text: BudgetController.formatMoney(BudgetController.analysisDailyAvg)
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: "daily limit " + BudgetController.formatMoney(BudgetController.dailyLimit)
                    font.pixelSize: 11.5
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: a3.implicitHeight + 28

            ColumnLayout {
                id: a3
                anchors.fill: parent
                anchors.margins: 14
                spacing: 3
                Label { text: "Peak Spending Day"; font.pixelSize: 12; color: ThemeManager.textMutedColor }
                Label {
                    text: BudgetController.formatMoney(BudgetController.analysisPeakAmount)
                    font.pixelSize: 20
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: BudgetController.analysisPeakLabel
                    font.pixelSize: 11.5
                    color: ThemeManager.textSecondaryColor
                }
            }
        }
    }

    // Category Breakdown Comparison Table
    Rectangle {
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: compCol.implicitHeight + 32

        ColumnLayout {
            id: compCol
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            Label {
                text: "Category Comparison"
                font.pixelSize: 15
                font.weight: Font.Bold
                color: ThemeManager.textPrimaryColor
            }

            Rectangle {
                Layout.fillWidth: true
                height: 30
                radius: 8
                color: ThemeManager.surfaceSubtleColor

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12

                    Label { Layout.fillWidth: true; text: "Series"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 54; horizontalAlignment: Text.AlignRight; text: "Share"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 96; horizontalAlignment: Text.AlignRight; text: "Daily Avg"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 106; horizontalAlignment: Text.AlignRight; text: "Total"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                }
            }

            Repeater {
                model: [
                    { key: "total", label: "Total", share: 100, avg: BudgetController.analysisDailyAvg, total: BudgetController.analysisTotal },
                    { key: "food", label: "Food", share: BudgetController.analysisFoodShare, avg: BudgetController.analysisFoodAvg, total: BudgetController.analysisFoodTotal },
                    { key: "travel", label: "Travel", share: BudgetController.analysisTravelShare, avg: BudgetController.analysisTravelAvg, total: BudgetController.analysisTravelTotal },
                    { key: "others", label: "Others", share: BudgetController.analysisOthersShare, avg: BudgetController.analysisOthersAvg, total: BudgetController.analysisOthersTotal }
                ]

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
                        Layout.leftMargin: 12
                        Layout.rightMargin: 12
                        Layout.topMargin: 10
                        Layout.bottomMargin: 10

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle { width: 12; height: 3; radius: 1.5; color: lineCol }
                            Label {
                                text: modelData.label
                                font.pixelSize: 13.5
                                font.weight: modelData.key === "total" ? Font.Bold : Font.Medium
                                color: ThemeManager.textPrimaryColor
                            }
                        }

                        Label {
                            Layout.preferredWidth: 54
                            horizontalAlignment: Text.AlignRight
                            text: modelData.share + "%"
                            font.pixelSize: 12.5
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                        }

                        Label {
                            Layout.preferredWidth: 96
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.avg)
                            font.pixelSize: 12.5
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                        }

                        Label {
                            Layout.preferredWidth: 106
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.total)
                            font.pixelSize: 13.5
                            font.weight: modelData.key === "total" ? Font.Bold : Font.DemiBold
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                        }
                    }
                }
            }
        }
    }
}
