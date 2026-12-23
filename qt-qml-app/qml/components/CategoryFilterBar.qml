import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

// Material Design 3 Outlined Segmented Button
Rectangle {
    id: root

    property string value: "all"
    signal selected(string category)

    implicitHeight: 40
    implicitWidth: row.implicitWidth + 2
    radius: 20
    color: ThemeManager.surfaceColor
    border.color: ThemeManager.borderStrongColor
    border.width: 1
    clip: true

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 1
        spacing: 0

        Repeater {
            model: [
                { id: "all", label: "All" },
                { id: "food", label: "Food" },
                { id: "travel", label: "Travel" },
                { id: "others", label: "Others" }
            ]

            delegate: Item {
                id: segWrap
                required property var modelData
                required property int index
                readonly property bool isSelected: root.value === modelData.id

                Layout.fillHeight: true
                Layout.fillWidth: true
                implicitWidth: Math.max(66, segRow.implicitWidth + 26)

                Rectangle {
                    visible: segWrap.index > 0
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: ThemeManager.borderStrongColor
                    z: 2
                }

                AbstractButton {
                    id: segBtn
                    anchors.fill: parent
                    padding: 0
                    onClicked: root.selected(segWrap.modelData.id)

                    background: Rectangle {
                        color: segWrap.isSelected
                               ? ThemeManager.accentTonalColor
                               : (segBtn.down ? ThemeManager.surfaceMutedColor
                                              : (segBtn.hovered ? ThemeManager.surfaceSubtleColor : "transparent"))

                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }
                    }

                    contentItem: Item {
                        RowLayout {
                            id: segRow
                            anchors.centerIn: parent
                            spacing: 5

                            AppIcon {
                                visible: segWrap.isSelected
                                iconName: "check"
                                width: 14
                                height: 14
                                strokeWidth: 2.4
                                color: ThemeManager.accentColor
                            }

                            Label {
                                text: segWrap.modelData.label
                                font.pixelSize: 13
                                font.weight: segWrap.isSelected ? Font.DemiBold : Font.Medium
                                font.letterSpacing: 0.1
                                color: segWrap.isSelected ? ThemeManager.accentColor : ThemeManager.textSecondaryColor
                            }
                        }
                    }
                }
            }
        }
    }
}
