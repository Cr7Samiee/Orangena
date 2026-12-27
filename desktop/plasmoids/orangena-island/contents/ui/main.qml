// Orangena Island — Expandable Top Status & Quick-Settings Pill (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png
// Features: centered status pill (Orangena • AI • Ready), 6 orange-themed tabs
//           (Music, Alerts, AI, System, Downloads, Controls), media controls, opaque fallback.

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property bool expandedPanel: false
    property string activeTab: "Music"
    property bool isPlaying: false
    property bool opaqueFallback: false
    property bool wifiEnabled: true
    property bool bluetoothEnabled: true
    property bool nightLightEnabled: false
    property bool dndEnabled: false
    property string statusLabel: "AI • Ready"
    property string mediaTitle: "Media Ready"
    property string mediaArtist: "Connect any media player (Firefox, VLC, Spotify)"
    property string systemInfo: "Root subvolume: @ • Wayland / Plasma 6"

    P5Support.DataSource {
        id: cmdRunner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            var out = (data["stdout"] || "").trim()
            if (sourceName.indexOf("playerctl metadata") !== -1 && out.length > 0) {
                var parts = out.split("|")
                root.mediaTitle = parts[0] || "Media Ready"
                root.mediaArtist = parts[1] || "Playing via MPRIS"
            } else if (sourceName.indexOf("uname -r") !== -1 && out.length > 0) {
                root.systemInfo = out
            }
            disconnectSource(sourceName)
        }
    }

    function runCmd(cmd) {
        cmdRunner.connectSource(cmd + " >/dev/null 2>&1 &")
    }

    function refreshLiveStatus() {
        cmdRunner.connectSource("playerctl metadata --format '{{title}}|{{artist}}' 2>/dev/null || true")
        cmdRunner.connectSource("uname -r")
    }

    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: "#FFB347"
    readonly property color surfaceColor: opaqueFallback ? "#1E1E22" : "#E61E1E22"
    readonly property color cardColor: opaqueFallback ? "#2A2A2E" : "#CC2A2A2E"
    readonly property color textPrimary: "#F5F1EA"
    readonly property color textMuted: "#B8AFA5"

    implicitWidth: expandedPanel ? 540 : 280
    implicitHeight: expandedPanel ? 250 : 48
    preferredRepresentation: fullRepresentation

    component IslandButton: QQC2.Button {
        id: btn
        property bool active: false
        property bool isPrimary: false
        property int radiusValue: 999

        implicitHeight: 30
        implicitWidth: Math.max(54, labelText.implicitWidth + 20)
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: btn.radiusValue
            color: {
                if (btn.isPrimary || btn.active) {
                    return btn.pressed ? "#E07600" : (btn.hovered ? "#FFA333" : "#FF8C00")
                }
                return btn.pressed ? "#38383E" : (btn.hovered ? "#323238" : "#2A2A2E")
            }
            border.width: (btn.isPrimary || btn.active) ? 0 : 1
            border.color: btn.activeFocus ? "#FFB347" : "#33FFFFFF"
        }

        contentItem: Text {
            id: labelText
            text: btn.text
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: (btn.isPrimary || btn.active) ? Font.DemiBold : Font.Medium
            color: (btn.isPrimary || btn.active) ? "#1A1A1E" : "#F5F1EA"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    fullRepresentation: Item {
        id: container
        implicitWidth: root.expandedPanel ? 540 : 280
        implicitHeight: root.expandedPanel ? 250 : 48

        Keys.onEscapePressed: root.expandedPanel = false

        ColumnLayout {
            anchors.fill: parent
            spacing: 8

            // Centered Top Pill (matches desktop-overview.png)
            Rectangle {
                id: topPill
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 260
                Layout.preferredHeight: 40
                radius: 20
                color: root.surfaceColor
                border.width: 1
                border.color: root.expandedPanel ? root.orangePrimary : "#66FF8C00"

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.expandedPanel = !root.expandedPanel
                        if (root.expandedPanel) {
                            root.refreshLiveStatus()
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Rectangle {
                        width: 20
                        height: 20
                        radius: 10
                        color: "#22FF8C00"
                        border.width: 1.5
                        border.color: root.orangePrimary

                        Rectangle {
                            width: 7
                            height: 7
                            radius: 3.5
                            color: root.orangePrimary
                            anchors.centerIn: parent
                        }
                    }

                    Text {
                        text: "Orangena"
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: root.textPrimary
                    }

                    Text {
                        text: "•  " + root.statusLabel
                        font.family: "Inter"
                        font.pixelSize: 12
                        color: root.amberAccent
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }

                    Text {
                        text: root.expandedPanel ? "▲" : "▼"
                        font.pixelSize: 10
                        color: root.orangePrimary
                    }
                }
            }

            // Expandable 6-Tab Card
            Rectangle {
                id: expandedCard
                visible: root.expandedPanel
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 18
                color: root.surfaceColor
                border.width: 1
                border.color: "#88FF8C00"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: ["Music", "Alerts", "AI", "System", "Downloads", "Controls"]
                            delegate: IslandButton {
                                text: modelData
                                active: root.activeTab === modelData
                                onClicked: root.activeTab = modelData
                            }
                        }

                        Item { Layout.fillWidth: true }

                        IslandButton {
                            text: "✕"
                            implicitWidth: 30
                            implicitHeight: 30
                            onClicked: root.expandedPanel = false
                        }
                    }

                    // Music
                    RowLayout {
                        visible: root.activeTab === "Music"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 14

                        Rectangle {
                            width: 56
                            height: 56
                            radius: 12
                            color: root.cardColor
                            border.width: 1
                            border.color: "#55FF8C00"
                            Text {
                                anchors.centerIn: parent
                                text: "♫"
                                font.pixelSize: 22
                                color: root.orangePrimary
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: root.mediaTitle
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                color: root.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: root.mediaArtist
                                font.pixelSize: 11
                                color: root.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                height: 4
                                radius: 2
                                color: "#33FFFFFF"
                                Rectangle {
                                    width: root.isPlaying ? parent.width * 0.55 : parent.width * 0.2
                                    height: parent.height
                                    radius: 2
                                    color: root.orangePrimary
                                }
                            }
                        }

                        RowLayout {
                            spacing: 6
                            IslandButton {
                                text: "⏮"
                                implicitWidth: 34
                                implicitHeight: 34
                                onClicked: root.runCmd("playerctl previous")
                            }
                            IslandButton {
                                text: root.isPlaying ? "⏸" : "▶"
                                isPrimary: true
                                implicitWidth: 40
                                implicitHeight: 40
                                onClicked: {
                                    root.isPlaying = !root.isPlaying
                                    root.runCmd("playerctl play-pause")
                                }
                            }
                            IslandButton {
                                text: "⏭"
                                implicitWidth: 34
                                implicitHeight: 34
                                onClicked: root.runCmd("playerctl next")
                            }
                        }
                    }

                    // Alerts
                    ColumnLayout {
                        visible: root.activeTab === "Alerts"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 4
                        Text { text: "No active alerts"; font.pixelSize: 14; font.weight: Font.DemiBold; color: root.textPrimary }
                        Text { text: "System notifications and update notices will appear here."; font.pixelSize: 11; color: root.textMuted }
                    }

                    // AI
                    RowLayout {
                        visible: root.activeTab === "AI"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 12
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: "Orangena AI (Local-First)"; font.pixelSize: 14; font.weight: Font.DemiBold; color: root.textPrimary }
                            Text { text: "Offline mode ready. Cloud providers disabled by default."; font.pixelSize: 11; color: root.textMuted; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }
                        IslandButton {
                            text: "Open Assistant"
                            isPrimary: true
                            radiusValue: 10
                            onClicked: root.runCmd("orangena-assistant")
                        }
                    }

                    // System
                    RowLayout {
                        visible: root.activeTab === "System"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 12
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: "System Health & Snapshots"; font.pixelSize: 14; font.weight: Font.DemiBold; color: root.textPrimary }
                            Text { text: "Kernel: " + root.systemInfo + " • Snapper active • Plasma 6"; font.pixelSize: 11; color: root.textMuted }
                        }
                        IslandButton {
                            text: "Recovery Center"
                            isPrimary: true
                            radiusValue: 10
                            onClicked: root.runCmd("orangena-recovery")
                        }
                    }

                    // Downloads
                    ColumnLayout {
                        visible: root.activeTab === "Downloads"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 4
                        Text { text: "No active downloads"; font.pixelSize: 14; font.weight: Font.DemiBold; color: root.textPrimary }
                        Text { text: "Package downloads and ISO transfers will appear here."; font.pixelSize: 11; color: root.textMuted }
                    }

                    // Controls
                    GridLayout {
                        visible: root.activeTab === "Controls"
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        columns: 3
                        rowSpacing: 8
                        columnSpacing: 8

                        IslandButton {
                            text: root.wifiEnabled ? "Wi-Fi: On" : "Wi-Fi: Off"
                            active: root.wifiEnabled
                            radiusValue: 10
                            Layout.fillWidth: true
                            onClicked: {
                                root.wifiEnabled = !root.wifiEnabled
                                root.runCmd("nmcli radio wifi " + (root.wifiEnabled ? "on" : "off"))
                            }
                        }
                        IslandButton {
                            text: root.bluetoothEnabled ? "Bluetooth: On" : "Bluetooth: Off"
                            active: root.bluetoothEnabled
                            radiusValue: 10
                            Layout.fillWidth: true
                            onClicked: {
                                root.bluetoothEnabled = !root.bluetoothEnabled
                                root.runCmd("rfkill " + (root.bluetoothEnabled ? "unblock" : "block") + " bluetooth")
                            }
                        }
                        IslandButton {
                            text: "Wi-Fi Settings"
                            active: false
                            radiusValue: 10
                            Layout.fillWidth: true
                            onClicked: root.runCmd("systemsettings kcm_networkmanagement")
                        }
                        IslandButton {
                            text: root.opaqueFallback ? "Opaque: On" : "Glass: On"
                            active: root.opaqueFallback
                            radiusValue: 10
                            Layout.fillWidth: true
                            onClicked: root.opaqueFallback = !root.opaqueFallback
                        }
                        IslandButton {
                            text: root.dndEnabled ? "DND: On" : "DND: Off"
                            active: root.dndEnabled
                            radiusValue: 10
                            Layout.fillWidth: true
                            onClicked: root.dndEnabled = !root.dndEnabled
                        }
                    }
                }
            }
        }
    }
}
