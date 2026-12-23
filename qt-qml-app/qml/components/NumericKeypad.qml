import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

// Material Design 3 Calculator-Style Numeric Keypad
ColumnLayout {
    id: root

    signal keyPressed(string key)

    spacing: 10

    GridLayout {
        Layout.fillWidth: true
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
                implicitHeight: 50
                Accessible.name: isBackspace ? "Backspace" : (modelData === "." ? "Decimal point" : modelData)
                onClicked: root.keyPressed(modelData)

                background: Rectangle {
                    radius: 25
                    color: keyBtn.down
                           ? ThemeManager.accentTonalColor
                           : (isBackspace
                              ? ThemeManager.accentTonalColor
                              : (keyBtn.hovered ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceSubtleColor))
                    border.color: isBackspace ? ThemeManager.accentBorderColor : ThemeManager.borderColor
                    border.width: 1

                    Behavior on color {
                        ColorAnimation { duration: 100 }
                    }
                }

                contentItem: Item {
                    AppIcon {
                        visible: isBackspace
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        iconName: "backspace"
                        color: ThemeManager.accentColor
                    }
                    Label {
                        visible: !isBackspace
                        anchors.centerIn: parent
                        text: modelData
                        font.pixelSize: 20
                        font.weight: Font.Medium
                        color: ThemeManager.textPrimaryColor
                    }
                }
            }
        }
    }

    AppButton {
        Layout.fillWidth: true
        compact: true
        variant: "secondary"
        text: "Clear Amount"
        onClicked: root.keyPressed("CLEAR")
    }
}
