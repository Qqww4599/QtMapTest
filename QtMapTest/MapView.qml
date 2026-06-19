import QtQuick
import QtQuick.Controls

// ============================================================
// Interactive OSM Tile Map for UAV Ground Control Station
// ============================================================
Item {
    id: root

    /* ----- Public Properties ----- */
    property real droneLatitude: 25.0330
    property real droneLongitude: 121.5654
    property real droneAltitude: 150.0
    property real droneGroundSpeed: 12.5
    property real droneHeading: 45
    property alias zoomLevel: mapState.zoom
    property alias centerLatitude: mapState.centerLat
    property alias centerLongitude: mapState.centerLon

    /* ----- Public Functions ----- */
    function centerOnDrone() {
        mapState.centerLat = droneLatitude
        mapState.centerLon = droneLongitude
    }
    function centerOn(lat, lon) {
        mapState.centerLat = lat
        mapState.centerLon = lon
    }

    /* ----- Tile Math Helpers ----- */
    function lonToTileX(lon, z) {
        return (lon + 180) / 360 * Math.pow(2, z)
    }
    function latToTileY(lat, z) {
        var latRad = lat * Math.PI / 180
        return (1 - Math.log(Math.tan(latRad) + 1 / Math.cos(latRad)) / Math.PI) / 2 * Math.pow(2, z)
    }
    function tileUrl(tx, ty, z) {
        var subdomains = ["a", "b", "c"]
        var s = subdomains[(tx + ty) % 3]
        return "https://" + s + ".tile.openstreetmap.org/" + z + "/" + tx + "/" + ty + ".png"
    }

    /* ----- Internal State ----- */
    QtObject {
        id: mapState
        property real centerLat: droneLatitude
        property real centerLon: droneLongitude
        property int zoom: 15
        property real tileSize: 256
        property int tilesAround: 2 // tiles rendered in each direction (2 → 5×5 grid)

        // Center in tile coords
        property real ctX: lonToTileX(centerLon, zoom)
        property real ctY: latToTileY(centerLat, zoom)
        property int baseTileX: Math.floor(ctX)
        property int baseTileY: Math.floor(ctY)
        property real fracX: ctX - baseTileX
        property real fracY: ctY - baseTileY

        // Drone in tile coords
        property real dTileX: lonToTileX(droneLongitude, zoom)
        property real dTileY: latToTileY(droneLatitude, zoom)
    }

    /* ----- Background ----- */
    Rectangle { anchors.fill: parent; color: "#1a1a2e" }

    /* ----- Tile Grid ----- */
    Item {
        id: tileContainer
        x: root.width  / 2 - mapState.fracX * mapState.tileSize
        y: root.height / 2 - mapState.fracY * mapState.tileSize

        Repeater {
            model: (mapState.tilesAround * 2 + 1) * (mapState.tilesAround * 2 + 1)

            Item {
                property int gx: index % (mapState.tilesAround * 2 + 1) - mapState.tilesAround
                property int gy: Math.floor(index / (mapState.tilesAround * 2 + 1)) - mapState.tilesAround
                property int tileX: mapState.baseTileX + gx
                property int tileY: mapState.baseTileY + gy
                property bool valid: tileX >= 0 && tileY >= 0 && tileX < Math.pow(2, mapState.zoom)

                x: gx * mapState.tileSize
                y: gy * mapState.tileSize
                width: mapState.tileSize
                height: mapState.tileSize

                // Tile image from OSM
                Image {
                    anchors.fill: parent
                    source: valid ? tileUrl(tileX, tileY, mapState.zoom) : ""
                    sourceSize.width: mapState.tileSize
                    sourceSize.height: mapState.tileSize
                    asynchronous: true
                    cache: true
                    fillMode: Image.Stretch

                    // Loading state
                    Rectangle {
                        anchors.fill: parent
                        color: "#f4f4f0"
                        visible: parent.status === Image.Loading
                                 || parent.status === Image.Null
                        border.color: "#ddd"
                        border.width: 1
                    }

                    // Error placeholder
                    Rectangle {
                        anchors.fill: parent
                        color: "#e0e0e0"
                        visible: parent.status === Image.Error
                        border.color: "#ccc"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "⚠"
                            font.pixelSize: 22
                            color: "#999"
                        }
                    }
                }
            }
        }
    }

    /* ----- Drone Marker (position relative to root) ----- */
    Item {
        id: droneMarker
        // Formula: tile offset in root coords = tileContainer origin
        //          + tile offset within container
        x: tileContainer.x + (mapState.dTileX - mapState.baseTileX) * mapState.tileSize
        y: tileContainer.y + (mapState.dTileY - mapState.baseTileY) * mapState.tileSize
        width: 40
        height: 40

        // Outer glow ring
        Rectangle {
            anchors.centerIn: parent
            width: 48; height: 48; radius: 24
            color: "transparent"
            border.color: Qt.rgba(0.2, 0.8, 1.0, 0.3)
            border.width: 2
        }

        // Drone icon (hexagon, rotated by heading)
        Canvas {
            anchors.fill: parent
            rotation: droneHeading
            antialiasing: true

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                var cx = width/2, cy = height/2, r = 16

                // Glow
                ctx.beginPath()
                ctx.arc(cx, cy, r+4, 0, Math.PI*2)
                ctx.fillStyle = Qt.rgba(0.2, 0.8, 1.0, 0.15)
                ctx.fill()

                // Hexagon
                ctx.beginPath()
                for (var i = 0; i < 6; i++) {
                    var a = i * Math.PI/3 - Math.PI/2
                    var px = cx + r * Math.cos(a)
                    var py = cy + r * Math.sin(a)
                    if (i === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.closePath()
                ctx.fillStyle = "#00bfff"
                ctx.fill()
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.5
                ctx.stroke()

                // Center dot
                ctx.beginPath()
                ctx.arc(cx, cy, 3, 0, Math.PI*2)
                ctx.fillStyle = "#ffffff"
                ctx.fill()
            }
        }

        // Heading line (points upward from drone)
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: -40; width: 2; height: 30
            color: "#00bfff"; opacity: 0.7
        }

        // Pulse animation
        SequentialAnimation on scale {
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 1.15; duration: 800; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.15; to: 1.0; duration: 800; easing.type: Easing.InOutSine }
        }
    }

    /* ----- Mouse Interaction (Pan & Zoom) ----- */
    property real dragStartX: 0
    property real dragStartY: 0
    property real dragCenterLat: 0
    property real dragCenterLon: 0

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.OpenHandCursor
        acceptedButtons: Qt.LeftButton

        onPressed: function(mouse) {
            cursorShape = Qt.ClosedHandCursor
            root.dragStartX = mouse.x
            root.dragStartY = mouse.y
            root.dragCenterLat = mapState.centerLat
            root.dragCenterLon = mapState.centerLon
        }

        onPositionChanged: function(mouse) {
            if (!pressed) return
            var dx = mouse.x - root.dragStartX
            var dy = mouse.y - root.dragStartY
            var n = Math.pow(2, mapState.zoom)
            var lonDelta = -dx * 360 / (n * mapState.tileSize)
            var latRad = root.dragCenterLat * Math.PI / 180
            var latDelta = dy * 360 / (n * mapState.tileSize * Math.PI) * Math.cos(latRad)
            mapState.centerLon = root.dragCenterLon + lonDelta
            mapState.centerLat = Math.max(-85, Math.min(85, root.dragCenterLat + latDelta))
        }

        onReleased: { cursorShape = Qt.OpenHandCursor }

        onWheel: function(wheel) {
            var oldZoom = mapState.zoom
            var mx = wheel.x, my = wheel.y
            var n = Math.pow(2, oldZoom)
            var ts = mapState.tileSize
            var cX = (mapState.centerLon + 180) / 360 * n
            var latRad = mapState.centerLat * Math.PI / 180
            var cY = (1 - Math.log(Math.tan(latRad) + 1 / Math.cos(latRad)) / Math.PI) / 2 * n
            var hw = root.width/2, hh = root.height/2
            var mouseTileX = cX + (mx - hw) / ts
            var mouseTileY = cY + (my - hh) / ts

            if (wheel.angleDelta.y > 0) mapState.zoom = Math.min(19, oldZoom + 1)
            else mapState.zoom = Math.max(1, oldZoom - 1)

            var n2 = Math.pow(2, mapState.zoom)
            var newLon = mouseTileX / n2 * 360 - 180
            var newLatRad = Math.atan(Math.sinh(Math.PI * (1 - 2 * mouseTileY / n2)))
            mapState.centerLat = Math.max(-85, Math.min(85, newLatRad * 180 / Math.PI))
            mapState.centerLon = newLon
        }
    }

    /* ----- Zoom Controls (right-bottom) ----- */
    Column {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 16
        spacing: 4
        RoundButton { width: 36; height: 36; text: "+";  font.pixelSize: 20; font.bold: true; highlighted: true; onClicked: if (mapState.zoom < 19) { mapState.zoom++ } }
        RoundButton { width: 36; height: 36; text: "−";  font.pixelSize: 20; font.bold: true; highlighted: true; onClicked: if (mapState.zoom > 1)  { mapState.zoom-- } }
        RoundButton { width: 36; height: 36; text: "⟲";  font.pixelSize: 16; highlighted: true;  onClicked: centerOnDrone() }
    }

    /* ----- Zoom Level Indicator ----- */
    Rectangle {
        anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 16
        width: zoomLabel.width + 20; height: 28; radius: 4
        color: Qt.rgba(0, 0, 0, 0.6)
        Text {
            id: zoomLabel; anchors.centerIn: parent
            text: "Zoom: " + mapState.zoom
            color: "#cccccc"; font.pixelSize: 12; font.family: "monospace"
        }
    }

    /* ----- Coordinate Display ----- */
    Rectangle {
        anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.bottomMargin: 48; anchors.leftMargin: 16
        width: coordLabel.width + 20; height: 28; radius: 4
        color: Qt.rgba(0, 0, 0, 0.6)
        Text {
            id: coordLabel; anchors.centerIn: parent
            text: centerLatitude.toFixed(4) + "°N, " + centerLongitude.toFixed(4) + "°E"
            color: "#cccccc"; font.pixelSize: 11; font.family: "monospace"
        }
    }

    /* ----- Center Crosshair ----- */
    Rectangle { x: root.width/2-1; y: root.height/2-12; width: 2; height: 24; color: Qt.rgba(1,1,1,0.15); z: 1 }
    Rectangle { x: root.width/2-12; y: root.height/2-1;  width: 24; height: 2;  color: Qt.rgba(1,1,1,0.15); z: 1 }
}
