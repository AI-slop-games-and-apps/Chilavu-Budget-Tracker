import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

// Web-matching segmented category filter bar (rounded-xl container + solid accent active button)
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
                id: catSegBtn
                required property var modelData
                readonly property bool isSelected: root.value === modelData.id

                padding: 0
                Layout.fillHeight: true
                Layout.fillWidth: true
                implicitWidth: Math.max(52, catSegLbl.implicitWidth + 20)
                onClicked: root.selected(modelData.id)

                background: Rectangle {
                    radius: 7
                    color: catSegBtn.isSelected
                           ? ThemeManager.accentColor
                           : (catSegBtn.hovered ? ThemeManager.surfaceMutedColor : "transparent")

                    Behavior on color {
                        ColorAnimation { duration: 110 }
                    }
                }

                contentItem: Label {
                    id: catSegLbl
                    text: catSegBtn.modelData.label
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: catSegBtn.isSelected ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                }
            }
        }
    }
}
