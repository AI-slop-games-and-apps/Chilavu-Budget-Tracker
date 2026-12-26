import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    signal addExpenseForDate(string dateKey)

    spacing: 18

    // Page heading (category filtering remains available via the interactive breakdown chips below)
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Label {
            text: "Spending Overview"
            color: ThemeManager.textPrimaryColor
            font.pixelSize: 22
            font.weight: Font.Bold
            font.letterSpacing: -0.3
        }

        RowLayout {
            spacing: 8

            Label {
                text: {
                    var suffix = ""
                    if (BudgetController.categoryFilter === "food") suffix = " · Filtered by Food"
                    else if (BudgetController.categoryFilter === "travel") suffix = " · Filtered by Travel"
                    else if (BudgetController.categoryFilter === "others") suffix = " · Filtered by Others"
                    return BudgetController.currentMonthHeading + suffix
                }
                color: ThemeManager.textSecondaryColor
                font.pixelSize: 13
            }

            AbstractButton {
                id: clearFilterBtn
                visible: BudgetController.categoryFilter !== "all"
                padding: 0
                implicitHeight: 22
                implicitWidth: clearFilterLbl.implicitWidth + 10
                onClicked: BudgetController.categoryFilter = "all"

                background: Rectangle {
                    radius: 6
                    color: clearFilterBtn.hovered ? ThemeManager.surfaceMutedColor : "transparent"
                }

                contentItem: Item {
                    Label {
                        id: clearFilterLbl
                        anchors.centerIn: parent
                        text: "Clear"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: ThemeManager.accentColor
                    }
                }
            }
        }
    }

    // 1. Monthly Overview Card (Matches Web rounded-2xl surface card with flat inline KPIs)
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
            spacing: 16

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

                    // Keep small limit label on the same baseline when there is enough width; wrap below otherwise
                    Item {
                        id: totalAmountRow
                        Layout.fillWidth: true
                        readonly property bool fitsSameLine: (monthlyTotalLbl.implicitWidth + 8 + monthlyLimitLbl.implicitWidth) <= width
                        implicitHeight: fitsSameLine
                                        ? Math.max(monthlyTotalLbl.implicitHeight, monthlyLimitLbl.implicitHeight)
                                        : (monthlyTotalLbl.implicitHeight + 2 + monthlyLimitLbl.implicitHeight)

                        Label {
                            id: monthlyTotalLbl
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text: BudgetController.formatMoney(BudgetController.currentMonthTotal)
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: root.width < 460 ? 24 : 30
                            font.family: "monospace"
                            font.weight: Font.Bold
                            font.letterSpacing: -0.4
                        }

                        Label {
                            id: monthlyLimitLbl
                            x: totalAmountRow.fitsSameLine ? (monthlyTotalLbl.implicitWidth + 8) : 0
                            y: totalAmountRow.fitsSameLine
                               ? (monthlyTotalLbl.y + monthlyTotalLbl.baselineOffset - baselineOffset)
                               : (monthlyTotalLbl.implicitHeight + 2)
                            text: "/ " + BudgetController.formatMoney(BudgetController.monthlyLimit) + " limit"
                            color: ThemeManager.textMutedColor
                            font.pixelSize: root.width < 460 ? 12 : 13
                            font.family: "monospace"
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

                // Secondary KPIs — flat inline 3-column grid (no nested boxes, matches Web)
                GridLayout {
                    width: root.width < 680 ? overviewCardCol.width : Math.floor(overviewCardCol.width * 0.48)
                    columns: 3
                    columnSpacing: 16
                    rowSpacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Label { text: "This Week"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                        Label {
                            text: BudgetController.formatMoney(BudgetController.currentWeekTotal)
                            font.pixelSize: 16
                            font.family: "monospace"
                            font.weight: Font.Bold
                            color: ThemeManager.textPrimaryColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Label {
                            text: "of " + BudgetController.formatMoney(BudgetController.weeklyLimit, true)
                            font.pixelSize: 12
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Label { text: "Daily Avg"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                        Label {
                            text: BudgetController.formatMoney(BudgetController.currentMonthDailyAverage)
                            font.pixelSize: 16
                            font.family: "monospace"
                            font.weight: Font.Bold
                            color: ThemeManager.textPrimaryColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Label {
                            text: "limit " + BudgetController.formatMoney(BudgetController.dailyLimit, true)
                            font.pixelSize: 12
                            font.family: "monospace"
                            color: ThemeManager.textSecondaryColor
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Label { text: "Entries"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                        Label {
                            text: String(BudgetController.currentMonthCount)
                            font.pixelSize: 16
                            font.family: "monospace"
                            font.weight: Font.Bold
                            color: ThemeManager.textPrimaryColor
                        }
                        Label {
                            text: "this month"
                            font.pixelSize: 12
                            color: ThemeManager.textSecondaryColor
                        }
                    }
                }
            }

            // Monthly Limit Progress Bar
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

                    Behavior on width {
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }
                }
            }

            // Category breakdown row + proportional stacked bar
            Rectangle { Layout.fillWidth: true; height: 1; color: ThemeManager.borderColor }

            Flow {
                Layout.fillWidth: true
                spacing: 8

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
                        implicitHeight: 30
                        implicitWidth: catRow.implicitWidth + 14
                        onClicked: BudgetController.categoryFilter = (BudgetController.categoryFilter === modelData.id ? "all" : modelData.id)

                        background: Rectangle {
                            radius: 6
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

                                Rectangle { width: 8; height: 8; radius: 4; color: catBtn.dotCol }
                                Label { text: catBtn.modelData.label; font.pixelSize: 13; font.weight: Font.Medium; color: ThemeManager.textSecondaryColor }
                                Label {
                                    text: BudgetController.formatMoney(catBtn.modelData.amount)
                                    font.pixelSize: 13
                                    font.family: "monospace"
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.textPrimaryColor
                                }
                                Label {
                                    text: "(" + catBtn.modelData.share + "%)"
                                    font.pixelSize: 12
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
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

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
                            font.pixelSize: 22
                            font.family: "monospace"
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
                    variant: "secondary"
                    iconName: "plus"
                    text: "Add Today"
                    onClicked: root.addExpenseForDate(BudgetController.todayDateKey)
                }
            }

            // Hairline table header (matches Web table header)
            Rectangle {
                visible: BudgetController.todayExpensesModel.length > 0
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
            }

            RowLayout {
                visible: BudgetController.todayExpensesModel.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                spacing: 8

                Label { Layout.fillWidth: true; text: "Expense"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                Label { Layout.preferredWidth: 76; text: "Category"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                Label { Layout.preferredWidth: 104; horizontalAlignment: Text.AlignRight; text: "Amount"; font.pixelSize: 12; font.weight: Font.Medium; color: ThemeManager.textMutedColor }
                Item { Layout.preferredWidth: 34 }
            }

            Rectangle {
                visible: BudgetController.todayExpensesModel.length > 0
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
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
                        Layout.leftMargin: 4
                        Layout.rightMargin: 2
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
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
                            font.family: "monospace"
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
