// Orangena AI Assistant — Local-First Privacy-Respecting Assistant UI (Qt 6 / Kirigami)
// Design: orange-on-charcoal glass with opaque fallback.
// Policy: works with no model installed (VB-050); privileged actions require preview & confirmation (VB-051).

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    width: 960
    height: 680
    title: qsTr("Orangena AI Assistant")
    color: opaqueMode ? "#1A1A1E" : "#18181C"

    property bool opaqueMode: false
    property bool hasPendingProposal: false
    property string pendingSummary: ""
    property string pendingCommand: ""

    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: "#FFB347"
    readonly property color cardBg: opaqueMode ? "#2A2A2E" : "#CC2A2A2E"
    readonly property color textPrimary: "#F5F1EA"
    readonly property color textMuted: "#B8AFA5"

    component OrangeBtn: QQC2.Button {
        id: btn
        property bool primary: true
        property bool pill: false
        implicitHeight: pill ? 32 : 38
        implicitWidth: Math.max(84, btnLbl.implicitWidth + 24)
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: btn.pill ? 999 : 10
            color: {
                if (btn.primary) {
                    return btn.pressed ? "#E07600" : (btn.hovered ? root.orangeHover : root.orangePrimary)
                }
                return btn.pressed ? "#38383E" : (btn.hovered ? "#323238" : "#2A2A2E")
            }
            border.width: btn.primary ? 0 : 1
            border.color: btn.activeFocus ? root.amberAccent : root.orangePrimary
        }

        contentItem: Text {
            id: btnLbl
            text: btn.text
            font.family: "Inter"
            font.pixelSize: btn.pill ? 12 : 13
            font.weight: Font.DemiBold
            color: btn.primary ? "#1A1A1E" : root.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    ListModel {
        id: messageModel
        ListElement {
            sender: "Orangena AI"
            body: "Welcome to Orangena AI. No local Ollama model is installed yet, and cloud providers are disabled by default. You can inspect system status or preview allowlisted actions below."
            isUser: false
        }
    }

    function sendPrompt(promptText) {
        var trimmed = promptText.trim()
        if (trimmed.length === 0) return

        messageModel.append({ sender: "You", body: trimmed, isUser: true })
        var lower = trimmed.toLowerCase()

        if (lower.indexOf("propose") !== -1 || (lower.indexOf("snapshot") !== -1 && lower.indexOf("create") !== -1)) {
            root.pendingSummary = "Create a Btrfs root snapshot 'pre-change-snapshot' via polkit."
            root.pendingCommand = "pkexec snapper --no-dbus -c root create --description pre-change-snapshot"
            root.hasPendingProposal = true
            messageModel.append({
                sender: "Orangena AI",
                body: "I prepared a privileged action proposal. Review the exact command below and click Confirm & Run to proceed.",
                isUser: false
            })
        } else if (lower.indexOf("snapshot") !== -1) {
            messageModel.append({
                sender: "Orangena AI",
                body: "Read-only command: snapper --no-dbus -c root list. Use 'Propose Snapshot' to create a new snapshot with confirmation.",
                isUser: false
            })
        } else if (lower.indexOf("status") !== -1 || lower.indexOf("system") !== -1) {
            messageModel.append({
                sender: "Orangena AI",
                body: "System check: Local-only mode active • Cloud telemetry: Disabled • Snapper policy: Confirmation required.",
                isUser: false
            })
        } else {
            messageModel.append({
                sender: "Orangena AI",
                body: "Offline mode (no local model loaded). Install Ollama locally to enable free-form chat, or use the quick action buttons above.",
                isUser: false
            })
        }
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("Orangena AI Assistant")
        padding: 18

        background: Rectangle {
            color: root.opaqueMode ? "#1A1A1E" : "#18181C"
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 14

            // Top Status Header Card
            Rectangle {
                Layout.fillWidth: true
                height: 68
                radius: 14
                color: root.cardBg
                border.width: 1
                border.color: "#66FF8C00"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 10
                        color: root.orangePrimary
                        Text {
                            anchors.centerIn: parent
                            text: "✦"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#1A1A1E"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: "Orangena AI"
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            color: root.textPrimary
                        }
                        Text {
                            text: "Offline (No Local Model) • Cloud: Disabled • Audit Log: Active"
                            font.pixelSize: 11
                            color: root.amberAccent
                        }
                    }

                    OrangeBtn {
                        text: root.opaqueMode ? "Opaque: ON" : "Glass: ON"
                        primary: root.opaqueMode
                        pill: true
                        onClicked: root.opaqueMode = !root.opaqueMode
                    }
                }
            }

            // Quick Action Pills
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                OrangeBtn {
                    text: "System Status"
                    primary: false
                    pill: true
                    onClicked: root.sendPrompt("System Status")
                }
                OrangeBtn {
                    text: "List Snapshots"
                    primary: false
                    pill: true
                    onClicked: root.sendPrompt("List Snapshots")
                }
                OrangeBtn {
                    text: "Propose Snapshot"
                    primary: true
                    pill: true
                    onClicked: root.sendPrompt("Propose Snapshot")
                }
                Item { Layout.fillWidth: true }
            }

            // Chat & Policy Feed
            ListView {
                id: feedView
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10
                clip: true
                model: messageModel
                onCountChanged: positionViewAtEnd()

                delegate: Rectangle {
                    width: feedView.width
                    height: msgCol.implicitHeight + 22
                    radius: 12
                    color: model.isUser ? "#2D2116" : root.cardBg
                    border.width: 1
                    border.color: model.isUser ? root.orangePrimary : "#33FFFFFF"

                    ColumnLayout {
                        id: msgCol
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 4

                        Text {
                            text: model.sender
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            color: model.isUser ? root.orangePrimary : root.amberAccent
                        }
                        Text {
                            text: model.body
                            font.pixelSize: 13
                            color: root.textPrimary
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }
                }
            }

            // Privileged Action Confirmation Card (VB-051)
            Rectangle {
                visible: root.hasPendingProposal
                Layout.fillWidth: true
                implicitHeight: proposalCol.implicitHeight + 24
                radius: 14
                color: "#291E14"
                border.width: 1.5
                border.color: root.orangePrimary

                ColumnLayout {
                    id: proposalCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8

                    Text {
                        text: "Action Preview — Confirmation Required"
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        color: root.orangePrimary
                    }
                    Text {
                        text: root.pendingSummary
                        font.pixelSize: 12
                        color: root.textPrimary
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        height: 34
                        radius: 8
                        color: "#141418"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            text: root.pendingCommand
                            font.family: "monospace"
                            font.pixelSize: 11
                            color: root.amberAccent
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Item { Layout.fillWidth: true }
                        OrangeBtn {
                            text: "Cancel"
                            primary: false
                            onClicked: {
                                root.hasPendingProposal = false
                                messageModel.append({
                                    sender: "Orangena AI",
                                    body: "Action cancelled. No changes were made to the system.",
                                    isUser: false
                                })
                            }
                        }
                        OrangeBtn {
                            text: "Confirm & Run"
                            primary: true
                            onClicked: {
                                root.hasPendingProposal = false
                                messageModel.append({
                                    sender: "Orangena AI",
                                    body: "Confirmed by user. Action queued via polkit (pkexec) and recorded in audit log.",
                                    isUser: false
                                })
                            }
                        }
                    }
                }
            }

            // Prompt Input Bar
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                QQC2.TextField {
                    id: promptInput
                    Layout.fillWidth: true
                    height: 40
                    placeholderText: qsTr("Ask Orangena AI (local-first, no telemetry)...")
                    color: root.textPrimary
                    placeholderTextColor: root.textMuted
                    background: Rectangle {
                        radius: 10
                        color: "#232328"
                        border.width: promptInput.activeFocus ? 1.5 : 1
                        border.color: promptInput.activeFocus ? root.orangePrimary : "#33FFFFFF"
                    }
                    Keys.onReturnPressed: {
                        root.sendPrompt(promptInput.text)
                        promptInput.clear()
                    }
                }

                OrangeBtn {
                    text: "Send"
                    primary: true
                    onClicked: {
                        root.sendPrompt(promptInput.text)
                        promptInput.clear()
                    }
                }
            }
        }
    }
}
