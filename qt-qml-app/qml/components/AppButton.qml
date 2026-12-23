import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

AbstractButton {
    id: root

    // "primary" | "secondary" | "danger" | "ghost"
    property string variant: "secondary"
    property string iconName: ""
    property bool compact: false
    property int cornerRadius: 10

    padding: 0
    implicitHeight: compact ? 36 : 42
    implicitWidth: Math.max(compact ? 36 : 44, contentRow.implicitWidth + (compact ? 20 : 28))
    opacity: enabled ? 1.0 : 0.45

    readonly property color bgColor: {
        if (variant === "primary") {
            return down ? ThemeManager.accentPressedColor : ThemeManager.accentColor
        }
        if (variant === "danger") {
            return down ? Qt.darker(ThemeManager.dangerColor, 1.15) : ThemeManager.dangerColor
        }
        if (variant === "ghost") {
            return (down || hovered) ? ThemeManager.surfaceMutedColor : "transparent"
        }
        return (down || hovered) ? ThemeManager.surfaceMutedColor : ThemeManager.surfaceColor
    }

    readonly property color fgColor: {
        if (variant === "primary") {
            return ThemeManager.onAccentColor
        }
        if (variant === "danger") {
            return "#FFFFFF"
        }
        return ThemeManager.textPrimaryColor
    }

    readonly property color strokeColor: {
        if (variant === "primary" || variant === "danger" || variant === "ghost") {
            return "transparent"
        }
        return ThemeManager.borderColor
    }

    background: Rectangle {
        radius: root.cornerRadius
        color: root.bgColor
        border.color: root.strokeColor
        border.width: root.variant === "secondary" ? 1 : 0
    }

    contentItem: Item {
        RowLayout {
            id: contentRow
            spacing: (root.iconName.length > 0 && root.text.length > 0) ? 7 : 0
            anchors.centerIn: parent

            AppIcon {
                visible: root.iconName.length > 0
                iconName: root.iconName
                color: root.fgColor
                width: root.compact ? 16 : 18
                height: root.compact ? 16 : 18
                Layout.alignment: Qt.AlignVCenter
            }

            Label {
                visible: root.text.length > 0
                text: root.text
                color: root.fgColor
                font.pixelSize: root.compact ? 13 : 14
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
