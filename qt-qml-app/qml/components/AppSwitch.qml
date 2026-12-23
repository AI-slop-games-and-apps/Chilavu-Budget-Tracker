import QtQuick
import QtQuick.Controls
import Chilavu

AbstractButton {
    id: root
    checkable: true
    padding: 0
    implicitWidth: 52
    implicitHeight: 32

    background: Rectangle {
        id: track
        radius: 16
        color: root.checked ? ThemeManager.accentColor : ThemeManager.surfaceMutedColor
        border.color: root.checked ? ThemeManager.accentColor : ThemeManager.borderStrongColor
        border.width: root.checked ? 0 : 2

        Behavior on color {
            ColorAnimation { duration: 150 }
        }
        Behavior on border.color {
            ColorAnimation { duration: 150 }
        }

        // Material 3 Switch Thumb: expands 16px -> 24px when checked, stays pure white when checked per THEMING.md
        Rectangle {
            id: thumb
            readonly property int thumbSize: root.down ? 26 : (root.checked ? 24 : 16)
            width: thumbSize
            height: thumbSize
            radius: thumbSize / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? (track.width - width - 4) : (8 - (thumbSize - 16) / 2)
            color: root.checked ? "#FFFFFF" : ThemeManager.textMutedColor

            Behavior on x {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
            Behavior on width {
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
            Behavior on height {
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }
            Behavior on color {
                ColorAnimation { duration: 140 }
            }

            AppIcon {
                visible: root.checked
                anchors.centerIn: parent
                width: 14
                height: 14
                iconName: "check"
                strokeWidth: 2.5
                color: ThemeManager.accentColor
            }
        }
    }
}
