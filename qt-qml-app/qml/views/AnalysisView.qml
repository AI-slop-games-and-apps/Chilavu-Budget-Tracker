import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    spacing: 18

    // Top bar: Title + Material 3 Week/Month Segmented Switch + Period Stepper
    Flow {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            width: Math.max(200, root.width - 440)
            spacing: 3

            Label {
                text: "Spending Analysis"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 24
                font.weight: Font.DemiBold
                font.letterSpacing: -0.3
            }

            Label {
                text: BudgetController.analysisPeriodLabel
                color: ThemeManager.textSecondaryColor
                font.pixelSize: 13
            }
        }

        // Top Material 3 Outlined Segmented Week / Month toggle
        Rectangle {
            implicitHeight: 40
            implicitWidth: periodSwitchRow.implicitWidth
            radius: 20
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderStrongColor
            border.width: 1
            clip: true

            RowLayout {
                id: periodSwitchRow
                anchors.fill: parent
                spacing: 0

                AbstractButton {
                    id: weekPeriodBtn
                    readonly property bool isSel: BudgetController.analysisPeriod === "week"
                    padding: 0
                    Layout.fillHeight: true
                    implicitWidth: weekPeriodRow.implicitWidth + 32
                    onClicked: BudgetController.analysisPeriod = "week"

                    background: Rectangle {
                        color: weekPeriodBtn.isSel
                               ? ThemeManager.accentTonalColor
                               : (weekPeriodBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                    }

                    contentItem: Item {
                        RowLayout {
                            id: weekPeriodRow
                            anchors.centerIn: parent
                            spacing: 5

                            AppIcon {
                                visible: weekPeriodBtn.isSel
                                width: 14
                                height: 14
                                iconName: "check"
                                color: ThemeManager.accentColor
                            }

                            Label {
                                text: "Week"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: weekPeriodBtn.isSel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillHeight: true
                    width: 1
                    color: ThemeManager.borderStrongColor
                }

                AbstractButton {
                    id: monthPeriodBtn
                    readonly property bool isSel: BudgetController.analysisPeriod === "month"
                    padding: 0
                    Layout.fillHeight: true
                    implicitWidth: monthPeriodRow.implicitWidth + 32
                    onClicked: BudgetController.analysisPeriod = "month"

                    background: Rectangle {
                        color: monthPeriodBtn.isSel
                               ? ThemeManager.accentTonalColor
                               : (monthPeriodBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                    }

                    contentItem: Item {
                        RowLayout {
                            id: monthPeriodRow
                            anchors.centerIn: parent
                            spacing: 5

                            AppIcon {
                                visible: monthPeriodBtn.isSel
                                width: 14
                                height: 14
                                iconName: "check"
                                color: ThemeManager.accentColor
                            }

                            Label {
                                text: "Month"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: monthPeriodBtn.isSel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            spacing: 6

            AppButton {
                compact: true
                variant: "secondary"
                iconName: "chevron-left"
                Accessible.name: "Previous period"
                onClicked: BudgetController.stepAnalysisPeriod(-1)
            }

            AppButton {
                compact: true
                variant: "tonal"
                text: BudgetController.analysisPeriod === "week" ? "This Week" : "This Month"
                enabled: !BudgetController.isCurrentAnalysisPeriod
                onClicked: BudgetController.resetAnalysisPeriod()
            }

            AppButton {
                compact: true
                variant: "secondary"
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

    // Period Summary KPIs (Material 3 cards)
    GridLayout {
        Layout.fillWidth: true
        columns: root.width < 580 ? 1 : 3
        columnSpacing: 12
        rowSpacing: 12

        Rectangle {
            Layout.fillWidth: true
            radius: 18
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: a1.implicitHeight + 32

            ColumnLayout {
                id: a1
                anchors.fill: parent
                anchors.margins: 16
                spacing: 4
                Label {
                    text: BudgetController.analysisPeriod === "week" ? "Week Total" : "Month Total"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }
                Label {
                    text: BudgetController.formatMoney(BudgetController.analysisTotal)
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    font.letterSpacing: -0.3
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: BudgetController.analysisPeriod === "week"
                          ? ("of " + BudgetController.formatMoney(BudgetController.weeklyLimit) + " weekly limit")
                          : ("of " + BudgetController.formatMoney(BudgetController.monthlyLimit) + " monthly limit")
                    font.pixelSize: 12
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            radius: 18
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: a2.implicitHeight + 32

            ColumnLayout {
                id: a2
                anchors.fill: parent
                anchors.margins: 16
                spacing: 4
                Label { text: "Daily Average"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                Label {
                    text: BudgetController.formatMoney(BudgetController.analysisDailyAvg)
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    font.letterSpacing: -0.3
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: "daily limit " + BudgetController.formatMoney(BudgetController.dailyLimit)
                    font.pixelSize: 12
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            radius: 18
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: a3.implicitHeight + 32

            ColumnLayout {
                id: a3
                anchors.fill: parent
                anchors.margins: 16
                spacing: 4
                Label { text: "Peak Spending Day"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                Label {
                    text: BudgetController.formatMoney(BudgetController.analysisPeakAmount)
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    font.letterSpacing: -0.3
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: BudgetController.analysisPeakLabel
                    font.pixelSize: 12
                    color: ThemeManager.textSecondaryColor
                }
            }
        }
    }

    // Category Breakdown Comparison Table
    Rectangle {
        Layout.fillWidth: true
        radius: 20
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: compCol.implicitHeight + 40

        ColumnLayout {
            id: compCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 12

            Label {
                text: "Category Comparison"
                font.pixelSize: 17
                font.weight: Font.DemiBold
                font.letterSpacing: -0.2
                color: ThemeManager.textPrimaryColor
            }

            Rectangle {
                Layout.fillWidth: true
                height: 36
                radius: 10
                color: ThemeManager.surfaceSubtleColor

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14

                    Label { Layout.fillWidth: true; text: "Series"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 56; horizontalAlignment: Text.AlignRight; text: "Share"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 100; horizontalAlignment: Text.AlignRight; text: "Daily Avg"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 112; horizontalAlignment: Text.AlignRight; text: "Total"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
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
                        Layout.leftMargin: 14
                        Layout.rightMargin: 14
                        Layout.topMargin: 12
                        Layout.bottomMargin: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle { width: 14; height: 3; radius: 2; color: lineCol }
                            Label {
                                text: modelData.label
                                font.pixelSize: 14
                                font.weight: modelData.key === "total" ? Font.Bold : Font.Medium
                                color: ThemeManager.textPrimaryColor
                            }
                        }

                        Label {
                            Layout.preferredWidth: 56
                            horizontalAlignment: Text.AlignRight
                            text: modelData.share + "%"
                            font.pixelSize: 13
                            color: ThemeManager.textSecondaryColor
                        }

                        Label {
                            Layout.preferredWidth: 100
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.avg)
                            font.pixelSize: 13
                            color: ThemeManager.textSecondaryColor
                        }

                        Label {
                            Layout.preferredWidth: 112
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.total)
                            font.pixelSize: 14
                            font.weight: modelData.key === "total" ? Font.Bold : Font.DemiBold
                            color: ThemeManager.textPrimaryColor
                        }
                    }
                }
            }
        }
    }
}
