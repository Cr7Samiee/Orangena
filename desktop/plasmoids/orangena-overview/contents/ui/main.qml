// Orangena Overview — 6-Card Floating Glass Dashboard (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png
// Cards: Weather, Calendar, Notes, Reminders, Recent Files, Media Controls
// Includes orange-themed buttons and opaque fallback mode.

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property bool opaqueFallback: false
    property bool mediaPlaying: false

    P5Support.DataSource {
        id: overviewRunner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    function runCmd(cmd) {
        overviewRunner.connectSource(cmd + " >/dev/null 2>&1 &")
    }

    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: "#FFB347"
    readonly property color cardBg: opaqueFallback ? "#1F1F24" : "#CC1F1F24"
    readonly property color innerBg: opaqueFallback ? "#2A2A30" : "#B32A2A30"
    readonly property color textPrimary: "#F5F1EA"
    readonly property color textMuted: "#B8AFA5"

    implicitWidth: 960
    implicitHeight: 480
    preferredRepresentation: fullRepresentation

    component OverviewCard: Rectangle {
        property string cardTitle: ""
        property string cardBadge: ""
        default property alias bodyContent: bodyColumn.data

        radius: 16
        color: root.cardBg
        border.width: 1
        border.color: "#44FF8C00"
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 190

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: cardTitle
                    font.family: "Inter"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: root.textPrimary
                    Layout.fillWidth: true
                }
                Text {
                    text: cardBadge
                    font.family: "Inter"
                    font.pixelSize: 11
                    color: root.orangePrimary
                }
            }

            ColumnLayout {
                id: bodyColumn
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8
            }
        }
    }

    component OrangeActionButton: QQC2.Button {
        id: btn
        property bool primary: true
        implicitHeight: 32
        implicitWidth: Math.max(84, btnText.implicitWidth + 24)
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: 16
            color: {
                if (btn.primary) {
                    return btn.pressed ? "#E07600" : (btn.hovered ? root.orangeHover : root.orangePrimary)
                }
                return btn.pressed ? "#35353B" : (btn.hovered ? "#303036" : "#2A2A2E")
            }
            border.width: btn.primary ? 0 : 1
            border.color: btn.activeFocus ? root.amberAccent : root.orangePrimary
        }

        contentItem: Text {
            id: btnText
            text: btn.text
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: btn.primary ? "#1A1A1E" : root.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    fullRepresentation: Item {
        implicitWidth: 960
        implicitHeight: 480

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            // Top bar with mode toggle
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Orangena Overview"
                    font.family: "Inter"
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    color: root.textPrimary
                    Layout.fillWidth: true
                }
                OrangeActionButton {
                    text: root.opaqueFallback ? "Opaque Fallback: ON" : "Glass Mode: ON"
                    primary: root.opaqueFallback
                    onClicked: root.opaqueFallback = !root.opaqueFallback
                }
            }

            // 3x2 Grid of Floating Cards
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 3
                rowSpacing: 14
                columnSpacing: 14

                // 1. Weather
                OverviewCard {
                    cardTitle: "☀ Weather"
                    cardBadge: "Local"

                    Text {
                        text: "16°C"
                        font.family: "Inter"
                        font.pixelSize: 30
                        font.weight: Font.Bold
                        color: root.textPrimary
                    }
                    Text {
                        text: "Clear • Feels like 15°"
                        font.pixelSize: 12
                        color: root.textMuted
                    }
                    Item { Layout.fillHeight: true }
                    RowLayout {
                        Layout.fillWidth: true
                        Repeater {
                            model: [
                                { t: "09:00", v: "16°", hi: false },
                                { t: "12:00", v: "19°", hi: true },
                                { t: "15:00", v: "18°", hi: false },
                                { t: "18:00", v: "14°", hi: false }
                            ]
                            delegate: ColumnLayout {
                                Layout.fillWidth: true
                                Text { text: modelData.t; font.pixelSize: 10; color: root.textMuted; Layout.alignment: Qt.AlignHCenter }
                                Text { text: modelData.v; font.pixelSize: 12; font.bold: modelData.hi; color: modelData.hi ? root.orangePrimary : root.textPrimary; Layout.alignment: Qt.AlignHCenter }
                            }
                        }
                    }
                }

                // 2. Calendar
                OverviewCard {
                    cardTitle: "📅 Calendar"
                    cardBadge: Qt.formatDateTime(new Date(), "MMM yyyy")

                    Repeater {
                        model: [
                            { title: "Plasma 6 UI Review", time: "10:00" },
                            { title: "Archiso Build Sync", time: "14:30" }
                        ]
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            height: 36
                            radius: 8
                            color: root.innerBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                Text { text: modelData.title; font.pixelSize: 12; color: root.textPrimary; Layout.fillWidth: true }
                                Text { text: modelData.time; font.pixelSize: 11; font.bold: true; color: root.orangePrimary }
                            }
                        }
                    }
                }

                // 3. Notes
                OverviewCard {
                    cardTitle: "📝 Notes"
                    cardBadge: "Orangena 0.1"

                    Text {
                        text: "Bind MPRIS2 media metadata and KNotification D-Bus signals to Orangena Island without idle timers."
                        font.pixelSize: 12
                        color: root.textPrimary
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                    Text {
                        text: "~/Notes/plasma-spec.md"
                        font.family: "monospace"
                        font.pixelSize: 11
                        color: root.textMuted
                    }
                }

                // 4. Reminders
                OverviewCard {
                    cardTitle: "✓ Reminders"
                    cardBadge: "2 active"

                    property bool task1Done: false
                    property bool task2Done: true

                    Repeater {
                        model: [
                            { text: "Test Wayland LayerShell centering", done: false },
                            { text: "Approve Orangena boot artwork", done: true }
                        ]
                        delegate: Rectangle {
                            id: remItem
                            property bool checked: modelData.done
                            Layout.fillWidth: true
                            height: 34
                            radius: 8
                            color: "transparent"

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: remItem.checked = !remItem.checked
                            }

                            RowLayout {
                                anchors.fill: parent
                                spacing: 8
                                Rectangle {
                                    width: 16
                                    height: 16
                                    radius: 8
                                    color: remItem.checked ? root.orangePrimary : "transparent"
                                    border.width: 1.5
                                    border.color: remItem.checked ? root.orangePrimary : root.textMuted
                                    Text {
                                        visible: remItem.checked
                                        anchors.centerIn: parent
                                        text: "✓"
                                        font.pixelSize: 10
                                        font.bold: true
                                        color: "#1A1A1E"
                                    }
                                }
                                Text {
                                    text: modelData.text
                                    font.pixelSize: 12
                                    font.strikeout: remItem.checked
                                    color: remItem.checked ? root.textMuted : root.textPrimary
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }

                // 5. Recent Files
                OverviewCard {
                    cardTitle: "📁 Recent Files"
                    cardBadge: "Home"

                    Repeater {
                        model: [
                            { name: "orangena-island/main.qml", ago: "4m ago" },
                            { name: "PKGBUILD", ago: "28m ago" }
                        ]
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            height: 36
                            radius: 8
                            color: root.innerBg
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                Text { text: modelData.name; font.pixelSize: 12; color: root.textPrimary; Layout.fillWidth: true; elide: Text.ElideRight }
                                Text { text: modelData.ago; font.pixelSize: 11; color: root.textMuted }
                            }
                        }
                    }
                }

                // 6. Media Controls
                OverviewCard {
                    cardTitle: "♫ Media Controls"
                    cardBadge: "MPRIS2"

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: root.mediaPlaying ? "Playing Track" : "No Active Stream"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: root.textPrimary
                        }
                        Text {
                            text: "Ready for local or browser audio"
                            font.pixelSize: 11
                            color: root.textMuted
                        }
                    }
                    Item { Layout.fillHeight: true }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        OrangeActionButton {
                            text: "⏮"
                            primary: false
                            implicitWidth: 38
                            onClicked: root.runCmd("playerctl previous")
                        }
                        OrangeActionButton {
                            text: root.mediaPlaying ? "Pause" : "Play"
                            primary: true
                            Layout.fillWidth: true
                            onClicked: {
                                root.mediaPlaying = !root.mediaPlaying
                                root.runCmd("playerctl play-pause")
                            }
                        }
                        OrangeActionButton {
                            text: "⏭"
                            primary: false
                            implicitWidth: 38
                            onClicked: root.runCmd("playerctl next")
                        }
                    }
                }
            }
        }
    }
}
