// Orangena System Recovery Center
// Snapshot, rollback, package repair, and boot-health workflows
// Design: orange-on-charcoal glass, opaque fallback
// Security: privileged actions via polkit, user confirmation required

import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.components 3.0 as PlasmaComponents

Kirigami.ApplicationWindow {
    id: root
    width: 900
    height: 600
    title: qsTr("Orangena Recovery Center")
    icon: "org.orangena.recovery"

    globalPalette.group === Kirigami.Theme.Dark ? Kirigami.Theme.darkTheme : Kirigami.Theme.lightTheme

    pageStack.initialPage: Kirigami.ScrollablePage {
        title: qsTr("System Recovery Center")
        subtitle: qsTr("Snapshot, rollback, and repair workflows")

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.topMargin: 24
            spacing: 20

            // Header card
            Rectangle {
                Layout.fillWidth: true
                height: 120
                color: "#2A2A2E"
                radius: 12
                border.color: "#FF8C00"
                border.width: 1

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "Recovery Center"
                        font.pointSize: 24
                        font.weight: Font.Bold
                        color: "#FFFFFF"
                    }

                    Text {
                        text: "Btrfs subvolume: @  •  Kernel: 7.3.11-arch1-2"
                        font.pointSize: 12
                        color: "#CCCCCC"
                    }

                    Text {
                        text: "Snapshots are not backups. Root rollback does not restore /home."
                        font.pointSize: 10
                        color: "#FFB347"
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Snapshot list
            GroupBox {
                title: qsTr("Snapshots")
                Layout.fillWidth: true
                Layout.minimumHeight: 200

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.topMargin: 16
                    anchors.bottomMargin: 16
                    spacing: 12

                    // Snapshot entries (placeholder — populated from snapper)
                    RowLayout {
                        Text {
                            text: "#1  baseline-2026-12-27-0942"
                            font.pointSize: 14
                            color: "#FFFFFF"
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "Sun 27 Dec 2026 09:42 AM"
                            font.pointSize: 12
                            color: "#888888"
                        }
                        PlasmaComponents.Button {
                            text: qsTr("Boot")
                            width: 80
                            flat: true
                            contentItem: Text { text: "Boot"; color: "#FF8C00"; font.bold: true }
                            background: Rectangle { color: "transparent" }
                        }
                        PlasmaComponents.Button {
                            text: qsTr("Delete")
                            width: 80
                            flat: true
                            contentItem: Text { text: "Delete"; color: "#CC4444" }
                            background: Rectangle { color: "transparent" }
                        }
                    }

                    RowLayout {
                        Text {
                            text: "#0  current (running system)"
                            font.pointSize: 14
                            color: "#44FF44"
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "Active subvolume @"
                            font.pointSize: 12
                            color: "#888888"
                        }
                    }
                }
            }

            // Rollback action
            GroupBox {
                title: qsTr("Rollback")
                Layout.fillWidth: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.topMargin: 16
                    anchors.bottomMargin: 16
                    spacing: 12

                    Text {
                        text: "Roll back to the selected snapshot. This requires polkit authentication."
                        font.pointSize: 12
                        color: "#CCCCCC"
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        PlasmaComponents.Button {
                            id: rollbackButton
                            text: qsTr("Roll Back to Snapshot #1")
                            Layout.fillWidth: true
                            height: 44
                            flat: true
                            contentItem: Text {
                                text: rollbackButton.text
                                color: "#FFFFFF"
                                font.bold: true
                            }
                            background: Rectangle {
                                color: rollbackButton.enabled ? "#FF8C00" : "#444444"
                                radius: 8
                            }
                            enabled: true
                            onClicked: {
                                // Confirmation dialog required before rollback
                                confirmDialog.open()
                            }
                        }
                    }
                }
            }

            // Confirmation dialog
            PlasmaComponents.Dialog {
                id: confirmDialog
                title: qsTr("Confirm Rollback")
                text: qsTr("This will restart your system into snapshot #1 (baseline-2026-12-27-0942). "
                           + "Root rollback does not restore /home. Continue?")
                standardButtons: PlasmaComponents.StandardButton.Yes | PlasmaComponents.StandardButton.No
                onAccepted: {
                    // polkit-authenticated rollback would go here
                    statusText.text = "Rollback initiated (polkit authentication required)"
                    statusText.color = "#FFB347"
                }
                onRejected: {
                    statusText.text = "Rollback cancelled"
                    statusText.color = "#CCCCCC"
                }
            }

            // Status message
            Text {
                id: statusText
                text: "Ready"
                font.pointSize: 12
                color: "#44FF44"
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }
}
