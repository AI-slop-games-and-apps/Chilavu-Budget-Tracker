import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

ColumnLayout {
    id: root

    signal keyPressed(string key)

    spacing: 8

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
                implicitHeight: 48
                Accessible.name: isBackspace ? "Backspace" : (modelData === "." ? "Decimal point" : modelData)
                onClicked: root.keyPressed(modelData)

                background: Rectangle {
                    radius: 10
                    color: keyBtn.down
                           ? ThemeManager.surfaceMutedColor
                           : (isBackspace ? ThemeManager.surfaceSubtleColor : ThemeManager.surfaceColor)
                    border.color: ThemeManager.borderColor
                    border.width: 1
                }

                contentItem: Item {
                    AppIcon {
                        visible: isBackspace
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        iconName: "backspace"
                        color: ThemeManager.textPrimaryColor
                    }
                    Label {
                        visible: !isBackspace
                        anchors.centerIn: parent
                        text: modelData
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        font.family: "monospace"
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
