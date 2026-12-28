// Orangena Clock — Minimal single-line date • time pill (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png
// Supports dark (charcoal) and light (porcelain) Orchid/UI modes with orange border.

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // Explicit root size so Plasma's "fit" panel grows to fit the clock pill
    implicitWidth: 224
    implicitHeight: 40
    Layout.minimumWidth: implicitWidth
    Layout.preferredWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredHeight: implicitHeight

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property bool lightMode: (Kirigami.Theme.backgroundColor.r + Kirigami.Theme.backgroundColor.g + Kirigami.Theme.backgroundColor.b) / 3 > 0.55
    readonly property color surfaceColor: lightMode ? "#F2FFFDF7" : "#E61E1E22"
    readonly property color textColor: lightMode ? "#1A1A1E" : "#F5F1EA"
    readonly property color timeColor: lightMode ? "#1A1A1E" : "#FFFFFF"
    readonly property color borderColor: "#CCFF8C00"

    property string dateText: ""
    property string timeText: ""

    function updateTime() {
        const now = new Date()
        const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        root.dateText = days[now.getDay()] + ", " + months[now.getMonth()] + " " + now.getDate()

        let hours = now.getHours()
        const minutes = now.getMinutes().toString().padStart(2, "0")
        const suffix = hours >= 12 ? "PM" : "AM"
        hours = hours % 12
        if (hours === 0) {
            hours = 12
        }
        root.timeText = hours.toString().padStart(2, "0") + ":" + minutes + " " + suffix
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateTime()
    }

    fullRepresentation: Rectangle {
        id: pill
        implicitWidth: root.implicitWidth
        implicitHeight: 36
        radius: 18
        color: root.surfaceColor
        border.width: 1.5
        border.color: root.borderColor

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 0

            Text {
                id: dateLabel
                text: root.dateText
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: root.textColor
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.alignment: Qt.AlignVCenter
                width: 5
                height: 5
                radius: 2.5
                color: "#FF8C00"
            }

            Text {
                id: timeLabel
                text: root.timeText
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: root.timeColor
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
