// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Orangena Developer Environment Manager
// Create and manage containerized development environments
// Podman/toolbox integration for isolated project workspaces

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import OrangenaComponents 1.0

Kirigami.ApplicationWindow {
    id: root
    width: 1000
    height: 700
    title: qsTr("Orangena Dev Environment Manager")
    color: OrangenaColors.backgroundDark

    property bool opaqueMode: false
    property bool showCreateDialog: false
    property string selectedTemplate: ""
    property string newEnvName: ""
    property string newEnvPath: ""

    ListModel { id: environmentsModel }
    ListModel { id: templatesModel }

    // Simulated backend
    QtObject {
        id: backend
        
        Component.onCompleted: {
            loadTemplates()
            refreshEnvironments()
        }
        
        function loadTemplates() {
            templatesModel.clear()
            const templates = [
                {id: "nodejs", name: "Node.js", version: "20 LTS", desc: "Node.js runtime with npm/yarn", icon: "🟢"},
                {id: "python", name: "Python", version: "3.12", desc: "Python interpreter with pip", icon: "🐍"},
                {id: "rust", name: "Rust", version: "1.75", desc: "Rust toolchain with cargo", icon: "🦀"},
                {id: "go", name: "Go", version: "1.21", desc: "Go programming language", icon: "🔷"},
                {id: "java", name: "Java", version: "OpenJDK 21", desc: "Java Development Kit", icon: "☕"},
                {id: "archlinux", name: "Arch Linux", version: "latest", desc: "Full Arch environment", icon: "🔵"}
            ]
            templates.forEach(t => templatesModel.append(t))
        }
        
        function refreshEnvironments() {
            environmentsModel.clear()
            const envs = [
                {name: "my-web-project", image: "node:20-alpine", status: "running", id: "a1b2c3d4e5f6"},
                {name: "python-ml", image: "python:3.12-slim", status: "exited", id: "f6e5d4c3b2a1"}
            ]
            envs.forEach(e => environmentsModel.append(e))
        }
        
        function createEnvironment(template, name, path) {
            console.log(`Creating ${template} environment: ${name} at ${path}`)
            root.showCreateDialog = false
            refreshEnvironments()
        }
        
        function startEnv(name) {
            console.log(`Starting ${name}`)
            refreshEnvironments()
        }
        
        function stopEnv(name) {
            console.log(`Stopping ${name}`)
            refreshEnvironments()
        }
        
        function deleteEnv(name) {
            console.log(`Deleting ${name}`)
            refreshEnvironments()
        }
        
        function enterEnv(name) {
            console.log(`Opening terminal for ${name}`)
            // Would exec: konsole -e podman exec -it name /bin/sh
        }
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("Dev Environment Manager")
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
                            text: "🛠️"
                            font.pixelSize: 20
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: "Developer Environment Manager"
                            font.pixelSize: 18
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }
                        Text {
                            text: `${environmentsModel.count} environments • Podman containers • Isolated workspaces`
                            font.pixelSize: 11
                            color: OrangenaColors.amberAccent
                        }
                    }

                    Item { Layout.fillWidth: true }

                    OrangenaButton {
                        text: "➕ Create New"
                        primary: true
                        onClicked: root.showCreateDialog = true
                    }

                    OrangenaButton {
                        text: root.opaqueMode ? "Opaque" : "Glass"
                        primary: false
                        pill: true
                        onClicked: root.opaqueMode = !root.opaqueMode
                    }
                }
            }

            // Main Content
            SplitView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                orientation: Qt.Horizontal

                // Left: Environment List
                Item {
                    SplitView.preferredWidth: 450
                    SplitView.minimumWidth: 350

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Text {
                                text: "Your Environments"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: OrangenaColors.textPrimary
                                Layout.fillWidth: true
                            }

                            OrangenaButton {
                                text: "↻ Refresh"
                                primary: false
                                pill: true
                                onClicked: backend.refreshEnvironments()
                            }
                        }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 10
                            clip: true
                            model: environmentsModel

                            delegate: GlassCard {
                                width: ListView.view.width
                                height: 100
                                useGlass: !root.opaqueMode

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Rectangle {
                                            width: 12
                                            height: 12
                                            radius: 6
                                            color: model.status === "running" ? OrangenaColors.success : OrangenaColors.textMuted
                                        }

                                        Text {
                                            text: model.name
                                            font.pixelSize: 15
                                            font.weight: Font.Bold
                                            color: OrangenaColors.textPrimary
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: model.status
                                            font.pixelSize: 11
                                            font.weight: Font.Medium
                                            color: model.status === "running" ? OrangenaColors.success : OrangenaColors.textMuted
                                        }
                                    }

                                    Text {
                                        text: model.image
                                        font.pixelSize: 11
                                        font.family: "monospace"
                                        color: OrangenaColors.textMuted
                                    }

                                    Text {
                                        text: `Container ID: ${model.id}`
                                        font.pixelSize: 10
                                        font.family: "monospace"
                                        color: OrangenaColors.textMuted
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 6

                                        OrangenaButton {
                                            visible: model.status !== "running"
                                            text: "▶ Start"
                                            primary: true
                                            pill: true
                                            onClicked: backend.startEnv(model.name)
                                        }

                                        OrangenaButton {
                                            visible: model.status === "running"
                                            text: "⏸ Stop"
                                            primary: false
                                            pill: true
                                            onClicked: backend.stopEnv(model.name)
                                        }

                                        OrangenaButton {
                                            visible: model.status === "running"
                                            text: "🖥️ Enter"
                                            primary: true
                                            pill: true
                                            onClicked: backend.enterEnv(model.name)
                                        }

                                        Item { Layout.fillWidth: true }

                                        OrangenaButton {
                                            text: "🗑️"
                                            danger: true
                                            pill: true
                                            implicitWidth: 36
                                            onClicked: backend.deleteEnv(model.name)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Right: Template Gallery
                Item {
                    SplitView.fillWidth: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 16

                        Text {
                            text: "Environment Templates"
                            font.pixelSize: 14
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }

                        GridView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            cellWidth: 200
                            cellHeight: 160
                            clip: true
                            model: templatesModel

                            delegate: GlassCard {
                                width: 190
                                height: 150
                                useGlass: !root.opaqueMode

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 8

                                    Text {
                                        text: model.icon
                                        font.pixelSize: 32
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    Text {
                                        text: model.name
                                        font.pixelSize: 14
                                        font.weight: Font.Bold
                                        color: OrangenaColors.textPrimary
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    Text {
                                        text: model.version
                                        font.pixelSize: 10
                                        color: OrangenaColors.textMuted
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    Text {
                                        text: model.desc
                                        font.pixelSize: 10
                                        color: OrangenaColors.textSecondary
                                        wrapMode: Text.WordWrap
                                        horizontalAlignment: Text.AlignHCenter
                                        Layout.fillWidth: true
                                    }

                                    OrangenaButton {
                                        text: "Use"
                                        primary: true
                                        pill: true
                                        Layout.alignment: Qt.AlignHCenter
                                        onClicked: {
                                            root.selectedTemplate = model.id
                                            root.showCreateDialog = true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Create Environment Dialog
        QQC2.Dialog {
            id: createDialog
            visible: root.showCreateDialog
            modal: true
            anchors.centerIn: parent
            width: 500
            height: 300
            title: "Create New Environment"

            background: Rectangle {
                color: OrangenaColors.cardOpaque
                radius: 14
                border.width: 1
                border.color: OrangenaColors.borderOrange
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 16

                Text {
                    text: `Template: ${root.selectedTemplate || "Choose from gallery"}`
                    font.pixelSize: 13
                    color: OrangenaColors.textPrimary
                }

                QQC2.TextField {
                    id: nameField
                    Layout.fillWidth: true
                    placeholderText: "Environment name (e.g., my-project)"
                    color: OrangenaColors.textPrimary
                    background: Rectangle {
                        color: OrangenaColors.fieldBg
                        radius: 8
                        border.color: nameField.activeFocus ? OrangenaColors.orangePrimary : OrangenaColors.borderSubtle
                    }
                }

                QQC2.TextField {
                    id: pathField
                    Layout.fillWidth: true
                    placeholderText: "Project path (e.g., ~/projects/myapp)"
                    color: OrangenaColors.textPrimary
                    background: Rectangle {
                        color: OrangenaColors.fieldBg
                        radius: 8
                        border.color: pathField.activeFocus ? OrangenaColors.orangePrimary : OrangenaColors.borderSubtle
                    }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Item { Layout.fillWidth: true }

                    OrangenaButton {
                        text: "Cancel"
                        primary: false
                        onClicked: root.showCreateDialog = false
                    }

                    OrangenaButton {
                        text: "Create"
                        primary: true
                        enabled: nameField.text.length > 0 && pathField.text.length > 0
                        onClicked: {
                            backend.createEnvironment(root.selectedTemplate, nameField.text, pathField.text)
                            nameField.clear()
                            pathField.clear()
                        }
                    }
                }
            }
        }
    }
}
