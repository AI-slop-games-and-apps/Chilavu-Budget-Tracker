import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import Chilavu

ApplicationWindow {
    id: window

    visible: true
    width: 1120
    height: 780
    minimumWidth: 360
    minimumHeight: 600
    title: "Chilavu Budget Tracker"
    color: ThemeManager.canvasColor

    // Keep native Qt Quick Controls Material theme synchronized with ThemeManager
    Material.theme: ThemeManager.effectiveDarkMode ? Material.Dark : Material.Light
    Material.primary: ThemeManager.accentColor
    Material.accent: ThemeManager.accentColor
    Material.background: ThemeManager.canvasColor

    property string activeTab: "overview" // "overview" | "month" | "analysis"
    readonly property bool compactMode: width < 720

    Component.onCompleted: {
        if (!BudgetController.setupCompleted) {
            initialSetupDialog.open()
        }
    }

    header: TopBar {
        activeTab: window.activeTab
        compactMode: window.compactMode
        onTabSelected: function(tab) {
            window.activeTab = tab
            mainFlickable.contentY = 0
        }
        onAddExpenseRequested: addExpenseDialog.openForDate(BudgetController.todayDateKey)
        onSettingsRequested: settingsDialog.open()
    }

    footer: MobileBottomNav {
        visible: window.compactMode
        height: visible ? implicitHeight : 0
        activeTab: window.activeTab
        onTabSelected: function(tab) {
            window.activeTab = tab
            mainFlickable.contentY = 0
        }
    }

    Flickable {
        id: mainFlickable
        anchors.fill: parent
        contentWidth: width
        contentHeight: contentFrame.implicitHeight + (window.compactMode ? 36 : 56)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {
            policy: window.compactMode ? ScrollBar.AsNeeded : ScrollBar.AsNeeded
        }

        Item {
            id: contentFrame
            width: Math.min(1080, mainFlickable.width)
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: window.compactMode ? 14 : 24
            implicitHeight: viewStack.implicitHeight

            Item {
                id: viewStack
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: window.compactMode ? 14 : 24
                anchors.rightMargin: window.compactMode ? 14 : 24
                implicitHeight: window.activeTab === "overview"
                                ? overviewView.implicitHeight
                                : (window.activeTab === "month"
                                   ? monthView.implicitHeight
                                   : analysisView.implicitHeight)

                OverviewView {
                    id: overviewView
                    visible: window.activeTab === "overview"
                    anchors.left: parent.left
                    anchors.right: parent.right
                    onAddExpenseForDate: function(dateKey) {
                        addExpenseDialog.openForDate(dateKey)
                    }
                }

                MonthView {
                    id: monthView
                    visible: window.activeTab === "month"
                    anchors.left: parent.left
                    anchors.right: parent.right
                }

                AnalysisView {
                    id: analysisView
                    visible: window.activeTab === "analysis"
                    anchors.left: parent.left
                    anchors.right: parent.right
                }
            }
        }
    }

    InitialSetupDialog {
        id: initialSetupDialog
    }

    AddExpenseDialog {
        id: addExpenseDialog
    }

    SettingsDialog {
        id: settingsDialog
    }
}
