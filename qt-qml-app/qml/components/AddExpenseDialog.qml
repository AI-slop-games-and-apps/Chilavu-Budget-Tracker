import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Dialog {
    id: root

    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(472, Overlay.overlay ? Overlay.overlay.width - 24 : 448)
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
        radius: 28
        color: ThemeManager.surfaceColor
        border.color: ThemeManager.borderColor
        border.width: 1
    }

    Overlay.modal: Rectangle {
        color: Qt.rgba(0, 0, 0, 0.48)
    }

    contentItem: Flickable {
        clip: true
        contentWidth: width
        implicitHeight: Math.min(addCol.implicitHeight + 48, root.Overlay.overlay ? root.Overlay.overlay.height - 36 : 700)
        contentHeight: addCol.implicitHeight + 48
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: addCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 14

            // Header
            RowLayout {
                Layout.fillWidth: true

                Label {
                    Layout.fillWidth: true
                    text: "Add Expense"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    font.letterSpacing: -0.2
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
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.2
                }

                AbstractButton {
                    id: dateFieldBtn
                    padding: 0
                    Layout.fillWidth: true
                    implicitHeight: 48
                    onClicked: root.showCalendar = !root.showCalendar

                    background: Rectangle {
                        radius: 12
                        color: dateFieldBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor
                        border.color: root.showCalendar ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: root.showCalendar ? 2 : 1
                    }

                    contentItem: Item {
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 10

                            AppIcon {
                                iconName: "calendar"
                                color: ThemeManager.accentColor
                                width: 18
                                height: 18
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
                                width: 17
                                height: 17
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

            // 2. MIDDLE: Material 3 Segmented Category + Expense Name field with Filter Chip suggestions
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10

                // Material 3 Outlined Segmented Button for Food / Travel / Others
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: 20
                    color: ThemeManager.surfaceColor
                    border.color: ThemeManager.borderStrongColor
                    border.width: 1
                    clip: true

                    RowLayout {
                        anchors.fill: parent
                        spacing: 0

                        Repeater {
                            model: [
                                { id: "food", label: "Food" },
                                { id: "travel", label: "Travel" },
                                { id: "others", label: "Others" }
                            ]

                            delegate: Item {
                                required property var modelData
                                required property int index
                                readonly property bool isSel: root.selectedCategory === modelData.id

                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    visible: index > 0
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    width: 1
                                    color: ThemeManager.borderStrongColor
                                    z: 2
                                }

                                AbstractButton {
                                    id: catSegBtn
                                    anchors.fill: parent
                                    padding: 0
                                    onClicked: root.selectedCategory = modelData.id

                                    background: Rectangle {
                                        color: isSel
                                               ? ThemeManager.accentTonalColor
                                               : (catSegBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                                    }

                                    contentItem: Item {
                                        RowLayout {
                                            anchors.centerIn: parent
                                            spacing: 5

                                            AppIcon {
                                                visible: isSel
                                                width: 14
                                                height: 14
                                                iconName: "check"
                                                color: ThemeManager.accentColor
                                            }

                                            Label {
                                                text: modelData.label
                                                font.pixelSize: 13
                                                font.weight: isSel ? Font.DemiBold : Font.Medium
                                                color: isSel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Label {
                        text: "Expense Name"
                        color: ThemeManager.textSecondaryColor
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.2
                    }

                    TextField {
                        id: nameField
                        Layout.fillWidth: true
                        implicitHeight: 48
                        leftPadding: 14
                        rightPadding: 14
                        verticalAlignment: TextInput.AlignVCenter
                        placeholderText: "e.g., Food, Travel, Coffee, Metro Card..."
                        color: ThemeManager.textPrimaryColor
                        placeholderTextColor: ThemeManager.textMutedColor
                        font.pixelSize: 15
                        onActiveFocusChanged: {
                            if (activeFocus) root.showSuggestions = true
                        }
                        onTextEdited: {
                            root.showSuggestions = true
                            root.selectedCategory = BudgetController.inferCategory(text, root.selectedCategory)
                        }
                        background: Rectangle {
                            radius: 12
                            color: ThemeManager.surfaceSubtleColor
                            border.color: nameField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            border.width: nameField.activeFocus ? 2 : 1
                        }
                    }

                    // Live Suggestions as Material 3 Filter Chips
                    Rectangle {
                        visible: root.showSuggestions && root.suggestions.length > 0
                        Layout.fillWidth: true
                        radius: 14
                        color: ThemeManager.surfaceSubtleColor
                        border.color: ThemeManager.borderColor
                        border.width: 1
                        implicitHeight: sugFlow.implicitHeight + 16

                        Flow {
                            id: sugFlow
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Repeater {
                                model: root.suggestions

                                delegate: AbstractButton {
                                    id: sugBtn
                                    required property var modelData
                                    padding: 0
                                    implicitHeight: 32
                                    implicitWidth: sugRow.implicitWidth + 20
                                    onClicked: {
                                        nameField.text = modelData.label
                                        root.selectedCategory = modelData.category
                                        root.showSuggestions = false
                                    }

                                    background: Rectangle {
                                        radius: 8
                                        color: sugBtn.hovered ? ThemeManager.accentTonalColor : ThemeManager.surfaceColor
                                        border.color: sugBtn.hovered ? ThemeManager.accentBorderColor : ThemeManager.borderColor
                                        border.width: 1
                                    }

                                    contentItem: Item {
                                        RowLayout {
                                            id: sugRow
                                            anchors.centerIn: parent
                                            spacing: 5

                                            Label {
                                                text: modelData.label
                                                font.pixelSize: 12
                                                font.weight: Font.Medium
                                                color: ThemeManager.textPrimaryColor
                                            }

                                            Label {
                                                visible: modelData.source !== "category"
                                                text: "· " + modelData.categoryLabel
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

            // 3. BOTTOM: Elevated Material Tonal Amount Readout + Stadium Numeric Keypad
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 58
                    radius: 16
                    color: ThemeManager.accentTonalColor
                    border.color: ThemeManager.accentBorderColor
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16

                        Label {
                            text: "Amount"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: ThemeManager.accentColor
                        }

                        Item { Layout.fillWidth: true }

                        Label {
                            text: BudgetController.currency + " " + (root.rawAmount.length > 0 ? root.rawAmount : "0.00")
                            font.pixelSize: 24
                            font.weight: Font.Bold
                            font.letterSpacing: -0.3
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
                spacing: 10

                AppButton {
                    Layout.fillWidth: true
                    implicitHeight: 44
                    variant: "secondary"
                    text: "Cancel"
                    onClicked: root.close()
                }

                AppButton {
                    Layout.fillWidth: true
                    implicitHeight: 44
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
