// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Reusable Orangena Button Component
// Supports primary/secondary styles, pill/rounded modes
import QtQuick
import QtQuick.Controls as QQC2

QQC2.Button {
    id: control

    // Custom properties
    property bool primary: true
    property bool pill: false
    property bool danger: false
    property color customColor: "transparent"

    implicitHeight: pill ? 32 : 38
    implicitWidth: Math.max(84, contentItem.implicitWidth + 24)
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    background: Rectangle {
        radius: control.pill ? 999 : 10
        color: {
            if (control.customColor.a > 0) {
                return control.pressed ? Qt.darker(control.customColor, 1.2) : 
                       control.hovered ? Qt.lighter(control.customColor, 1.1) : 
                       control.customColor
            }
            if (control.danger) {
                return control.pressed ? "#992222" : 
                       control.hovered ? "#DD3333" : "#CC4444"
            }
            if (control.primary) {
                return control.pressed ? OrangenaColors.orangePressed : 
                       control.hovered ? OrangenaColors.orangeHover : 
                       OrangenaColors.orangePrimary
            }
            return control.pressed ? "#38383E" : 
                   control.hovered ? "#323238" : OrangenaColors.cardOpaque
        }
        border.width: (control.primary || control.danger) ? 0 : 1
        border.color: control.activeFocus ? OrangenaColors.borderFocus : OrangenaColors.borderSubtle
    }

    contentItem: Text {
        text: control.text
        font.family: "Inter"
        font.pixelSize: control.pill ? 12 : 13
        font.weight: (control.primary || control.danger) ? Font.DemiBold : Font.Medium
        color: (control.primary || control.danger) ? OrangenaColors.textOnOrange : OrangenaColors.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
