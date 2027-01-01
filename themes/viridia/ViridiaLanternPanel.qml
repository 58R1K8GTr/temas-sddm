import QtQuick 2.0

Item {
    id: root

    required property var themeState
    property string monoFont: "Roboto Mono"
    property string uiFont: "Adwaita Sans"
    property bool use24h: true
    property string hostName: ""
    property bool showKeyboardLayout: true
    property bool capsLockActive: false

    signal focusPasswordRequested()

    property string timeText: ""
    property string dateText: ""

    function updateClock() {
        var now = new Date()
        var hours = now.getHours()
        var minutes = now.getMinutes()
        var minStr = (minutes < 10 ? "0" : "") + minutes

        if (root.use24h) {
            var hStr = (hours < 10 ? "0" : "") + hours
            root.timeText = hStr + ":" + minStr
        } else {
            var suffix = hours >= 12 ? "PM" : "AM"
            var h12 = hours % 12
            if (h12 === 0) {
                h12 = 12
            }
            root.timeText = h12 + ":" + minStr + " " + suffix
        }

        var dias = ["Domingo", "Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado"]
        var meses = ["Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez"]
        var dayNum = (now.getDate() < 10 ? "0" : "") + now.getDate()
        root.dateText = dias[now.getDay()] + ", " + dayNum + " " + meses[now.getMonth()]
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateClock()
    }

    // Exact 960:1029 aspect ratio of viridia-right-top-lantern-panel.png
    Image {
        id: lanternBg
        anchors.fill: parent
        source: "../../assets/imagens_png/viridia-right-top-lantern-panel.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    // Clock & Date centered inside the glowing round lantern glass
    Column {
        x: Math.round(root.width * 0.38)
        y: Math.round(root.height * 0.37)
        width: Math.round(root.width * 0.43)
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "DATA & HORA"
            color: "#E8F4E1"
            font.family: root.uiFont
            font.pixelSize: Math.max(10, Math.round(root.width * 0.029))
            font.bold: true
            font.letterSpacing: 1.2
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.timeText
            color: "#FFFFFF"
            font.family: root.uiFont
            font.pixelSize: Math.max(28, Math.round(root.width * 0.102))
            font.bold: true
            lineHeight: 0.92
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.dateText
            color: "#E5F2DD"
            font.family: root.uiFont
            font.pixelSize: Math.max(10, Math.round(root.width * 0.031))
            elide: Text.ElideRight
        }
    }

    // Relevant login info inside the hanging plaque below the lantern (replaces fake notifications)
    Column {
        x: Math.round(root.width * 0.49)
        y: Math.round(root.height * 0.77)
        width: Math.round(root.width * 0.38)
        spacing: 4

        Text {
            width: parent.width
            text: root.hostName !== "" ? ("HOST • " + root.hostName.toUpperCase()) : "AMBIENTE • LINUX"
            color: "#EAF3E5"
            font.family: root.monoFont
            font.pixelSize: Math.max(10, Math.round(root.width * 0.027))
            font.bold: true
            elide: Text.ElideRight
        }

        Text {
            visible: typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 0
            width: parent.width
            text: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
                ? ("TECLADO • " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() + (keyboard.layouts.length > 1 ? " (TROCAR)" : ""))
                : "TECLADO • PADRÃO"
            color: keyArea.containsMouse ? "#98D48B" : "#D5E5CE"
            font.family: root.monoFont
            font.pixelSize: Math.max(9, Math.round(root.width * 0.025))
            elide: Text.ElideRight

            MouseArea {
                id: keyArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 1) ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 1) {
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
                    }
                    root.focusPasswordRequested()
                }
            }
        }

        Text {
            width: parent.width
            property bool capsOn: (typeof keyboard !== "undefined" && keyboard && keyboard.capsLock) || root.capsLockActive
            text: capsOn ? "CAPS LOCK • ATIVADO" : "CAPS LOCK • INATIVO"
            color: capsOn ? "#F0C674" : "#BBD0B4"
            font.family: root.monoFont
            font.pixelSize: Math.max(9, Math.round(root.width * 0.025))
            font.bold: capsOn
            elide: Text.ElideRight
        }
    }
}
