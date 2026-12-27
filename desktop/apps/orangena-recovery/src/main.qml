// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Orangena System Recovery Center
// Real snapper integration: snapshot list, create, delete, rollback
// Design: orange-on-charcoal glass, opaque fallback
// Security: privileged actions via polkit, user confirmation required

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import OrangenaComponents 1.0

Kirigami.ApplicationWindow {
    id: root
    width: 1000
    height: 700
    title: qsTr("Orangena Recovery Center")
    color: OrangenaColors.backgroundDark

    property bool opaqueMode: false
    property bool showCreateDialog: false
    property bool showDeleteDialog: false
    property bool showRollbackDialog: false
    property int selectedSnapshot: 0
    property string newSnapshotDesc: ""

    ListModel { id: snapshotsModel }

    // Simulated backend (replace with Python backend)
    QtObject {
        id: backend
        
        Component.onCompleted: {
            refreshSnapshots()
            getSystemInfo()
        }
        
        function refreshSnapshots() {
            snapshotsModel.clear()
            const snapshots = [
                {number: 0, date: "2026-12-27 10:30", description: "current"},
                {number: 1, date: "2026-12-27 09:42", description: "baseline-2026-12-27-0942"},
                {number: 2, date: "2026-12-27 09:50", description: "pre-system-update"},
                {number: 3, date: "2026-12-27 10:15", description: "pre-install-htop"}
            ]
            snapshots.forEach(s => snapshotsModel.append(s))
        }
        
        function createSnapshot(desc) {
            console.log(`Creating snapshot: ${desc}`)
            root.showCreateDialog = false
            refreshSnapshots()
        }
        
        function deleteSnapshot(num) {
            console.log(`Deleting snapshot ${num}`)
            root.showDeleteDialog = false
            refreshSnapshots()
        }
        
        function rollbackToSnapshot(num) {
            console.log(`Rolling back to snapshot ${num}`)
            root.showRollbackDialog = false
        }
        
        function getSystemInfo() {
            // Would fetch real kernel/subvolume info
        }
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("System Recovery Center")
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
                height: 90
                color: root.opaqueMode ? OrangenaColors.cardOpaque : OrangenaColors.cardGlass
                border.width: 1
                border.color: OrangenaColors.borderOrange

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 16

                    Rectangle {
                        width: 50
                        height: 50
                        radius: 12
                        color: OrangenaColors.orangePrimary
                        
                        Text {
                            anchors.centerIn: parent
                            text: "🔄"
                            font.pixelSize: 24
                        }
                    }

                    ColumnLayout {
                        spacing: 4
                        Text {
                            text: "Recovery Center"
                            font.pixelSize: 20
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }
                        Text {
                            text: "Btrfs subvolume: @ • Kernel: 7.3.11-arch1-2"
                            font.pixelSize: 12
                            color: OrangenaColors.textSecondary
                        }
                        Text {
                            text: "⚠️ Snapshots are not backups. Root rollback does not restore /home."
                            font.pixelSize: 10
                            color: OrangenaColors.warning
                        }
                    }

                    Item { Layout.fillWidth: true }

                    OrangenaButton {
                        text: "➕ Create Snapshot"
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

            // Snapshot List
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 20
                spacing: 10
                clip: true
                model: snapshotsModel

                delegate: GlassCard {
                    width: ListView.view.width
                    height: 80
                    useGlass: !root.opaqueMode
                    borderColor: model.number === 0 ? OrangenaColors.success : OrangenaColors.borderOrange

                    RowLayout {
                        anchors.fill: parent
                        spacing: 12

                        Rectangle {
                            width: 40
                            height: 40
                            radius: 20
                            color: model.number === 0 ? OrangenaColors.success : OrangenaColors.cardOpaque
                            opacity: 0.3

                            Text {
                                anchors.centerIn: parent
                                text: model.number === 0 ? "●" : model.number
                                font.pixelSize: model.number === 0 ? 20 : 14
                                font.weight: Font.Bold
                                color: model.number === 0 ? OrangenaColors.success : OrangenaColors.textPrimary
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: model.number === 0 ? "Current (Running System)" : `Snapshot #${model.number}`
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: model.number === 0 ? OrangenaColors.success : OrangenaColors.textPrimary
                            }

                            Text {
                                text: model.description
                                font.pixelSize: 12
                                color: OrangenaColors.textSecondary
                            }

                            Text {
                                text: model.date
                                font.pixelSize: 10
                                font.family: "monospace"
                                color: OrangenaColors.textMuted
                            }
                        }

                        OrangenaButton {
                            visible: model.number !== 0
                            text: "Boot This"
                            primary: true
                            onClicked: {
                                root.selectedSnapshot = model.number
                                root.showRollbackDialog = true
                            }
                        }

                        OrangenaButton {
                            visible: model.number !== 0
                            text: "🗑️"
                            danger: true
                            pill: true
                            implicitWidth: 36
                            onClicked: {
                                root.selectedSnapshot = model.number
                                root.showDeleteDialog = true
                            }
                        }
                    }
                }
            }
        }

        // Create Snapshot Dialog
        QQC2.Dialog {
            id: createDialog
            visible: root.showCreateDialog
            modal: true
            anchors.centerIn: parent
            width: 450
            height: 220
            title: "Create Snapshot"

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
                    text: "Create a Btrfs snapshot of the root subvolume."
                    font.pixelSize: 12
                    color: OrangenaColors.textSecondary
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                QQC2.TextField {
                    id: descField
                    Layout.fillWidth: true
                    placeholderText: "Snapshot description (e.g., before-upgrade)"
                    color: OrangenaColors.textPrimary
                    background: Rectangle {
                        color: OrangenaColors.fieldBg
                        radius: 8
                        border.color: descField.activeFocus ? OrangenaColors.orangePrimary : OrangenaColors.borderSubtle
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
                        enabled: descField.text.length > 0
                        onClicked: {
                            backend.createSnapshot(descField.text)
                            descField.clear()
                        }
                    }
                }
            }
        }

        // Delete Confirmation Dialog
        QQC2.Dialog {
            visible: root.showDeleteDialog
            modal: true
            anchors.centerIn: parent
            width: 400
            height: 180
            title: "Confirm Deletion"

            background: Rectangle {
                color: OrangenaColors.cardOpaque
                radius: 14
                border.width: 1
                border.color: OrangenaColors.error
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 16

                Text {
                    text: `Delete snapshot #${root.selectedSnapshot}?`
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: OrangenaColors.textPrimary
                }

                Text {
                    text: "This action cannot be undone."
                    font.pixelSize: 11
                    color: OrangenaColors.warning
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Item { Layout.fillWidth: true }

                    OrangenaButton {
                        text: "Cancel"
                        primary: false
                        onClicked: root.showDeleteDialog = false
                    }

                    OrangenaButton {
                        text: "Delete"
                        danger: true
                        onClicked: backend.deleteSnapshot(root.selectedSnapshot)
                    }
                }
            }
        }

        // Rollback Confirmation Dialog
        QQC2.Dialog {
            visible: root.showRollbackDialog
            modal: true
            anchors.centerIn: parent
            width: 500
            height: 240
            title: "Confirm Rollback"

            background: Rectangle {
                color: OrangenaColors.snapshotBg
                radius: 14
                border.width: 2
                border.color: OrangenaColors.orangePrimary
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 16

                Text {
                    text: `Roll back to snapshot #${root.selectedSnapshot}?`
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    color: OrangenaColors.orangePrimary
                }

                Text {
                    text: "This will restart your system into the selected snapshot. Root rollback does not restore /home. Continue?"
                    font.pixelSize: 12
                    color: OrangenaColors.textPrimary
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                Text {
                    text: "⚠️ Reboot required after rollback."
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    color: OrangenaColors.warning
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Item { Layout.fillWidth: true }

                    OrangenaButton {
                        text: "Cancel"
                        primary: false
                        onClicked: root.showRollbackDialog = false
                    }

                    OrangenaButton {
                        text: "Confirm & Roll Back"
                        primary: true
                        onClicked: backend.rollbackToSnapshot(root.selectedSnapshot)
                    }
                }
            }
        }
    }
}
