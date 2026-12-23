import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    property string expandedDay: ""
    property int expandedWeek: -1

    spacing: 16

    // Header + Month Stepper + Daily/Weeks Toggle + Category Filter
    Flow {
        Layout.fillWidth: true
        spacing: 12

        ColumnLayout {
            width: Math.max(200, root.width - 340)
            spacing: 2

            Label {
                text: "Month View"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 22
                font.weight: Font.Bold
            }

            Label {
                text: BudgetController.monthHeading + " · " + BudgetController.monthExpenseCount + " entries"
                color: ThemeManager.textSecondaryColor
                font.pixelSize: 13
            }
        }

        RowLayout {
            spacing: 6

            AppButton {
                compact: true
                iconName: "chevron-left"
                Accessible.name: "Previous month"
                onClicked: {
                    root.expandedDay = ""
                    root.expandedWeek = -1
                    BudgetController.stepMonth(-1)
                }
            }

            AppButton {
                compact: true
                text: BudgetController.monthHeading
                onClicked: {
                    root.expandedDay = ""
                    root.expandedWeek = -1
                    BudgetController.resetMonth()
                }
            }

            AppButton {
                compact: true
                iconName: "chevron-right"
                Accessible.name: "Next month"
                onClicked: {
                    root.expandedDay = ""
                    root.expandedWeek = -1
                    BudgetController.stepMonth(1)
                }
            }
        }
    }

    Flow {
        Layout.fillWidth: true
        spacing: 10

        // Daily / Weeks only toggle
        Rectangle {
            implicitHeight: 40
            implicitWidth: modeRow.implicitWidth + 8
            radius: 10
            color: ThemeManager.surfaceSubtleColor
            border.color: ThemeManager.borderColor
            border.width: 1

            RowLayout {
                id: modeRow
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                AbstractButton {
                    Layout.fillHeight: true
                    implicitWidth: 74
                    onClicked: BudgetController.monthShowWeeksOnly = false
                    background: Rectangle {
                        radius: 7
                        color: !BudgetController.monthShowWeeksOnly ? ThemeManager.accentColor : "transparent"
                    }
                    contentItem: Label {
                        text: "Daily"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: !BudgetController.monthShowWeeksOnly ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                    }
                }

                AbstractButton {
                    Layout.fillHeight: true
                    implicitWidth: 102
                    onClicked: BudgetController.monthShowWeeksOnly = true
                    background: Rectangle {
                        radius: 7
                        color: BudgetController.monthShowWeeksOnly ? ThemeManager.accentColor : "transparent"
                    }
                    contentItem: Label {
                        text: "Weeks only"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: BudgetController.monthShowWeeksOnly ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                    }
                }
            }
        }

        CategoryFilterBar {
            value: BudgetController.categoryFilter
            onSelected: function(cat) { BudgetController.categoryFilter = cat }
        }
    }

    // Top Stats Strip (4 KPIs)
    GridLayout {
        Layout.fillWidth: true
        columns: root.width < 600 ? 2 : 4
        columnSpacing: 12
        rowSpacing: 12

        // Month Total
        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: st1.implicitHeight + 28

            ColumnLayout {
                id: st1
                anchors.fill: parent
                anchors.margins: 14
                spacing: 4

                Label { text: "Month Total"; font.pixelSize: 12; color: ThemeManager.textMutedColor }
                Label {
                    text: BudgetController.formatMoney(BudgetController.monthTotalSpent)
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: "limit " + BudgetController.formatMoney(BudgetController.monthlyLimit, true)
                    font.pixelSize: 11.5
                    font.family: "monospace"
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        // Active Day Average
        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: st2.implicitHeight + 28

            ColumnLayout {
                id: st2
                anchors.fill: parent
                anchors.margins: 14
                spacing: 4

                Label { text: "Active Day Avg"; font.pixelSize: 12; color: ThemeManager.textMutedColor }
                Label {
                    text: BudgetController.formatMoney(BudgetController.monthAveragePerActiveDay)
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    text: "daily limit " + BudgetController.formatMoney(BudgetController.dailyLimit, true)
                    font.pixelSize: 11.5
                    font.family: "monospace"
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        // Over-limit count
        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: st3.implicitHeight + 28

            ColumnLayout {
                id: st3
                anchors.fill: parent
                anchors.margins: 14
                spacing: 4

                Label {
                    text: BudgetController.monthShowWeeksOnly ? "Weeks Over Limit" : "Days Over Limit"
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                }
                Label {
                    readonly property int countVal: BudgetController.monthShowWeeksOnly
                                                    ? BudgetController.monthWeeksOverLimit
                                                    : BudgetController.monthDaysOverLimit
                    text: String(countVal)
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: countVal > 0 ? ThemeManager.dangerColor : ThemeManager.successColor
                }
                Label {
                    text: BudgetController.monthShowWeeksOnly
                          ? ("above " + BudgetController.formatMoney(BudgetController.weeklyLimit, true))
                          : ("above " + BudgetController.formatMoney(BudgetController.dailyLimit, true))
                    font.pixelSize: 11.5
                    font.family: "monospace"
                    color: ThemeManager.textSecondaryColor
                }
            }
        }

        // Highest Day or Week
        Rectangle {
            Layout.fillWidth: true
            radius: 14
            color: ThemeManager.surfaceColor
            border.color: ThemeManager.borderColor
            border.width: 1
            implicitHeight: st4.implicitHeight + 28

            ColumnLayout {
                id: st4
                anchors.fill: parent
                anchors.margins: 14
                spacing: 4

                Label {
                    text: BudgetController.monthShowWeeksOnly ? "Highest Week" : "Highest Day"
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                }
                Label {
                    text: BudgetController.formatMoney(BudgetController.monthShowWeeksOnly
                                                       ? BudgetController.monthHighestWeekTotal
                                                       : BudgetController.monthHighestDayTotal)
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    font.family: "monospace"
                    color: ThemeManager.textPrimaryColor
                }
                Label {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: BudgetController.monthShowWeeksOnly
                          ? BudgetController.monthHighestWeekLabel
                          : BudgetController.monthHighestDayLabel
                    font.pixelSize: 11.5
                    color: ThemeManager.textSecondaryColor
                }
            }
        }
    }

    // Table Card (Daily OR Weeks-Only)
    Rectangle {
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: tableCol.implicitHeight + 24

        ColumnLayout {
            id: tableCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 0

            // Header row
            Rectangle {
                Layout.fillWidth: true
                height: 34
                radius: 8
                color: ThemeManager.surfaceSubtleColor

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12

                    Label {
                        Layout.fillWidth: true
                        text: BudgetController.monthShowWeeksOnly ? "Week" : "Day"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: ThemeManager.textMutedColor
                    }

                    Label {
                        Layout.preferredWidth: 70
                        horizontalAlignment: Text.AlignRight
                        text: "Entries"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: ThemeManager.textMutedColor
                    }

                    Label {
                        Layout.preferredWidth: 116
                        horizontalAlignment: Text.AlignRight
                        text: "Total"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: ThemeManager.textMutedColor
                    }
                }
            }

            // DAILY ROWS
            Repeater {
                model: BudgetController.monthShowWeeksOnly ? [] : BudgetController.monthDaysModel

                delegate: ColumnLayout {
                    required property var modelData
                    required property int index
                    readonly property bool isExpanded: root.expandedDay === modelData.date
                    readonly property bool isToday: modelData.date === BudgetController.todayDateKey

                    Layout.fillWidth: true
                    spacing: 0

                    Rectangle {
                        visible: index > 0
                        Layout.fillWidth: true
                        height: 1
                        color: ThemeManager.borderColor
                    }

                    AbstractButton {
                        id: dayRowBtn
                        padding: 0
                        Layout.fillWidth: true
                        implicitHeight: 44
                        onClicked: {
                            if (modelData.count === 0) return
                            root.expandedDay = isExpanded ? "" : modelData.date
                        }

                        background: Rectangle {
                            color: isExpanded ? ThemeManager.surfaceSubtleColor
                                   : (dayRowBtn.hovered && modelData.count > 0 ? ThemeManager.surfaceMutedColor : "transparent")
                        }

                        contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 8

                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.weekdayShort + ", " + modelData.shortDate + (isToday ? " · Today" : "")
                                    font.pixelSize: 13.5
                                    font.weight: (isToday || modelData.count > 0) ? Font.Medium : Font.Normal
                                    color: isToday ? ThemeManager.accentColor
                                           : (modelData.count > 0 ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor)
                                    elide: Text.ElideRight
                                }

                                Label {
                                    Layout.preferredWidth: 70
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.count > 0 ? String(modelData.count) : "—"
                                    font.pixelSize: 12.5
                                    font.family: "monospace"
                                    color: ThemeManager.textMutedColor
                                }

                                Label {
                                    Layout.preferredWidth: 116
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.total > 0 ? BudgetController.formatMoney(modelData.total) : "—"
                                    font.pixelSize: 13.5
                                    font.weight: modelData.total > 0 ? Font.DemiBold : Font.Normal
                                    font.family: "monospace"
                                    color: modelData.overLimit ? ThemeManager.dangerColor
                                           : (modelData.total > 0 ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor)
                                }
                            }
                        }
                    }

                    // Expanded day's expense breakdown
                    Rectangle {
                        visible: isExpanded && modelData.expenses && modelData.expenses.length > 0
                        Layout.fillWidth: true
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: expDetailCol.implicitHeight + 12

                        ColumnLayout {
                            id: expDetailCol
                            anchors.fill: parent
                            anchors.leftMargin: 20
                            anchors.rightMargin: 10
                            anchors.topMargin: 6
                            anchors.bottomMargin: 6
                            spacing: 4

                            Repeater {
                                model: isExpanded ? modelData.expenses : []

                                delegate: RowLayout {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.name + " · " + modelData.categoryLabel
                                        font.pixelSize: 12.5
                                        color: ThemeManager.textSecondaryColor
                                        elide: Text.ElideRight
                                    }

                                    Label {
                                        text: BudgetController.formatMoney(modelData.amount)
                                        font.pixelSize: 12.5
                                        font.weight: Font.DemiBold
                                        font.family: "monospace"
                                        color: ThemeManager.textPrimaryColor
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

            // WEEKS-ONLY ROWS
            Repeater {
                model: BudgetController.monthShowWeeksOnly ? BudgetController.monthWeeksModel : []

                delegate: ColumnLayout {
                    required property var modelData
                    required property int index
                    readonly property bool isExpanded: root.expandedWeek === modelData.weekIndex

                    Layout.fillWidth: true
                    spacing: 0

                    Rectangle {
                        visible: index > 0
                        Layout.fillWidth: true
                        height: 1
                        color: ThemeManager.borderColor
                    }

                    AbstractButton {
                        id: weekRowBtn
                        padding: 0
                        Layout.fillWidth: true
                        implicitHeight: 50
                        onClicked: {
                            if (modelData.count === 0) return
                            root.expandedWeek = isExpanded ? -1 : modelData.weekIndex
                        }

                        background: Rectangle {
                            color: isExpanded ? ThemeManager.surfaceSubtleColor
                                   : (weekRowBtn.hovered && modelData.count > 0 ? ThemeManager.surfaceMutedColor : "transparent")
                        }

                        contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    Label {
                                        text: modelData.label + " · " + modelData.rangeLabel
                                        font.pixelSize: 13.5
                                        font.weight: Font.DemiBold
                                        color: ThemeManager.textPrimaryColor
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Label {
                                        text: modelData.percentOfLimit + "% of weekly limit" + (modelData.overLimit ? " · Over limit" : "")
                                        font.pixelSize: 11.5
                                        color: modelData.overLimit ? ThemeManager.dangerColor : ThemeManager.textMutedColor
                                    }
                                }

                                Label {
                                    Layout.preferredWidth: 70
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.count > 0 ? String(modelData.count) : "—"
                                    font.pixelSize: 12.5
                                    font.family: "monospace"
                                    color: ThemeManager.textMutedColor
                                }

                                Label {
                                    Layout.preferredWidth: 116
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.total > 0 ? BudgetController.formatMoney(modelData.total) : "—"
                                    font.pixelSize: 14
                                    font.weight: Font.Bold
                                    font.family: "monospace"
                                    color: modelData.overLimit ? ThemeManager.dangerColor
                                           : (modelData.total > 0 ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor)
                                }
                            }
                        }
                    }

                    // Expanded week's active days
                    Rectangle {
                        visible: isExpanded && modelData.activeDays && modelData.activeDays.length > 0
                        Layout.fillWidth: true
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: wkDetailCol.implicitHeight + 12

                        ColumnLayout {
                            id: wkDetailCol
                            anchors.fill: parent
                            anchors.leftMargin: 20
                            anchors.rightMargin: 14
                            anchors.topMargin: 6
                            anchors.bottomMargin: 6
                            spacing: 6

                            Repeater {
                                model: isExpanded ? modelData.activeDays : []

                                delegate: RowLayout {
                                    required property var modelData
                                    Layout.fillWidth: true

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.weekdayShort + ", " + modelData.shortDate + " · " + modelData.count + " entries"
                                        font.pixelSize: 12.5
                                        color: ThemeManager.textSecondaryColor
                                    }

                                    Label {
                                        text: BudgetController.formatMoney(modelData.total)
                                        font.pixelSize: 12.5
                                        font.weight: Font.DemiBold
                                        font.family: "monospace"
                                        color: modelData.overLimit ? ThemeManager.dangerColor : ThemeManager.textPrimaryColor
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
