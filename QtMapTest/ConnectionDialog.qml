import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

// ============================================================
// Connection Dialog — Network (TCP/UDP) & Serial Port
// ============================================================
Popup {
    id: root
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    x: (parent.width - width) / 2
    y: (parent.height - height) / 2
    width: 440
    height: 460
    padding: 0

    // ----- Public API -----
    property bool connected: false
    signal connectNetwork(string host, int port, string protocol)
    signal connectSerial(string portName, int baudRate, string dataBits, string stopBits, string parity)
    signal disconnect()

    // ----- Internal State -----
    property string activeProtocol: "tcp"
    property string activePortName: "/dev/tty.usbmodem"
    property int activeBaud: 57600

    background: Rectangle {
        color: "#1e1e32"
        radius: 10
        border.color: "#3a3a5a"
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ===== Header =====
        Rectangle {
            Layout.fillWidth: true
            height: 50
            color: "#16162a"
            radius: 10

            Rectangle {
                anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#3a3a5a"
            }

            Row {
                anchors.left: parent.left; anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Text { text: "🔗"; font.pixelSize: 22; anchors.verticalCenter: parent.verticalCenter }
                Text { text: "Vehicle Connection"; color: "#ffffff"; font.pixelSize: 16; font.bold: true; anchors.verticalCenter: parent.verticalCenter }
            }
            // Close button
            RoundButton {
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                width: 30; height: 30; text: "✕"; flat: true
                Material.foreground: "#888"
                onClicked: root.close()
            }
        }

        // ===== Tab Bar =====
        TabBar {
            id: tabBar
            Layout.fillWidth: true
            Material.background: "#16162a"

            TabButton { text: "🌐  Network"; width: implicitWidth }
            TabButton { text: "🔌  Serial Port"; width: implicitWidth }
        }

        // ===== Stack (per tab) =====
        StackLayout {
            currentIndex: tabBar.currentIndex
            Layout.fillWidth: true
            Layout.fillHeight: true

            // ------ Network Tab ------
            Rectangle {
                color: "transparent"

                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 20
                    spacing: 14

                    // Protocol selector
                    RowLayout {
                        spacing: 16
                        Text { text: "Protocol"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        ComboBox {
                            id: protocolCombo
                            model: ["TCP", "UDP"]
                            Layout.preferredWidth: 120
                            currentIndex: 0
                            Material.accent: "#00bfff"
                            onActivated: root.activeProtocol = currentText.toLowerCase()
                        }
                    }

                    // Host IP
                    RowLayout {
                        spacing: 16
                        Text { text: "Host"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        TextField {
                            id: hostField
                            Layout.preferredWidth: 240
                            placeholderText: "192.168.1.100"
                            text: "127.0.0.1"
                            color: "#e0e0ff"; font.family: "monospace"
                            Material.accent: "#00bfff"
                            background: Rectangle { color: "#0d0d1a"; radius: 4; border.color: "#3a3a5a"; border.width: 1 }
                        }
                    }

                    // Port
                    RowLayout {
                        spacing: 16
                        Text { text: "Port"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        SpinBox {
                            id: portSpinBox
                            Layout.preferredWidth: 120
                            from: 1; to: 65535; value: 14550
                            editable: true
                            Material.accent: "#00bfff"
                            background: Rectangle { color: "#0d0d1a"; radius: 4; border.color: "#3a3a5a"; border.width: 1 }
                            contentItem: TextInput {
                                text: portSpinBox.textFromValue(portSpinBox.value, portSpinBox.locale)
                                color: "#e0e0ff"; font.family: "monospace"
                                horizontalAlignment: Qt.AlignHCenter
                                readOnly: !portSpinBox.editable
                                validator: portSpinBox.validator
                                inputMethodHints: Qt.ImhDigitsOnly
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Status / Connect button
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 80
                        color: "#16162a"; radius: 6

                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 12
                            RowLayout {
                                spacing: 6
                                Rectangle {
                                    width: 8; height: 8; radius: 4
                                    color: root.connected ? "#44ff44" : "#ff4444"
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: root.connected ? "Connected" : "Disconnected"
                                    color: root.connected ? "#44ff44" : "#ff4444"
                                    font.pixelSize: 11; font.family: "monospace"
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Item { Layout.fillWidth: true }
                            }

                            RowLayout {
                                spacing: 8
                                Button {
                                    Layout.fillWidth: true
                                    height: 36
                                    text: root.connected ? "✕  Disconnect" : "●  Connect"
                                    Material.background: root.connected ? "#cc3333" : "#336633"
                                    Material.foreground: "#ffffff"
                                    font.bold: true
                                    onClicked: {
                                        if (root.connected) {
                                            root.disconnect()
                                        } else {
                                            root.connectNetwork(
                                                hostField.text,
                                                Number(portSpinBox.textFromValue(portSpinBox.value, portSpinBox.locale)),
                                                root.activeProtocol
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ------ Serial Port Tab ------
            Rectangle {
                color: "transparent"

                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 20
                    spacing: 14

                    // Port selector
                    RowLayout {
                        spacing: 16
                        Text { text: "Port"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        ComboBox {
                            id: portCombo
                            Layout.preferredWidth: 240
                            editable: true
                            model: ["/dev/tty.usbmodem", "/dev/ttyUSB0", "/dev/ttyS0", "/dev/ttyACM0"]
                            currentIndex: 0
                            Material.accent: "#00bfff"
                            onActivated: root.activePortName = currentText
                        }
                    }

                    // Baud rate
                    RowLayout {
                        spacing: 16
                        Text { text: "Baud"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        ComboBox {
                            id: baudCombo
                            Layout.preferredWidth: 120
                            model: ["9600", "14400", "19200", "38400", "57600", "115200", "230400", "921600"]
                            currentIndex: 4  // 57600
                            Material.accent: "#00bfff"
                            onActivated: root.activeBaud = parseInt(currentText, 10)
                        }
                    }

                    // Data bits
                    RowLayout {
                        spacing: 16
                        Text { text: "Data Bits"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        ComboBox {
                            id: dataBitsCombo
                            Layout.preferredWidth: 80
                            model: ["5", "6", "7", "8"]
                            currentIndex: 3
                            Material.accent: "#00bfff"
                        }
                    }

                    // Parity
                    RowLayout {
                        spacing: 16
                        Text { text: "Parity"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        ComboBox {
                            id: parityCombo
                            Layout.preferredWidth: 100
                            model: ["None", "Even", "Odd", "Mark", "Space"]
                            currentIndex: 0
                            Material.accent: "#00bfff"
                        }
                    }

                    // Stop bits
                    RowLayout {
                        spacing: 16
                        Text { text: "Stop Bits"; color: "#aaaacc"; font.pixelSize: 12; font.family: "monospace" }
                        Item { Layout.fillWidth: true }
                        ComboBox {
                            id: stopBitsCombo
                            Layout.preferredWidth: 80
                            model: ["1", "1.5", "2"]
                            currentIndex: 0
                            Material.accent: "#00bfff"
                        }
                    }

                    // Scan ports button
                    Button {
                        Layout.fillWidth: true; height: 32
                        text: "🔄  Scan for available ports"
                        Material.background: "#2a2a44"
                        Material.foreground: "#aaaaaa"
                        font.pixelSize: 11
                        onClicked: {
                            // Placeholder: will enumerate ports later
                            portCombo.model = ["/dev/tty.usbmodem", "/dev/ttyUSB0", "/dev/ttyAMA0"]
                        }
                    }

                    Item { Layout.fillHeight: true }

                    // Status / Connect button
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 80
                        color: "#16162a"; radius: 6

                        ColumnLayout {
                            anchors.fill: parent; anchors.margins: 12
                            RowLayout {
                                spacing: 6
                                Rectangle {
                                    width: 8; height: 8; radius: 4
                                    color: root.connected ? "#44ff44" : "#ff4444"
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: root.connected ? "Connected" : "Disconnected"
                                    color: root.connected ? "#44ff44" : "#ff4444"
                                    font.pixelSize: 11; font.family: "monospace"
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Item { Layout.fillWidth: true }
                            }

                            RowLayout {
                                spacing: 8
                                Button {
                                    Layout.fillWidth: true
                                    height: 36
                                    text: root.connected ? "✕  Disconnect" : "●  Connect"
                                    Material.background: root.connected ? "#cc3333" : "#336633"
                                    Material.foreground: "#ffffff"
                                    font.bold: true
                                    onClicked: {
                                        if (root.connected) {
                                            root.disconnect()
                                        } else {
                                            root.connectSerial(
                                                portCombo.currentText,
                                                root.activeBaud,
                                                dataBitsCombo.currentText,
                                                stopBitsCombo.currentText,
                                                parityCombo.currentText
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
