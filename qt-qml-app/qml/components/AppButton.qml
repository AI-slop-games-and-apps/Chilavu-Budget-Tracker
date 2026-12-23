import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Chilavu

AbstractButton {
    id: root

    // Material 3 variants: "primary" (Filled) | "tonal" (Filled Tonal) | "secondary" (Outlined) | "ghost" (Text/Icon) | "danger" | "fab"
    property string variant: "secondary"
    property string iconName: ""
    property bool compact: false
    property int cornerRadius: -1 // -1 = Material 3 automatic (stadium pill, or 16px squircle for FAB)

    readonly property bool iconOnly: iconName.length > 0 && text.length === 0
    readonly property int resolvedRadius: cornerRadius >= 0
                                          ? cornerRadius
                                          : (variant === "fab" ? 16 : Math.round(height / 2))

    padding: 0
    implicitHeight: variant === "fab" ? (compact ? 40 : 44) : (compact ? 36 : 42)
    implicitWidth: iconOnly
                   ? implicitHeight
                   : Math.max(compact ? 44 : 64, contentRow.implicitWidth + (compact ? 28 : 36))
    opacity: enabled ? 1.0 : 0.38

    readonly property color bgColor: {
        if (variant === "primary" || variant === "fab") {
            return ThemeManager.accentColor
        }
        if (variant === "tonal") {
            return ThemeManager.accentTonalColor
        }
        if (variant === "danger") {
            return ThemeManager.dangerColor
        }
        if (variant === "ghost") {
            return "transparent"
        }
        return ThemeManager.surfaceColor
    }

    readonly property color fgColor: {
        if (variant === "primary" || variant === "fab") {
            return ThemeManager.onAccentColor
        }
        if (variant === "tonal") {
            return ThemeManager.accentColor
        }
        if (variant === "danger") {
            return "#FFFFFF"
        }
        return ThemeManager.textPrimaryColor
    }

    readonly property color strokeColor: {
        if (variant === "secondary") {
            return hovered ? ThemeManager.accentColor : ThemeManager.borderStrongColor
        }
        if (variant === "tonal") {
            return ThemeManager.accentBorderColor
        }
        return "transparent"
    }

    readonly property color stateLayerColor: {
        if (variant === "primary" || variant === "fab") {
            return ThemeManager.onAccentColor
        }
        if (variant === "danger") {
            return "#FFFFFF"
        }
        return ThemeManager.accentColor
    }

    background: Item {
        // Subtle Material elevation halo for Filled / FAB buttons
        Rectangle {
            visible: (root.variant === "primary" || root.variant === "fab" || root.variant === "danger") && root.enabled
            anchors.fill: bgShape
            anchors.topMargin: root.down ? 1 : 2
            anchors.bottomMargin: root.down ? -1 : -2
            radius: bgShape.radius
            color: "#000000"
            opacity: ThemeManager.effectiveDarkMode ? (root.down ? 0.16 : 0.28) : (root.down ? 0.08 : 0.14)
        }

        Rectangle {
            id: bgShape
            anchors.fill: parent
            radius: root.resolvedRadius
            color: root.bgColor
            border.color: root.strokeColor
            border.width: (root.variant === "secondary" || root.variant === "tonal") ? 1 : 0
            clip: true

            Behavior on color {
                ColorAnimation { duration: 130 }
            }
            Behavior on border.color {
                ColorAnimation { duration: 130 }
            }

            // Material 3 State Layer (8% hover, 14% pressed)
            Rectangle {
                anchors.fill: parent
                radius: bgShape.radius
                color: root.stateLayerColor
                opacity: root.down ? 0.14 : (root.hovered ? 0.08 : 0.0)

                Behavior on opacity {
                    NumberAnimation { duration: 120 }
                }
            }

            // Centered Material ink press wave
            Rectangle {
                anchors.centerIn: parent
                width: root.down ? Math.max(bgShape.width, bgShape.height) * 1.2 : 0
                height: width
                radius: width / 2
                color: root.stateLayerColor
                opacity: root.down ? 0.12 : 0.0

                Behavior on width {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
                Behavior on opacity {
                    NumberAnimation { duration: 150 }
                }
            }
        }
    }

    contentItem: Item {
        RowLayout {
            id: contentRow
            spacing: (root.iconName.length > 0 && root.text.length > 0) ? 8 : 0
            anchors.centerIn: parent

            AppIcon {
                visible: root.iconName.length > 0
                iconName: root.iconName
                color: root.fgColor
                width: root.compact ? 17 : 18
                height: root.compact ? 17 : 18
                Layout.alignment: Qt.AlignVCenter
            }

            Label {
                visible: root.text.length > 0
                text: root.text
                color: root.fgColor
                font.pixelSize: root.compact ? 13 : 14
                font.weight: Font.DemiBold
                font.letterSpacing: 0.1
                elide: Text.ElideRight
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
