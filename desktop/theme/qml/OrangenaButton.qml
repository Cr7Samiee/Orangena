// OrangenaButton — Reusable Orange-Themed Button Component (Qt 6 / Plasma 6)
// Variants: "primary" (solid orange), "secondary" (charcoal + orange border),
//           "pill" (rounded tab/filter pill), "ghost" (transparent + orange text),
//           "danger" (red destructive action)

import QtQuick
import QtQuick.Controls as QQC2

QQC2.Button {
    id: control

    property string variant: "primary"
    property bool active: false
    property int cornerRadius: variant === "pill" ? 999 : 10
    property color customAccent: "#FF8C00"

    implicitWidth: Math.max(88, contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: variant === "pill" ? 32 : 40
    leftPadding: variant === "pill" ? 14 : 18
    rightPadding: variant === "pill" ? 14 : 18
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true

    readonly property bool isPrimaryStyle: variant === "primary" || (variant === "pill" && active)

    Accessible.role: Accessible.Button
    Accessible.name: control.text

    background: Rectangle {
        radius: control.cornerRadius
        color: {
            if (!control.enabled) return "#2A2A2E"
            if (control.variant === "danger") {
                return control.pressed ? "#B83B3B" : (control.hovered ? "#F06060" : "#E05252")
            }
            if (control.isPrimaryStyle) {
                return control.pressed ? "#E07600" : (control.hovered ? "#FFA333" : control.customAccent)
            }
            if (control.variant === "ghost") {
                return control.pressed ? "#33FF8C00" : (control.hovered ? "#1FFF8C00" : "transparent")
            }
            // secondary or inactive pill
            return control.pressed ? "#35353B" : (control.hovered ? "#303036" : "#2A2A2E")
        }
        border.width: (control.activeFocus || control.variant === "secondary" || (control.variant === "pill" && !control.active)) ? 1 : 0
        border.color: {
            if (control.activeFocus) return "#FFB347"
            if (control.variant === "secondary") return control.hovered ? "#FFA333" : "#FF8C00"
            return "#33FFFFFF"
        }

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    contentItem: Text {
        text: control.text
        font.family: "Inter"
        font.pixelSize: control.variant === "pill" ? 12 : 13
        font.weight: (control.isPrimaryStyle || control.variant === "secondary") ? Font.DemiBold : Font.Medium
        color: {
            if (!control.enabled) return "#777777"
            if (control.isPrimaryStyle) return "#1A1A1E"
            if (control.variant === "ghost") return "#FF8C00"
            return "#F5F1EA"
        }
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
