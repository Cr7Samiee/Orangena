// Orangena Dock — Floating Bottom App Dock with Launcher (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png
// Features: clicking the white Orangena logo opens the full-screen Orangena Launcher
//           (app grid, search, power actions), plus quick access to docked apps.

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

    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: "#FFB347"
    readonly property bool lightMode: (Kirigami.Theme.backgroundColor.r + Kirigami.Theme.backgroundColor.g + Kirigami.Theme.backgroundColor.b) / 3 > 0.55
    readonly property color surfaceColor: opaqueFallback ? (lightMode ? "#FFFDF7" : "#1E1E22") : (lightMode ? "#F2FFFDF7" : "#E61E1E22")
    readonly property color cardColor: opaqueFallback ? (lightMode ? "#F0EAE0" : "#2A2A2E") : (lightMode ? "#E6EDE7DD" : "#CC2A2A2E")
    readonly property color textPrimary: lightMode ? "#1A1A1E" : "#F5F1EA"
    readonly property color textMuted: lightMode ? "#6B645C" : "#B8AFA5"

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
            // Plasma 5 Support executable engine splits arguments; run through sh -c
            appRunner.connectSource("sh -c '" + cmd + " >/dev/null 2>&1 &'")
        }
    }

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

        // Bottom Floating Dock Pill
        Rectangle {
            id: dockPill
            anchors.centerIn: parent
            width: dockRow.implicitWidth + 24
            height: 58
            radius: 20
            color: root.surfaceColor
            border.width: 1.5
            border.color: "#CCFF8C00"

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
                                // Opens the dedicated Ubuntu-style full-screen launcher window
                                root.launchApp("orangena-launcher")
                            } else {
                                root.launchApp(modelData.cmd)
                            }
                        }

                        background: Rectangle {
                            radius: 12
                            color: {
                                if (appBtn.pressed) return "#3D2A1A"
                                if (appBtn.isActive) return "#33FF8C00"
                                if (appBtn.hovered) return root.lightMode ? "#F0EAE0" : "#2A2A2E"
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
                            // Original white transparent orbital O logo for the launcher button
                            Rectangle {
                                visible: appBtn.index === 0 && whiteLogo.status !== Image.Ready
                                width: 26
                                height: 26
                                radius: 13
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

                            // In light mode keep the white logo visible on a charcoal badge
                            Rectangle {
                                visible: appBtn.index === 0 && root.lightMode && whiteLogo.status === Image.Ready
                                width: 34
                                height: 34
                                radius: 17
                                anchors.centerIn: parent
                                color: "#1E1E22"
                                border.width: 1.5
                                border.color: root.orangePrimary
                            }

                            Image {
                                id: whiteLogo
                                visible: appBtn.index === 0 && status === Image.Ready
                                source: "file:///usr/share/orangena/branding/icon-white-64.png"
                                sourceSize.width: 28
                                sourceSize.height: 28
                                width: 28
                                height: 28
                                anchors.centerIn: parent
                                fillMode: Image.PreserveAspectFit
                            }

                            Kirigami.Icon {
                                visible: appBtn.index !== 0
                                source: appBtn.modelData.icon
                                implicitWidth: 24
                                implicitHeight: 24
                                anchors.centerIn: parent
                                color: appBtn.isActive ? root.orangePrimary : root.textPrimary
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
