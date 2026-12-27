// Orangena OS Graphical Installer / First-Time Setup (Qt 6 / Kirigami)
// Orange-on-charcoal wizard for Language, Timezone, Btrfs Storage, and User Account.

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.ApplicationWindow {
    id: root
    width: 880
    height: 620
    title: qsTr("Install Orangena")
    color: opaqueMode ? "#1A1A1E" : "#18181C"

    property int currentStep: 0
    property bool opaqueMode: false
    property string selectedLocale: "en_US.UTF-8"
    property string selectedKeyboard: "us"
    property string selectedTimezone: "Asia/Kathmandu"
    property string selectedDisk: "/dev/sda"
    property bool useBtrfsSnapshots: true
    property string hostName: "orangena"
    property string userName: "orangena"
    property string installStatus: ""

    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeHover: "#FFA333"
    readonly property color amberAccent: "#FFB347"
    readonly property color cardBg: opaqueMode ? "#2A2A2E" : "#CC2A2A2E"
    readonly property color textPrimary: "#F5F1EA"
    readonly property color textMuted: "#B8AFA5"

    component OrangeBtn: QQC2.Button {
        id: btn
        property bool primary: true
        implicitHeight: 38
        implicitWidth: Math.max(96, lbl.implicitWidth + 26)
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        background: Rectangle {
            radius: 10
            color: btn.primary
                   ? (btn.pressed ? "#E07600" : (btn.hovered ? root.orangeHover : root.orangePrimary))
                   : (btn.pressed ? "#38383E" : (btn.hovered ? "#323238" : "#2A2A2E"))
            border.width: btn.primary ? 0 : 1
            border.color: btn.activeFocus ? root.amberAccent : root.orangePrimary
        }

        contentItem: Text {
            id: lbl
            text: btn.text
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: btn.primary ? "#1A1A1E" : root.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    pageStack.initialPage: Kirigami.Page {
        title: qsTr("Orangena Setup")
        padding: 20

        background: Rectangle {
            color: root.opaqueMode ? "#1A1A1E" : "#18181C"
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 16

            // Stepper Header
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: ["1. Region & Time", "2. Storage (Btrfs)", "3. Account", "4. Install"]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 36
                        radius: 18
                        color: root.currentStep === index ? root.orangePrimary : root.cardBg
                        border.width: 1
                        border.color: root.currentStep >= index ? root.orangePrimary : "#33FFFFFF"

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: root.currentStep === index ? "#1A1A1E" : root.textPrimary
                        }
                    }
                }
            }

            // Main Step Card
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                color: root.cardBg
                border.width: 1
                border.color: "#55FF8C00"

                // Step 0: Language, Keyboard & Timezone
                ColumnLayout {
                    visible: root.currentStep === 0
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 14

                    Text { text: "Language, Keyboard & Timezone"; font.pixelSize: 18; font.weight: Font.Bold; color: root.textPrimary }

                    Text { text: "System Locale"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.ComboBox {
                        Layout.fillWidth: true
                        model: ["en_US.UTF-8", "ne_NP.UTF-8", "en_GB.UTF-8"]
                        onCurrentTextChanged: root.selectedLocale = currentText
                    }

                    Text { text: "Keyboard Layout"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.ComboBox {
                        Layout.fillWidth: true
                        model: ["us", "np", "gb"]
                        onCurrentTextChanged: root.selectedKeyboard = currentText
                    }

                    Text { text: "Timezone"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.ComboBox {
                        Layout.fillWidth: true
                        model: ["Asia/Kathmandu", "UTC", "America/New_York", "Europe/London"]
                        onCurrentTextChanged: root.selectedTimezone = currentText
                    }

                    Item { Layout.fillHeight: true }
                }

                // Step 1: Storage (Btrfs + Snapper)
                ColumnLayout {
                    visible: root.currentStep === 1
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 14

                    Text { text: "Storage & Snapshot Layout"; font.pixelSize: 18; font.weight: Font.Bold; color: root.textPrimary }

                    Text { text: "Target Virtual / Physical Disk"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.ComboBox {
                        Layout.fillWidth: true
                        model: ["/dev/sda", "/dev/vda", "/dev/nvme0n1"]
                        onCurrentTextChanged: root.selectedDisk = currentText
                    }

                    QQC2.CheckBox {
                        checked: root.useBtrfsSnapshots
                        text: "Use Btrfs subvolumes (@, @home, @snapshots) + Snapper + GRUB rollback"
                        onCheckedChanged: root.useBtrfsSnapshots = checked
                        contentItem: Text {
                            text: parent.text
                            color: root.textPrimary
                            font.pixelSize: 13
                            leftPadding: parent.indicator.width + 8
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 54
                        radius: 10
                        color: "#2D1E12"
                        border.width: 1
                        border.color: root.orangePrimary
                        Text {
                            anchors.centerIn: parent
                            text: "Warning: Selecting Install will format the chosen target disk."
                            font.pixelSize: 12
                            color: root.amberAccent
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Step 2: Account & Hostname
                ColumnLayout {
                    visible: root.currentStep === 2
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 14

                    Text { text: "Create Your Account"; font.pixelSize: 18; font.weight: Font.Bold; color: root.textPrimary }

                    Text { text: "Computer Name (Hostname)"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.TextField {
                        Layout.fillWidth: true
                        text: root.hostName
                        color: root.textPrimary
                        onTextChanged: root.hostName = text
                        background: Rectangle { radius: 8; color: "#141418"; border.color: root.orangePrimary; border.width: 1 }
                    }

                    Text { text: "Username"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.TextField {
                        Layout.fillWidth: true
                        text: root.userName
                        color: root.textPrimary
                        onTextChanged: root.userName = text
                        background: Rectangle { radius: 8; color: "#141418"; border.color: root.orangePrimary; border.width: 1 }
                    }

                    Text { text: "Password"; font.pixelSize: 12; color: root.amberAccent }
                    QQC2.TextField {
                        Layout.fillWidth: true
                        echoMode: TextInput.Password
                        placeholderText: "Enter password..."
                        color: root.textPrimary
                        background: Rectangle { radius: 8; color: "#141418"; border.color: root.orangePrimary; border.width: 1 }
                    }

                    Item { Layout.fillHeight: true }
                }

                // Step 3: Summary & Install
                ColumnLayout {
                    visible: root.currentStep === 3
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 12

                    Text { text: "Ready to Install Orangena"; font.pixelSize: 18; font.weight: Font.Bold; color: root.textPrimary }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 160
                        radius: 12
                        color: "#141418"
                        border.width: 1
                        border.color: "#44FF8C00"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 6
                            Text { text: "Locale: " + root.selectedLocale + "   |   Keyboard: " + root.selectedKeyboard; color: root.textPrimary; font.pixelSize: 13 }
                            Text { text: "Timezone: " + root.selectedTimezone; color: root.textPrimary; font.pixelSize: 13 }
                            Text { text: "Disk: " + root.selectedDisk + "   |   Btrfs + Snapper: " + (root.useBtrfsSnapshots ? "Enabled" : "Disabled"); color: root.textPrimary; font.pixelSize: 13 }
                            Text { text: "User: " + root.userName + "@" + root.hostName; color: root.amberAccent; font.pixelSize: 13; font.weight: Font.DemiBold }
                            Text { text: "Backend: archinstall --config /etc/orangena/installer-config.json"; color: root.textMuted; font.family: "monospace"; font.pixelSize: 11 }
                        }
                    }

                    Text {
                        visible: root.installStatus !== ""
                        text: root.installStatus
                        font.pixelSize: 13
                        color: root.amberAccent
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // Bottom Navigation Buttons
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                OrangeBtn {
                    text: root.opaqueMode ? "Opaque: ON" : "Glass: ON"
                    primary: false
                    onClicked: root.opaqueMode = !root.opaqueMode
                }

                Item { Layout.fillWidth: true }

                OrangeBtn {
                    visible: root.currentStep > 0
                    text: "Back"
                    primary: false
                    onClicked: root.currentStep -= 1
                }

                OrangeBtn {
                    visible: root.currentStep < 3
                    text: "Next"
                    primary: true
                    onClicked: root.currentStep += 1
                }

                OrangeBtn {
                    visible: root.currentStep === 3
                    text: "Install Orangena"
                    primary: true
                    onClicked: root.installStatus = "Configuration prepared. Run 'sudo archinstall --config /etc/orangena/installer-config.json' in Konsole to execute disk partitioning safely."
                }
            }
        }
    }
}
