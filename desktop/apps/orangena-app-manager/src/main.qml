// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Orangena Smart Application Manager
// Package search, install, update with pre-transaction snapshots
// Design: orange-on-charcoal glass matching Recovery Center style

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import OrangenaComponents 1.0

Kirigami.ApplicationWindow {
    id: root
    width: 1000
    height: 700
    title: qsTr("Orangena App Manager")
    color: OrangenaColors.backgroundDark

    property bool opaqueMode: false
    property string currentView: "discover"  // discover, installed, updates
    property int updatesAvailable: 0
    property string statusMessage: ""
    property string statusLevel: "info"  // info, success, warning, error

    ListModel {
        id: packagesModel
    }

    ListModel {
        id: installedModel
    }

    // Simulated backend (replace with Python backend integration)
    QtObject {
        id: backend
        
        function searchPackages(query) {
            packagesModel.clear()
            // Simulate search results
            const samples = [
                {name: "firefox", version: "120.0", installed: true, desc: "Mozilla Firefox web browser"},
                {name: "gimp", version: "2.10.36", installed: false, desc: "GNU Image Manipulation Program"},
                {name: "vlc", version: "3.0.20", installed: false, desc: "VLC media player"},
                {name: "htop", version: "3.3.0", installed: true, desc: "Interactive process viewer"},
                {name: "neovim", version: "0.9.5", installed: false, desc: "Hyperextensible Vim-based text editor"}
            ]
            
            samples.forEach(pkg => {
                if (pkg.name.includes(query.toLowerCase())) {
                    packagesModel.append(pkg)
                }
            })
        }
        
        function listInstalled() {
            installedModel.clear()
            const installed = [
                {name: "firefox", version: "120.0"},
                {name: "htop", version: "3.3.0"},
                {name: "konsole", version: "24.08"},
                {name: "dolphin", version: "24.08"}
            ]
            installed.forEach(pkg => installedModel.append(pkg))
        }
        
        function checkUpdates() {
            root.updatesAvailable = 3
            root.statusMessage = "3 updates available"
            root.statusLevel = "warning"
        }
        
        function installPackage(name) {
            root.statusMessage = `Creating snapshot before installing ${name}...`
            root.statusLevel = "info"
            // Simulate async operation
            timer.pkg = name
            timer.action = "install"
            timer.start()
        }
        
        function removePackage(name) {
            root.statusMessage = `Creating snapshot before removing ${name}...`
            root.statusLevel = "info"
            timer.pkg = name
            timer.action = "remove"
            timer.start()
        }
        
        function updateSystem() {
            root.statusMessage = "Creating pre-update snapshot..."
            root.statusLevel = "info"
            timer.action = "update"
            timer.start()
        }
    }

    Timer {
        id: timer
        interval: 2000
        property string pkg: ""
        property string action: ""
        onTriggered: {
            if (action === "install") {
                root.statusMessage = `Successfully installed ${pkg} (snapshot created)`
                root.statusLevel = "success"
            } else if (action === "remove") {
                root.statusMessage = `Successfully removed ${pkg} (snapshot created)`
                root.statusLevel = "success"
            } else if (action === "update") {
                root.statusMessage = "System updated successfully (snapshot created)"
                root.statusLevel = "success"
                root.updatesAvailable = 0
            }
        }
    }

    Component.onCompleted: {
        backend.checkUpdates()
        backend.listInstalled()
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("App Manager")
        padding: 0

        background: Rectangle {
            color: OrangenaColors.backgroundDark
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Top Header Bar
            Rectangle {
                Layout.fillWidth: true
                height: 72
                color: root.opaqueMode ? OrangenaColors.cardOpaque : OrangenaColors.cardGlass
                
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 10
                        color: OrangenaColors.orangePrimary
                        
                        Text {
                            anchors.centerIn: parent
                            text: "📦"
                            font.pixelSize: 20
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: "Orangena App Manager"
                            font.pixelSize: 18
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }
                        Text {
                            text: root.updatesAvailable > 0 ? 
                                  `${root.updatesAvailable} updates available • Snapshot-protected` : 
                                  "All packages up to date"
                            font.pixelSize: 11
                            color: root.updatesAvailable > 0 ? OrangenaColors.warning : OrangenaColors.amberAccent
                        }
                    }

                    Item { Layout.fillWidth: true }

                    OrangenaButton {
                        text: root.opaqueMode ? "Opaque" : "Glass"
                        primary: false
                        pill: true
                        onClicked: root.opaqueMode = !root.opaqueMode
                    }
                }
            }

            // Navigation Tabs
            Rectangle {
                Layout.fillWidth: true
                height: 50
                color: Qt.darker(OrangenaColors.backgroundDark, 1.1)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    spacing: 8

                    Repeater {
                        model: [
                            {id: "discover", label: "Discover", icon: "🔍"},
                            {id: "installed", label: "Installed", icon: "📋"},
                            {id: "updates", label: `Updates (${root.updatesAvailable})`, icon: "⬆️"}
                        ]
                        
                        delegate: OrangenaButton {
                            text: `${modelData.icon} ${modelData.label}`
                            primary: root.currentView === modelData.id
                            pill: true
                            onClicked: {
                                root.currentView = modelData.id
                                if (modelData.id === "installed") {
                                    backend.listInstalled()
                                } else if (modelData.id === "updates") {
                                    backend.checkUpdates()
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            // Status Bar
            Rectangle {
                visible: root.statusMessage !== ""
                Layout.fillWidth: true
                height: 36
                color: {
                    if (root.statusLevel === "success") return OrangenaColors.success
                    if (root.statusLevel === "error") return OrangenaColors.error
                    if (root.statusLevel === "warning") return OrangenaColors.warning
                    return OrangenaColors.info
                }
                opacity: 0.15

                Text {
                    anchors.centerIn: parent
                    text: root.statusMessage
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: OrangenaColors.textPrimary
                }
            }

            // Main Content Area
            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: {
                    if (root.currentView === "discover") return 0
                    if (root.currentView === "installed") return 1
                    if (root.currentView === "updates") return 2
                    return 0
                }

                // Discover View
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        // Search Bar
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            QQC2.TextField {
                                id: searchField
                                Layout.fillWidth: true
                                height: 42
                                placeholderText: qsTr("Search packages (e.g., firefox, gimp, htop)...")
                                color: OrangenaColors.textPrimary
                                placeholderTextColor: OrangenaColors.textMuted
                                background: Rectangle {
                                    radius: 10
                                    color: OrangenaColors.fieldBg
                                    border.width: searchField.activeFocus ? 1.5 : 1
                                    border.color: searchField.activeFocus ? OrangenaColors.orangePrimary : OrangenaColors.borderSubtle
                                }
                                Keys.onReturnPressed: backend.searchPackages(searchField.text)
                            }

                            OrangenaButton {
                                text: "Search"
                                primary: true
                                onClicked: backend.searchPackages(searchField.text)
                            }
                        }

                        // Package List
                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 10
                            clip: true
                            model: packagesModel

                            delegate: GlassCard {
                                width: ListView.view.width
                                height: 80
                                useGlass: !root.opaqueMode

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 12

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 4

                                        Text {
                                            text: model.name
                                            font.pixelSize: 15
                                            font.weight: Font.Bold
                                            color: OrangenaColors.textPrimary
                                        }
                                        Text {
                                            text: model.version
                                            font.pixelSize: 11
                                            color: OrangenaColors.textMuted
                                        }
                                        Text {
                                            text: model.desc
                                            font.pixelSize: 12
                                            color: OrangenaColors.textSecondary
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Rectangle {
                                        visible: model.installed
                                        width: 70
                                        height: 24
                                        radius: 12
                                        color: OrangenaColors.success
                                        opacity: 0.2
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Installed"
                                            font.pixelSize: 10
                                            font.weight: Font.Bold
                                            color: OrangenaColors.success
                                        }
                                    }

                                    OrangenaButton {
                                        visible: !model.installed
                                        text: "Install"
                                        primary: true
                                        onClicked: backend.installPackage(model.name)
                                    }

                                    OrangenaButton {
                                        visible: model.installed
                                        text: "Remove"
                                        primary: false
                                        danger: true
                                        onClicked: backend.removePackage(model.name)
                                    }
                                }
                            }
                        }
                    }
                }

                // Installed View
                Item {
                    ListView {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 10
                        clip: true
                        model: installedModel

                        delegate: GlassCard {
                            width: ListView.view.width
                            height: 60
                            useGlass: !root.opaqueMode

                            RowLayout {
                                anchors.fill: parent
                                spacing: 12

                                Text {
                                    text: model.name
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: OrangenaColors.textPrimary
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: model.version
                                    font.pixelSize: 12
                                    color: OrangenaColors.textMuted
                                }

                                OrangenaButton {
                                    text: "Remove"
                                    primary: false
                                    danger: true
                                    onClicked: backend.removePackage(model.name)
                                }
                            }
                        }
                    }
                }

                // Updates View
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        GlassCard {
                            Layout.fillWidth: true
                            height: 100
                            useGlass: !root.opaqueMode

                            RowLayout {
                                anchors.fill: parent
                                spacing: 12

                                Rectangle {
                                    width: 50
                                    height: 50
                                    radius: 25
                                    color: root.updatesAvailable > 0 ? OrangenaColors.warning : OrangenaColors.success
                                    opacity: 0.2

                                    Text {
                                        anchors.centerIn: parent
                                        text: root.updatesAvailable > 0 ? "⬆️" : "✓"
                                        font.pixelSize: 24
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Text {
                                        text: root.updatesAvailable > 0 ? 
                                              `${root.updatesAvailable} Updates Available` : 
                                              "System Up to Date"
                                        font.pixelSize: 16
                                        font.weight: Font.Bold
                                        color: OrangenaColors.textPrimary
                                    }
                                    Text {
                                        text: "Pre-update snapshot will be created automatically"
                                        font.pixelSize: 11
                                        color: OrangenaColors.textMuted
                                    }
                                }

                                OrangenaButton {
                                    text: root.updatesAvailable > 0 ? "Update All" : "Check Updates"
                                    primary: root.updatesAvailable > 0
                                    onClicked: {
                                        if (root.updatesAvailable > 0) {
                                            backend.updateSystem()
                                        } else {
                                            backend.checkUpdates()
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            text: "Snapshot Protection"
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }

                        Text {
                            text: "Every package installation, removal, or system update automatically creates a Btrfs snapshot. If something goes wrong, use Recovery Center to roll back."
                            font.pixelSize: 12
                            color: OrangenaColors.textSecondary
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
