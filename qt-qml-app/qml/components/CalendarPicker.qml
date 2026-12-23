import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string selectedDate: BudgetController.todayDateKey
    signal datePicked(string dateKey)

    property int viewYear: BudgetController.yearOfDate(selectedDate)
    property int viewMonth: BudgetController.monthOfDate(selectedDate)

    onSelectedDateChanged: {
        if (selectedDate.length === 10) {
            viewYear = BudgetController.yearOfDate(selectedDate)
            viewMonth = BudgetController.monthOfDate(selectedDate)
        }
    }

    function stepMonth(delta) {
        var m = viewMonth + delta
        var y = viewYear
        if (m < 1) {
            m = 12
            y -= 1
        } else if (m > 12) {
            m = 1
            y += 1
        }
        viewYear = y
        viewMonth = m
    }

    radius: 14
    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderStrongColor
    border.width: 1
    implicitHeight: calCol.implicitHeight + 24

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
                Accessible.name: "Previous calendar month"
                onClicked: root.stepMonth(-1)
            }

            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: BudgetController.formatMonthTitle(root.viewYear, root.viewMonth)
                color: ThemeManager.textPrimaryColor
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            AppButton {
                compact: true
                variant: "ghost"
                iconName: "chevron-right"
                Accessible.name: "Next calendar month"
                onClicked: root.stepMonth(1)
            }
        }

        // Weekday headers
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 4
            rowSpacing: 4

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                delegate: Label {
                    required property string modelData
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: ThemeManager.textMutedColor
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }

            // 42 day cells (Web rounded-lg style)
            Repeater {
                model: BudgetController.calendarGrid(root.viewYear, root.viewMonth)

                delegate: AbstractButton {
                    id: dayCell
                    required property var modelData
                    readonly property bool isSel: modelData.date === root.selectedDate
                    readonly property bool isToday: modelData.date === BudgetController.todayDateKey

                    padding: 0
                    Layout.fillWidth: true
                    implicitHeight: 34
                    opacity: (modelData.inCurrentMonth || isSel) ? 1.0 : 0.45
                    onClicked: root.datePicked(modelData.date)

                    background: Rectangle {
                        radius: 8
                        color: dayCell.isSel
                               ? ThemeManager.accentColor
                               : (dayCell.isToday
                                  ? ThemeManager.accentTonalColor
                                  : (dayCell.hovered ? ThemeManager.surfaceMutedColor : "transparent"))
                    }

                    contentItem: Label {
                        text: String(dayCell.modelData.day)
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 12
                        font.family: "monospace"
                        font.weight: (dayCell.isSel || dayCell.isToday) ? Font.Bold : Font.Medium
                        color: dayCell.isSel
                               ? ThemeManager.onAccentColor
                               : (dayCell.isToday ? ThemeManager.accentColor : ThemeManager.textPrimaryColor)
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: ThemeManager.borderColor
        }

        RowLayout {
            Layout.fillWidth: true

            AppButton {
                compact: true
                variant: "ghost"
                text: "Jump to Today"
                onClicked: root.datePicked(BudgetController.todayDateKey)
            }

            Item { Layout.fillWidth: true }
        }
    }
}
