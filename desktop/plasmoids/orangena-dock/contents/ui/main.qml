// Orangena Dock — Floating Bottom App Dock with Logo Launcher Popup (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png
// Features: clicking the Orangena logo opens an orange-themed app launcher (Terminal, Files,
//           App Store, Orangena AI, Recovery Center, Settings) with live search filtering.

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property bool opaqueFallback: false
    property bool reducedMotion: false
    property int activeIndex: -1
    property string searchQuery: ""

    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: "#FFB347"
    readonly property color surfaceColor: opaqueFallback ? "#1E1E22" : "#E61E1E22"
    readonly property color cardColor: opaqueFallback ? "#2A2A2E" : "#CC2A2A2E"

    implicitWidth: 460
    implicitHeight: 64
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    P5Support.DataSource {
        id: appRunner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    function launchApp(cmd) {
        if (cmd && cmd.length > 0) {
            appRunner.connectSource(cmd + " >/dev/null 2>&1 &")
        }
        launcherPopup.close()
    }

    readonly property var launcherApps: [
        { name: "Terminal", subtitle: "Konsole (Orange Theme)", icon: "utilities-terminal", cmd: "konsole" },
        { name: "Files", subtitle: "Dolphin File Explorer", icon: "system-file-manager", cmd: "dolphin" },
        { name: "App Store", subtitle: "Software & Packages", icon: "system-software-install", cmd: "plasma-discover" },
        { name: "Orangena AI", subtitle: "Local-First Assistant", icon: "preferences-desktop-assistive-technology", cmd: "orangena-assistant" },
        { name: "Recovery Center", subtitle: "Btrfs Snapshots & Rollback", icon: "preferences-system-backup", cmd: "orangena-recovery" },
        { name: "System Settings", subtitle: "Plasma Configuration", icon: "preferences-system", cmd: "systemsettings" }
    ]

    readonly property var dockApps: [
        { name: "Orangena Launcher", icon: "start-here-kde", cmd: "__launcher__" },
        { name: "Files (Dolphin)", icon: "system-file-manager", cmd: "dolphin" },
        { name: "Terminal (Konsole)", icon: "utilities-terminal", cmd: "konsole" },
        { name: "App Store", icon: "system-software-install", cmd: "plasma-discover" },
        { name: "Recovery Center", icon: "preferences-system-backup", cmd: "orangena-recovery" },
        { name: "System Settings", icon: "preferences-system", cmd: "systemsettings" }
    ]

    fullRepresentation: Item {
        id: container
        implicitWidth: dockPill.width
        implicitHeight: dockPill.height
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight

        // Logo App Launcher Popup (opens above the dock when Orangena logo is clicked)
        QQC2.Popup {
            id: launcherPopup
            x: Math.round((container.width - width) / 2)
            y: -height - 12
            width: 390
            height: 360
            modal: false
            focus: true
            closePolicy: QQC2.Popup.CloseOnEscape | QQC2.Popup.CloseOnPressOutsideParent

            background: Rectangle {
                radius: 18
                color: root.surfaceColor
                border.width: 1.5
                border.color: root.orangePrimary
            }

            contentItem: ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Orangena Apps"
                        font.family: "Inter"
                        font.pixelSize: 15
                        font.weight: Font.Bold
                        color: "#F5F1EA"
                        Layout.fillWidth: true
                    }
                    Text {
                        text: "Arch + Plasma 6"
                        font.pixelSize: 11
                        color: root.amberAccent
                    }
                }

                QQC2.TextField {
                    id: searchField
                    Layout.fillWidth: true
                    height: 36
                    placeholderText: "Search Terminal, Files, App Store..."
                    color: "#F5F1EA"
                    placeholderTextColor: "#857E77"
                    onTextChanged: root.searchQuery = text.toLowerCase()
                    background: Rectangle {
                        radius: 10
                        color: "#141418"
                        border.width: searchField.activeFocus ? 1.5 : 1
                        border.color: searchField.activeFocus ? root.orangePrimary : "#33FFFFFF"
                    }
                }

                GridView {
                    id: appGrid
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    cellWidth: 118
                    cellHeight: 96
                    clip: true
                    model: root.launcherApps.filter(function(item) {
                        return root.searchQuery === "" ||
                               item.name.toLowerCase().indexOf(root.searchQuery) !== -1 ||
                               item.subtitle.toLowerCase().indexOf(root.searchQuery) !== -1
                    })

                    delegate: QQC2.Button {
                        id: tileBtn
                        required property var modelData
                        width: 112
                        height: 90
                        hoverEnabled: true
                        focusPolicy: Qt.StrongFocus
                        onClicked: root.launchApp(modelData.cmd)

                        background: Rectangle {
                            radius: 12
                            color: tileBtn.pressed ? "#3D2A1A" : (tileBtn.hovered ? "#33FF8C00" : root.cardColor)
                            border.width: (tileBtn.hovered || tileBtn.activeFocus) ? 1 : 0
                            border.color: root.orangePrimary
                        }

                        contentItem: ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            Kirigami.Icon {
                                source: tileBtn.modelData.icon
                                implicitWidth: 28
                                implicitHeight: 28
                                Layout.alignment: Qt.AlignHCenter
                                color: tileBtn.hovered ? root.orangePrimary : "#F5F1EA"
                            }
                            Text {
                                text: tileBtn.modelData.name
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: "#F5F1EA"
                                Layout.alignment: Qt.AlignHCenter
                                elide: Text.ElideRight
                            }
                            Text {
                                text: tileBtn.modelData.subtitle
                                font.pixelSize: 9
                                color: "#B8AFA5"
                                Layout.alignment: Qt.AlignHCenter
                                elide: Text.ElideRight
                                Layout.maximumWidth: 100
                            }
                        }
                    }
                }
            }
        }

        // Bottom Floating Dock Pill
        Rectangle {
            id: dockPill
            anchors.centerIn: parent
            width: dockRow.implicitWidth + 24
            height: 58
            radius: 20
            color: root.surfaceColor
            border.width: 1
            border.color: "#26FFFFFF"

            RowLayout {
                id: dockRow
                anchors.centerIn: parent
                spacing: 8

                Repeater {
                    model: root.dockApps
                    delegate: QQC2.Button {
                        id: appBtn
                        required property var modelData
                        required property int index

                        readonly property bool isActive: root.activeIndex === index

                        implicitWidth: 44
                        implicitHeight: 44
                        hoverEnabled: true
                        focusPolicy: Qt.StrongFocus
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.text: modelData.name
                        Accessible.name: modelData.name

                        onClicked: {
                            root.activeIndex = index
                            if (modelData.cmd === "__launcher__") {
                                if (launcherPopup.opened) {
                                    launcherPopup.close()
                                } else {
                                    searchField.clear()
                                    launcherPopup.open()
                                    searchField.forceActiveFocus()
                                }
                            } else {
                                root.launchApp(modelData.cmd)
                            }
                        }

                        background: Rectangle {
                            radius: 12
                            color: {
                                if (appBtn.pressed) return "#3D2A1A"
                                if (appBtn.isActive) return "#33FF8C00"
                                if (appBtn.hovered) return "#2A2A2E"
                                return "transparent"
                            }
                            border.width: (appBtn.isActive || appBtn.activeFocus) ? 1 : 0
                            border.color: appBtn.activeFocus ? root.amberAccent : root.orangePrimary

                            Rectangle {
                                visible: appBtn.isActive
                                width: 14
                                height: 3
                                radius: 1.5
                                color: root.orangePrimary
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }

                        contentItem: Item {
                            // Custom Orangena orbital O mark for the first launcher button
                            Rectangle {
                                visible: appBtn.index === 0
                                width: 24
                                height: 24
                                radius: 12
                                anchors.centerIn: parent
                                color: "#22FF8C00"
                                border.width: 2
                                border.color: root.orangePrimary
                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: root.orangePrimary
                                    anchors.centerIn: parent
                                }
                            }

                            Kirigami.Icon {
                                visible: appBtn.index !== 0
                                source: appBtn.modelData.icon
                                implicitWidth: 24
                                implicitHeight: 24
                                anchors.centerIn: parent
                                color: appBtn.isActive ? root.orangePrimary : "#F5F1EA"
                            }
                        }

                        scale: (appBtn.hovered && !root.reducedMotion) ? 1.08 : 1.0
                        Behavior on scale {
                            NumberAnimation { duration: root.reducedMotion ? 0 : 120 }
                        }
                    }
                }

                Rectangle {
                    width: 1
                    height: 28
                    color: "#33FFFFFF"
                    Layout.leftMargin: 2
                    Layout.rightMargin: 2
                }

                // Solid Orange Orangena AI Button
                QQC2.Button {
                    id: aiButton
                    implicitWidth: 44
                    implicitHeight: 44
                    hoverEnabled: true
                    focusPolicy: Qt.StrongFocus
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: "Orangena AI Assistant"
                    Accessible.name: "Orangena AI Assistant"

                    onClicked: root.launchApp("orangena-assistant")

                    background: Rectangle {
                        radius: 13
                        color: aiButton.pressed ? "#E07600" : (aiButton.hovered ? root.orangeHover : root.orangePrimary)
                        border.width: aiButton.activeFocus ? 2 : 0
                        border.color: "#FFFFFF"
                    }

                    contentItem: Text {
                        text: "✦"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#1A1A1E"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    scale: (aiButton.hovered && !root.reducedMotion) ? 1.08 : 1.0
                    Behavior on scale {
                        NumberAnimation { duration: root.reducedMotion ? 0 : 120 }
                    }
                }
            }
        }
    }
}
