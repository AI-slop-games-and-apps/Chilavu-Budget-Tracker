import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Dialog {
    id: root

    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(520, Overlay.overlay ? Overlay.overlay.width - 24 : 500)
    padding: 0

    property string activeTab: "limits" // "limits" | "appearance"
    property bool showingAbout: false
    property string feedbackMessage: ""
    property bool confirmClear: false

    readonly property var paletteOptions: [
        { id: "cobalt", label: "Cobalt Blue", swatch: "#2563EB" },
        { id: "teal", label: "Deep Teal", swatch: "#0F766E" },
        { id: "sage", label: "Pine Sage", swatch: "#147A39" },
        { id: "indigo", label: "Slate Indigo", swatch: "#4F46E5" }
    ]

    readonly property var currencyOptions: [
        { code: "AED", label: "AED" },
        { code: "USD", label: "USD ($)" },
        { code: "EUR", label: "EUR (€)" },
        { code: "GBP", label: "GBP (£)" },
        { code: "INR", label: "INR (₹)" }
    ]

    onOpened: {
        showingAbout = false
        feedbackMessage = ""
        confirmClear = false
        dailyInput.text = String(BudgetController.dailyLimit)
        weeklyInput.text = String(BudgetController.weeklyLimit)
        monthlyInput.text = String(BudgetController.monthlyLimit)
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
        implicitHeight: Math.min(settingsCol.implicitHeight + 36, root.Overlay.overlay ? root.Overlay.overlay.height - 40 : 660)
        contentHeight: settingsCol.implicitHeight + 36
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: settingsCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 14

            // Header bar
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                AppButton {
                    visible: root.showingAbout
                    compact: true
                    variant: "ghost"
                    iconName: "back"
                    text: "Back"
                    onClicked: root.showingAbout = false
                }

                Label {
                    Layout.fillWidth: true
                    text: root.showingAbout ? "About Chilavu Budget Tracker" : "Settings"
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 17
                    font.weight: Font.Bold
                }

                AppButton {
                    compact: true
                    variant: "ghost"
                    iconName: "close"
                    Accessible.name: "Close settings"
                    onClicked: root.close()
                }
            }

            // Tab switcher (hidden when in About sub-view)
            Rectangle {
                visible: !root.showingAbout
                Layout.fillWidth: true
                implicitHeight: 40
                radius: 10
                color: ThemeManager.surfaceSubtleColor
                border.color: ThemeManager.borderColor
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4

                    Repeater {
                        model: [
                            { id: "limits", label: "Limits & Data" },
                            { id: "appearance", label: "Appearance" }
                        ]

                        delegate: AbstractButton {
                            required property var modelData
                            readonly property bool isSel: root.activeTab === modelData.id
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.activeTab = modelData.id

                            background: Rectangle {
                                radius: 7
                                color: isSel ? ThemeManager.accentColor : "transparent"
                            }

                            contentItem: Label {
                                text: modelData.label
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }

            // TAB 1: Limits & Data
            ColumnLayout {
                visible: !root.showingAbout && root.activeTab === "limits"
                Layout.fillWidth: true
                spacing: 12

                GridLayout {
                    Layout.fillWidth: true
                    columns: width < 380 ? 1 : 3
                    columnSpacing: 10
                    rowSpacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Label { text: "Daily Limit"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textSecondaryColor }
                        TextField {
                            id: dailyInput
                            Layout.fillWidth: true
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 9
                                color: ThemeManager.surfaceSubtleColor
                                border.color: dailyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Label { text: "Weekly Limit"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textSecondaryColor }
                        TextField {
                            id: weeklyInput
                            Layout.fillWidth: true
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 9
                                color: ThemeManager.surfaceSubtleColor
                                border.color: weeklyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Label { text: "Monthly Limit"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textSecondaryColor }
                        TextField {
                            id: monthlyInput
                            Layout.fillWidth: true
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.family: "monospace"
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 9
                                color: ThemeManager.surfaceSubtleColor
                                border.color: monthlyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                            }
                        }
                    }
                }

                AppButton {
                    Layout.fillWidth: true
                    variant: "primary"
                    text: "Save Spending Limits"
                    onClicked: {
                        var d = parseFloat(dailyInput.text)
                        var w = parseFloat(weeklyInput.text)
                        var m = parseFloat(monthlyInput.text)
                        if (BudgetController.updateLimits(d, w, m)) {
                            root.feedbackMessage = "Spending limits updated."
                        } else {
                            root.feedbackMessage = "Please enter valid positive numbers for all three limits."
                        }
                    }
                }

                // Currency selector
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Label {
                        text: "Display Currency"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textSecondaryColor
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: root.currencyOptions

                            delegate: AbstractButton {
                                required property var modelData
                                readonly property bool isSel: BudgetController.currency === modelData.code
                                implicitHeight: 34
                                implicitWidth: curLbl.implicitWidth + 20
                                onClicked: BudgetController.currency = modelData.code

                                background: Rectangle {
                                    radius: 8
                                    color: isSel ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                    border.color: isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: 1
                                }

                                contentItem: Label {
                                    id: curLbl
                                    text: modelData.label
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: isSel ? ThemeManager.onAccentColor : ThemeManager.textPrimaryColor
                                }
                            }
                        }
                    }
                }

                // Local data actions
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: ThemeManager.borderColor
                }

                Label {
                    text: "Local Data (" + BudgetController.totalExpenseCount + " entries stored on device)"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: ThemeManager.textSecondaryColor
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    AppButton {
                        compact: true
                        iconName: "download"
                        text: "Export CSV"
                        onClicked: {
                            var savedPath = BudgetController.exportCsv()
                            if (savedPath.length > 0) {
                                root.feedbackMessage = "Saved CSV to: " + savedPath
                            } else {
                                root.feedbackMessage = "Could not write CSV file on this device."
                            }
                        }
                    }

                    AppButton {
                        compact: true
                        iconName: "refresh"
                        text: "Restore Sample Data"
                        onClicked: {
                            BudgetController.restoreSampleData()
                            root.confirmClear = false
                            root.feedbackMessage = "Sample expenses restored."
                        }
                    }

                    AppButton {
                        compact: true
                        variant: root.confirmClear ? "danger" : "secondary"
                        iconName: "trash"
                        text: root.confirmClear ? "Confirm Clear All" : "Clear All"
                        onClicked: {
                            if (!root.confirmClear) {
                                root.confirmClear = true
                                root.feedbackMessage = "Tap 'Confirm Clear All' again to permanently remove all expenses."
                            } else {
                                BudgetController.resetAllExpenses()
                                root.confirmClear = false
                                root.feedbackMessage = "All expenses cleared."
                            }
                        }
                    }
                }

                Label {
                    visible: root.feedbackMessage.length > 0
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: root.feedbackMessage
                    color: ThemeManager.accentColor
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            // TAB 2: Appearance (strict THEMING.md parity)
            ColumnLayout {
                visible: !root.showingAbout && root.activeTab === "appearance"
                Layout.fillWidth: true
                spacing: 14

                // Theme mode (3-way)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Label {
                        text: "Theme"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: [
                                { id: "system", label: "System" },
                                { id: "light", label: "Light" },
                                { id: "dark", label: "Dark" }
                            ]

                            delegate: AbstractButton {
                                required property var modelData
                                readonly property bool isSel: ThemeManager.themeMode === modelData.id
                                Layout.fillWidth: true
                                implicitHeight: 38
                                onClicked: ThemeManager.themeMode = modelData.id

                                background: Rectangle {
                                    radius: 9
                                    color: isSel ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                    border.color: isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: 1
                                }

                                contentItem: Label {
                                    text: modelData.label
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: isSel ? ThemeManager.onAccentColor : ThemeManager.textPrimaryColor
                                }
                            }
                        }
                    }
                }

                // Accent Color (System accent + 2x2 grid)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        text: "Accent Color"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

                    AbstractButton {
                        id: sysAccentBtn
                        padding: 0
                        Layout.fillWidth: true
                        implicitHeight: 40
                        readonly property bool isSel: ThemeManager.accentId === "system"
                        onClicked: ThemeManager.accentId = "system"

                        background: Rectangle {
                            radius: 10
                            color: sysAccentBtn.isSel ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                            border.color: sysAccentBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                            border.width: sysAccentBtn.isSel ? 2 : 1
                        }

                        contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12

                                Label {
                                    Layout.fillWidth: true
                                    text: "System accent"
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: ThemeManager.textPrimaryColor
                                }

                                AppIcon {
                                    visible: ThemeManager.accentId === "system"
                                    iconName: "check"
                                    color: ThemeManager.accentColor
                                    width: 16
                                    height: 16
                                }
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        Repeater {
                            model: root.paletteOptions

                            delegate: AbstractButton {
                                required property var modelData
                                readonly property bool isSel: ThemeManager.accentId === modelData.id
                                padding: 0
                                Layout.fillWidth: true
                                implicitHeight: 42
                                onClicked: ThemeManager.accentId = modelData.id

                                background: Rectangle {
                                    radius: 10
                                    color: isSel ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: isSel ? 2 : 1
                                }

                                contentItem: Item {
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 8

                                        Rectangle {
                                            width: 16
                                            height: 16
                                            radius: 8
                                            color: modelData.swatch
                                        }

                                        Label {
                                            Layout.fillWidth: true
                                            text: modelData.label
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            color: ThemeManager.textPrimaryColor
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Qt 6 Desktop Interface Style section (per THEMING.md Section 4)
                ColumnLayout {
                    visible: ThemeManager.desktopEnvironment !== "android"
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle { Layout.fillWidth: true; height: 1; color: ThemeManager.borderColor }

                    Label {
                        text: "Interface Style (Qt 6)"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

                    Label {
                        text: "Desktop: " + ThemeManager.desktopEnvironment + " · Active style: " + ThemeManager.activeStyle
                        font.pixelSize: 12
                        color: ThemeManager.textMutedColor
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Label {
                            Layout.fillWidth: true
                            text: "Force Material Theme"
                            font.pixelSize: 13
                            color: ThemeManager.textPrimaryColor
                        }

                        AppSwitch {
                            checked: ThemeManager.forceMaterial
                            onToggled: ThemeManager.forceMaterial = checked
                        }
                    }

                    Flow {
                        visible: !ThemeManager.forceMaterial
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: {
                                var list = ["auto"]
                                var styles = ThemeManager.availableStyles
                                for (var i = 0; i < styles.length; ++i) {
                                    list.push(styles[i])
                                }
                                return list
                            }

                            delegate: AbstractButton {
                                required property string modelData
                                readonly property bool isSel: ThemeManager.styleOverride === modelData
                                implicitHeight: 32
                                implicitWidth: stLbl.implicitWidth + 18
                                onClicked: ThemeManager.styleOverride = modelData

                                background: Rectangle {
                                    radius: 8
                                    color: isSel ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                    border.color: isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: 1
                                }

                                contentItem: Label {
                                    id: stLbl
                                    text: modelData === "auto" ? "Auto" : modelData
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: isSel ? ThemeManager.onAccentColor : ThemeManager.textPrimaryColor
                                }
                            }
                        }
                    }

                    Label {
                        visible: ThemeManager.restartRequired
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: "Restart Chilavu Budget Tracker to apply the new Qt Quick Controls style."
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: ThemeManager.warningColor
                    }
                }
            }

            // ABOUT SUB-VIEW
            ColumnLayout {
                visible: root.showingAbout
                Layout.fillWidth: true
                spacing: 12

                RowLayout {
                    spacing: 12

                    Rectangle {
                        width: 44
                        height: 44
                        radius: 12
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
                        spacing: 2
                        Label {
                            text: "Chilavu Budget Tracker"
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            color: ThemeManager.textPrimaryColor
                        }
                        Label {
                            text: "Version 1.0.0 · Qt 6 Native (" + ThemeManager.desktopEnvironment + ")"
                            font.pixelSize: 12
                            color: ThemeManager.textMutedColor
                        }
                    }
                }

                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    font.pixelSize: 13
                    color: ThemeManager.textSecondaryColor
                    text: "Chilavu Budget Tracker is an offline-first personal expense tracker with daily, weekly, and monthly spending limits, category filtering, interactive weekly bar charts, month tables, and multi-line spending trend analysis."
                }

                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    font.pixelSize: 13
                    color: ThemeManager.textMutedColor
                    text: "Privacy: All expenses and spending limits are stored locally on your device. No accounts, telemetry, or cloud uploads."
                }

                Label {
                    Layout.fillWidth: true
                    font.pixelSize: 12
                    color: ThemeManager.textMutedColor
                    text: "License: Apache License 2.0"
                }
            }

            // Footer link to About sub-view (per building.md Navigation Hygiene)
            Rectangle {
                visible: !root.showingAbout
                Layout.fillWidth: true
                height: 1
                color: ThemeManager.borderColor
            }

            AppButton {
                visible: !root.showingAbout
                Layout.fillWidth: true
                variant: "ghost"
                text: "About Chilavu Budget Tracker"
                onClicked: root.showingAbout = true
            }
        }
    }
}
