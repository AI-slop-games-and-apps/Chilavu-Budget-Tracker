import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Dialog {
    id: root

    modal: true
    closePolicy: Popup.NoAutoClose
    anchors.centerIn: Overlay.overlay
    width: Math.min(440, Overlay.overlay ? Overlay.overlay.width - 28 : 420)
    padding: 0

    property string errorText: ""

    onOpened: {
        dailyField.text = String(BudgetController.dailyLimit)
        weeklyField.text = String(BudgetController.weeklyLimit)
        monthlyField.text = String(BudgetController.monthlyLimit)
        errorText = ""
    }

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
        implicitHeight: Math.min(setupCol.implicitHeight + 40, root.Overlay.overlay ? root.Overlay.overlay.height - 48 : 560)
        contentHeight: setupCol.implicitHeight + 40
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: setupCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 20
            spacing: 14

            RowLayout {
                spacing: 10

                Rectangle {
                    width: 34
                    height: 34
                    radius: 9
                    color: ThemeManager.accentColor

                    AppIcon {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        iconName: "logo"
                        color: ThemeManager.onAccentColor
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Label {
                        text: "Set Your Spending Limits"
                        color: ThemeManager.textPrimaryColor
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Label {
                        text: "Configure daily, weekly, and monthly targets to track spending on your charts. You can adjust these anytime in Settings."
                        color: ThemeManager.textSecondaryColor
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // Daily limit
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Label {
                    text: "Daily Spending Limit (" + BudgetController.currency + ")"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                TextField {
                    id: dailyField
                    Layout.fillWidth: true
                    implicitHeight: 42
                    leftPadding: 12
                    rightPadding: 12
                    verticalAlignment: TextInput.AlignVCenter
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    color: ThemeManager.textPrimaryColor
                    placeholderText: "150"
                    font.family: "monospace"
                    font.pixelSize: 15
                    background: Rectangle {
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: dailyField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: dailyField.activeFocus ? 2 : 1
                    }
                }
            }

            // Weekly limit
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Label {
                    text: "Weekly Spending Limit (" + BudgetController.currency + ")"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                TextField {
                    id: weeklyField
                    Layout.fillWidth: true
                    implicitHeight: 42
                    leftPadding: 12
                    rightPadding: 12
                    verticalAlignment: TextInput.AlignVCenter
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    color: ThemeManager.textPrimaryColor
                    placeholderText: "900"
                    font.family: "monospace"
                    font.pixelSize: 15
                    background: Rectangle {
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: weeklyField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: weeklyField.activeFocus ? 2 : 1
                    }
                }
            }

            // Monthly limit
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Label {
                    text: "Monthly Spending Limit (" + BudgetController.currency + ")"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                TextField {
                    id: monthlyField
                    Layout.fillWidth: true
                    implicitHeight: 42
                    leftPadding: 12
                    rightPadding: 12
                    verticalAlignment: TextInput.AlignVCenter
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    color: ThemeManager.textPrimaryColor
                    placeholderText: "3500"
                    font.family: "monospace"
                    font.pixelSize: 15
                    background: Rectangle {
                        radius: 10
                        color: ThemeManager.surfaceSubtleColor
                        border.color: monthlyField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: monthlyField.activeFocus ? 2 : 1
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

            AppButton {
                Layout.fillWidth: true
                variant: "primary"
                text: "Save Limits & Start Tracking"
                onClicked: {
                    var d = parseFloat(dailyField.text)
                    var w = parseFloat(weeklyField.text)
                    var m = parseFloat(monthlyField.text)
                    if (!isFinite(d) || d <= 0 || !isFinite(w) || w <= 0 || !isFinite(m) || m <= 0) {
                        root.errorText = "Please enter positive numbers for daily, weekly, and monthly limits."
                        return
                    }
                    if (BudgetController.completeInitialSetup(d, w, m)) {
                        root.close()
                    }
                }
            }
        }
    }
}
