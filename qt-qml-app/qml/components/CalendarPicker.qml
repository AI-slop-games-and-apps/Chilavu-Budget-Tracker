import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

// Material Design 3 Inline Date Picker Card
Rectangle {
    id: root

    property string selectedDate: BudgetController.todayDateKey
    property int viewYear: BudgetController.yearOfDate(selectedDate)
    property int viewMonth: BudgetController.monthOfDate(selectedDate)

    signal datePicked(string dateKey)

    radius: 20
    color: ThemeManager.surfaceSubtleColor
    border.color: ThemeManager.borderColor
    border.width: 1
    implicitHeight: calCol.implicitHeight + 28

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
        anchors.margins: 14
        spacing: 10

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
                font.pixelSize: 14
                font.weight: Font.DemiBold
                font.letterSpacing: 0.1
            }

            AppButton {
                compact: true
                variant: "ghost"
                iconName: "chevron-right"
                Accessible.name: "Next month"
                onClicked: root.stepViewMonth(1)
            }
        }

        // Monday-first weekday headers + circular Material 3 day buttons
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 2
            rowSpacing: 4

            Repeater {
                model: ["M", "T", "W", "T", "F", "S", "S"]
                delegate: Label {
                    required property string modelData
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: ThemeManager.textMutedColor
                }
            }

            Repeater {
                model: root.cells

                delegate: Item {
                    id: cellWrap
                    required property var modelData
                    readonly property bool isSelected: modelData.date === root.selectedDate
                    readonly property bool isToday: modelData.date === BudgetController.todayDateKey

                    Layout.fillWidth: true
                    implicitHeight: 36

                    AbstractButton {
                        id: dayBtn
                        width: 36
                        height: 36
                        anchors.centerIn: parent
                        padding: 0
                        onClicked: root.datePicked(cellWrap.modelData.date)

                        background: Rectangle {
                            radius: 18
                            color: cellWrap.isSelected
                                   ? ThemeManager.accentColor
                                   : (dayBtn.down ? ThemeManager.surfaceMutedColor
                                                  : (dayBtn.hovered ? ThemeManager.accentTonalColor : "transparent"))
                            border.color: (!cellWrap.isSelected && cellWrap.isToday) ? ThemeManager.accentColor : "transparent"
                            border.width: (!cellWrap.isSelected && cellWrap.isToday) ? 1 : 0

                            Behavior on color {
                                ColorAnimation { duration: 110 }
                            }
                        }

                        contentItem: Label {
                            text: String(cellWrap.modelData.day)
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 13
                            font.weight: (cellWrap.isSelected || cellWrap.isToday) ? Font.DemiBold : Font.Normal
                            color: cellWrap.isSelected
                                   ? ThemeManager.onAccentColor
                                   : (cellWrap.isToday
                                      ? ThemeManager.accentColor
                                      : (cellWrap.modelData.inCurrentMonth ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor))
                            opacity: cellWrap.modelData.inCurrentMonth || cellWrap.isSelected ? 1.0 : 0.45
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Item { Layout.fillWidth: true }

            AppButton {
                compact: true
                variant: "tonal"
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
