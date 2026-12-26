import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    property string expandedDay: ""
    property int expandedWeek: -1
    property bool hideEmptyDays: false

    readonly property bool isSmallScreen: width < 600
    readonly property bool isMonthlyOver: BudgetController.monthlyLimit > 0 && BudgetController.monthTotalSpent > BudgetController.monthlyLimit
    readonly property int monthlyPct: BudgetController.monthlyLimit > 0
                                      ? Math.round((BudgetController.monthTotalSpent / BudgetController.monthlyLimit) * 100)
                                      : 0
    readonly property string activeFilterSuffix: {
        if (BudgetController.categoryFilter === "food") return " · Food only"
        if (BudgetController.categoryFilter === "travel") return " · Travel only"
        if (BudgetController.categoryFilter === "others") return " · Others only"
        return ""
    }
    readonly property real averagePerWeek: {
        var wks = BudgetController.monthWeeksModel
        return (wks && wks.length > 0) ? (BudgetController.monthTotalSpent / wks.length) : 0.0
    }
    readonly property var displayedDays: {
        var all = BudgetController.monthDaysModel || []
        if (!root.hideEmptyDays) return all
        var filtered = []
        for (var i = 0; i < all.length; ++i) {
            if (all[i].count > 0) filtered.push(all[i])
        }
        return filtered
    }

    spacing: 18

    // 1. Header: [<] [>] + Month Heading & count, plus Category Filter & Daily/Weeks toggle
    Flow {
        Layout.fillWidth: true
        spacing: 12

        RowLayout {
            spacing: 10
            width: root.width < 760 ? root.width : Math.max(240, root.width - 520)

            RowLayout {
                spacing: 4

                AppButton {
                    compact: true
                    variant: "secondary"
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
                    variant: "secondary"
                    iconName: "chevron-right"
                    Accessible.name: "Next month"
                    onClicked: {
                        root.expandedDay = ""
                        root.expandedWeek = -1
                        BudgetController.stepMonth(1)
                    }
                }
            }

            AbstractButton {
                id: monthTitleBtn
                padding: 0
                Layout.fillWidth: true
                implicitHeight: monthTitleCol.implicitHeight
                onClicked: {
                    root.expandedDay = ""
                    root.expandedWeek = -1
                    BudgetController.resetMonth()
                }

                background: Item {}

                contentItem: Item {
                    ColumnLayout {
                        id: monthTitleCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Label {
                            text: BudgetController.monthHeading
                            color: ThemeManager.textPrimaryColor
                            font.pixelSize: root.isSmallScreen ? 22 : 24
                            font.weight: Font.Bold
                            font.letterSpacing: -0.3
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Label {
                            text: BudgetController.monthExpenseCount +
                                  (BudgetController.monthExpenseCount === 1 ? " expense" : " expenses") +
                                  root.activeFilterSuffix
                            color: ThemeManager.textSecondaryColor
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }

        // Both selectors on one single row (compact padding on small screens)
        RowLayout {
            id: selectorsRow
            width: root.width < 760 ? root.width : implicitWidth
            spacing: root.isSmallScreen ? 6 : 10

            CategoryFilterBar {
                compact: root.isSmallScreen
                Layout.fillWidth: root.isSmallScreen
                value: BudgetController.categoryFilter
                onSelected: function(cat) {
                    root.expandedDay = ""
                    root.expandedWeek = -1
                    BudgetController.categoryFilter = cat
                }
            }

            // Web-style Segmented Toggle: Daily / Weeks (solid accent active tab)
            Rectangle {
                implicitHeight: root.isSmallScreen ? 36 : 38
                implicitWidth: modeRow.implicitWidth + (root.isSmallScreen ? 6 : 8)
                radius: 10
                color: ThemeManager.surfaceSubtleColor
                border.color: ThemeManager.borderColor
                border.width: 1

                RowLayout {
                    id: modeRow
                    anchors.fill: parent
                    anchors.margins: root.isSmallScreen ? 3 : 4
                    spacing: root.isSmallScreen ? 2 : 4

                    AbstractButton {
                        id: dailyModeBtn
                        readonly property bool isSel: !BudgetController.monthShowWeeksOnly
                        padding: 0
                        Layout.fillHeight: true
                        implicitWidth: dailyModeLbl.implicitWidth + (root.isSmallScreen ? 16 : 22)
                        onClicked: {
                            root.expandedDay = ""
                            root.expandedWeek = -1
                            BudgetController.monthShowWeeksOnly = false
                        }

                        background: Rectangle {
                            radius: 7
                            color: dailyModeBtn.isSel
                                   ? ThemeManager.accentColor
                                   : (dailyModeBtn.hovered ? ThemeManager.surfaceMutedColor : "transparent")
                        }

                        contentItem: Item {
                            Label {
                                id: dailyModeLbl
                                anchors.centerIn: parent
                                text: "Daily"
                                font.pixelSize: root.isSmallScreen ? 12 : 13
                                font.weight: Font.DemiBold
                                color: dailyModeBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }

                    AbstractButton {
                        id: weeksModeBtn
                        readonly property bool isSel: BudgetController.monthShowWeeksOnly
                        padding: 0
                        Layout.fillHeight: true
                        implicitWidth: weeksModeLbl.implicitWidth + (root.isSmallScreen ? 16 : 22)
                        onClicked: {
                            root.expandedDay = ""
                            root.expandedWeek = -1
                            BudgetController.monthShowWeeksOnly = true
                        }

                        background: Rectangle {
                            radius: 7
                            color: weeksModeBtn.isSel
                                   ? ThemeManager.accentColor
                                   : (weeksModeBtn.hovered ? ThemeManager.surfaceMutedColor : "transparent")
                        }

                        contentItem: Item {
                            Label {
                                id: weeksModeLbl
                                anchors.centerIn: parent
                                text: "Weeks"
                                font.pixelSize: root.isSmallScreen ? 12 : 13
                                font.weight: Font.DemiBold
                                color: weeksModeBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }
        }
    }

    // 2. Unified Top Stats Card (2x2 hairline-divided grid on small screens, 4-column strip on wide screens)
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
            columns: root.width < 680 ? 2 : 4
            columnSpacing: 0
            rowSpacing: 0

            // Cell 1: Month Total
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: st1.implicitHeight + (root.isSmallScreen ? 28 : 36)

                ColumnLayout {
                    id: st1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: "Month Total"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: BudgetController.formatMoney(BudgetController.monthTotalSpent)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: root.isMonthlyOver ? ThemeManager.dangerColor : ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: root.monthlyPct + "% of " + BudgetController.formatMoney(BudgetController.monthlyLimit, true) + " limit"
                        font.pixelSize: 12
                        font.family: "monospace"
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Cell 2: Daily Average / Average per Week
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: st2.implicitHeight + (root.isSmallScreen ? 28 : 36)

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: ThemeManager.borderColor
                }

                ColumnLayout {
                    id: st2
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: BudgetController.monthShowWeeksOnly ? "Average / Week" : "Daily Average"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: BudgetController.formatMoney(BudgetController.monthShowWeeksOnly
                                                           ? root.averagePerWeek
                                                           : BudgetController.monthAveragePerActiveDay)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        text: BudgetController.monthShowWeeksOnly
                              ? ("Across " + BudgetController.monthWeeksModel.length + " weeks")
                              : "On active spending days"
                        font.pixelSize: 12
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Cell 3: Days / Weeks Over Limit
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: st3.implicitHeight + (root.isSmallScreen ? 28 : 36)

                Rectangle {
                    visible: root.width < 680
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: ThemeManager.borderColor
                }

                Rectangle {
                    visible: root.width >= 680
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: ThemeManager.borderColor
                }

                ColumnLayout {
                    id: st3
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: BudgetController.monthShowWeeksOnly ? "Weeks Over Limit" : "Days Over Limit"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        readonly property int countVal: BudgetController.monthShowWeeksOnly
                                                        ? BudgetController.monthWeeksOverLimit
                                                        : BudgetController.monthDaysOverLimit
                        text: String(countVal)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        color: countVal > 0 ? ThemeManager.dangerColor : ThemeManager.successColor
                    }
                    Label {
                        text: "Limit " + BudgetController.formatMoney(BudgetController.monthShowWeeksOnly
                                                                      ? BudgetController.weeklyLimit
                                                                      : BudgetController.dailyLimit)
                        font.pixelSize: 12
                        font.family: "monospace"
                        color: ThemeManager.textSecondaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Cell 4: Highest Day / Highest Week
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: st4.implicitHeight + (root.isSmallScreen ? 28 : 36)

                Rectangle {
                    visible: root.width < 680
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
                    id: st4
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: root.isSmallScreen ? 14 : 18
                    spacing: 4

                    Label {
                        text: BudgetController.monthShowWeeksOnly ? "Highest Week" : "Highest Day"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.textMutedColor
                    }
                    Label {
                        text: BudgetController.formatMoney(BudgetController.monthShowWeeksOnly
                                                           ? BudgetController.monthHighestWeekTotal
                                                           : BudgetController.monthHighestDayTotal)
                        font.pixelSize: root.isSmallScreen ? 18 : 22
                        font.family: "monospace"
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: ThemeManager.textPrimaryColor
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Label {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: BudgetController.monthShowWeeksOnly
                              ? BudgetController.monthHighestWeekLabel
                              : BudgetController.monthHighestDayLabel
                        font.pixelSize: 12
                        color: ThemeManager.textSecondaryColor
                    }
                }
            }
        }
    }

    // 3. Main Breakdown Table Card (Matches Web MonthView small-screen & desktop layout)
    Rectangle {
        Layout.fillWidth: true
        radius: 16
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
        implicitHeight: tableCol.implicitHeight + (root.isSmallScreen ? 32 : 36)

        ColumnLayout {
            id: tableCol
            anchors.fill: parent
            anchors.margins: root.isSmallScreen ? 16 : 18
            spacing: 0

            // Card Header: Breakdown Title + Hide zero-spend days checkbox
            Flow {
                Layout.fillWidth: true
                Layout.bottomMargin: 12
                spacing: 10

                ColumnLayout {
                    width: root.isSmallScreen ? tableCol.width : Math.max(200, tableCol.width - 190)
                    spacing: 2

                    Label {
                        text: BudgetController.monthShowWeeksOnly ? "Weekly Breakdown" : "Daily Breakdown"
                        font.pixelSize: root.isSmallScreen ? 16 : 17
                        font.weight: Font.Bold
                        font.letterSpacing: -0.2
                        color: ThemeManager.textPrimaryColor
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: BudgetController.monthShowWeeksOnly
                              ? "Select a week row to inspect individual expenses"
                              : "Select any day with expenses to inspect line items"
                        font.pixelSize: 12
                        color: ThemeManager.textMutedColor
                    }
                }

                // Inline Checkbox: Hide zero-spend days (Daily mode only)
                AbstractButton {
                    id: hideEmptyBtn
                    visible: !BudgetController.monthShowWeeksOnly
                    padding: 0
                    implicitHeight: 30
                    implicitWidth: hideEmptyRow.implicitWidth + 8
                    onClicked: root.hideEmptyDays = !root.hideEmptyDays

                    background: Rectangle {
                        radius: 6
                        color: hideEmptyBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent"
                    }

                    contentItem: Item {
                        RowLayout {
                            id: hideEmptyRow
                            anchors.centerIn: parent
                            spacing: 7

                            Rectangle {
                                width: 16
                                height: 16
                                radius: 4
                                color: root.hideEmptyDays ? ThemeManager.accentColor : "transparent"
                                border.color: root.hideEmptyDays ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: 1

                                AppIcon {
                                    visible: root.hideEmptyDays
                                    anchors.centerIn: parent
                                    width: 11
                                    height: 11
                                    strokeWidth: 2.4
                                    iconName: "check"
                                    color: ThemeManager.onAccentColor
                                }
                            }

                            Label {
                                text: "Hide zero-spend days"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }

            // Top hairline border above table
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
            }

            // Clean Web-style column header row
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 10
                Layout.bottomMargin: 10
                spacing: 8

                Label {
                    Layout.fillWidth: true
                    text: BudgetController.monthShowWeeksOnly ? "Week" : "Day"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }

                Label {
                    Layout.preferredWidth: root.isSmallScreen ? 64 : 84
                    text: "Entries"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }

                Label {
                    visible: !root.isSmallScreen
                    Layout.preferredWidth: 172
                    text: BudgetController.monthShowWeeksOnly ? "Weekly Limit Progress" : "Daily Limit Progress"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: ThemeManager.textMutedColor
                }

                Label {
                    Layout.preferredWidth: root.isSmallScreen ? 96 : 112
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

            // Empty state for daily table when hideEmptyDays yields 0 rows
            Label {
                visible: !BudgetController.monthShowWeeksOnly && root.displayedDays.length === 0
                Layout.fillWidth: true
                padding: 24
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "No spending recorded in this month for the active filter."
                font.pixelSize: 13
                color: ThemeManager.textMutedColor
            }

            // DAILY ROWS
            Repeater {
                model: BudgetController.monthShowWeeksOnly ? [] : root.displayedDays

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
                        implicitHeight: 42
                        onClicked: {
                            if (modelData.count === 0) return
                            root.expandedDay = isExpanded ? "" : modelData.date
                        }

                        background: Rectangle {
                            color: isExpanded ? ThemeManager.surfaceSubtleColor
                                   : (dayRowBtn.hovered && modelData.count > 0 ? ThemeManager.surfaceSubtleColor : "transparent")
                        }

                        contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                spacing: 8

                                // Day column: chevron + shortDate + weekdayShort (+ Today)
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Item {
                                        width: 14
                                        height: 14

                                        AppIcon {
                                            visible: modelData.count > 0
                                            anchors.centerIn: parent
                                            width: 14
                                            height: 14
                                            iconName: isExpanded ? "chevron-up" : "chevron-down"
                                            color: ThemeManager.textMutedColor
                                        }
                                    }

                                    Label {
                                        text: modelData.shortDate
                                        font.pixelSize: 13
                                        font.family: "monospace"
                                        font.weight: Font.DemiBold
                                        color: isToday ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.weekdayShort + (isToday ? " · Today" : "")
                                        font.pixelSize: 12
                                        color: ThemeManager.textMutedColor
                                        elide: Text.ElideRight
                                    }
                                }

                                // Entries column
                                Label {
                                    Layout.preferredWidth: root.isSmallScreen ? 64 : 84
                                    text: modelData.count === 0
                                          ? "—"
                                          : (modelData.count + (modelData.count === 1 ? " item" : " items"))
                                    font.pixelSize: 12
                                    color: modelData.count === 0 ? ThemeManager.textMutedColor : ThemeManager.textSecondaryColor
                                    elide: Text.ElideRight
                                }

                                // Progress column (hidden on small screens, matches Web sm:table-cell)
                                RowLayout {
                                    visible: !root.isSmallScreen
                                    Layout.preferredWidth: 172
                                    spacing: 8

                                    Rectangle {
                                        width: 96
                                        height: 6
                                        radius: 3
                                        color: ThemeManager.surfaceMutedColor

                                        Rectangle {
                                            visible: modelData.total > 0
                                            width: parent.width * Math.min(1.0, modelData.percentOfLimit / 100.0)
                                            height: parent.height
                                            radius: 3
                                            color: modelData.overLimit ? ThemeManager.dangerColor : ThemeManager.accentColor
                                        }
                                    }

                                    Label {
                                        text: modelData.total > 0
                                              ? (modelData.overLimit ? "Over limit" : (modelData.percentOfLimit + "%"))
                                              : ""
                                        font.pixelSize: 12
                                        font.family: "monospace"
                                        color: modelData.overLimit ? ThemeManager.dangerColor : ThemeManager.textMutedColor
                                    }
                                }

                                // Total column
                                Label {
                                    Layout.preferredWidth: root.isSmallScreen ? 96 : 112
                                    horizontalAlignment: Text.AlignRight
                                    text: BudgetController.formatMoney(modelData.total)
                                    font.pixelSize: 13
                                    font.family: "monospace"
                                    font.weight: Font.DemiBold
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
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: expDetailCol.implicitHeight + 16

                        ColumnLayout {
                            id: expDetailCol
                            anchors.fill: parent
                            anchors.leftMargin: root.isSmallScreen ? 14 : 24
                            anchors.rightMargin: 8
                            anchors.topMargin: 8
                            anchors.bottomMargin: 8
                            spacing: 6

                            Repeater {
                                model: isExpanded ? modelData.expenses : []

                                delegate: RowLayout {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.name + " · " + modelData.categoryLabel
                                        font.pixelSize: 13
                                        color: ThemeManager.textPrimaryColor
                                        elide: Text.ElideRight
                                    }

                                    Label {
                                        text: BudgetController.formatMoney(modelData.amount)
                                        font.pixelSize: 13
                                        font.family: "monospace"
                                        font.weight: Font.DemiBold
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
                        implicitHeight: root.isSmallScreen ? 50 : 46
                        onClicked: {
                            if (modelData.count === 0) return
                            root.expandedWeek = isExpanded ? -1 : modelData.weekIndex
                        }

                        background: Rectangle {
                            color: isExpanded ? ThemeManager.surfaceSubtleColor
                                   : (weekRowBtn.hovered && modelData.count > 0 ? ThemeManager.surfaceSubtleColor : "transparent")
                        }

                        contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                spacing: 8

                                // Week column: chevron + Week N + date range
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Item {
                                        width: 14
                                        height: 14

                                        AppIcon {
                                            visible: modelData.count > 0
                                            anchors.centerIn: parent
                                            width: 14
                                            height: 14
                                            iconName: isExpanded ? "chevron-up" : "chevron-down"
                                            color: ThemeManager.textMutedColor
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1

                                        Label {
                                            text: modelData.label
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            color: ThemeManager.textPrimaryColor
                                        }

                                        Label {
                                            text: modelData.rangeLabel
                                            font.pixelSize: 11
                                            color: ThemeManager.textMutedColor
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                // Entries column
                                Label {
                                    Layout.preferredWidth: root.isSmallScreen ? 64 : 84
                                    text: modelData.count === 0
                                          ? "—"
                                          : (modelData.count + (modelData.count === 1 ? " item" : " items"))
                                    font.pixelSize: 12
                                    color: modelData.count === 0 ? ThemeManager.textMutedColor : ThemeManager.textSecondaryColor
                                    elide: Text.ElideRight
                                }

                                // Weekly limit progress (hidden on small screens)
                                RowLayout {
                                    visible: !root.isSmallScreen
                                    Layout.preferredWidth: 172
                                    spacing: 8

                                    Rectangle {
                                        width: 96
                                        height: 6
                                        radius: 3
                                        color: ThemeManager.surfaceMutedColor

                                        Rectangle {
                                            visible: modelData.total > 0
                                            width: parent.width * Math.min(1.0, modelData.percentOfLimit / 100.0)
                                            height: parent.height
                                            radius: 3
                                            color: modelData.overLimit ? ThemeManager.dangerColor : ThemeManager.accentColor
                                        }
                                    }

                                    Label {
                                        text: modelData.total > 0
                                              ? (modelData.overLimit ? "Over limit" : (modelData.percentOfLimit + "%"))
                                              : ""
                                        font.pixelSize: 12
                                        font.family: "monospace"
                                        color: modelData.overLimit ? ThemeManager.dangerColor : ThemeManager.textMutedColor
                                    }
                                }

                                // Total column
                                Label {
                                    Layout.preferredWidth: root.isSmallScreen ? 96 : 112
                                    horizontalAlignment: Text.AlignRight
                                    text: BudgetController.formatMoney(modelData.total)
                                    font.pixelSize: 13
                                    font.family: "monospace"
                                    font.weight: Font.DemiBold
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
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        implicitHeight: wkDetailCol.implicitHeight + 16

                        ColumnLayout {
                            id: wkDetailCol
                            anchors.fill: parent
                            anchors.leftMargin: root.isSmallScreen ? 14 : 24
                            anchors.rightMargin: 12
                            anchors.topMargin: 8
                            anchors.bottomMargin: 8
                            spacing: 6

                            Repeater {
                                model: isExpanded ? modelData.activeDays : []

                                delegate: RowLayout {
                                    required property var modelData
                                    Layout.fillWidth: true

                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.shortDate + " · " + modelData.weekdayShort + " (" +
                                              modelData.count + (modelData.count === 1 ? " item)" : " items)")
                                        font.pixelSize: 13
                                        color: ThemeManager.textSecondaryColor
                                        elide: Text.ElideRight
                                    }

                                    Label {
                                        text: BudgetController.formatMoney(modelData.total)
                                        font.pixelSize: 13
                                        font.family: "monospace"
                                        font.weight: Font.DemiBold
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
