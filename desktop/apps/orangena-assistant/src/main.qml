// Orangena AI Assistant — Local-First Privacy-Respecting Assistant UI (Qt 6 / Kirigami)
// Design: orange-on-charcoal glass with opaque fallback.
// Policy: works with no model installed (VB-050); privileged actions require preview & confirmation (VB-051).

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    width: 1000
    height: 720
    title: qsTr("Orangena AI Assistant")
    color: opaqueMode ? "#1A1A1E" : "#18181C"

    property bool opaqueMode: false
    property bool hasPendingProposal: false
    property string pendingToolName: ""
    property string pendingSummary: ""
    property string pendingCommand: ""

    property string backendUrl: "http://127.0.0.1:11435"
    property bool llamaAvailable: false
    property bool isBusy: false
    property bool isListening: false
    property bool autoSpeak: true
    property bool ttsAvailable: false
    property string statusText: "Checking local Llama models..."
    property var availableModels: []
    property string selectedModel: ""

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
        implicitWidth: Math.max(76, btnLbl.implicitWidth + 24)
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: btn.pill ? 999 : 10
            color: {
                if (!btn.enabled) return "#242428"
                if (btn.primary) {
                    return btn.pressed ? "#E07600" : (btn.hovered ? root.orangeHover : root.orangePrimary)
                }
                return btn.pressed ? "#38383E" : (btn.hovered ? "#323238" : "#2A2A2E")
            }
            border.width: btn.primary ? 0 : 1
            border.color: btn.activeFocus ? root.amberAccent : "#55FF8C00"
        }

        contentItem: Text {
            id: btnLbl
            text: btn.text
            font.family: "Inter"
            font.pixelSize: btn.pill ? 12 : 13
            font.weight: Font.DemiBold
            color: !btn.enabled ? root.textMuted : (btn.primary ? "#1A1A1E" : root.textPrimary)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    TextEdit {
        id: clipboardHelper
        visible: false
    }

    function copyText(str) {
        clipboardHelper.text = str
        clipboardHelper.selectAll()
        clipboardHelper.copy()
    }

    function speakReply(text) {
        var cleaned = (text || "").trim()
        if (!cleaned || !root.autoSpeak) return
        var xhr = new XMLHttpRequest()
        xhr.open("POST", root.backendUrl + "/api/speak")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.send(JSON.stringify({ text: cleaned }))
    }

    ListModel {
        id: messageModel
        ListElement {
            sender: "Orangena AI"
            body: "Welcome to Orangena AI (Local-First Llama). Ask anything, tap Speak to use your microphone, or try \"Ok Orangena, open konsole\"."
            isUser: false
        }
    }

    function clearChat() {
        messageModel.clear()
        messageModel.append({
            sender: "Orangena AI",
            body: "Chat cleared. Ready for local Llama queries or commands like \"open konsole\".",
            isUser: false
        })
    }

    function buildHistory() {
        var hist = []
        var start = Math.max(0, messageModel.count - 10)
        for (var i = start; i < messageModel.count; i++) {
            var item = messageModel.get(i)
            hist.push({
                role: item.isUser ? "user" : "assistant",
                content: item.body
            })
        }
        return hist
    }

    function refreshStatus() {
        var xhr = new XMLHttpRequest()
        xhr.open("GET", root.backendUrl + "/api/status")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText)
                    root.llamaAvailable = !!data.llama_available
                    root.ttsAvailable = !!data.tts_available
                    root.availableModels = data.models || []
                    if (data.active_model && root.selectedModel === "") {
                        root.selectedModel = data.active_model
                    } else if (root.availableModels.length > 0 && root.availableModels.indexOf(root.selectedModel) === -1) {
                        root.selectedModel = root.availableModels[0]
                    }
                    root.statusText = (data.mode || "Offline") + " • Cloud: Disabled • Voice: " + (data.tts_available ? "Ready" : "Install espeak-ng")
                } catch (e) {
                    root.statusText = "Offline (Bridge parse error) • Cloud: Disabled"
                }
            } else {
                root.llamaAvailable = false
                root.availableModels = []
                root.statusText = "Offline (No Local Model) • Cloud: Disabled • Audit Log: Active"
            }
        }
        xhr.send()
    }

    function sendPrompt(promptText) {
        var trimmed = promptText.trim()
        if (trimmed.length === 0 || root.isBusy) return

        var history = buildHistory()
        messageModel.append({ sender: "You", body: trimmed, isUser: true })
        root.isBusy = true

        var xhr = new XMLHttpRequest()
        xhr.open("POST", root.backendUrl + "/api/chat")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            root.isBusy = false
            if (xhr.status === 200) {
                try {
                    var resp = JSON.parse(xhr.responseText)
                    var senderLabel = resp.model ? ("Orangena AI (" + resp.model + ")") : "Orangena AI"
                    messageModel.append({
                        sender: senderLabel,
                        body: resp.reply || "No response received.",
                        isUser: false
                    })
                    if (root.autoSpeak && resp.reply) {
                        root.speakReply(resp.reply)
                    }
                    if (resp.proposal && resp.proposal.requires_confirmation) {
                        root.pendingToolName = resp.proposal.tool_name || "propose_snapshot"
                        root.pendingSummary = resp.proposal.summary || ""
                        root.pendingCommand = resp.proposal.command || ""
                        root.hasPendingProposal = true
                    }
                } catch (e) {
                    messageModel.append({
                        sender: "Orangena AI",
                        body: "Error parsing response from local assistant backend.",
                        isUser: false
                    })
                }
            } else {
                handleOfflineFallback(trimmed)
            }
        }
        xhr.send(JSON.stringify({
            prompt: trimmed,
            model: root.selectedModel,
            history: history
        }))
    }

    function executeConfirmedProposal() {
        var tool = root.pendingToolName || "propose_snapshot"
        root.hasPendingProposal = false
        root.isBusy = true

        var xhr = new XMLHttpRequest()
        xhr.open("POST", root.backendUrl + "/api/execute")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            root.isBusy = false
            if (xhr.status === 200) {
                try {
                    var res = JSON.parse(xhr.responseText)
                    var msg = res.ok
                        ? ("Executed successfully.\n" + (res.stdout || "Recorded in audit log."))
                        : ("Action status: " + (res.status || "failed") + (res.message ? (" — " + res.message) : "") + (res.stderr ? ("\n" + res.stderr) : ""))
                    messageModel.append({
                        sender: "Orangena AI",
                        body: msg,
                        isUser: false
                    })
                } catch (e) {
                    messageModel.append({
                        sender: "Orangena AI",
                        body: "Confirmed action sent, but failed to parse execution result.",
                        isUser: false
                    })
                }
            } else {
                messageModel.append({
                    sender: "Orangena AI",
                    body: "Confirmed by user. Backend bridge unavailable; could not execute.",
                    isUser: false
                })
            }
        }
        xhr.send(JSON.stringify({
            tool_name: tool,
            description: "pre-change-snapshot",
            approved: true
        }))
    }

    function handleOfflineFallback(trimmed) {
        var lower = trimmed.toLowerCase()
        if (lower.indexOf("propose") !== -1 || (lower.indexOf("snapshot") !== -1 && lower.indexOf("create") !== -1)) {
            root.pendingToolName = "propose_snapshot"
            root.pendingSummary = "Create a Btrfs root snapshot 'pre-change-snapshot' via polkit."
            root.pendingCommand = "pkexec snapper --no-dbus -c root create --description pre-change-snapshot"
            root.hasPendingProposal = true
            messageModel.append({
                sender: "Orangena AI",
                body: "I prepared a privileged action proposal. Review the exact command below and click Confirm & Run to proceed.",
                isUser: false
            })
        } else {
            messageModel.append({
                sender: "Orangena AI",
                body: "Offline mode (local backend unreachable). Start Ollama ('ollama serve') and pull a Llama model ('ollama pull llama3.2') for local AI chat.",
                isUser: false
            })
        }
    }

    function triggerVoiceInput() {
        if (root.isBusy) return
        root.isBusy = true
        root.isListening = true
        var xhr = new XMLHttpRequest()
        xhr.open("POST", root.backendUrl + "/api/voice")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            root.isBusy = false
            root.isListening = false
            if (xhr.status === 200) {
                try {
                    var res = JSON.parse(xhr.responseText)
                    if (res.ok && res.transcript) {
                        root.sendPrompt(res.transcript)
                    } else {
                        messageModel.append({
                            sender: "Orangena AI",
                            body: res.message || "Voice input is not configured yet.",
                            isUser: false
                        })
                    }
                } catch (e) {
                    messageModel.append({
                        sender: "Orangena AI",
                        body: "Failed to read voice input response.",
                        isUser: false
                    })
                }
            } else {
                messageModel.append({
                    sender: "Orangena AI",
                    body: "Voice service unavailable. You can type commands like 'open konsole' or 'hey orangena open files'.",
                    isUser: false
                })
            }
        }
        xhr.send("{}")
    }

    Component.onCompleted: refreshStatus()

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("Orangena AI Assistant")
        padding: 18

        background: Rectangle {
            color: root.opaqueMode ? "#1A1A1E" : "#18181C"
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // Top Status Header Card
            Rectangle {
                Layout.fillWidth: true
                height: 70
                radius: 16
                color: root.cardBg
                border.width: 1
                border.color: "#66FF8C00"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 12
                        color: root.orangePrimary

                        Image {
                            id: brandLogo
                            anchors.centerIn: parent
                            width: 26
                            height: 26
                            source: "file:///usr/share/orangena/branding/icon-white-64.png"
                            fillMode: Image.PreserveAspectFit
                            visible: status === Image.Ready
                        }
                        Text {
                            anchors.centerIn: parent
                            text: "✦"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#1A1A1E"
                            visible: brandLogo.status !== Image.Ready
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        RowLayout {
                            spacing: 8
                            Text {
                                text: "Orangena AI"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: root.textPrimary
                            }
                            Rectangle {
                                radius: 999
                                height: 20
                                width: badgeLbl.implicitWidth + 14
                                color: root.llamaAvailable ? "#227CE38B" : "#22FFB347"
                                border.width: 1
                                border.color: root.llamaAvailable ? "#667CE38B" : "#66FFB347"
                                Text {
                                    id: badgeLbl
                                    anchors.centerIn: parent
                                    text: root.llamaAvailable ? "LLAMA READY" : "OFFLINE"
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    color: root.llamaAvailable ? "#7CE38B" : root.amberAccent
                                }
                            }
                        }
                        Text {
                            text: root.isListening ? "Listening... speak now" : (root.isBusy ? "Thinking locally..." : root.statusText)
                            font.pixelSize: 11
                            color: root.llamaAvailable ? "#7CE38B" : root.amberAccent
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    QQC2.ComboBox {
                        id: modelSelector
                        visible: root.availableModels.length > 0
                        model: root.availableModels
                        implicitWidth: 175
                        implicitHeight: 32
                        onActivated: root.selectedModel = currentText

                        background: Rectangle {
                            radius: 999
                            color: "#232328"
                            border.width: 1
                            border.color: modelSelector.activeFocus ? root.orangePrimary : "#55FF8C00"
                        }
                        contentItem: Text {
                            leftPadding: 12
                            rightPadding: 24
                            text: modelSelector.displayText
                            font.pixelSize: 12
                            color: root.textPrimary
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                        popup: QQC2.Popup {
                            y: modelSelector.height + 4
                            width: modelSelector.width
                            implicitHeight: contentItem.implicitHeight + 8
                            padding: 4
                            background: Rectangle {
                                color: "#232328"
                                radius: 10
                                border.width: 1
                                border.color: root.orangePrimary
                            }
                            contentItem: ListView {
                                clip: true
                                implicitHeight: contentHeight
                                model: modelSelector.popup.visible ? modelSelector.delegateModel : null
                            }
                        }
                    }

                    OrangeBtn {
                        text: "Refresh"
                        primary: false
                        pill: true
                        onClicked: root.refreshStatus()
                    }

                    OrangeBtn {
                        text: "Clear"
                        primary: false
                        pill: true
                        onClicked: root.clearChat()
                    }

                    OrangeBtn {
                        text: root.opaqueMode ? "Opaque" : "Glass"
                        primary: root.opaqueMode
                        pill: true
                        onClicked: root.opaqueMode = !root.opaqueMode
                    }
                }
            }

            // Quick Action & App Launch Pills
            Flow {
                Layout.fillWidth: true
                spacing: 8

                OrangeBtn {
                    text: "Open Konsole"
                    primary: false
                    pill: true
                    enabled: !root.isBusy
                    onClicked: root.sendPrompt("Open Konsole")
                }
                OrangeBtn {
                    text: "Open Files"
                    primary: false
                    pill: true
                    enabled: !root.isBusy
                    onClicked: root.sendPrompt("Open Files")
                }
                OrangeBtn {
                    text: "System Status"
                    primary: false
                    pill: true
                    enabled: !root.isBusy
                    onClicked: root.sendPrompt("System Status")
                }
                OrangeBtn {
                    text: "AI Health Check"
                    primary: false
                    pill: true
                    enabled: !root.isBusy
                    onClicked: root.sendPrompt("Diagnose system health")
                }
                OrangeBtn {
                    text: "List Snapshots"
                    primary: false
                    pill: true
                    enabled: !root.isBusy
                    onClicked: root.sendPrompt("List Snapshots")
                }
                OrangeBtn {
                    text: "Propose Snapshot"
                    primary: true
                    pill: true
                    enabled: !root.isBusy
                    onClicked: root.sendPrompt("Propose Snapshot")
                }
                OrangeBtn {
                    text: root.autoSpeak ? "Voice Replies: On" : "Voice Replies: Off"
                    primary: false
                    pill: true
                    onClicked: root.autoSpeak = !root.autoSpeak
                }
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

                QQC2.ScrollBar.vertical: QQC2.ScrollBar {
                    policy: QQC2.ScrollBar.AsNeeded
                }

                delegate: Rectangle {
                    width: feedView.width
                    height: msgCol.implicitHeight + 22
                    radius: 14
                    color: model.isUser ? "#2D2116" : root.cardBg
                    border.width: 1
                    border.color: model.isUser ? root.orangePrimary : "#33FFFFFF"

                    ColumnLayout {
                        id: msgCol
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: model.sender
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                color: model.isUser ? root.orangePrimary : root.amberAccent
                                Layout.fillWidth: true
                            }
                            QQC2.ToolButton {
                                visible: !model.isUser
                                text: "Copy"
                                implicitHeight: 22
                                font.pixelSize: 10
                                contentItem: Text {
                                    text: parent.text
                                    font.pixelSize: 10
                                    color: root.textMuted
                                    horizontalAlignment: Text.AlignCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    radius: 6
                                    color: parent.hovered ? "#38383E" : "transparent"
                                }
                                onClicked: root.copyText(model.body)
                            }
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
                            onClicked: root.executeConfirmedProposal()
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
                    height: 42
                    enabled: !root.isBusy
                    placeholderText: qsTr("Try 'Ok Orangena, open konsole' or ask Llama anything...")
                    color: root.textPrimary
                    placeholderTextColor: root.textMuted
                    leftPadding: 14
                    background: Rectangle {
                        radius: 12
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
                    text: root.isListening ? "Listening..." : "Speak"
                    primary: false
                    enabled: !root.isBusy
                    onClicked: root.triggerVoiceInput()
                }

                OrangeBtn {
                    text: root.isBusy ? "Thinking..." : "Send"
                    primary: true
                    enabled: !root.isBusy
                    onClicked: {
                        root.sendPrompt(promptInput.text)
                        promptInput.clear()
                    }
                }
            }
        }
    }
}