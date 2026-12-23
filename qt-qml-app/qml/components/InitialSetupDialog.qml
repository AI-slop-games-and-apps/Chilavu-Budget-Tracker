import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Dialog {
    id: root

    modal: true
    closePolicy: Popup.NoAutoClose
    anchors.centerIn: Overlay.overlay
    width: Math.min(460, Overlay.overlay ? Overlay.overlay.width - 28 : 430)
    padding: 0

    property string errorText: ""

    onOpened: {
        dailyField.text = String(BudgetController.dailyLimit)
        weeklyField.text = String(BudgetController.weeklyLimit)
        monthlyField.text = String(BudgetController.monthlyLimit)
        errorText = ""
    }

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
        implicitHeight: Math.min(setupCol.implicitHeight + 48, root.Overlay.overlay ? root.Overlay.overlay.height - 48 : 580)
        contentHeight: setupCol.implicitHeight + 48
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: setupCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 16

            RowLayout {
                spacing: 14

                Rectangle {
                    width: 44
                    height: 44
                    radius: 14
                    color: ThemeManager.accentColor

                    AppIcon {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        iconName: "logo"
                        color: ThemeManager.onAccentColor
                    }
                }

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true

                    Label {
                        text: "Welcome to Chilavu"
                        color: ThemeManager.textPrimaryColor
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                        font.letterSpacing: -0.2
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Label {
                        text: "Set your daily, weekly, and monthly spending limits. You can adjust them anytime in Settings."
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
                spacing: 6

                Label {
                    text: "Daily Spending Limit (" + BudgetController.currency + ")"
                    color: ThemeManager.textSecondaryColor
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.2
                }

                TextField {
                    id: dailyField
                    Layout.fillWidth: true
                    implicitHeight: 48
                    leftPadding: 14
                    rightPadding: 14
                    verticalAlignment: TextInput.AlignVCenter
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    color: ThemeManager.textPrimaryColor
                    placeholderTextColor: ThemeManager.textMutedColor
                    placeholderText: "150"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    background: Rectangle {
                        radius: 12
                        color: ThemeManager.surfaceSubtleColor
                        border.color: dailyField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: dailyField.activeFocus ? 2 : 1
                    }
                }
            }

            // Weekly limit
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Label {
                    text: "Weekly Spending Limit (" + BudgetController.currency + ")"
                    color: ThemeManager.textSecondaryColor
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.2
                }

                TextField {
                    id: weeklyField
                    Layout.fillWidth: true
                    implicitHeight: 48
                    leftPadding: 14
                    rightPadding: 14
                    verticalAlignment: TextInput.AlignVCenter
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    color: ThemeManager.textPrimaryColor
                    placeholderTextColor: ThemeManager.textMutedColor
                    placeholderText: "900"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    background: Rectangle {
                        radius: 12
                        color: ThemeManager.surfaceSubtleColor
                        border.color: weeklyField.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                        border.width: weeklyField.activeFocus ? 2 : 1
                    }
                }
            }

            // Monthly limit
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Label {
                    text: "Monthly Spending Limit (" + BudgetController.currency + ")"
                    color: ThemeManager.textSecondaryColor
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.2
                }

                TextField {
                    id: monthlyField
                    Layout.fillWidth: true
                    implicitHeight: 48
                    leftPadding: 14
                    rightPadding: 14
                    verticalAlignment: TextInput.AlignVCenter
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    color: ThemeManager.textPrimaryColor
                    placeholderTextColor: ThemeManager.textMutedColor
                    placeholderText: "3500"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    background: Rectangle {
                        radius: 12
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
                implicitHeight: 46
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
