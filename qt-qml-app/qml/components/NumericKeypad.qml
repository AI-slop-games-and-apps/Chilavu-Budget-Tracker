import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

// Web-matching rounded-xl numeric keypad
GridLayout {
    id: root

    signal keyPressed(string key)

    columns: 3
    columnSpacing: 8
    rowSpacing: 8

    Repeater {
        model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "BACKSPACE"]

        delegate: AbstractButton {
            id: keyBtn
            required property string modelData
            readonly property bool isBackspace: modelData === "BACKSPACE"

            padding: 0
            Layout.fillWidth: true
            implicitHeight: 46
            Accessible.name: isBackspace ? "Backspace" : (modelData === "." ? "Decimal point" : "Digit " + modelData)
            onClicked: root.keyPressed(modelData)

            background: Rectangle {
                radius: 10
                color: keyBtn.down
                       ? ThemeManager.accentTonalColor
                       : (keyBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor)
                border.color: ThemeManager.borderColor
                border.width: 1
            }

            contentItem: Item {
                AppIcon {
                    visible: keyBtn.isBackspace
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    iconName: "backspace"
                    color: ThemeManager.textPrimaryColor
                }

                Label {
                    visible: !keyBtn.isBackspace
                    anchors.centerIn: parent
                    text: keyBtn.modelData
                    color: ThemeManager.textPrimaryColor
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    font.family: "monospace"
                }
            }
        }
    }

    AppButton {
        Layout.columnSpan: 3
        Layout.fillWidth: true
        compact: true
        variant: "ghost"
        text: "Clear amount"
        onClicked: root.keyPressed("CLEAR")
    }
}
