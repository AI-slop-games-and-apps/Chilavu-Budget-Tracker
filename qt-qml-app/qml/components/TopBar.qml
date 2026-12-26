import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string activeTab: "overview"
    property bool compactMode: false
    property bool hasDemoData: false

    signal tabSelected(string tab)
    signal addExpenseRequested()
    signal settingsRequested()
    signal clearDemoDataRequested()

    implicitHeight: 58
    color: ThemeManager.surfaceColor

    // Bottom hairline divider
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: ThemeManager.borderColor
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: root.compactMode ? 14 : 24
        anchors.rightMargin: root.compactMode ? 14 : 24
        spacing: root.compactMode ? 8 : 20

        // Zone 1: Brand mark + single-line title
        RowLayout {
            spacing: root.compactMode ? 8 : 10
            Layout.fillWidth: root.compactMode

            Rectangle {
                width: 30
                height: 30
                radius: 8
                color: ThemeManager.accentColor

                AppIcon {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    iconName: "logo"
                    color: ThemeManager.onAccentColor
                }
            }

            Label {
                text: "Chilavu Budget Tracker"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: root.compactMode ? 15 : 17
                font.weight: Font.Bold
                elide: Text.ElideRight
                Layout.fillWidth: root.compactMode
            }
        }

        // Zone 2: Desktop primary text navigation tabs (Web underline style)
        RowLayout {
            visible: !root.compactMode
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Item { Layout.fillWidth: true }

            Repeater {
                model: [
                    { id: "overview", label: "Overview" },
                    { id: "month", label: "Month View" },
                    { id: "analysis", label: "Analysis" }
                ]

                delegate: AbstractButton {
                    id: navTabBtn
                    required property var modelData
                    readonly property bool isActive: root.activeTab === modelData.id

                    padding: 0
                    implicitHeight: root.implicitHeight
                    implicitWidth: tabLabel.implicitWidth + 24
                    onClicked: root.tabSelected(modelData.id)

                    background: Item {
                        Rectangle {
                            visible: navTabBtn.isActive
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            anchors.bottom: parent.bottom
                            height: 2
                            radius: 1
                            color: ThemeManager.accentColor
                        }
                    }

                    contentItem: Label {
                        id: tabLabel
                        text: navTabBtn.modelData.label
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 14
                        font.weight: navTabBtn.isActive ? Font.DemiBold : Font.Medium
                        color: navTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }

        // Zone 3: Demo clear button, Theme toggle, Settings, Primary + Add Expense CTA
        RowLayout {
            spacing: root.compactMode ? 4 : 8
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

            AppButton {
                visible: root.hasDemoData
                variant: "tonal"
                compact: true
                iconName: "close"
                text: "Demo"
                Accessible.name: "Remove demo data"
                onClicked: root.clearDemoDataRequested()
            }

            AppButton {
                variant: "ghost"
                compact: true
                iconName: ThemeManager.effectiveDarkMode ? "sun" : "moon"
                Accessible.name: ThemeManager.effectiveDarkMode ? "Switch to light mode" : "Switch to dark mode"
                onClicked: ThemeManager.toggleDarkMode()
            }

            AppButton {
                variant: "ghost"
                compact: true
                iconName: "settings"
                Accessible.name: "Open settings"
                onClicked: root.settingsRequested()
            }

            AppButton {
                variant: "primary"
                compact: root.compactMode
                iconName: "plus"
                text: root.compactMode ? "" : "Add Expense"
                Accessible.name: "Add new expense"
                onClicked: root.addExpenseRequested()
            }
        }
    }
}
