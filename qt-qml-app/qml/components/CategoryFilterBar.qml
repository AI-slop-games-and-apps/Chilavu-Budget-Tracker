import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

// Web-matching segmented category filter bar (rounded-xl container + solid accent active button)
Rectangle {
    id: root

    property string value: "all"
    property bool compact: false
    signal selected(string category)

    implicitHeight: compact ? 36 : 38
    implicitWidth: row.implicitWidth + (compact ? 6 : 8)
    radius: 10
    color: ThemeManager.surfaceSubtleColor
    border.color: ThemeManager.borderColor
    border.width: 1

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: root.compact ? 3 : 4
        spacing: root.compact ? 2 : 4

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
                implicitWidth: root.compact
                               ? (catSegLbl.implicitWidth + 14)
                               : Math.max(48, catSegLbl.implicitWidth + 20)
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

                contentItem: Item {
                    Label {
                        id: catSegLbl
                        anchors.centerIn: parent
                        text: catSegBtn.modelData.label
                        font.pixelSize: root.compact ? 12 : 13
                        font.weight: Font.DemiBold
                        color: catSegBtn.isSelected ? ThemeManager.onAccentColor : ThemeManager.textSecondaryColor
                    }
                }
            }
        }
    }
}
