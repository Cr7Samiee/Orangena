// Orangena Island — Expandable Top Status & Quick-Settings Pill (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png
// Features: centered status pill (Orangena • AI • Ready), 6 orange-themed tabs
//           (Music, Alerts, AI, System, Downloads, Controls), media controls, opaque fallback.

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    property bool isPlaying: false
    property bool mediaAvailable: false
    property bool opaqueFallback: false
    property bool wifiEnabled: true
    property bool bluetoothEnabled: true
    property bool nightLightEnabled: false
    property bool dndEnabled: false
    property string statusLabel: "AI • Ready"
    property string mediaTitle: "Media Ready"
    property string mediaArtist: "Connect any media player (Spotify, VLC, Firefox)"
    property string systemInfo: "Root subvolume: @ • Wayland / Plasma 6"

    P5Support.DataSource {
        id: cmdRunner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            var out = (data["stdout"] || "").trim()
            if (sourceName.indexOf("playerctl metadata") !== -1) {
                if (out.length > 0) {
                    var parts = out.split("\n")[0].split("|")
                    root.mediaTitle = (parts[0] || "").trim() || "Unknown Title"
                    root.mediaArtist = (parts[1] || "").trim() || "Unknown Artist"
                    root.isPlaying = ((parts[2] || "").trim() === "Playing")
                    root.mediaAvailable = true
                    root.statusLabel = root.isPlaying ? ("♪ " + root.mediaTitle) : "AI • Ready"
                } else {
                    root.isPlaying = false
                    root.mediaAvailable = false
                    root.mediaTitle = "Media Ready"
                    root.mediaArtist = "Connect any media player (Spotify, VLC, Firefox)"
                    root.statusLabel = "AI • Ready"
                }
            } else if (sourceName.indexOf("uname -r") !== -1 && out.length > 0) {
                root.systemInfo = out
            }
            disconnectSource(sourceName)
        }
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshLiveStatus()
    }

    Component.onCompleted: root.refreshSystemInfo()

    function runCmd(cmd) {
        // Plasma 5 Support executable engine splits arguments; run through sh -c
        cmdRunner.connectSource("sh -c '" + cmd + " >/dev/null 2>&1 &'")
    }

    function refreshLiveStatus() {
        cmdRunner.connectSource("sh -c \"playerctl metadata --format '{{title}}|{{artist}}|{{status}}' 2>/dev/null || true\"")
    }

    function refreshSystemInfo() {
        cmdRunner.connectSource("uname -r")
    }

    property string activeTab: "Music"
    readonly property bool lightMode: (Kirigami.Theme.backgroundColor.r + Kirigami.Theme.backgroundColor.g + Kirigami.Theme.backgroundColor.b) / 3 > 0.55
    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: lightMode ? "#D97700" : "#FFB347"
    readonly property color surfaceColor: opaqueFallback ? (lightMode ? "#FFFDF7" : "#1E1E22") : (lightMode ? "#F2FFFDF7" : "#E61E1E22")
    readonly property color cardColor: opaqueFallback ? (lightMode ? "#F0EAE0" : "#2A2A2E") : (lightMode ? "#E6EDE7DD" : "#CC2A2A2E")
    readonly property color textPrimary: lightMode ? "#1A1A1E" : "#F5F1EA"
    readonly property color textMuted: lightMode ? "#6B645C" : "#B8AFA5"
    readonly property color borderColor: lightMode ? "#CCFF8C00" : "#88FF8C00"

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    component IslandButton: QQC2.Button {
        id: btn
        property bool active: false
        property bool isPrimary: false
        property int radiusValue: 999

        implicitHeight: 30
        implicitWidth: Math.max(54, labelText.implicitWidth + 20)
        Layout.preferredHeight: 30
        Layout.minimumWidth: Math.max(54, labelText.implicitWidth + 20)
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: btn.radiusValue
            color: {
                if (btn.isPrimary || btn.active) {
                    return btn.pressed ? "#E07600" : (btn.hovered ? "#FFA333" : "#FF8C00")
                }
                if (root.lightMode) {
                    return btn.pressed ? "#E3DDD2" : (btn.hovered ? "#EDE7DD" : "#F5F1EA")
                }
                return btn.pressed ? "#38383E" : (btn.hovered ? "#323238" : "#2A2A2E")
            }
            border.width: (btn.isPrimary || btn.active) ? 0 : 1
            border.color: btn.activeFocus ? "#FFB347" : (root.lightMode ? "#66FF8C00" : "#33FFFFFF")
        }

        contentItem: Text {
            id: labelText
            text: btn.text
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: (btn.isPrimary || btn.active) ? Font.DemiBold : Font.Medium
            color: (btn.isPrimary || btn.active) ? "#1A1A1E" : root.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    compactRepresentation: Item {
        id: pillWrapper
        implicitWidth: 260
        implicitHeight: 40
        Layout.minimumWidth: 240
        Layout.preferredWidth: 260
        Layout.preferredHeight: 40

        Rectangle {
            id: topPill
            anchors.centerIn: parent
            width: Math.min(parent.width, 260)
            height: 36
            radius: 18
            color: root.surfaceColor
            border.width: 1.5
            border.color: root.borderColor

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.expanded = !root.expanded
                    if (root.expanded) {
                        root.refreshLiveStatus()
                        root.refreshSystemInfo()
                    }
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                Image {
                    source: root.lightMode
                        ? "file:///usr/share/orangena/branding/icon-orange-64.png"
                        : "file:///usr/share/orangena/branding/icon-white-64.png"
                    sourceSize.width: 20
                    sourceSize.height: 20
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20
                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    text: "Orangena"
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: root.orangePrimary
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
                    text: root.expanded ? "▲" : "▼"
                    font.pixelSize: 10
                    color: root.orangePrimary
                }
            }
        }
    }

    fullRepresentation: Item {
        id: container
        implicitWidth: 580
        implicitHeight: 220
        Layout.minimumWidth: 560
        Layout.minimumHeight: 210
        Layout.preferredWidth: 580
        Layout.preferredHeight: 220

        Keys.onEscapePressed: root.expanded = false

        // Expandable 6-Tab Card
        Rectangle {
            id: expandedCard
            anchors.fill: parent
            radius: 18
            color: root.surfaceColor
            border.width: 1.5
            border.color: root.borderColor
            clip: true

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
                        Layout.minimumWidth: 30
                        Layout.preferredWidth: 30
                        onClicked: root.expanded = false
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
                        IslandButton {
                            text: root.lightMode ? "Theme: Light" : "Theme: Dark"
                            active: root.lightMode
                            radiusValue: 10
                            Layout.fillWidth: true
                            onClicked: {
                                var scheme = root.lightMode ? "Orangena" : "OrangenaLight"
                                var wallpaper = root.lightMode
                                    ? "/usr/share/wallpapers/Orangena-Orange-Ember/contents/images/1920x1080.png"
                                    : "/usr/share/wallpapers/Orangena-Porcelain-Light/contents/images/1920x1080.jpeg"
                                root.runCmd("plasma-apply-colorscheme " + scheme + " && plasma-apply-wallpaperimage " + wallpaper)
                            }
                        }
                    }
                }
            }
        }
    }
