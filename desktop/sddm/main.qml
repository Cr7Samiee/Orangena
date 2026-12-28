// Orangena SDDM Login Screen QML (Qt 6 / SDDM 0.21)
// Orange-on-charcoal glass design with white orbital O boot mark

import QtQuick
import QtQuick.Controls as QQC
import SddmComponents 2.0

Item {
    id: root
    width: 1920
    height: 1080

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    function attemptLogin() {
        errorText.visible = false
        sddm.login(usernameField.text, passwordField.text, sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorText.text = "Invalid username or password"
            errorText.visible = true
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
    }

    // Dark charcoal background (#1A1A1E)
    Rectangle {
        id: background
        anchors.fill: parent
        color: "#1A1A1E"

        // White orbital O boot mark
        Image {
            id: bootMark
            source: "logo-white.png"
            width: 120
            height: 120
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -200
            fillMode: Image.PreserveAspectFit
        }

        // Orangena wordmark
        Text {
            id: wordmark
            text: "Orangena"
            font.family: "Inter"
            font.pointSize: 42
            font.weight: Font.Bold
            color: "#FFFFFF"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: bootMark.bottom
            anchors.topMargin: 16
        }

        // Tagline
        Text {
            id: tagline
            text: "Explore. Create. Innovate."
            font.family: "Inter"
            font.pointSize: 14
            color: "#FFB347"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: wordmark.bottom
            anchors.topMargin: 8
        }

        // Login form card
        Rectangle {
            id: loginCard
            width: 420
            height: 310
            color: "#2A2A2E"
            radius: 16
            border.color: "#FF8C00"
            border.width: 1
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: tagline.bottom
            anchors.topMargin: 28

            // Username label & field
            Text {
                id: usernameLabel
                text: "Username"
                font.pointSize: 12
                color: "#CCCCCC"
                anchors.top: loginCard.top
                anchors.left: loginCard.left
                anchors.topMargin: 28
                anchors.leftMargin: 32
            }

            QQC.TextField {
                id: usernameField
                width: 356
                height: 40
                color: "#FFFFFF"
                text: userModel.lastUser ? userModel.lastUser : "orangena"
                placeholderText: "orangena"
                anchors.top: usernameLabel.bottom
                anchors.left: loginCard.left
                anchors.right: loginCard.right
                anchors.topMargin: 8
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                KeyNavigation.tab: passwordField
                Keys.onReturnPressed: passwordField.forceActiveFocus()
                background: Rectangle {
                    color: "#1A1A1E"
                    radius: 8
                    border.color: "#FF8C00"
                    border.width: usernameField.activeFocus ? 2 : 1
                }
            }

            // Password label & field
            Text {
                id: passwordLabel
                text: "Password"
                font.pointSize: 12
                color: "#CCCCCC"
                anchors.top: usernameField.bottom
                anchors.left: loginCard.left
                anchors.topMargin: 20
                anchors.leftMargin: 32
            }

            QQC.TextField {
                id: passwordField
                width: 356
                height: 40
                echoMode: TextInput.Password
                color: "#FFFFFF"
                placeholderText: "••••••••"
                focus: true
                anchors.top: passwordLabel.bottom
                anchors.left: loginCard.left
                anchors.right: loginCard.right
                anchors.topMargin: 8
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                KeyNavigation.tab: loginButton
                Keys.onReturnPressed: root.attemptLogin()
                background: Rectangle {
                    color: "#1A1A1E"
                    radius: 8
                    border.color: "#FF8C00"
                    border.width: passwordField.activeFocus ? 2 : 1
                }
            }

            // Login button
            QQC.Button {
                id: loginButton
                text: "Sign In"
                width: 356
                height: 44
                anchors.top: passwordField.bottom
                anchors.left: loginCard.left
                anchors.topMargin: 24
                anchors.leftMargin: 32
                contentItem: Text {
                    text: loginButton.text
                    font.bold: true
                    color: "#FFFFFF"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: loginButton.pressed ? "#CC7000" : "#FF8C00"
                    radius: 8
                }
                onClicked: root.attemptLogin()
            }

            // Error message
            Text {
                id: errorText
                color: "#FF4444"
                font.pointSize: 11
                visible: false
                text: ""
                anchors.top: loginButton.bottom
                anchors.left: loginCard.left
                anchors.right: loginCard.right
                anchors.topMargin: 10
                anchors.leftMargin: 32
                anchors.rightMargin: 32
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            }
        }

        // Footer
        Text {
            id: footer
            text: "Orangena 0.1 Technical Preview  •  Live login: orangena / orangena"
            font.pointSize: 11
            color: "#888888"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 28
        }
    }
}
