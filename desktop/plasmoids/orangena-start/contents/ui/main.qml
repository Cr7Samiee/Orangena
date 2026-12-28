// Orangena Start — White orbital O logo button that opens the Ubuntu-style
// full-screen Orangena Launcher when clicked (Plasma 6 taskbar).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    implicitWidth: 44
    implicitHeight: 44
    Layout.minimumWidth: implicitWidth
    Layout.preferredWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredHeight: implicitHeight
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            disconnectSource(sourceName)
        }
    }

    function launchLauncher() {
        // orangena-launcher toggles itself (single instance) so clicking again closes it
        runner.connectSource("sh -c 'orangena-launcher >/dev/null 2>&1 &'")
    }

    fullRepresentation: Item {
        id: btn
        implicitWidth: 44
        implicitHeight: 44
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 12
            color: mouseArea.pressed ? "#3D2A1A"
                 : (mouseArea.containsMouse ? "#33FF8C00" : "transparent")
            border.width: mouseArea.containsMouse ? 1 : 0
            border.color: "#CCFF8C00"

            Image {
                id: whiteLogo
                anchors.centerIn: parent
                source: "file:///usr/share/orangena/branding/icon-white-64.png"
                sourceSize.width: 28
                sourceSize.height: 28
                width: 28
                height: 28
                fillMode: Image.PreserveAspectFit
                visible: status === Image.Ready
            }

            // Fallback orbital O if the logo asset is unavailable
            Rectangle {
                visible: whiteLogo.status !== Image.Ready
                width: 24
                height: 24
                radius: 12
                anchors.centerIn: parent
                color: "#22FF8C00"
                border.width: 2
                border.color: "#FF8C00"

                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: "#FF8C00"
                    anchors.centerIn: parent
                }
            }
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.launchLauncher()
        }
    }
}
