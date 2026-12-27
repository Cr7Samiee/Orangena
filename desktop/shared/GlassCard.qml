// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Glass Card Component with opaque fallback
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property bool useGlass: true
    property bool showBorder: true
    property color borderColor: OrangenaColors.borderOrange
    property int borderWidth: 1
    
    radius: 14
    color: root.useGlass ? OrangenaColors.cardGlass : OrangenaColors.cardOpaque
    border.width: root.showBorder ? root.borderWidth : 0
    border.color: root.borderColor

    // Optional content layout
    default property alias content: contentItem.data
    
    Item {
        id: contentItem
        anchors.fill: parent
        anchors.margins: 16
    }
}
