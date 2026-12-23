import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    signal addExpenseForDate(string dateKey)

    spacing: 18

    // Page heading + Category Filter
    Flow {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            width: Math.max(200, root.width - 290)
            spacing: 2

            Label {
                text: "Spending Overview"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 22
                font.weight: Font.Bold
            }

            Label {
                text: BudgetController.currentMonthHeading
                color: ThemeManager.textSecondaryColor
                font.pixelSize: 13
            }
        }

        CategoryFilterBar {
            value: BudgetController.categoryFilter
            onSelected: function(cat) { BudgetController.categoryFilter = cat }
        }
    }

    // 1. Monthly Overview Card
    Rectangle {
        id: overviewCard
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: overviewCardCol.implicitHeight + 36

        readonly property bool isOverMonthly: BudgetController.monthlyRemaining < 0
        readonly property real progressRatio: BudgetController.monthlyLimit > 0
                                              ? Math.min(1.0, BudgetController.currentMonthTotal / BudgetController.monthlyLimit)
                                              : 0.0

        ColumnLayout {
            id: overviewCardCol
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            Flow {
                Layout.fillWidth: true
                spacing: 16

                // Primary monthly total
                ColumnLayout {
                    width: root.width < 680 ? overviewCardCol.width : Math.floor(overviewCardCol.width * 0.48)
                    spacing: 4

                    Label {
                        text: "Monthly Spending Total"
                        color: ThemeManager.textSecondaryColor
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8

                        Label {
                            text: BudgetController.formatMoney(BudgetController.currentMonthTotal)
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: root.width < 460 ? 26 : 30
                            font.weight: Font.Bold
                            font.family: "monospace"
                        }

                        Label {
                            text: "/ " + BudgetController.formatMoney(BudgetController.monthlyLimit) + " limit"
                            color: ThemeManager.textMutedColor
                            font.pixelSize: 13
                            font.family: "monospace"
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        font.pixelSize: 12.5
                        color: overviewCard.isOverMonthly ? ThemeManager.dangerColor : ThemeManager.textSecondaryColor
                        text: overviewCard.isOverMonthly
                              ? (BudgetController.formatMoney(Math.abs(BudgetController.monthlyRemaining)) +
                                 " over monthly limit (" + BudgetController.monthlyPercentUsed + "% used)")
                              : (BudgetController.formatMoney(BudgetController.monthlyRemaining) +
                                 " remaining this month (" + BudgetController.monthlyPercentUsed + "% used)")
                    }
                }

                // Secondary KPIs (This Week, Daily Average, Entries)
                GridLayout {
                    width: root.width < 680 ? overviewCardCol.width : Math.floor(overviewCardCol.width * 0.48)
                    columns: 3
                    columnSpacing: 12
                    rowSpacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Label { text: "This Week"; font.pixelSize: 11.5; color: ThemeManager.textMutedColor }
                        Label {
                            text: BudgetController.formatMoney(BudgetController.currentWeekTotal)
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                        }
                        Label {
                            text: "of " + BudgetController.formatMoney(BudgetController.weeklyLimit, true)
                            font.pixelSize: 11
                            font.family: "monospace"
                            color: ThemeManager.textMutedColor
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Label { text: "Daily Average"; font.pixelSize: 11.5; color: ThemeManager.textMutedColor }
                        Label {
                            text: BudgetController.formatMoney(BudgetController.currentMonthDailyAverage)
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                        }
                        Label {
                            text: "limit " + BudgetController.formatMoney(BudgetController.dailyLimit, true)
                            font.pixelSize: 11
                            font.family: "monospace"
                            color: ThemeManager.textMutedColor
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Label { text: "Entries"; font.pixelSize: 11.5; color: ThemeManager.textMutedColor }
                        Label {
                            text: String(BudgetController.currentMonthCount)
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                        }
                        Label {
                            text: "this month"
                            font.pixelSize: 11
                            color: ThemeManager.textMutedColor
                        }
                    }
                }
            }

            // Monthly limit progress bar
            Rectangle {
                Layout.fillWidth: true
                height: 8
                radius: 4
                color: ThemeManager.surfaceMutedColor

                Rectangle {
                    width: parent.width * overviewCard.progressRatio
                    height: parent.height
                    radius: 4
                    color: overviewCard.isOverMonthly ? ThemeManager.dangerColor : ThemeManager.accentColor
                }
            }

            // Category breakdown row + proportional stacked bar
            Rectangle { Layout.fillWidth: true; height: 1; color: ThemeManager.borderColor }

            Flow {
                Layout.fillWidth: true
                spacing: 14

                Repeater {
                    model: [
                        { id: "food", label: "Food", amount: BudgetController.foodTotal, share: BudgetController.foodShare },
                        { id: "travel", label: "Travel", amount: BudgetController.travelTotal, share: BudgetController.travelShare },
                        { id: "others", label: "Others", amount: BudgetController.othersTotal, share: BudgetController.othersShare }
                    ]

                    delegate: AbstractButton {
                        id: catBtn
                        required property var modelData
                        readonly property color dotCol: modelData.id === "food" ? ThemeManager.foodColor
                                                      : (modelData.id === "travel" ? ThemeManager.travelColor : ThemeManager.othersColor)

                        padding: 0
                        implicitHeight: 28
                        implicitWidth: catRow.implicitWidth + 8
                        onClicked: BudgetController.categoryFilter = (BudgetController.categoryFilter === modelData.id ? "all" : modelData.id)

                        background: Rectangle {
                            radius: 6
                            color: catBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent"
                        }

                        contentItem: Item {
                            RowLayout {
                                id: catRow
                                anchors.centerIn: parent
                                spacing: 6

                                Rectangle { width: 8; height: 8; radius: 4; color: dotCol }
                                Label { text: modelData.label; font.pixelSize: 12.5; color: ThemeManager.textSecondaryColor }
                                Label {
                                    text: BudgetController.formatMoney(modelData.amount)
                                    font.pixelSize: 12.5
                                    font.weight: Font.DemiBold
                                    font.family: "monospace"
                                    color: ThemeManager.textPrimaryColor
                                }
                                Label {
                                    text: "(" + modelData.share + "%)"
                                    font.pixelSize: 11.5
                                    font.family: "monospace"
                                    color: ThemeManager.textMutedColor
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: ThemeManager.surfaceMutedColor
                clip: true

                Row {
                    anchors.fill: parent
                    Rectangle {
                        height: parent.height
                        width: parent.width * (BudgetController.foodShare / 100.0)
                        color: ThemeManager.foodColor
                    }
                    Rectangle {
                        height: parent.height
                        width: parent.width * (BudgetController.travelShare / 100.0)
                        color: ThemeManager.travelColor
                    }
                    Rectangle {
                        height: parent.height
                        width: parent.width * (BudgetController.othersShare / 100.0)
                        color: ThemeManager.othersColor
                    }
                }
            }
        }
    }

    // 2. Per-Day Weekly Bar Chart with Daily Limit Line
    WeeklyBarChart {
        Layout.fillWidth: true
    }

    // 3. Today's Spending Card with Total on Top + Table Below
    Rectangle {
        id: todayCard
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: todayCol.implicitHeight + 36

        readonly property real todayRemaining: BudgetController.dailyLimit - BudgetController.todayTotal

        ColumnLayout {
            id: todayCol
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        text: "Today · " + BudgetController.todayDisplayDate
                        color: ThemeManager.textSecondaryColor
                        font.pixelSize: 12.5
                        font.weight: Font.Medium
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 10

                        Label {
                            text: BudgetController.formatMoney(BudgetController.todayTotal)
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: 22
                            font.weight: Font.Bold
                            font.family: "monospace"
                        }

                        Label {
                            font.pixelSize: 12.5
                            color: todayCard.todayRemaining < 0
                                   ? ThemeManager.dangerColor
                                   : ThemeManager.textMutedColor
                            text: todayCard.todayRemaining < 0
                                  ? (BudgetController.formatMoney(Math.abs(todayCard.todayRemaining)) +
                                     " over daily limit")
                                  : (BudgetController.formatMoney(todayCard.todayRemaining) +
                                     " left of " + BudgetController.formatMoney(BudgetController.dailyLimit) + " daily limit")
                        }
                    }
                }

                AppButton {
                    compact: true
                    variant: "secondary"
                    iconName: "plus"
                    text: "Add Today"
                    onClicked: root.addExpenseForDate(BudgetController.todayDateKey)
                }
            }

            // Table header
            Rectangle {
                visible: BudgetController.todayExpensesModel.length > 0
                Layout.fillWidth: true
                height: 30
                color: ThemeManager.surfaceSubtleColor
                radius: 8

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    Label { Layout.fillWidth: true; text: "Expense"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 72; text: "Category"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 96; horizontalAlignment: Text.AlignRight; text: "Amount"; font.pixelSize: 11.5; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Item { Layout.preferredWidth: 32 }
                }
            }

            // Empty state
            Label {
                visible: BudgetController.todayExpensesModel.length === 0
                Layout.fillWidth: true
                padding: 14
                horizontalAlignment: Text.AlignHCenter
                text: "No expenses recorded for today yet."
                color: ThemeManager.textMutedColor
                font.pixelSize: 13
            }

            // Today's expenses rows
            Repeater {
                model: BudgetController.todayExpensesModel

                delegate: ColumnLayout {
                    required property var modelData
                    required property int index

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
                        Layout.rightMargin: 6
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
                        spacing: 8

                        Label {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: 13.5
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.preferredWidth: 72
                            text: modelData.categoryLabel
                            color: ThemeManager.textSecondaryColor
                            font.pixelSize: 12.5
                        }

                        Label {
                            Layout.preferredWidth: 96
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.amount)
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: 13.5
                            font.weight: Font.DemiBold
                            font.family: "monospace"
                        }

                        AppButton {
                            compact: true
                            variant: "ghost"
                            iconName: "trash"
                            Accessible.name: "Delete " + modelData.name
                            onClicked: BudgetController.deleteExpense(modelData.id)
                        }
                    }
                }
            }
        }
    }
}
