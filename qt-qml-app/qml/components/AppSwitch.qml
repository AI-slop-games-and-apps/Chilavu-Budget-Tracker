import QtQuick
import QtQuick.Controls
import Chilavu

// Clean Web-matching switch (THEMING.md: pure white thumb when checked)
AbstractButton {
    id: root

    checkable: true
    padding: 0
    implicitWidth: 44
    implicitHeight: 24

    background: Rectangle {
        radius: 12
        color: root.checked ? ThemeManager.accentColor : ThemeManager.surfaceMutedColor
        border.color: root.checked ? ThemeManager.accentColor : ThemeManager.borderStrongColor
        border.width: 1

        Behavior on color {
            ColorAnimation { duration: 130 }
        }

        Rectangle {
            width: 18
            height: 18
            radius: 9
            y: 3
            x: root.checked ? (parent.width - width - 3) : 3
            color: root.checked ? "#FFFFFF" : ThemeManager.surfaceColor
            border.color: root.checked ? "transparent" : ThemeManager.borderStrongColor
            border.width: root.checked ? 0 : 1

            Behavior on x {
                NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
            }
        }
    }

    contentItem: Item {}
}
