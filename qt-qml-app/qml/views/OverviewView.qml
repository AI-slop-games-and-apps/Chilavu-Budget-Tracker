import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    signal addExpenseForDate(string dateKey)

    spacing: 20

    // Page heading + Material 3 Category Filter
    Flow {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            width: Math.max(200, root.width - 320)
            spacing: 3

            Label {
                text: "Spending Overview"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 24
                font.weight: Font.DemiBold
                font.letterSpacing: -0.3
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

    // 1. Monthly Overview Card (Material 3 20px card + nested tonal KPIs)
    Rectangle {
        id: overviewCard
        Layout.fillWidth: true
        radius: 20
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: overviewCardCol.implicitHeight + 40

        readonly property bool isOverMonthly: BudgetController.monthlyRemaining < 0
        readonly property real progressRatio: BudgetController.monthlyLimit > 0
                                              ? Math.min(1.0, BudgetController.currentMonthTotal / BudgetController.monthlyLimit)
                                              : 0.0

        ColumnLayout {
            id: overviewCardCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            Flow {
                Layout.fillWidth: true
                spacing: 16

                // Primary monthly total
                ColumnLayout {
                    width: root.width < 680 ? overviewCardCol.width : Math.floor(overviewCardCol.width * 0.46)
                    spacing: 5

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
                            font.pixelSize: root.width < 460 ? 28 : 32
                            font.weight: Font.Bold
                            font.letterSpacing: -0.5
                        }

                        Label {
                            text: "/ " + BudgetController.formatMoney(BudgetController.monthlyLimit) + " limit"
                            color: ThemeManager.textMutedColor
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        font.pixelSize: 13
                        font.weight: overviewCard.isOverMonthly ? Font.DemiBold : Font.Normal
                        color: overviewCard.isOverMonthly ? ThemeManager.dangerColor : ThemeManager.textSecondaryColor
                        text: overviewCard.isOverMonthly
                              ? (BudgetController.formatMoney(Math.abs(BudgetController.monthlyRemaining)) +
                                 " over monthly limit (" + BudgetController.monthlyPercentUsed + "% used)")
                              : (BudgetController.formatMoney(BudgetController.monthlyRemaining) +
                                 " remaining this month (" + BudgetController.monthlyPercentUsed + "% used)")
                    }
                }

                // Secondary KPIs in Material 3 14px tonal containers
                GridLayout {
                    width: root.width < 680 ? overviewCardCol.width : Math.floor(overviewCardCol.width * 0.50)
                    columns: 3
                    columnSpacing: 10
                    rowSpacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        radius: 14
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: kpi1.implicitHeight + 20

                        ColumnLayout {
                            id: kpi1
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 3
                            Label { text: "This Week"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                            Label {
                                text: BudgetController.formatMoney(BudgetController.currentWeekTotal)
                                font.pixelSize: 15
                                font.weight: Font.Bold
                                color: ThemeManager.textPrimaryColor
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Label {
                                text: "of " + BudgetController.formatMoney(BudgetController.weeklyLimit, true)
                                font.pixelSize: 11
                                color: ThemeManager.textSecondaryColor
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        radius: 14
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: kpi2.implicitHeight + 20

                        ColumnLayout {
                            id: kpi2
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 3
                            Label { text: "Daily Avg"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                            Label {
                                text: BudgetController.formatMoney(BudgetController.currentMonthDailyAverage)
                                font.pixelSize: 15
                                font.weight: Font.Bold
                                color: ThemeManager.textPrimaryColor
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Label {
                                text: "limit " + BudgetController.formatMoney(BudgetController.dailyLimit, true)
                                font.pixelSize: 11
                                color: ThemeManager.textSecondaryColor
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        radius: 14
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: kpi3.implicitHeight + 20

                        ColumnLayout {
                            id: kpi3
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 3
                            Label { text: "Entries"; font.pixelSize: 11; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                            Label {
                                text: String(BudgetController.currentMonthCount)
                                font.pixelSize: 15
                                font.weight: Font.Bold
                                color: ThemeManager.textPrimaryColor
                            }
                            Label {
                                text: "this month"
                                font.pixelSize: 11
                                color: ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }

            // Material 3 Linear Progress Indicator (rounded track + animated fill)
            Rectangle {
                Layout.fillWidth: true
                height: 10
                radius: 5
                color: ThemeManager.surfaceMutedColor

                Rectangle {
                    width: parent.width * overviewCard.progressRatio
                    height: parent.height
                    radius: 5
                    color: overviewCard.isOverMonthly ? ThemeManager.dangerColor : ThemeManager.accentColor

                    Behavior on width {
                        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                    }
                }
            }

            // Category breakdown row + proportional stacked bar
            Rectangle { Layout.fillWidth: true; height: 1; color: ThemeManager.borderColor }

            Flow {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: [
                        { id: "food", label: "Food", amount: BudgetController.foodTotal, share: BudgetController.foodShare },
                        { id: "travel", label: "Travel", amount: BudgetController.travelTotal, share: BudgetController.travelShare },
                        { id: "others", label: "Others", amount: BudgetController.othersTotal, share: BudgetController.othersShare }
                    ]

                    delegate: AbstractButton {
                        id: catBtn
                        required property var modelData
                        readonly property bool isActiveFilter: BudgetController.categoryFilter === modelData.id
                        readonly property color dotCol: modelData.id === "food" ? ThemeManager.foodColor
                                                      : (modelData.id === "travel" ? ThemeManager.travelColor : ThemeManager.othersColor)

                        padding: 0
                        implicitHeight: 34
                        implicitWidth: catRow.implicitWidth + 20
                        onClicked: BudgetController.categoryFilter = (BudgetController.categoryFilter === modelData.id ? "all" : modelData.id)

                        background: Rectangle {
                            radius: 17
                            color: catBtn.isActiveFilter
                                   ? ThemeManager.accentTonalColor
                                   : (catBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                            border.color: catBtn.isActiveFilter ? ThemeManager.accentBorderColor : "transparent"
                            border.width: catBtn.isActiveFilter ? 1 : 0
                        }

                        contentItem: Item {
                            RowLayout {
                                id: catRow
                                anchors.centerIn: parent
                                spacing: 6

                                Rectangle { width: 9; height: 9; radius: 5; color: catBtn.dotCol }
                                Label { text: catBtn.modelData.label; font.pixelSize: 13; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                                Label {
                                    text: BudgetController.formatMoney(catBtn.modelData.amount)
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.textPrimaryColor
                                }
                                Label {
                                    text: "(" + catBtn.modelData.share + "%)"
                                    font.pixelSize: 12
                                    color: ThemeManager.textMutedColor
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 8
                radius: 4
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
        radius: 20
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: todayCol.implicitHeight + 40

        readonly property real todayRemaining: BudgetController.dailyLimit - BudgetController.todayTotal

        ColumnLayout {
            id: todayCol
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Label {
                        text: "Today · " + BudgetController.todayDisplayDate
                        color: ThemeManager.textSecondaryColor
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 10

                        Label {
                            text: BudgetController.formatMoney(BudgetController.todayTotal)
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: 24
                            font.weight: Font.Bold
                            font.letterSpacing: -0.3
                        }

                        Label {
                            font.pixelSize: 13
                            font.weight: todayCard.todayRemaining < 0 ? Font.DemiBold : Font.Normal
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
                    variant: "tonal"
                    iconName: "plus"
                    text: "Add Today"
                    onClicked: root.addExpenseForDate(BudgetController.todayDateKey)
                }
            }

            // Table header
            Rectangle {
                visible: BudgetController.todayExpensesModel.length > 0
                Layout.fillWidth: true
                height: 36
                color: ThemeManager.surfaceSubtleColor
                radius: 10

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 8

                    Label { Layout.fillWidth: true; text: "Expense"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 76; text: "Category"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Label { Layout.preferredWidth: 104; horizontalAlignment: Text.AlignRight; text: "Amount"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textMutedColor }
                    Item { Layout.preferredWidth: 36 }
                }
            }

            // Empty state
            Label {
                visible: BudgetController.todayExpensesModel.length === 0
                Layout.fillWidth: true
                padding: 18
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
                        Layout.leftMargin: 14
                        Layout.rightMargin: 6
                        Layout.topMargin: 10
                        Layout.bottomMargin: 10
                        spacing: 8

                        Label {
                            Layout.fillWidth: true
                            text: modelData.name
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.preferredWidth: 76
                            text: modelData.categoryLabel
                            color: ThemeManager.textSecondaryColor
                            font.pixelSize: 13
                        }

                        Label {
                            Layout.preferredWidth: 104
                            horizontalAlignment: Text.AlignRight
                            text: BudgetController.formatMoney(modelData.amount)
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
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
