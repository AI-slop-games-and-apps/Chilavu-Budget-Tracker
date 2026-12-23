import QtQuick
import QtQuick.Controls
import Chilavu

AbstractButton {
    id: root
    checkable: true
    implicitWidth: 46
    implicitHeight: 26

    background: Rectangle {
        radius: height / 2
        color: root.checked ? ThemeManager.accentColor : ThemeManager.borderStrongColor

        Behavior on color {
            ColorAnimation { duration: 140 }
        }

        // Switch thumb stays pure white in both light and dark modes per THEMING.md
        Rectangle {
            width: 20
            height: 20
            radius: 10
            y: 3
            x: root.checked ? (parent.width - width - 3) : 3
            color: "#FFFFFF"

            Behavior on x {
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
        }
    }
}
