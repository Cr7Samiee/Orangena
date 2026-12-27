// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Orangena Privacy Dashboard
// View app permissions, firewall status, services, network connections
// Clean transparency tool - no ML/AI, just facts

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import OrangenaComponents 1.0

Kirigami.ApplicationWindow {
    id: root
    width: 1000
    height: 700
    title: qsTr("Orangena Privacy Dashboard")
    color: OrangenaColors.backgroundDark

    property bool opaqueMode: false
    property string currentTab: "firewall"  // firewall, services, network, permissions
    property bool firewallEnabled: false
    property string firewallBackend: "ufw"

    ListModel { id: servicesModel }
    ListModel { id: connectionsModel }
    ListModel { id: polkitModel }
    ListModel { id: appsModel }

    // Simulated backend
    QtObject {
        id: backend
        
        Component.onCompleted: {
            updateFirewallStatus()
            updateServices()
        }
        
        function updateFirewallStatus() {
            // Simulate firewall status
            root.firewallEnabled = true
            root.firewallBackend = "ufw"
        }
        
        function toggleFirewall() {
            root.firewallEnabled = !root.firewallEnabled
        }
        
        function updateServices() {
            servicesModel.clear()
            const services = [
                {name: "NetworkManager", desc: "Network connection manager"},
                {name: "sddm", desc: "Display manager"},
                {name: "systemd-timesyncd", desc: "Network time sync"},
                {name: "dbus", desc: "System message bus"},
                {name: "polkit", desc: "Authorization manager"}
            ]
            services.forEach(s => servicesModel.append(s))
        }
        
        function updateNetwork() {
            connectionsModel.clear()
            const conns = [
                {proto: "tcp", state: "ESTABLISHED", local: "192.168.1.100:443", remote: "1.1.1.1:443"},
                {proto: "udp", state: "OPEN", local: "192.168.1.100:53", remote: "8.8.8.8:53"}
            ]
            conns.forEach(c => connectionsModel.append(c))
        }
        
        function updatePolkit() {
            polkitModel.clear()
            const actions = [
                {id: "org.orangena.recovery.rollback", vendor: "orangena"},
                {id: "org.orangena.appmanager.install", vendor: "orangena"},
                {id: "org.freedesktop.NetworkManager.settings", vendor: "freedesktop"}
            ]
            actions.forEach(a => polkitModel.append(a))
        }
        
        function updateApps() {
            appsModel.clear()
            const apps = [
                {name: "Firefox", network: true, audio: true, camera: false},
                {name: "Dolphin", network: true, audio: false, camera: false},
                {name: "Konsole", network: true, audio: true, camera: false},
                {name: "VLC", network: true, audio: true, camera: true}
            ]
            apps.forEach(a => appsModel.append(a))
        }
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("Privacy Dashboard")
        padding: 0

        background: Rectangle {
            color: OrangenaColors.backgroundDark
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Top Header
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
                            text: "🔒"
                            font.pixelSize: 20
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: "Orangena Privacy Dashboard"
                            font.pixelSize: 18
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }
                        Text {
                            text: `Firewall: ${root.firewallEnabled ? "Active" : "Inactive"} • ${root.firewallBackend} • No telemetry`
                            font.pixelSize: 11
                            color: root.firewallEnabled ? OrangenaColors.success : OrangenaColors.warning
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
                            {id: "firewall", label: "Firewall", icon: "🛡️"},
                            {id: "services", label: "Services", icon: "⚙️"},
                            {id: "network", label: "Network", icon: "🌐"},
                            {id: "permissions", label: "Permissions", icon: "🔑"}
                        ]
                        
                        delegate: OrangenaButton {
                            text: `${modelData.icon} ${modelData.label}`
                            primary: root.currentTab === modelData.id
                            pill: true
                            onClicked: {
                                root.currentTab = modelData.id
                                if (modelData.id === "services") backend.updateServices()
                                else if (modelData.id === "network") backend.updateNetwork()
                                else if (modelData.id === "permissions") {
                                    backend.updatePolkit()
                                    backend.updateApps()
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }
            }

            // Main Content
            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: {
                    if (root.currentTab === "firewall") return 0
                    if (root.currentTab === "services") return 1
                    if (root.currentTab === "network") return 2
                    if (root.currentTab === "permissions") return 3
                    return 0
                }

                // Firewall Tab
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        GlassCard {
                            Layout.fillWidth: true
                            height: 120
                            useGlass: !root.opaqueMode

                            RowLayout {
                                anchors.fill: parent
                                spacing: 16

                                Rectangle {
                                    width: 60
                                    height: 60
                                    radius: 30
                                    color: root.firewallEnabled ? OrangenaColors.success : OrangenaColors.error
                                    opacity: 0.2

                                    Text {
                                        anchors.centerIn: parent
                                        text: root.firewallEnabled ? "🛡️" : "⚠️"
                                        font.pixelSize: 28
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Text {
                                        text: root.firewallEnabled ? "Firewall Active" : "Firewall Disabled"
                                        font.pixelSize: 18
                                        font.weight: Font.Bold
                                        color: OrangenaColors.textPrimary
                                    }
                                    Text {
                                        text: `Backend: ${root.firewallBackend} • Incoming: Blocked • Outgoing: Allowed`
                                        font.pixelSize: 12
                                        color: OrangenaColors.textMuted
                                    }
                                    Text {
                                        text: "Controls network traffic to protect your system from unauthorized access"
                                        font.pixelSize: 11
                                        color: OrangenaColors.textSecondary
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                }

                                OrangenaButton {
                                    text: root.firewallEnabled ? "Disable" : "Enable"
                                    primary: !root.firewallEnabled
                                    danger: root.firewallEnabled
                                    onClicked: backend.toggleFirewall()
                                }
                            }
                        }

                        Text {
                            text: "Firewall Rules"
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }

                        GlassCard {
                            Layout.fillWidth: true
                            height: 60
                            useGlass: !root.opaqueMode

                            RowLayout {
                                anchors.fill: parent
                                spacing: 12

                                Text {
                                    text: "22/tcp"
                                    font.pixelSize: 13
                                    font.family: "monospace"
                                    color: OrangenaColors.textPrimary
                                }
                                Text {
                                    text: "ALLOW"
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    color: OrangenaColors.success
                                }
                                Text {
                                    text: "SSH (Secure Shell)"
                                    font.pixelSize: 12
                                    color: OrangenaColors.textSecondary
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // Services Tab
                Item {
                    ListView {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 10
                        clip: true
                        model: servicesModel

                        delegate: GlassCard {
                            width: ListView.view.width
                            height: 60
                            useGlass: !root.opaqueMode

                            RowLayout {
                                anchors.fill: parent
                                spacing: 12

                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: OrangenaColors.success
                                }

                                Text {
                                    text: model.name
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    color: OrangenaColors.textPrimary
                                    Layout.preferredWidth: 200
                                }

                                Text {
                                    text: model.desc
                                    font.pixelSize: 12
                                    color: OrangenaColors.textSecondary
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: "running"
                                    font.pixelSize: 11
                                    color: OrangenaColors.success
                                }
                            }
                        }
                    }
                }

                // Network Tab
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Text {
                                text: "Active Network Connections"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: OrangenaColors.textPrimary
                                Layout.fillWidth: true
                            }

                            OrangenaButton {
                                text: "Refresh"
                                primary: false
                                pill: true
                                onClicked: backend.updateNetwork()
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 10
                            clip: true
                            model: connectionsModel

                            delegate: GlassCard {
                                width: ListView.view.width
                                height: 60
                                useGlass: !root.opaqueMode

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 12

                                    Text {
                                        text: model.proto
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                        color: OrangenaColors.orangePrimary
                                        Layout.preferredWidth: 40
                                    }

                                    Text {
                                        text: model.state
                                        font.pixelSize: 11
                                        color: OrangenaColors.success
                                        Layout.preferredWidth: 100
                                    }

                                    Text {
                                        text: model.local
                                        font.pixelSize: 11
                                        font.family: "monospace"
                                        color: OrangenaColors.textPrimary
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: "→"
                                        font.pixelSize: 11
                                        color: OrangenaColors.textMuted
                                    }

                                    Text {
                                        text: model.remote
                                        font.pixelSize: 11
                                        font.family: "monospace"
                                        color: OrangenaColors.textSecondary
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }
                }

                // Permissions Tab
                Item {
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        Text {
                            text: "Application Permissions"
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }

                        Repeater {
                            model: 4
                            delegate: GlassCard {
                                Layout.fillWidth: true
                                height: 70
                                useGlass: !root.opaqueMode

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 12

                                    Text {
                                        text: ["Firefox", "Dolphin", "Konsole", "VLC"][index]
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: OrangenaColors.textPrimary
                                        Layout.preferredWidth: 120
                                    }

                                    Rectangle {
                                        width: 60
                                        height: 24
                                        radius: 12
                                        color: OrangenaColors.success
                                        opacity: 0.2
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "🌐 Net"
                                            font.pixelSize: 10
                                            color: OrangenaColors.success
                                        }
                                    }

                                    Rectangle {
                                        visible: index !== 1
                                        width: 60
                                        height: 24
                                        radius: 12
                                        color: OrangenaColors.info
                                        opacity: 0.2
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "🔊 Audio"
                                            font.pixelSize: 10
                                            color: OrangenaColors.info
                                        }
                                    }

                                    Rectangle {
                                        visible: index === 3
                                        width: 60
                                        height: 24
                                        radius: 12
                                        color: OrangenaColors.warning
                                        opacity: 0.2
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "📷 Cam"
                                            font.pixelSize: 10
                                            color: OrangenaColors.warning
                                        }
                                    }

                                    Item { Layout.fillWidth: true }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
