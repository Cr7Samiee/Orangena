// Orangena Launcher — full-screen Ubuntu-style application grid with search and power actions
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

Window {
    id: win
    visible: true
    visibility: Window.FullScreen
    flags: Qt.FramelessWindowHint
    color: "#B8101014"
    title: "Orangena Launcher"

    property var allApps: []
    property var filteredApps: []
    property string query: ""

    readonly property bool lightMode: (Kirigami.Theme.backgroundColor.r + Kirigami.Theme.backgroundColor.g + Kirigami.Theme.backgroundColor.b) / 3 > 0.55
    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color panelColor: lightMode ? "#F7FFFDF7" : "#F216161B"
    readonly property color tileColor: lightMode ? "#FFF8EE" : "#B0222228"
    readonly property color tileHoverColor: lightMode ? "#FFE9D2" : "#332A2A30"
    readonly property color fieldColor: lightMode ? "#FFFDF7" : "#111115"
    readonly property color textPrimary: lightMode ? "#1A1A1E" : "#F5F1EA"
    readonly property color textMuted: lightMode ? "#6B645C" : "#B8AFA5"
    readonly property color subtleBorder: lightMode ? "#22000000" : "#22FFFFFF"

    P5Support.DataSource {
        id: appScanner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            var out = (data["stdout"] || "").trim()
            try {
                var parsed = JSON.parse(out)
                if (Array.isArray(parsed)) {
                    win.allApps = parsed
                    win.updateFiltered()
                }
            } catch (err) {
                console.log("orangena-launcher: failed to parse app list: " + err)
            }
            disconnectSource(sourceName)
        }
    }

    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    Timer {
        id: quitTimer
        interval: 300
        repeat: false
        onTriggered: Qt.quit()
    }

    function updateFiltered() {
        var q = query.trim().toLowerCase()
        if (q.length === 0) {
            filteredApps = allApps
            return
        }
        var out = []
        for (var i = 0; i < allApps.length; i++) {
            var app = allApps[i]
            var haystack = ((app.name || "") + " " + (app.comment || "") + " " + (app.categories || "")).toLowerCase()
            if (haystack.indexOf(q) !== -1) {
                out.push(app)
            }
        }
        filteredApps = out
    }

    function shellEscape(text) {
        return String(text || "").replace(/'/g, "'\\''")
    }

    function launch(app) {
        if (!app || !app.exec) return
        runner.connectSource("sh -c '" + shellEscape(app.exec) + " >/dev/null 2>&1 &'")
        win.visible = false
        quitTimer.restart()
    }

    function runPower(action) {
        var cmd = ""
        if (action === "lock") {
            cmd = "loginctl lock-session"
        } else if (action === "logout") {
            cmd = "qdbus6 org.kde.LogoutPrompt /LogoutPrompt promptLogout"
        } else if (action === "reboot") {
            cmd = "qdbus6 org.kde.LogoutPrompt /LogoutPrompt promptReboot"
        } else if (action === "shutdown") {
            cmd = "qdbus6 org.kde.LogoutPrompt /LogoutPrompt promptShutDown"
        }
        if (cmd.length === 0) return
        runner.connectSource("sh -c '" + cmd + " >/dev/null 2>&1 &'")
        win.visible = false
        quitTimer.restart()
    }

    function focusSearch() {
        win.raise()
        win.requestActivate()
        searchField.forceActiveFocus()
    }

    onActiveChanged: {
        if (active) {
            Qt.callLater(focusSearch)
        }
    }

    Component.onCompleted: {
        appScanner.connectSource("/usr/bin/orangena-app-list")
        Qt.callLater(focusSearch)
    }

    // Full-screen scrim: clicking outside the panel closes the launcher
    MouseArea {
        anchors.fill: parent
        onClicked: Qt.quit()
    }

    Rectangle {
        id: panel
        width: Math.min(parent.width - 80, 1120)
        height: Math.min(parent.height - 80, 680)
        anchors.centerIn: parent
        radius: 28
        color: win.panelColor
        border.width: 2
        border.color: win.orangePrimary

        // Swallow clicks inside the panel so they don't reach the closing scrim
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 26
            spacing: 16

            // Header: logo badge, title, search, close
            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Rectangle {
                    Layout.preferredWidth: 56
                    Layout.preferredHeight: 56
                    radius: 16
                    color: win.lightMode ? "#1E1E22" : "#22FFFFFF"
                    border.width: 1.5
                    border.color: win.orangePrimary

                    Image {
                        anchors.centerIn: parent
                        source: "file:///usr/share/orangena/branding/icon-white-64.png"
                        sourceSize.width: 38
                        sourceSize.height: 38
                        width: 38
                        height: 38
                        fillMode: Image.PreserveAspectFit
                    }
                }

                ColumnLayout {
                    spacing: 0
                    Text {
                        text: "Orangena"
                        font.family: "Inter"
                        font.pixelSize: 26
                        font.weight: Font.Bold
                        color: win.orangePrimary
                    }
                    Text {
                        text: "Applications"
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: win.textMuted
                    }
                }

                Item { Layout.fillWidth: true }

                QQC2.TextField {
                    id: searchField
                    Layout.preferredWidth: 390
                    Layout.preferredHeight: 44
                    leftPadding: 16
                    rightPadding: 16
                    placeholderText: "Search applications…"
                    font.family: "Inter"
                    font.pixelSize: 14
                    color: win.textPrimary
                    placeholderTextColor: win.textMuted
                    selectByMouse: true
                    background: Rectangle {
                        radius: 14
                        color: win.fieldColor
                        border.width: searchField.activeFocus ? 2 : 1
                        border.color: searchField.activeFocus ? win.orangePrimary : (win.lightMode ? "#55FF8C00" : "#33FFFFFF")
                    }
                    onTextChanged: {
                        win.query = text
                        win.updateFiltered()
                    }
                    onAccepted: {
                        if (win.filteredApps.length > 0) {
                            win.launch(win.filteredApps[0])
                        }
                    }
                    Keys.onEscapePressed: Qt.quit()
                }

                QQC2.Button {
                    id: closeButton
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    hoverEnabled: true
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: "Close launcher (Esc)"
                    Accessible.name: "Close launcher"
                    onClicked: Qt.quit()
                    background: Rectangle {
                        radius: 21
                        color: closeButton.hovered ? "#33FF8C00" : "transparent"
                        border.width: 1
                        border.color: closeButton.hovered ? win.orangePrimary : win.subtleBorder
                    }
                    contentItem: Text {
                        text: "✕"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                        color: closeButton.hovered ? win.orangePrimary : win.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: win.subtleBorder
            }

            // Application grid
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                GridView {
                    id: grid
                    anchors.fill: parent
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    cellWidth: Math.floor(width / Math.max(3, Math.floor(width / 152)))
                    cellHeight: 112
                    model: win.filteredApps
                    focus: true

                    delegate: QQC2.Button {
                        id: tile
                        required property var modelData
                        width: grid.cellWidth - 14
                        height: grid.cellHeight - 14
                        hoverEnabled: true
                        focusPolicy: Qt.StrongFocus
                        QQC2.ToolTip.visible: hovered && !!modelData.comment
                        QQC2.ToolTip.text: modelData.comment || modelData.name
                        Accessible.name: modelData.name
                        onClicked: win.launch(modelData)

                        background: Rectangle {
                            radius: 16
                            color: tile.pressed ? "#3D2A1A" : (tile.hovered ? win.tileHoverColor : win.tileColor)
                            border.width: (tile.hovered || tile.activeFocus) ? 1.5 : 1
                            border.color: (tile.hovered || tile.activeFocus) ? win.orangePrimary : (win.lightMode ? "#22FF8C00" : "#18FFFFFF")
                        }

                        contentItem: ColumnLayout {
                            spacing: 8
                            Kirigami.Icon {
                                source: tile.modelData.icon || "application-x-executable"
                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 44
                                implicitWidth: 44
                                implicitHeight: 44
                            }
                            Text {
                                text: tile.modelData.name
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: win.textPrimary
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                Layout.preferredHeight: 32
                            }
                        }
                    }
                }

                Text {
                    visible: win.filteredApps.length === 0
                    anchors.centerIn: parent
                    text: win.allApps.length === 0 ? "Loading applications…" : "No applications match \"" + win.query + "\""
                    font.family: "Inter"
                    font.pixelSize: 15
                    color: win.textMuted
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: win.subtleBorder
            }

            // Footer: hint + power actions
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ColumnLayout {
                    spacing: 0
                    Text {
                        text: win.allApps.length + " applications"
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: win.textPrimary
                    }
                    Text {
                        text: "Type to search • Enter opens first result • Esc closes"
                        font.family: "Inter"
                        font.pixelSize: 10
                        color: win.textMuted
                    }
                }

                Item { Layout.fillWidth: true }

                Repeater {
                    model: [
                        { label: "Lock", icon: "system-lock-screen", action: "lock", primary: false },
                        { label: "Log Out", icon: "system-log-out", action: "logout", primary: false },
                        { label: "Restart", icon: "system-reboot", action: "reboot", primary: false },
                        { label: "Shut Down", icon: "system-shutdown", action: "shutdown", primary: true }
                    ]
                    delegate: QQC2.Button {
                        id: powerBtn
                        required property var modelData
                        Layout.preferredHeight: 40
                        hoverEnabled: true
                        focusPolicy: Qt.StrongFocus
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.text: modelData.label
                        Accessible.name: modelData.label
                        onClicked: win.runPower(modelData.action)

                        background: Rectangle {
                            radius: 12
                            color: {
                                if (powerBtn.pressed) return "#E07600"
                                if (win.lightMode) return powerBtn.modelData.primary ? "#FF8C00" : (powerBtn.hovered ? "#FFE9D2" : "#FFF8EE")
                                return powerBtn.modelData.primary ? win.orangePrimary : (powerBtn.hovered ? "#332A2A30" : "#22FFFFFF")
                            }
                            border.width: 1
                            border.color: powerBtn.modelData.primary ? win.orangePrimary : (powerBtn.hovered ? win.orangePrimary : win.subtleBorder)
                        }

                        contentItem: RowLayout {
                            spacing: 7
                            Kirigami.Icon {
                                source: powerBtn.modelData.icon
                                Layout.preferredWidth: 16
                                Layout.preferredHeight: 16
                                implicitWidth: 16
                                implicitHeight: 16
                                color: powerBtn.modelData.primary ? "#1A1A1E" : (win.lightMode ? win.orangePrimary : win.textPrimary)
                            }
                            Text {
                                text: powerBtn.modelData.label
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: powerBtn.modelData.primary ? "#1A1A1E" : win.textPrimary
                            }
                        }
                    }
                }
            }
        }
    }
}
