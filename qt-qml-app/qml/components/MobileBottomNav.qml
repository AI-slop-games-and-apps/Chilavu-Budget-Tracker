import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string activeTab: "overview"
    signal tabSelected(string tab)

    implicitHeight: 62
    color: ThemeManager.surfaceColor

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 1
        color: ThemeManager.borderColor
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Repeater {
            model: [
                { id: "overview", label: "Overview", icon: "overview" },
                { id: "month", label: "Month", icon: "calendar" },
                { id: "analysis", label: "Analysis", icon: "analysis" }
            ]

            delegate: AbstractButton {
                id: bottomTabBtn
                required property var modelData
                readonly property bool isActive: root.activeTab === modelData.id

                padding: 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                onClicked: root.tabSelected(modelData.id)

                background: Item {}

                contentItem: Item {
                    ColumnLayout {
                        spacing: 3
                        anchors.centerIn: parent

                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            width: 52
                            height: 28
                            radius: 14
                            color: bottomTabBtn.isActive ? ThemeManager.accentTonalColor : "transparent"

                            AppIcon {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                iconName: bottomTabBtn.modelData.icon
                                color: bottomTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textMutedColor
                            }
                        }

                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: bottomTabBtn.modelData.label
                            font.pixelSize: 11
                            font.weight: bottomTabBtn.isActive ? Font.DemiBold : Font.Medium
                            color: bottomTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                        }
                    }
                }
            }
        }
    }
}
