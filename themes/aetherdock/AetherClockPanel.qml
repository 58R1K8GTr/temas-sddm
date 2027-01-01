import QtQuick 2.15

Item {
    id: root

    property var themeState: null
    property string serifFont: "Cinzel"
    property string uiFont: "Liberation Serif"
    property bool use24h: true
    property string hostName: ""
    property string keyboardLayout: ""
    property bool showKeyboardLayout: true
    property bool animationsEnabled: true

    property date currentDate: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.currentDate = new Date()
    }

    // Hanging pocket-watch barometer frame (864x1152)
    Image {
        id: panelImg
        anchors.fill: parent
        source: "../../assets/imagens_png/aetherdock-clock-barometer-panel.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    // Circular pocket-watch dial area (cx = 0.50, cy = 0.495)
    Item {
        id: dialFace
        readonly property real dialSize: Math.round(panelImg.paintedWidth * 0.45)
        width: dialSize
        height: dialSize
        x: Math.round(panelImg.x + (panelImg.width - panelImg.paintedWidth) / 2 + panelImg.paintedWidth * 0.50 - width / 2)
        y: Math.round(panelImg.y + (panelImg.height - panelImg.paintedHeight) / 2 + panelImg.paintedHeight * 0.495 - height / 2)

        // Subtle vintage Roman numerals around the dial
        Repeater {
            model: [
                { txt: "XII", ang: -90 },
                { txt: "III", ang: 0 },
                { txt: "VI", ang: 90 },
                { txt: "IX", ang: 180 }
            ]
            delegate: Text {
                required property var modelData
                readonly property real rad: modelData.ang * Math.PI / 180.0
                readonly property real r: dialFace.width * 0.38
                x: dialFace.width / 2 + Math.cos(rad) * r - width / 2
                y: dialFace.height / 2 + Math.sin(rad) * r - height / 2
                text: modelData.txt
                color: "#3A2512"
                font.family: root.serifFont
                font.pixelSize: Math.max(10, Math.round(dialFace.width * 0.088))
                font.bold: true
            }
        }

        // Digital vintage readout inside dial
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.63)
            text: root.use24h
                ? Qt.formatDateTime(root.currentDate, "HH:mm")
                : Qt.formatDateTime(root.currentDate, "hh:mm AP")
            color: "#3D2614"
            font.family: root.serifFont
            font.pixelSize: Math.max(11, Math.round(dialFace.width * 0.115))
            font.bold: true
            opacity: 0.85
        }

        // Hour hand
        Rectangle {
            width: Math.max(3, Math.round(dialFace.width * 0.028))
            height: Math.round(dialFace.height * 0.25)
            radius: width / 2
            color: "#2B190B"
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 - height + 4
            transformOrigin: Item.Bottom
            rotation: ((root.currentDate.getHours() % 12) + root.currentDate.getMinutes() / 60.0) * 30.0
            antialiasing: true
        }

        // Minute hand
        Rectangle {
            width: Math.max(2, Math.round(dialFace.width * 0.02))
            height: Math.round(dialFace.height * 0.34)
            radius: width / 2
            color: "#3A2210"
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 - height + 4
            transformOrigin: Item.Bottom
            rotation: (root.currentDate.getMinutes() + root.currentDate.getSeconds() / 60.0) * 6.0
            antialiasing: true
        }

        // Second hand (brass copper)
        Rectangle {
            width: 1.5
            height: Math.round(dialFace.height * 0.39)
            color: "#9E3B18"
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 - height + 8
            transformOrigin: Item.Bottom
            rotation: root.currentDate.getSeconds() * 6.0
            antialiasing: true
            Behavior on rotation {
                enabled: root.animationsEnabled && root.currentDate.getSeconds() !== 0
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }

        // Brass center rivet
        Rectangle {
            anchors.centerIn: parent
            width: Math.max(8, Math.round(dialFace.width * 0.07))
            height: width
            radius: width / 2
            color: "#C49143"
            border.width: 1.5
            border.color: "#3B230F"
        }
    }

    // Hanging brass plaque below pocket-watch (cx = 0.50, cy = 0.865)
    Item {
        id: plaqueArea
        width: Math.round(panelImg.paintedWidth * 0.43)
        height: Math.round(panelImg.paintedHeight * 0.115)
        x: Math.round(panelImg.x + (panelImg.width - panelImg.paintedWidth) / 2 + panelImg.paintedWidth * 0.50 - width / 2)
        y: Math.round(panelImg.y + (panelImg.height - panelImg.paintedHeight) / 2 + panelImg.paintedHeight * 0.865 - height / 2)

        Column {
            anchors.centerIn: parent
            spacing: 2
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(root.currentDate, "ddd, dd MMM yyyy").toUpperCase()
                color: "#281709"
                font.family: root.serifFont
                font.pixelSize: Math.max(9, Math.round(plaqueArea.height * 0.25))
                font.bold: true
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                readonly property string hostPart: root.hostName !== "" ? root.hostName.toUpperCase() : "AETHER-STATION"
                readonly property string kbPart: (root.showKeyboardLayout && root.keyboardLayout !== "") ? ("  ·  " + root.keyboardLayout.toUpperCase()) : ""
                text: hostPart + kbPart
                color: "#4B3017"
                font.family: root.uiFont
                font.pixelSize: Math.max(8, Math.round(plaqueArea.height * 0.19))
                font.bold: true
            }
        }
    }
}
