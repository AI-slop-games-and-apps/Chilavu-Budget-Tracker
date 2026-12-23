import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Dialog {
    id: root

    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(540, Overlay.overlay ? Overlay.overlay.width - 24 : 510)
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
        implicitHeight: Math.min(settingsCol.implicitHeight + 48, root.Overlay.overlay ? root.Overlay.overlay.height - 36 : 690)
        contentHeight: settingsCol.implicitHeight + 48
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: settingsCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 16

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
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    font.letterSpacing: -0.2
                }

                AppButton {
                    compact: true
                    variant: "ghost"
                    iconName: "close"
                    Accessible.name: "Close settings"
                    onClicked: root.close()
                }
            }

            // Material 3 Stadium Outlined Segmented Tab Switcher
            Rectangle {
                visible: !root.showingAbout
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
                            { id: "limits", label: "Limits & Data" },
                            { id: "appearance", label: "Appearance" }
                        ]

                        delegate: Item {
                            required property var modelData
                            required property int index
                            readonly property bool isSel: root.activeTab === modelData.id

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
                                id: tabSegBtn
                                anchors.fill: parent
                                padding: 0
                                onClicked: root.activeTab = modelData.id

                                background: Rectangle {
                                    color: isSel
                                           ? ThemeManager.accentTonalColor
                                           : (tabSegBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                                }

                                contentItem: Item {
                                    RowLayout {
                                        anchors.centerIn: parent
                                        spacing: 6

                                        AppIcon {
                                            visible: isSel
                                            width: 15
                                            height: 15
                                            iconName: "check"
                                            color: ThemeManager.accentColor
                                        }

                                        Label {
                                            text: modelData.label
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            color: isSel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // TAB 1: Limits & Data
            ColumnLayout {
                visible: !root.showingAbout && root.activeTab === "limits"
                Layout.fillWidth: true
                spacing: 14

                GridLayout {
                    Layout.fillWidth: true
                    columns: width < 380 ? 1 : 3
                    columnSpacing: 10
                    rowSpacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Label { text: "Daily Limit"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textSecondaryColor }
                        TextField {
                            id: dailyInput
                            Layout.fillWidth: true
                            implicitHeight: 46
                            leftPadding: 12
                            rightPadding: 12
                            verticalAlignment: TextInput.AlignVCenter
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.pixelSize: 15
                            font.weight: Font.Medium
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 12
                                color: ThemeManager.surfaceSubtleColor
                                border.color: dailyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: dailyInput.activeFocus ? 2 : 1
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Label { text: "Weekly Limit"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textSecondaryColor }
                        TextField {
                            id: weeklyInput
                            Layout.fillWidth: true
                            implicitHeight: 46
                            leftPadding: 12
                            rightPadding: 12
                            verticalAlignment: TextInput.AlignVCenter
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.pixelSize: 15
                            font.weight: Font.Medium
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 12
                                color: ThemeManager.surfaceSubtleColor
                                border.color: weeklyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: weeklyInput.activeFocus ? 2 : 1
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5
                        Label { text: "Monthly Limit"; font.pixelSize: 12; font.weight: Font.DemiBold; color: ThemeManager.textSecondaryColor }
                        TextField {
                            id: monthlyInput
                            Layout.fillWidth: true
                            implicitHeight: 46
                            leftPadding: 12
                            rightPadding: 12
                            verticalAlignment: TextInput.AlignVCenter
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            font.pixelSize: 15
                            font.weight: Font.Medium
                            color: ThemeManager.textPrimaryColor
                            background: Rectangle {
                                radius: 12
                                color: ThemeManager.surfaceSubtleColor
                                border.color: monthlyInput.activeFocus ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                border.width: monthlyInput.activeFocus ? 2 : 1
                            }
                        }
                    }
                }

                AppButton {
                    Layout.fillWidth: true
                    implicitHeight: 44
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

                // Material 3 Filter Chips for Display Currency
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        text: "Display Currency"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textSecondaryColor
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: root.currencyOptions

                            delegate: AbstractButton {
                                id: curChipBtn
                                required property var modelData
                                readonly property bool isSel: BudgetController.currency === modelData.code
                                padding: 0
                                implicitHeight: 34
                                implicitWidth: curRow.implicitWidth + 24
                                onClicked: BudgetController.currency = modelData.code

                                background: Rectangle {
                                    radius: 8
                                    color: curChipBtn.isSel
                                           ? ThemeManager.accentTonalColor
                                           : (curChipBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                                    border.color: curChipBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                    border.width: 1
                                }

                                contentItem: Item {
                                    RowLayout {
                                        id: curRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        AppIcon {
                                            visible: curChipBtn.isSel
                                            width: 14
                                            height: 14
                                            iconName: "check"
                                            color: ThemeManager.accentColor
                                        }

                                        Label {
                                            text: curChipBtn.modelData.label
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                            color: curChipBtn.isSel ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Local Data & Export Format Section
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: ThemeManager.borderColor
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Label {
                        text: "Export & Local Data (" + BudgetController.totalExpenseCount + " entries on device)"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

                    // Material 3 Outlined Segmented Format Chooser: Excel (.xlsx) vs CSV (.csv)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Label {
                            text: "Format"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: ThemeManager.textSecondaryColor
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: 19
                            color: ThemeManager.surfaceColor
                            border.color: ThemeManager.borderStrongColor
                            border.width: 1
                            clip: true

                            RowLayout {
                                anchors.fill: parent
                                spacing: 0

                                Repeater {
                                    model: [
                                        { id: "xlsx", label: "Excel (.xlsx)" },
                                        { id: "csv", label: "CSV (.csv)" }
                                    ]

                                    delegate: Item {
                                        required property var modelData
                                        required property int index
                                        readonly property bool isSel: root.exportFormat === modelData.id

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
                                            id: fmtBtn
                                            anchors.fill: parent
                                            padding: 0
                                            onClicked: root.exportFormat = modelData.id

                                            background: Rectangle {
                                                color: isSel
                                                       ? ThemeManager.accentTonalColor
                                                       : (fmtBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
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
                                                        font.pixelSize: 12
                                                        font.weight: Font.DemiBold
                                                        color: isSel ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                                                    }
                                                }
                                            }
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
                            variant: "tonal"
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

            // TAB 2: Appearance (strict THEMING.md parity + Material 3 shapes)
            ColumnLayout {
                visible: !root.showingAbout && root.activeTab === "appearance"
                Layout.fillWidth: true
                spacing: 16

                // Theme mode (Material 3 3-way stadium segmented button)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        text: "Theme"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: ThemeManager.textPrimaryColor
                    }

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
                                    { id: "system", label: "System" },
                                    { id: "light", label: "Light" },
                                    { id: "dark", label: "Dark" }
                                ]

                                delegate: Item {
                                    required property var modelData
                                    required property int index
                                    readonly property bool isSel: ThemeManager.themeMode === modelData.id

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
                                        id: modeSegBtn
                                        anchors.fill: parent
                                        padding: 0
                                        onClicked: ThemeManager.themeMode = modelData.id

                                        background: Rectangle {
                                            color: isSel
                                                   ? ThemeManager.accentTonalColor
                                                   : (modeSegBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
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
                                                    font.weight: Font.DemiBold
                                                    color: isSel ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Accent Color (System accent + 2x2 Material palette cards)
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
                        implicitHeight: 44
                        readonly property bool isSel: ThemeManager.accentId === "system"
                        onClicked: ThemeManager.accentId = "system"

                        background: Rectangle {
                            radius: 14
                            color: sysAccentBtn.isSel
                                   ? ThemeManager.accentTonalColor
                                   : (sysAccentBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor)
                            border.color: sysAccentBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                            border.width: sysAccentBtn.isSel ? 2 : 1
                        }

                        contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14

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
                                    width: 17
                                    height: 17
                                }
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        Repeater {
                            model: root.paletteOptions

                            delegate: AbstractButton {
                                id: palBtn
                                required property var modelData
                                readonly property bool isSel: ThemeManager.accentId === modelData.id
                                padding: 0
                                Layout.fillWidth: true
                                implicitHeight: 46
                                onClicked: ThemeManager.accentId = modelData.id

                                background: Rectangle {
                                    radius: 14
                                    color: palBtn.isSel
                                           ? ThemeManager.accentTonalColor
                                           : (palBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor)
                                    border.color: palBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderColor
                                    border.width: palBtn.isSel ? 2 : 1
                                }

                                contentItem: Item {
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Rectangle {
                                            width: 18
                                            height: 18
                                            radius: 9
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
                                            width: 16
                                            height: 16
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
                    spacing: 10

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
                            font.weight: Font.Medium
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
                        spacing: 8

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
                                id: stChipBtn
                                required property string modelData
                                readonly property bool isSel: ThemeManager.styleOverride === modelData
                                padding: 0
                                implicitHeight: 34
                                implicitWidth: stRow.implicitWidth + 22
                                onClicked: ThemeManager.styleOverride = modelData

                                background: Rectangle {
                                    radius: 8
                                    color: stChipBtn.isSel
                                           ? ThemeManager.accentTonalColor
                                           : (stChipBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                                    border.color: stChipBtn.isSel ? ThemeManager.accentColor : ThemeManager.borderStrongColor
                                    border.width: 1
                                }

                                contentItem: Item {
                                    RowLayout {
                                        id: stRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        AppIcon {
                                            visible: stChipBtn.isSel
                                            width: 14
                                            height: 14
                                            iconName: "check"
                                            color: ThemeManager.accentColor
                                        }

                                        Label {
                                            text: stChipBtn.modelData === "auto" ? "Auto" : stChipBtn.modelData
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                            color: stChipBtn.isSel ? ThemeManager.accentColor : ThemeManager.textPrimaryColor
                                        }
                                    }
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
                    spacing: 14

                    Rectangle {
                        width: 48
                        height: 48
                        radius: 16
                        color: ThemeManager.accentColor

                        AppIcon {
                            anchors.centerIn: parent
                            width: 26
                            height: 26
                            iconName: "logo"
                            color: ThemeManager.onAccentColor
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Label {
                            text: "Chilavu Budget Tracker"
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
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
