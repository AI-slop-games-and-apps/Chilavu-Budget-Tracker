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
    property string exportFormat: "xlsx" // "xlsx" | "csv"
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

            // Web-style Tab switcher (hidden when in About sub-view)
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
                            { id: "limits", label: "Spending Limits" },
                            { id: "appearance", label: "Appearance" }
                        ]

                        delegate: AbstractButton {
                            id: tabSegBtn
                            required property var modelData
                            readonly property bool isSel: root.activeTab === modelData.id
                            padding: 0
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.activeTab = modelData.id

                            background: Rectangle {
                                radius: 7
                                color: tabSegBtn.isSel ? ThemeManager.accentColor : "transparent"
                            }

                            contentItem: Label {
                                text: tabSegBtn.modelData.label
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: tabSegBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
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
                            implicitHeight: 40
                            leftPadding: 10
                            rightPadding: 10
                            verticalAlignment: TextInput.AlignVCenter
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.family: "monospace"
                            font.pixelSize: 14
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 9
                                color: ThemeManager.surfaceSubtleColor
                                border.color: dailyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: dailyInput.activeFocus ? 2 : 1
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
                            implicitHeight: 40
                            leftPadding: 10
                            rightPadding: 10
                            verticalAlignment: TextInput.AlignVCenter
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.family: "monospace"
                            font.pixelSize: 14
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 9
                                color: ThemeManager.surfaceSubtleColor
                                border.color: weeklyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: weeklyInput.activeFocus ? 2 : 1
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
                            implicitHeight: 40
                            leftPadding: 10
                            rightPadding: 10
                            verticalAlignment: TextInput.AlignVCenter
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.family: "monospace"
                            font.pixelSize: 14
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 9
                                color: ThemeManager.surfaceSubtleColor
                                border.color: monthlyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: monthlyInput.activeFocus ? 2 : 1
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
                                id: curBtn
                                required property var modelData
                                readonly property bool isSel: BudgetController.currency === modelData.code
                                padding: 0
                                implicitHeight: 34
                                implicitWidth: curLbl.implicitWidth + 20
                                onClicked: BudgetController.currency = modelData.code

                                background: Rectangle {
                                    radius: 8
                                    color: curBtn.isSel ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                    border.color: curBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: 1
                                }

                                contentItem: Label {
                                    id: curLbl
                                    text: curBtn.modelData.label
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: curBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textPrimaryColor
                                }
                            }
                        }
                    }
                }

                // Local data actions + Export format choice (Excel / CSV)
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

                // Web-style segmented Export Format Chooser: Excel (.xlsx) vs CSV (.csv)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        text: "Format"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: ThemeManager.textSecondaryColor
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 38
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
                                    { id: "xlsx", label: "Excel (.xlsx)" },
                                    { id: "csv", label: "CSV (.csv)" }
                                ]

                                delegate: AbstractButton {
                                    id: fmtBtn
                                    required property var modelData
                                    readonly property bool isSel: root.exportFormat === modelData.id
                                    padding: 0
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    onClicked: root.exportFormat = modelData.id

                                    background: Rectangle {
                                        radius: 7
                                        color: fmtBtn.isSel ? ThemeManager.accentColor : "transparent"
                                    }

                                    contentItem: Label {
                                        text: fmtBtn.modelData.label
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        color: fmtBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                    }
                                }
                            }
                        }
                    }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    AppButton {
                        compact: true
                        variant: "secondary"
                        iconName: "download"
                        text: root.exportFormat === "xlsx" ? "Export Excel (.xlsx)" : "Export CSV (.csv)"
                        onClicked: {
                            var savedPath = root.exportFormat === "xlsx"
                                            ? BudgetController.exportXlsx()
                                            : BudgetController.exportCsv()
                            var fmtLabel = root.exportFormat === "xlsx" ? "Excel (.xlsx)" : "CSV (.csv)"
                            if (savedPath.length > 0) {
                                root.feedbackMessage = "Saved " + fmtLabel + " to: " + savedPath
                            } else {
                                root.feedbackMessage = "Could not write " + fmtLabel + " file on this device."
                            }
                        }
                    }

                    AppButton {
                        compact: true
                        variant: "secondary"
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

                // Theme mode (3-way Web segmented bar)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Label {
                        text: "Theme"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

                    Rectangle {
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
                                    { id: "system", label: "System" },
                                    { id: "light", label: "Light" },
                                    { id: "dark", label: "Dark" }
                                ]

                                delegate: AbstractButton {
                                    id: modeBtn
                                    required property var modelData
                                    readonly property bool isSel: ThemeManager.themeMode === modelData.id
                                    padding: 0
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    onClicked: ThemeManager.themeMode = modelData.id

                                    background: Rectangle {
                                        radius: 7
                                        color: modeBtn.isSel ? ThemeManager.accentColor : "transparent"
                                    }

                                    contentItem: Label {
                                        text: modeBtn.modelData.label
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        color: modeBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                                    }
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
                                id: palBtn
                                required property var modelData
                                readonly property bool isSel: ThemeManager.accentId === modelData.id
                                padding: 0
                                Layout.fillWidth: true
                                implicitHeight: 42
                                onClicked: ThemeManager.accentId = modelData.id

                                background: Rectangle {
                                    radius: 10
                                    color: palBtn.isSel ? ThemeManager.accentTonalColor : ThemeManager.surfaceSubtleColor
                                    border.color: palBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: palBtn.isSel ? 2 : 1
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
                                            color: palBtn.modelData.swatch
                                        }

                                        Label {
                                            Layout.fillWidth: true
                                            text: palBtn.modelData.label
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            color: ThemeManager.textPrimaryColor
                                            elide: Text.ElideRight
                                        }

                                        AppIcon {
                                            visible: palBtn.isSel
                                            iconName: "check"
                                            color: ThemeManager.accentColor
                                            width: 15
                                            height: 15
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
                                id: stBtn
                                required property string modelData
                                readonly property bool isSel: ThemeManager.styleOverride === modelData
                                padding: 0
                                implicitHeight: 32
                                implicitWidth: stLbl.implicitWidth + 18
                                onClicked: ThemeManager.styleOverride = modelData

                                background: Rectangle {
                                    radius: 8
                                    color: stBtn.isSel ? ThemeManager.accentColor : ThemeManager.surfaceSubtleColor
                                    border.color: stBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: 1
                                }

                                contentItem: Label {
                                    id: stLbl
                                    text: stBtn.modelData === "auto" ? "Auto" : stBtn.modelData
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                    color: stBtn.isSel ? ThemeManager.onAccentColor : ThemeManager.textPrimaryColor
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
                    text: "Chilavu Budget Tracker is an offline-first personal expense tracker with daily, weekly, and monthly spending limits, category filtering, interactive weekly bar charts, month tables, multi-line spending trend analysis, and Excel/CSV export."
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
