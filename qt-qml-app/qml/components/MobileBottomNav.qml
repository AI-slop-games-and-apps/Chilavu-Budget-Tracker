import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string activeTab: "overview"
    signal tabSelected(string tab)

    implicitHeight: 72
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
                        spacing: 4
                        anchors.centerIn: parent

                        // Material 3 64x32 stadium active indicator pill
                        Item {
                            Layout.alignment: Qt.AlignHCenter
                            width: 64
                            height: 32

                            Rectangle {
                                anchors.centerIn: parent
                                width: bottomTabBtn.isActive ? 64 : (bottomTabBtn.hovered ? 48 : 0)
                                height: 32
                                radius: 16
                                color: bottomTabBtn.isActive
                                       ? ThemeManager.accentTonalColor
                                       : ThemeManager.surfaceSubtleColor
                                opacity: bottomTabBtn.isActive ? 1.0 : (bottomTabBtn.hovered ? 0.7 : 0.0)

                                Behavior on width {
                                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                                }
                                Behavior on opacity {
                                    NumberAnimation { duration: 150 }
                                }
                            }

                            AppIcon {
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                iconName: bottomTabBtn.modelData.icon
                                color: bottomTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textMutedColor
                            }
                        }

                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: bottomTabBtn.modelData.label
                            font.pixelSize: 12
                            font.weight: bottomTabBtn.isActive ? Font.DemiBold : Font.Medium
                            font.letterSpacing: 0.2
                            color: bottomTabBtn.isActive ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                        }
                    }
                }
            }
        }
    }
}
