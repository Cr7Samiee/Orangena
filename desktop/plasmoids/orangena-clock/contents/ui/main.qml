// Orangena Clock — Minimal single-line date • time pill (Plasma 6)
// Design reference: branding/reference/ui/desktop-overview.png

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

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

    fullRepresentation: RowLayout {
        id: pill
        implicitWidth: row.implicitWidth + 28
        implicitHeight: 36
        spacing: 0

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 0

            Text {
                text: root.dateText
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.Medium
                color: "#F5F1EA"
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
                text: root.timeText
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: "#FFFFFF"
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
