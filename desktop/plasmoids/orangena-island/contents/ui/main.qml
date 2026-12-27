// Orangena Island — Dynamic Island-style top status pill
// Design reference: branding/reference/ui/desktop-overview.png
// Orange pill with compact status: AI, media, network, battery
// Opaque fallback: solid #2A2A2E background when blur disabled

import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.quick 2.0
import org.kde.plasma.plasmoid 2.0

Item {
    id: root
    width: plasmoid.formFactor === Plasma.Types.Horizontal ? 600 : 60
    height: plasmoid.formFactor === Plasma.Types.Horizontal ? 60 : 600

    property bool compactMode: plasmoid.formFactor === Plasma.Types.Vertical

    // Background pill — orange-on-charcoal glass
    Rectangle {
        id: pill
        width: compactMode ? 56 : parent.width
        height: compactMode ? parent.height : 56
        color: "#2A2A2E"
        radius: compactMode ? 28 : 28
        border.color: "#FF8C00"
        border.width: 1
        anchors.centerIn: parent

        // Glass blur effect with opaque fallback
        Layer.Enabled: !compactMode
        effect: enabled ? PlasmaComponents.BlurEffect {} : null

        // Compact pill content
        RowLayout {
            anchors.centerIn: parent
            spacing: 16
            leftMargin: 20
            rightMargin: 20
            topMargin: 10
            bottomMargin: 10

            // AI assistant status
            PlasmaComponents.IconItem {
                id: aiIcon
                icon.name: "org.orangena.ai"
                color: "#FF8C00"
                contentWidth: 20
                contentHeight: 20
                visible: !compactMode
            }

            // Media controls (MPRIS)
            PlasmaComponents.IconItem {
                id: mediaIcon
                icon.name: "media-playback-pause"
                color: "#FFFFFF"
                contentWidth: 20
                contentHeight: 20
                visible: !compactMode
            }

            // Network status
            PlasmaComponents.IconItem {
                id: networkIcon
                icon.name: "network-wireless-symbolic"
                color: "#FFFFFF"
                contentWidth: 16
                contentHeight: 16
            }

            // Battery status
            PlasmaComponents.IconItem {
                id: batteryIcon
                icon.name: "battery-full-symbolic"
                color: "#FFB347"
                contentWidth: 16
                contentHeight: 16
            }
        }

        // Compact mode: just the Orbital O
        Image {
            id: orbitalMark
            source: "icon-mark-orange.png"
            width: 24
            height: 24
            anchors.centerIn: parent
            visible: compactMode
            fillMode: Image.PreserveAspectFit
        }
    }

    // Tooltip with full status on hover
    PlasmaComponents.ToolTip {
        id: tooltip
        target: pill
        text: "Orangena Island\nAI • Media • Network • Battery"
        visible: pill.containsMouse
    }
}
