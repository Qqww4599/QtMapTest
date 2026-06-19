import QtQuick
import QtQuick.Controls

// ============================================================
// Telemetry Data Panel for UAV Ground Control Station
// ============================================================
Rectangle {
    id: root
    color: "#1e1e36"
    radius: 8

    /* ----- Public Properties ----- */
    property real altitude: 150.0
    property real groundSpeed: 12.5
    property real verticalSpeed: 0.0
    property real heading: 45
    property int satelliteCount: 12
    property real batteryPercent: 85.0
    property real batteryVoltage: 22.4
    property real signalStrength: -75
    property bool isArmed: false
    property string flightMode: "AUTO"
    property real roll: 0.5
    property real pitch: -2.1
    property real yaw: 45.0

    Column {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 6

        // ----- Section: Status Header -----
        Rectangle {
            width: parent.width
            height: 36
            radius: 6
            color: root.isArmed ? Qt.rgba(0.8, 0.2, 0.2, 0.3) : Qt.rgba(0.2, 0.8, 0.2, 0.2)
            border.color: root.isArmed ? "#cc3333" : "#33cc33"
            border.width: 1

            Row {
                anchors.centerIn: parent
                spacing: 10
                Rectangle {
                    width: 10; height: 10; radius: 5
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.isArmed ? "#ff4444" : "#44ff44"
                }
                Text {
                    text: root.isArmed ? "ARMED" : "DISARMED"
                    color: "#ffffff"
                    font.bold: true
                    font.pixelSize: 14
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: "|  " + root.flightMode
                    color: "#aaaaaa"
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Item { width: 1; height: 4 }  // spacer

        // ----- Section Title -----
        Text { text: "TELEMETRY"; color: "#666688"; font.pixelSize: 10; font.bold: true; font.family: "monospace" }

        // ----- Data Grid -----
        Grid {
            columns: 2
            columnSpacing: 12
            rowSpacing: 6
            width: parent.width

            // Each row: label + value
            TelemetryRow { label: "Altitude";      value: root.altitude.toFixed(1) + " m";     icon: "↕" }
            TelemetryRow { label: "Ground Speed";  value: root.groundSpeed.toFixed(1) + " m/s"; icon: "▶" }
            TelemetryRow { label: "Vert Speed";    value: root.verticalSpeed.toFixed(1) + " m/s"; icon: "↑" }
            TelemetryRow { label: "Heading";       value: root.heading.toFixed(1) + "°";       icon: "⟹" }
            TelemetryRow { label: "GPS Sats";      value: root.satelliteCount;                 icon: "🛰" }
            TelemetryRow { label: "Battery";       value: root.batteryPercent.toFixed(1) + "%"; icon: "⚡" }
            TelemetryRow { label: "Voltage";       value: root.batteryVoltage.toFixed(1) + "V"; icon: "🔋" }
            TelemetryRow { label: "Signal";        value: root.signalStrength.toFixed(1) + " dBm"; icon: "📡" }
        }

        Item { width: 1; height: 4 }  // spacer

        // ----- Section: Attitude -----
        Text { text: "ATTITUDE"; color: "#666688"; font.pixelSize: 10; font.bold: true; font.family: "monospace" }

        Grid {
            columns: 2
            columnSpacing: 12
            rowSpacing: 6
            width: parent.width

            TelemetryRow { label: "Roll";  value: root.roll.toFixed(1) + "°";  icon: "◄" }
            TelemetryRow { label: "Pitch"; value: root.pitch.toFixed(1) + "°";  icon: "▼" }
            TelemetryRow { label: "Yaw";   value: root.yaw.toFixed(1) + "°";   icon: "⟳" }
        }

        Item { width: 1; height: 8 }  // spacer

        // ----- Battery Bar -----
        Rectangle {
            width: parent.width
            height: 18
            radius: 4
            color: Qt.rgba(0, 0, 0, 0.3)
            border.color: "#3a3a5c"
            border.width: 1

            Rectangle {
                width: parent.width * Math.min(root.batteryPercent / 100, 1)
                height: parent.height
                radius: 3
                color: root.batteryPercent > 40 ? "#33cc33" : (root.batteryPercent > 20 ? "#ffaa00" : "#ff4444")
            }
            Text {
                anchors.centerIn: parent
                text: "BATTERY: " + root.batteryPercent.toFixed(1) + "%"
                color: "#ffffff"
                font.pixelSize: 10
                font.bold: true
            }
        }

        // ----- Signal Strength Bar -----
        Rectangle {
            width: parent.width
            height: 12
            radius: 4
            color: Qt.rgba(0, 0, 0, 0.3)
            border.color: "#3a3a5c"
            border.width: 1

            Rectangle {
                width: parent.width * Math.min(Math.max((root.signalStrength + 100) / 50, 0), 1)
                height: parent.height
                radius: 3
                color: root.signalStrength > -60 ? "#33cc33" : (root.signalStrength > -80 ? "#ffaa00" : "#ff4444")
            }
            Text {
                anchors.centerIn: parent
                text: "SIGNAL: " + root.signalStrength.toFixed(0) + " dBm"
                color: "#ffffff"
                font.pixelSize: 9
                font.bold: true
            }
        }
    }

    // ============================================================
    // Telemetry Row Component (in-line)
    // ============================================================
    component TelemetryRow : Item {
        property string label: ""
        property string value: ""
        property string icon: ""

        width: (parent.width - 12) / 2
        height: 20

        Text {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            text: parent.icon + " " + parent.label
            color: "#888899"
            font.pixelSize: 11
            font.family: "monospace"
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: parent.value
            color: "#e0e0ff"
            font.pixelSize: 11
            font.family: "monospace"
            font.bold: true
        }
    }
}
