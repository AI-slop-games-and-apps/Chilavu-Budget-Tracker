import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

Rectangle {
    id: root

    property string value: "all"
    signal selected(string category)

    implicitHeight: 40
    implicitWidth: row.implicitWidth + 8
    radius: 10
    color: ThemeManager.surfaceSubtleColor
    border.color: ThemeManager.borderColor
    border.width: 1

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 4
        spacing: 4

        Repeater {
            model: [
                { id: "all", label: "All" },
                { id: "food", label: "Food" },
                { id: "travel", label: "Travel" },
                { id: "others", label: "Others" }
            ]

            delegate: AbstractButton {
                required property var modelData
                readonly property bool isSelected: root.value === modelData.id

                Layout.fillHeight: true
                Layout.fillWidth: true
                implicitWidth: Math.max(54, lbl.implicitWidth + 20)
                onClicked: root.selected(modelData.id)

                background: Rectangle {
                    radius: 7
                    color: isSelected
                           ? ThemeManager.accentColor
                           : (hovered ? ThemeManager.surfaceMutedColor : "transparent")
                }

                contentItem: Label {
                    id: lbl
                    text: modelData.label
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 13
                    font.weight: isSelected ? Font.DemiBold : Font.Medium
                    color: isSelected ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                }
            }
        }
    }
}
