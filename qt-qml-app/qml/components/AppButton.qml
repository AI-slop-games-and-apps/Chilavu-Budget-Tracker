import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

AbstractButton {
    id: root

    // Web-matching variants: "primary" | "secondary" | "tonal" | "ghost" | "danger"
    property string variant: "secondary"
    property string iconName: ""
    property bool compact: false
    property int cornerRadius: 10

    readonly property bool iconOnly: iconName.length > 0 && text.length === 0

    padding: 0
    implicitHeight: compact ? 36 : 40
    implicitWidth: iconOnly
                   ? implicitHeight
                   : Math.max(compact ? 40 : 60, contentRow.implicitWidth + (compact ? 22 : 28))
    opacity: enabled ? 1.0 : 0.45

    readonly property color bgColor: {
        if (variant === "primary") {
            return (down || hovered) ? ThemeManager.accentPressedColor : ThemeManager.accentColor
        }
        if (variant === "tonal") {
            return down ? ThemeManager.surfaceMutedColor : ThemeManager.accentTonalColor
        }
        if (variant === "danger") {
            return ThemeManager.dangerColor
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
        if (variant === "tonal") {
            return ThemeManager.accentColor
        }
        if (variant === "danger") {
            return "#FFFFFF"
        }
        if (variant === "ghost") {
            return ThemeManager.textSecondaryColor
        }
        return ThemeManager.textPrimaryColor
    }

    readonly property color strokeColor: {
        if (variant === "secondary") {
            return ThemeManager.borderStrongColor
        }
        if (variant === "tonal") {
            return ThemeManager.accentBorderColor
        }
        return "transparent"
    }

    background: Rectangle {
        radius: root.cornerRadius
        color: root.bgColor
        border.color: root.strokeColor
        border.width: (root.variant === "secondary" || root.variant === "tonal") ? 1 : 0

        Behavior on color {
            ColorAnimation { duration: 110 }
        }
    }

    contentItem: Item {
        RowLayout {
            id: contentRow
            spacing: (root.iconName.length > 0 && root.text.length > 0) ? 6 : 0
            anchors.centerIn: parent

            AppIcon {
                visible: root.iconName.length > 0
                iconName: root.iconName
                color: root.fgColor
                width: root.compact ? 16 : 17
                height: root.compact ? 16 : 17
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
