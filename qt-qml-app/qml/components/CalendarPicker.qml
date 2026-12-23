import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string selectedDate: BudgetController.todayDateKey
    property int viewYear: BudgetController.yearOfDate(selectedDate)
    property int viewMonth: BudgetController.monthOfDate(selectedDate)

    signal datePicked(string dateKey)

    radius: 12
    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderStrongColor
    border.width: 1
    implicitHeight: calCol.implicitHeight + 24

    readonly property var cells: BudgetController.calendarGrid(viewYear, viewMonth)

    function stepViewMonth(delta) {
        var m = viewMonth + delta
        var y = viewYear
        while (m < 1) { m += 12; y -= 1 }
        while (m > 12) { m -= 12; y += 1 }
        viewYear = y
        viewMonth = m
    }

    ColumnLayout {
        id: calCol
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true

            AppButton {
                compact: true
                variant: "ghost"
                iconName: "chevron-left"
                Accessible.name: "Previous month"
                onClicked: root.stepViewMonth(-1)
            }

            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: BudgetController.formatMonthTitle(root.viewYear, root.viewMonth)
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 13.5
                font.weight: Font.Bold
            }

            AppButton {
                compact: true
                variant: "ghost"
                iconName: "chevron-right"
                Accessible.name: "Next month"
                onClicked: root.stepViewMonth(1)
            }
        }

        // Monday-first weekday headers
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 2
            rowSpacing: 2

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                delegate: Label {
                    required property string modelData
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    color: ThemeManager.textMutedColor
                }
            }

            Repeater {
                model: root.cells

                delegate: AbstractButton {
                    required property var modelData
                    readonly property bool isSelected: modelData.date === root.selectedDate
                    readonly property bool isToday: modelData.date === BudgetController.todayDateKey

                    Layout.fillWidth: true
                    implicitHeight: 32
                    onClicked: root.datePicked(modelData.date)

                    background: Rectangle {
                        radius: 8
                        color: isSelected
                               ? ThemeManager.accentColor
                               : (hovered ? ThemeManager.surfaceMutedColor : "transparent")
                        border.color: (!isSelected && isToday) ? ThemeManager.accentColor : "transparent"
                        border.width: (!isSelected && isToday) ? 1.5 : 0
                    }

                    contentItem: Label {
                        text: String(modelData.day)
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 12
                        font.family: "monospace"
                        font.weight: (isSelected || isToday) ? Font.Bold : Font.Normal
                        color: isSelected
                               ? ThemeManager.onAccentColor
                               : (modelData.inCurrentMonth ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor)
                        opacity: modelData.inCurrentMonth || isSelected ? 1.0 : 0.5
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Item { Layout.fillWidth: true }

            AppButton {
                compact: true
                variant: "ghost"
                text: "Jump to Today"
                onClicked: {
                    root.viewYear = BudgetController.yearOfDate(BudgetController.todayDateKey)
                    root.viewMonth = BudgetController.monthOfDate(BudgetController.todayDateKey)
                    root.datePicked(BudgetController.todayDateKey)
                }
            }
        }
    }
}
