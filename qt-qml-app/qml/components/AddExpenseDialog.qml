import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Dialog {
    id: root

    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(460, Overlay.overlay ? Overlay.overlay.width - 24 : 440)
    padding: 0

    property string selectedDate: BudgetController.todayDateKey
    property string selectedCategory: "food"
    property string rawAmount: ""
    property bool showCalendar: false
    property bool showSuggestions: false
    property string errorText: ""

    function openForDate(dateKey) {
        selectedDate = (dateKey && dateKey.length > 0) ? dateKey : BudgetController.todayDateKey
        selectedCategory = "food"
        rawAmount = ""
        nameField.text = ""
        showCalendar = false
        showSuggestions = false
        errorText = ""
        open()
    }

    readonly property var suggestions: BudgetController.suggestionsFor(nameField.text, root.selectedCategory)
    readonly property real parsedAmount: BudgetController.parseKeypadAmount(root.rawAmount)

    background: Rectangle {
        radius: 18
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
    }

    Overlay.modal: Rectangle {
        color: Qt.rgba(0, 0, 0, 0.52)
    }

    contentItem: Flickable {
        clip: true
        contentWidth: width
        implicitHeight: Math.min(addCol.implicitHeight + 36, root.Overlay.overlay ? root.Overlay.overlay.height - 40 : 680)
        contentHeight: addCol.implicitHeight + 36
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: addCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 12

            // Header
            RowLayout {
                Layout.fillWidth: true

                Label {
                    Layout.fillWidth: true
                    text: "Add Expense"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 17
                    font.weight: Font.Bold
                }

                AppButton {
                    compact: true
                    variant: "ghost"
                    iconName: "close"
                    Accessible.name: "Close"
                    onClicked: root.close()
                }
            }

            // 1. TOP: Date field auto-filled with today's date + clean calendar picker on click
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Label {
                    text: "Date"
                    color: ThemeManager.textSecondaryColor
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                AbstractButton {
                    id: dateFieldBtn
                    padding: 0
                    Layout.fillWidth: true
                    implicitHeight: 42
                    onClicked: root.showCalendar = !root.showCalendar

                    background: Rectangle {
                        radius: 10
                        color: dateFieldBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                        border.color: root.showCalendar ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: root.showCalendar ? 2 : 1
                    }

                    contentItem: Item {
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8

                            AppIcon {
                                iconName: "calendar"
                                color: ThemeManager.accentColor
                                width: 17
                                height: 17
                            }

                            Label {
                                Layout.fillWidth: true
                                text: BudgetController.formatDateLabel(root.selectedDate) +
                                      (root.selectedDate === BudgetController.todayDateKey ? " · Today" : "")
                                color: ThemeManager.textPrimaryColor
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }

                            AppIcon {
                                iconName: "chevron-down"
                                color: ThemeManager.textMutedColor
                                width: 16
                                height: 16
                            }
                        }
                    }
                }

                CalendarPicker {
                    visible: root.showCalendar
                    Layout.fillWidth: true
                    selectedDate: root.selectedDate
                    onDatePicked: function(dateKey) {
                        root.selectedDate = dateKey
                        root.showCalendar = false
                    }
                }
            }

            // 2. MIDDLE: Category + Expense Name field with live suggestions
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: [
                            { id: "food", label: "Food" },
                            { id: "travel", label: "Travel" },
                            { id: "others", label: "Others" }
                        ]

                        delegate: AbstractButton {
                            id: catPickBtn
                            required property var modelData
                            readonly property bool isSel: root.selectedCategory === modelData.id

                            padding: 0
                            Layout.fillWidth: true
                            implicitHeight: 36
                            onClicked: root.selectedCategory = modelData.id

                            background: Rectangle {
                                radius: 9
                                color: catPickBtn.isSel ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                border.color: catPickBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                border.width: 1
                            }

                            contentItem: Label {
                                text: catPickBtn.modelData.label
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.pixelSize: 13
                                font.weight: catPickBtn.isSel ? Font.DemiBold : Font.Medium
                                color: catPickBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Label {
                        text: "Expense Name"
                        color: ThemeManager.textSecondaryColor
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    TextField {
                        id: nameField
                        Layout.fillWidth: true
                        implicitHeight: 42
                        leftPadding: 12
                        rightPadding: 12
                        verticalAlignment: TextInput.AlignVCenter
                        placeholderText: "e.g., Food, Travel, Coffee, Metro Card..."
                        color: ThemeManager.textPrimaryColor
                        placeholderTextColor: ThemeManager.textMutedColor
                        font.pixelSize: 14
                        onActiveFocusChanged: {
                            if (activeFocus) root.showSuggestions = true
                        }
                        onTextEdited: {
                            root.showSuggestions = true
                            root.selectedCategory = BudgetController.inferCategory(text, root.selectedCategory)
                        }
                        background: Rectangle {
                            radius: 10
                            color: ThemeManager.surfaceSubtleColor
                            border.color: nameField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: nameField.activeFocus ? 2 : 1
                        }
                    }

                    // Live Suggestions list
                    Rectangle {
                        visible: root.showSuggestions && root.suggestions.length > 0
                        Layout.fillWidth: true
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: sugFlow.implicitHeight + 12

                        Flow {
                            id: sugFlow
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 6

                            Repeater {
                                model: root.suggestions

                                delegate: AbstractButton {
                                    id: sugBtn
                                    required property var modelData
                                    padding: 0
                                    implicitHeight: 30
                                    implicitWidth: sugRow.implicitWidth + 16
                                    onClicked: {
                                        nameField.text = modelData.label
                                        root.selectedCategory = modelData.category
                                        root.showSuggestions = false
                                    }

                                    background: Rectangle {
                                        radius: 7
                                        color: sugBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceColor
                                        border.color: ThemeManager.borderColor
                                        border.width: 1
                                    }

                                    contentItem: Item {
                                        RowLayout {
                                            id: sugRow
                                            anchors.centerIn: parent
                                            spacing: 5

                                            Label {
                                                text: sugBtn.modelData.label
                                                font.pixelSize: 12
                                                font.weight: Font.Medium
                                                color: ThemeManager.textPrimaryColor
                                            }

                                            Label {
                                                visible: sugBtn.modelData.source !== "category"
                                                text: "· " + sugBtn.modelData.categoryLabel
                                                font.pixelSize: 11
                                                color: ThemeManager.textMutedColor
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 3. BOTTOM: Amount readout + Built-in Numeric Keypad
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 54
                    radius: 12
                    color: ThemeManager.surfaceSubtleColor
                    border.color: ThemeManager.borderStrongColor
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14

                        Label {
                            text: "Amount"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: ThemeManager.textMutedColor
                        }

                        Item { Layout.fillWidth: true }

                        Label {
                            text: BudgetController.currency + " " + (root.rawAmount.length > 0 ? root.rawAmount : "0.00")
                            font.pixelSize: 22
                            font.weight: Font.Bold
                            font.family: "monospace"
                            color: root.rawAmount.length > 0 ? ThemeManager.textPrimaryColor : ThemeManager.textMutedColor
                        }
                    }
                }

                NumericKeypad {
                    Layout.fillWidth: true
                    onKeyPressed: function(key) {
                        root.rawAmount = BudgetController.applyKeypadKey(root.rawAmount, key)
                        root.errorText = ""
                    }
                }
            }

            Label {
                visible: root.errorText.length > 0
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: root.errorText
                color: ThemeManager.dangerColor
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                AppButton {
                    Layout.fillWidth: true
                    variant: "secondary"
                    text: "Cancel"
                    onClicked: root.close()
                }

                AppButton {
                    Layout.fillWidth: true
                    variant: "primary"
                    text: "Save Expense"
                    onClicked: {
                        var trimmed = nameField.text.trim()
                        if (trimmed.length === 0) {
                            root.errorText = "Enter an expense name (or pick Food, Travel, or Others)."
                            return
                        }
                        if (root.parsedAmount <= 0) {
                            root.errorText = "Enter an amount greater than zero using the keypad."
                            return
                        }
                        if (BudgetController.addExpense(trimmed, root.selectedCategory, root.parsedAmount, root.selectedDate)) {
                            root.close()
                        }
                    }
                }
            }
        }
    }
}
