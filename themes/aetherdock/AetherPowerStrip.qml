import QtQuick 2.15

Item {
    id: root

    property string serifFont: "Cinzel"
    property string selectedSessionName: "Sway"
    property int selectedSessionIndex: 0
    property int sessionCount: 1

    signal suspendRequested()
    signal rebootRequested()
    signal powerOffRequested()
    signal sessionPrevRequested()
    signal sessionNextRequested()

    // Riveted brass & mahogany control strip (2048x512)
    Image {
        id: stripImg
        anchors.fill: parent
        source: "../../assets/imagens_png/aetherdock-power-control-strip.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    readonly property real px: stripImg.x + (stripImg.width - stripImg.paintedWidth) / 2
    readonly property real py: stripImg.y + (stripImg.height - stripImg.paintedHeight) / 2
    readonly property real pw: stripImg.paintedWidth
    readonly property real ph: stripImg.paintedHeight

    // 1. SUSPEND BUTTON (seated cleanly over the strip's brass collar at cx=0.188, cy=0.500)
    Item {
        width: Math.round(root.ph * 0.54)
        height: width
        x: Math.round(root.px + root.pw * 0.188 - width / 2)
        y: Math.round(root.py + root.ph * 0.500 - height / 2)
        scale: suspMouse.pressed ? 0.92 : (suspMouse.containsMouse ? 1.06 : 1.0)
        Behavior on scale { NumberAnimation { duration: 120 } }

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/aetherdock-btn-suspend.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
        MouseArea {
            id: suspMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.suspendRequested()
        }
    }

    // 2. REBOOT BUTTON (cx = 0.390, cy = 0.500)
    Item {
        width: Math.round(root.ph * 0.54)
        height: width
        x: Math.round(root.px + root.pw * 0.390 - width / 2)
        y: Math.round(root.py + root.ph * 0.500 - height / 2)
        scale: rebMouse.pressed ? 0.92 : (rebMouse.containsMouse ? 1.06 : 1.0)
        Behavior on scale { NumberAnimation { duration: 120 } }

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/aetherdock-btn-reboot.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
        MouseArea {
            id: rebMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.rebootRequested()
        }
    }

    // 3. POWEROFF BUTTON (cx = 0.592, cy = 0.500)
    Item {
        width: Math.round(root.ph * 0.54)
        height: width
        x: Math.round(root.px + root.pw * 0.592 - width / 2)
        y: Math.round(root.py + root.ph * 0.500 - height / 2)
        scale: pwrMouse.pressed ? 0.92 : (pwrMouse.containsMouse ? 1.06 : 1.0)
        Behavior on scale { NumberAnimation { duration: 120 } }

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/aetherdock-btn-power.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
        MouseArea {
            id: pwrMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.powerOffRequested()
        }
    }

    // 4. SESSION DIAL KNOB (fitted flush onto the etched brass dial ring at cx=0.819, cy=0.498)
    Item {
        id: dialHolder
        width: Math.round(root.ph * 0.78)
        height: width
        x: Math.round(root.px + root.pw * 0.819 - width / 2)
        y: Math.round(root.py + root.ph * 0.498 - height / 2)

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/aetherdock-session-dial-knob.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
            rotation: -50 + (root.selectedSessionIndex * 32)
            Behavior on rotation { NumberAnimation { duration: 240; easing.type: Easing.OutBack } }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    root.sessionPrevRequested()
                } else {
                    root.sessionNextRequested()
                }
            }
            onWheel: wheel => {
                if (wheel.angleDelta.y > 0) root.sessionPrevRequested()
                else root.sessionNextRequested()
            }
        }
    }

    // Session Name Plate above the dial
    Rectangle {
        anchors.horizontalCenter: dialHolder.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 6
        width: sessText.implicitWidth + 18
        height: 22
        radius: 5
        color: "#22140B"
        border.width: 1
        border.color: "#A4783A"

        Text {
            id: sessText
            anchors.centerIn: parent
            text: "SESSÃO: " + root.selectedSessionName.toUpperCase()
            color: "#F2D79B"
            font.family: root.serifFont
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }
    }
}
