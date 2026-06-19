import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

// ============================================================
// UAV Ground Control Station — Main Application Window
// ============================================================
ApplicationWindow {
    id: window
    width: 1280
    height: 800
    visible: true
    title: "UAV Ground Control Station"
    minimumWidth: 900
    minimumHeight: 600

    // ----- Connection State -----
    property bool vehicleConnected: false
    property string connectionType: ""     // "tcp", "udp", "serial"
    property string connectionInfo: ""     // e.g. "127.0.0.1:14550" or "/dev/ttyUSB0@57600"

    // ----- Simulated Telemetry Data -----
    property real simLatitude: 25.0330
    property real simLongitude: 121.5654
    property real simAltitude: 150.0
    property real simGroundSpeed: 12.5
    property real simVerticalSpeed: 0.0
    property real simHeading: 45.0
    property real simBattery: 85.0
    property real simSignal: -75.0
    property real simRoll: 0.5
    property real simPitch: -2.1
    property real simYaw: 45.0
    property int simSatellites: 12
    property bool simArmed: false
    property string simFlightMode: "STANDBY"
    property real simPathIndex: 0
    property bool simulationRunning: false

    property var flightPath: [
        { lat: 25.0330, lon: 121.5654 },
        { lat: 25.0380, lon: 121.5700 },
        { lat: 25.0420, lon: 121.5650 },
        { lat: 25.0380, lon: 121.5580 },
        { lat: 25.0320, lon: 121.5580 },
        { lat: 25.0280, lon: 121.5600 },
        { lat: 25.0280, lon: 121.5680 },
        { lat: 25.0330, lon: 121.5720 },
    ]

    // ----- Simulation Timer -----
    Timer {
        id: simTimer
        interval: 100
        repeat: true
        running: simulationRunning

        onTriggered: {
            var len = flightPath.length
            var idx1 = Math.floor(simPathIndex) % len
            var idx2 = (idx1 + 1) % len
            var frac = simPathIndex - Math.floor(simPathIndex)
            var p1 = flightPath[idx1]
            var p2 = flightPath[idx2]

            simLatitude  = p1.lat + (p2.lat - p1.lat) * frac
            simLongitude = p1.lon + (p2.lon - p1.lon) * frac

            var dLon = (p2.lon - p1.lon) * Math.PI / 180
            var lat1R = p1.lat * Math.PI / 180
            var lat2R = p2.lat * Math.PI / 180
            var y = Math.sin(dLon) * Math.cos(lat2R)
            var x = Math.cos(lat1R) * Math.sin(lat2R) - Math.sin(lat1R) * Math.cos(lat2R) * Math.cos(dLon)
            var h = Math.atan2(y, x) * 180 / Math.PI
            simHeading = h < 0 ? h + 360 : h

            simAltitude = 150 + Math.sin(simPathIndex * 0.3) * 20
            simVerticalSpeed = 3 * Math.cos(simPathIndex * 0.3)
            simGroundSpeed = 12 + Math.sin(simPathIndex * 0.5) * 2
            simBattery = Math.max(10, simBattery - 0.005)
            simSignal = -75 + Math.sin(simPathIndex * 0.2) * 5
            simRoll = 3 * Math.sin(simPathIndex * 0.4)
            simPitch = -2 + 2 * Math.cos(simPathIndex * 0.3)
            simYaw = simHeading
            simPathIndex += 0.08
        }
    }

    // ============================================================
    // Main Layout
    // ============================================================
    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ===================== Map =====================
        MapView {
            id: mapView
            Layout.fillWidth: true
            Layout.fillHeight: true
            droneLatitude: window.simLatitude
            droneLongitude: window.simLongitude
            droneAltitude: window.simAltitude
            droneGroundSpeed: window.simGroundSpeed
            droneHeading: window.simHeading
        }

        // ===================== Right Sidebar =====================
        Rectangle {
            id: sidebar
            width: 300
            Layout.fillHeight: true
            color: "#16162a"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // ----- Branding -----
                Rectangle {
                    Layout.fillWidth: true
                    height: 48
                    color: "#1a1a30"
                    radius: 8
                    Row {
                        anchors.centerIn: parent; spacing: 8
                        Text { text: "🛸"; font.pixelSize: 24; anchors.verticalCenter: parent.verticalCenter }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            Text { text: "GCS"; color: "#ffffff"; font.bold: true; font.pixelSize: 16; font.family: "monospace" }
                            Text { text: "Ground Control Station"; color: "#666688"; font.pixelSize: 10 }
                        }
                    }
                }

                // ----- Connection Button -----
                Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    radius: 6
                    color: Qt.rgba(0,0,0,0.2)
                    border.color: vehicleConnected ? "#336633" : "#3a3a5a"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent; anchors.margins: 12
                        spacing: 8
                        Rectangle {
                            width: 10; height: 10; radius: 5
                            color: vehicleConnected ? "#44ff44" : "#ff4444"
                        }
                        Column {
                            Layout.fillWidth: true
                            Text {
                                text: vehicleConnected ? "Connected" : "Disconnected"
                                color: vehicleConnected ? "#44ff44" : "#ff4444"
                                font.bold: true; font.pixelSize: 12
                            }
                            Text {
                                text: vehicleConnected ? connectionInfo : "Click to connect"
                                color: "#888899"; font.pixelSize: 10; font.family: "monospace"
                                visible: !vehicleConnected || connectionInfo.length > 0
                            }
                        }
                        RoundButton {
                            text: vehicleConnected ? "✕" : "⚙"
                            font.pixelSize: 14
                            implicitWidth: 30; implicitHeight: 30
                            flat: true
                            Material.foreground: "#aaa"
                            onClicked: connectionDialog.open()
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: connectionDialog.open()
                    }
                }

                // ----- Telemetry Panel -----
                TelemetryPanel {
                    id: telemPanel
                    Layout.fillWidth: true
                    Layout.preferredHeight: 340
                    altitude: window.simAltitude
                    groundSpeed: window.simGroundSpeed
                    verticalSpeed: window.simVerticalSpeed
                    heading: window.simHeading
                    satelliteCount: window.simSatellites
                    batteryPercent: window.simBattery
                    batteryVoltage: 22.4
                    signalStrength: window.simSignal
                    isArmed: window.simArmed
                    flightMode: window.simFlightMode
                    roll: window.simRoll
                    pitch: window.simPitch
                    yaw: window.simYaw
                }

                // ----- Control Buttons -----
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 136
                    color: "#1e1e36"
                    radius: 8

                    Column {
                        anchors.fill: parent; anchors.margins: 12; spacing: 6
                        Text { text: "CONTROLS"; color: "#666688"; font.pixelSize: 10; font.bold: true; font.family: "monospace" }

                        // Simulation toggle
                        Button {
                            width: parent.width; height: 28
                            text: simulationRunning ? "⏸  Pause Simulation" : "▶  Start Simulation"
                            highlighted: !simulationRunning
                            Material.background: simulationRunning ? "#cc3333" : "#2a6a3a"
                            Material.foreground: "#ffffff"
                            font.pixelSize: 10; font.bold: true
                            onClicked: {
                                simulationRunning = !simulationRunning
                                if (simulationRunning) vehicleConnected = true
                            }
                        }

                        Grid {
                            columns: 2; columnSpacing: 6; rowSpacing: 4; width: parent.width

                            Button {
                                width: (parent.width - 6) / 2; height: 30
                                text: simArmed ? "✕  DISARM" : "✓  ARM"
                                Material.background: simArmed ? "#cc3333" : "#333366"
                                Material.foreground: "#ffffff"
                                font.pixelSize: 10; font.bold: true
                                onClicked: {
                                    simArmed = !simArmed
                                    simFlightMode = simArmed ? "AUTO" : "STANDBY"
                                }
                            }
                            Button {
                                width: (parent.width - 6) / 2; height: 30
                                text: "↩  RTL"
                                Material.background: "#664433"
                                Material.foreground: "#ffffff"
                                font.pixelSize: 10; font.bold: true
                                onClicked: { simFlightMode = "RTL"; simArmed = true }
                            }
                            Button {
                                width: (parent.width - 6) / 2; height: 30
                                text: "↓  LAND"
                                Material.background: "#664433"
                                Material.foreground: "#ffffff"
                                font.pixelSize: 10; font.bold: true
                                onClicked: { simFlightMode = "LAND"; simArmed = true }
                            }
                            Button {
                                width: (parent.width - 6) / 2; height: 30
                                text: "⟲  Center"
                                Material.background: "#2a2a44"
                                Material.foreground: "#aaaaaa"
                                font.pixelSize: 10
                                onClicked: mapView.centerOnDrone()
                            }
                        }
                    }
                }

                // ----- Event Log -----
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "#1e1e36"
                    radius: 8

                    Column {
                        anchors.fill: parent; anchors.margins: 12; spacing: 4
                        Text { text: "EVENT LOG"; color: "#666688"; font.pixelSize: 10; font.bold: true; font.family: "monospace" }

                        Rectangle {
                            width: parent.width; height: parent.height - 30
                            color: "#0d0d1a"; radius: 4; clip: true
                            Flickable {
                                anchors.fill: parent; anchors.margins: 4
                                contentHeight: logText.height; interactive: true
                                Text {
                                    id: logText
                                    text: {
                                        var t = function() {
                                            var d = new Date()
                                            return ("0"+d.getHours()).slice(-2)+":"+
                                                   ("0"+d.getMinutes()).slice(-2)+":"+
                                                   ("0"+d.getSeconds()).slice(-2)
                                        }
                                        var lines = []
                                        lines.push(t() + "  GCS initialized")
                                        if (vehicleConnected)
                                            lines.push(t() + "  Vehicle connected [" + connectionInfo + "]")
                                        else
                                            lines.push(t() + "  No vehicle link — waiting for connection")
                                        lines.push(t() + "  Status: " + (window.simArmed ? "ARMED" : "DISARMED") + " | " + window.simFlightMode)
                                        lines.push(t() + "  GPS: " + simLatitude.toFixed(5) + ", " + simLongitude.toFixed(5))
                                        lines.push(t() + "  Bat: " + simBattery.toFixed(1) + "% | Sats: " + simSatellites)
                                        return lines.join("\n")
                                    }
                                    color: "#44bb44"
                                    font.pixelSize: 10; font.family: "monospace"; lineHeight: 1.4
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ===================== Connection Dialog =====================
    ConnectionDialog {
        id: connectionDialog
        parent: Overlay.overlay
        connected: window.vehicleConnected

        onConnectNetwork: function(host, port, protocol) {
            console.log("connectNetwork:", host, port, protocol)
            window.vehicleConnected = true
            window.connectionType = protocol
            window.connectionInfo = host + ":" + port + " (" + protocol.toUpperCase() + ")"
            window.simulationRunning = true
            connectionDialog.close()
        }

        onConnectSerial: function(portName, baud, dataBits, stopBits, parity) {
            console.log("connectSerial:", portName, baud, dataBits, stopBits, parity)
            window.vehicleConnected = true
            window.connectionType = "serial"
            window.connectionInfo = portName + " @" + baud
            window.simulationRunning = true
            connectionDialog.close()
        }

        onDisconnect: {
            console.log("disconnect")
            window.vehicleConnected = false
            window.connectionType = ""
            window.connectionInfo = ""
            window.simulationRunning = false
            window.simArmed = false
            window.simFlightMode = "STANDBY"
        }
    }

    // ===================== Status Bar =====================
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 24; color: "#0d0d1a"

        Row {
            anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
            spacing: 20
            Text {
                text: "📡 " + (vehicleConnected ? connectionType.toUpperCase() + " LINK" : "NO LINK")
                color: vehicleConnected ? "#33cc33" : "#ff4444"
                font.pixelSize: 11; font.family: "monospace"
            }
            Text { text: "🛰 " + simSatellites + " sats"; color: "#888899"; font.pixelSize: 11; font.family: "monospace" }
            Text { text: "⚡ " + simBattery.toFixed(1) + "%"; color: simBattery > 20 ? "#888899" : "#ff4444"; font.pixelSize: 11; font.family: "monospace" }
            Text { text: "📶 " + simSignal.toFixed(0) + " dBm"; color: "#888899"; font.pixelSize: 11; font.family: "monospace" }
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
            text: "Qt6 GCS v0.1"; color: "#444466"; font.pixelSize: 10; font.family: "monospace"
        }
    }

    // ===================== Shortcuts =====================
    Shortcut { sequence: "Space"; onActivated: simulationRunning = !simulationRunning }
    Shortcut { sequence: "A";     onActivated: simArmed = !simArmed }
    Shortcut { sequence: "R";     onActivated: { simFlightMode = "RTL"; simArmed = true } }
    Shortcut { sequence: "L";     onActivated: { simFlightMode = "LAND"; simArmed = true } }
    Shortcut { sequence: "C";     onActivated: connectionDialog.open() }
    Shortcut { sequence: "Escape"; onActivated: connectionDialog.close() }
}
