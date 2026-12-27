// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Orangena System Monitor (Phase 4 Stub)
// Real-time metrics viewer with charts
// Note: ML anomaly detection will be implemented in Phase 6

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import OrangenaComponents 1.0

Kirigami.ApplicationWindow {
    id: root
    width: 1000
    height: 700
    title: qsTr("Orangena System Monitor")
    color: OrangenaColors.backgroundDark

    property bool opaqueMode: false
    property int cpuUsage: 45
    property int memUsage: 62
    property int diskUsage: 38
    property int netUsage: 15

    Timer {
        id: updateTimer
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            root.cpuUsage = Math.min(100, Math.max(0, root.cpuUsage + Math.random() * 20 - 10))
            root.memUsage = Math.min(100, Math.max(0, root.memUsage + Math.random() * 10 - 5))
            root.diskUsage = Math.min(100, Math.max(0, root.diskUsage + Math.random() * 4 - 2))
            root.netUsage = Math.min(100, Math.max(0, root.netUsage + Math.random() * 30 - 15))
        }
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("System Monitor")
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
                            text: "📊"
                            font.pixelSize: 20
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Text {
                            text: "Orangena System Monitor"
                            font.pixelSize: 18
                            font.weight: Font.Bold
                            color: OrangenaColors.textPrimary
                        }
                        Text {
                            text: "Real-time metrics • ML anomaly detection: Phase 6"
                            font.pixelSize: 11
                            color: OrangenaColors.amberAccent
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

            // Main Content
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 20
                columns: 2
                rowSpacing: 16
                columnSpacing: 16

                // CPU Card
                GlassCard {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200
                    useGlass: !root.opaqueMode

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: "🔥 CPU Usage"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: OrangenaColors.textPrimary
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: `${root.cpuUsage}%`
                                font.pixelSize: 24
                                font.weight: Font.Bold
                                color: root.cpuUsage > 80 ? OrangenaColors.error : OrangenaColors.orangePrimary
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 20
                            radius: 10
                            color: OrangenaColors.fieldBg

                            Rectangle {
                                width: parent.width * (root.cpuUsage / 100)
                                height: parent.height
                                radius: 10
                                color: root.cpuUsage > 80 ? OrangenaColors.error : OrangenaColors.orangePrimary
                            }
                        }

                        Text {
                            text: "4 cores / 8 threads"
                            font.pixelSize: 11
                            color: OrangenaColors.textMuted
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // Memory Card
                GlassCard {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200
                    useGlass: !root.opaqueMode

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: "🧠 Memory Usage"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: OrangenaColors.textPrimary
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: `${root.memUsage}%`
                                font.pixelSize: 24
                                font.weight: Font.Bold
                                color: root.memUsage > 85 ? OrangenaColors.error : OrangenaColors.info
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 20
                            radius: 10
                            color: OrangenaColors.fieldBg

                            Rectangle {
                                width: parent.width * (root.memUsage / 100)
                                height: parent.height
                                radius: 10
                                color: root.memUsage > 85 ? OrangenaColors.error : OrangenaColors.info
                            }
                        }

                        Text {
                            text: `${(root.memUsage * 0.16).toFixed(1)} GB / 16 GB`
                            font.pixelSize: 11
                            color: OrangenaColors.textMuted
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // Disk Card
                GlassCard {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200
                    useGlass: !root.opaqueMode

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: "💾 Disk Usage"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: OrangenaColors.textPrimary
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: `${root.diskUsage}%`
                                font.pixelSize: 24
                                font.weight: Font.Bold
                                color: root.diskUsage > 90 ? OrangenaColors.warning : OrangenaColors.success
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 20
                            radius: 10
                            color: OrangenaColors.fieldBg

                            Rectangle {
                                width: parent.width * (root.diskUsage / 100)
                                height: parent.height
                                radius: 10
                                color: root.diskUsage > 90 ? OrangenaColors.warning : OrangenaColors.success
                            }
                        }

                        Text {
                            text: `${(root.diskUsage * 10.0).toFixed(1)} GB / 1 TB (Btrfs)`
                            font.pixelSize: 11
                            color: OrangenaColors.textMuted
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // Network Card
                GlassCard {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200
                    useGlass: !root.opaqueMode

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: "🌐 Network Activity"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: OrangenaColors.textPrimary
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: `${(root.netUsage * 1.2).toFixed(1)} MB/s`
                                font.pixelSize: 20
                                font.weight: Font.Bold
                                color: OrangenaColors.amberAccent
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 20
                            radius: 10
                            color: OrangenaColors.fieldBg

                            Rectangle {
                                width: parent.width * (root.netUsage / 100)
                                height: parent.height
                                radius: 10
                                color: OrangenaColors.amberAccent
                            }
                        }

                        Text {
                            text: "enp0s3 (NAT) • Connected"
                            font.pixelSize: 11
                            color: OrangenaColors.textMuted
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // ML Anomaly Detection Note (Phase 6 Placeholder)
                GlassCard {
                    Layout.columnSpan: 2
                    Layout.fillWidth: true
                    Layout.preferredHeight: 120
                    useGlass: !root.opaqueMode
                    borderColor: OrangenaColors.info

                    RowLayout {
                        anchors.fill: parent
                        spacing: 16

                        Rectangle {
                            width: 60
                            height: 60
                            radius: 30
                            color: OrangenaColors.info
                            opacity: 0.2

                            Text {
                                anchors.centerIn: parent
                                text: "🤖"
                                font.pixelSize: 28
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                text: "ML Anomaly Detection (Coming in Phase 6)"
                                font.pixelSize: 15
                                font.weight: Font.Bold
                                color: OrangenaColors.info
                            }

                            Text {
                                text: "Machine learning models will analyze system metrics to detect unusual patterns and predict potential issues before they become critical."
                                font.pixelSize: 12
                                color: OrangenaColors.textSecondary
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Text {
                                text: "• Offline scikit-learn models • Explainable alerts • No automatic actions"
                                font.pixelSize: 10
                                color: OrangenaColors.textMuted
                            }
                        }
                    }
                }
            }
        }
    }
}
