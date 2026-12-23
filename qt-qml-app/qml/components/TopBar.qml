import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string activeTab: "overview"
    property bool compactMode: false

    signal tabSelected(string tab)
    signal addExpenseRequested()
    signal settingsRequested()

    implicitHeight: 64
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

        // Zone 1: Brand mark (Material 3 squircle) + single-line title
        RowLayout {
            spacing: root.compactMode ? 10 : 12
            Layout.fillWidth: root.compactMode

            Rectangle {
                width: 36
                height: 36
                radius: 12
                color: ThemeManager.accentColor

                AppIcon {
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    iconName: "logo"
                    color: ThemeManager.onAccentColor
                }
            }

            Label {
                text: "Chilavu Budget Tracker"
                color: ThemeManager.textPrimaryColor
                font.pixelSize: root.compactMode ? 16 : 18
                font.weight: Font.DemiBold
                font.letterSpacing: -0.2
                elide: Text.ElideRight
                Layout.fillWidth: root.compactMode
            }
        }

        // Zone 2: Desktop Material 3 tonal pill navigation tabs
        RowLayout {
            visible: !root.compactMode
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: 6

            Item { Layout.fillWidth: true }

            Repeater {
                model: [
                    { id: "overview", label: "Overview", icon: "overview" },
                    { id: "month", label: "Month View", icon: "calendar" },
                    { id: "analysis", label: "Analysis", icon: "analysis" }
                ]

                delegate: AbstractButton {
                    id: navTabBtn
                    required property var modelData
                    readonly property bool isActive: root.activeTab === modelData.id

                    padding: 0
                    implicitHeight: 38
                    implicitWidth: navTabRow.implicitWidth + 28
                    onClicked: root.tabSelected(modelData.id)

                    background: Rectangle {
                        radius: 19
                        color: navTabBtn.isActive
                               ? ThemeManager.accentTonalColor
                               : (navTabBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent")
                        border.color: navTabBtn.isActive ? ThemeManager.accentBorderColor : "transparent"
                        border.width: navTabBtn.isActive ? 1 : 0

                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }
                    }

                    contentItem: Item {
                        RowLayout {
                            id: navTabRow
                            anchors.centerIn: parent
                            spacing: 7

                            AppIcon {
                                width: 17
                                height: 17
                                iconName: navTabBtn.modelData.icon
                                color: navTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textMutedColor
                            }

                            Label {
                                text: navTabBtn.modelData.label
                                font.pixelSize: 14
                                font.weight: navTabBtn.isActive ? Font.DemiBold : Font.Medium
                                font.letterSpacing: 0.1
                                color: navTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }

        // Zone 3: Theme toggle, Settings, Material 3 Extended FAB CTA
        RowLayout {
            spacing: root.compactMode ? 6 : 8
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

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
                variant: "fab"
                compact: root.compactMode
                iconName: "plus"
                text: root.compactMode ? "" : "Add Expense"
                Accessible.name: "Add new expense"
                onClicked: root.addExpenseRequested()
            }
        }
    }
}
