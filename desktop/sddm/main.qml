// Orangena SDDM Login Screen QML
// Orange-on-charcoal glass design with white orbital O boot mark
// Design reference: branding/reference/ui/terminal.png (dark panel, orange accents)

import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import QtQuick.Templates 2.15 as T
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.plasma.quick 2.0

Item {
    id: root
    width: 1920
    height: 1080

    // Dark charcoal background (#1A1A1E)
    Rectangle {
        id: background
        anchors.fill: parent
        color: "#1A1A1E"

        // White orbital O boot mark (icon-mark-white.png)
        Image {
            id: bootMark
            source: "logo-white.png"
            width: 120
            height: 120
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -120
            fillMode: Image.PreserveAspectFit
        }

        // Orangena wordmark
        Text {
            id: wordmark
            text: "Orangena"
            font.family: "Inter"
            font.pointSize: 48
            font.weight: Font.Bold
            color: "#FFFFFF"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: bootMark.bottom
            anchors.topMargin: 24
        }

        // Tagline
        Text {
            id: tagline
            text: "Explore. Create. Innovate."
            font.family: "Inter"
            font.pointSize: 16
            color: "#FFB347"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: wordmark.bottom
            anchors.topMargin: 12
        }

        // Login form card (glass effect with opaque fallback)
        Rectangle {
            id: loginCard
            width: 420
            height: 320
            color: "#2A2A2E"
            radius: 16
            border.color: "#FF8C00"
            border.width: 1
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 40

            // Username field
            Text {
                text: "Username"
                font.pointSize: 12
                color: "#CCCCCC"
                anchors.top: loginCard.top
                anchors.left: loginCard.left
                anchors.topMargin: 32
                anchors.leftMargin: 32
            }

            TextField {
                id: usernameField
                width: 356
                height: 40
                color: "#FFFFFF"
                placeholderText: "orangena"
                anchors.top: usernameLabel.bottom
                anchors.left: loginCard.left
                anchors.right: loginCard.right
                anchors.topMargin: 8
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                background: Rectangle {
                    color: "#1A1A1E"
                    radius: 8
                    border.color: "#FF8C00"
                    border.width: usernameField.focus ? 2 : 1
                }
            }

            // Password field
            Text {
                text: "Password"
                font.pointSize: 12
                color: "#CCCCCC"
                anchors.top: usernameField.bottom
                anchors.left: loginCard.left
                anchors.topMargin: 24
                anchors.leftMargin: 32
            }

            TextField {
                id: passwordField
                width: 356
                height: 40
                echoMode: TextInput.Password
                color: "#FFFFFF"
                placeholderText: "••••••••"
                anchors.top: passwordLabel.bottom
                anchors.left: loginCard.left
                anchors.right: loginCard.right
                anchors.topMargin: 8
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                background: Rectangle {
                    color: "#1A1A1E"
                    radius: 8
                    border.color: "#FF8C00"
                    border.width: passwordField.focus ? 2 : 1
                }
            }

            // Login button
            PlasmaComponents.Button {
                id: loginButton
                text: "Sign In"
                width: 356
                height: 44
                anchors.top: passwordField.bottom
                anchors.left: loginCard.left
                anchors.topMargin: 32
                anchors.leftMargin: 32
                flat: true
                contentItem: Text {
                    text: button.text
                    font.bold: true
                    color: "#FFFFFF"
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: "#FF8C00"
                    radius: 8
                }
                onClicked: greeter.authenticate(usernameField.text, passwordField.text)
            }

            // Error message
            Text {
                id: errorText
                color: "#FF4444"
                font.pointSize: 12
                visible: false
                text: greeter.authenticationErrorMessage
                anchors.top: loginButton.bottom
                anchors.left: loginCard.left
                anchors.right: loginCard.right
                anchors.topMargin: 16
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            }
        }

        // Footer
        Text {
            id: footer
            text: "Orangena 0.1 Technical Preview"
            font.pointSize: 11
            color: "#666666"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 32
        }
    }
}
