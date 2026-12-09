import QtQuick 2.0

Item {
    id: root

    required property var themeState
    property string monoFont: "Roboto Mono"
    property bool use24h: true
    property string hostName: ""
    property int widgetWidth: 390

    property string timeText: ""
    property string dateText: ""

    width: root.widgetWidth
    height: 128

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

        var dias = ["DOM", "SEG", "TER", "QUA", "QUI", "SEX", "SAB"]
        var meses = ["JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"]
        var dayNum = (now.getDate() < 10 ? "0" : "") + now.getDate()
        root.dateText = dias[now.getDay()] + " • " + dayNum + " " + meses[now.getMonth()] + " " + now.getFullYear()
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateClock()
    }

    // Hard cartoon ink shadow
    Rectangle {
        x: 6
        y: 22
        width: shell.width
        height: shell.height
        radius: 14
        color: "#AA090F0A"
    }

    // Retro handheld LCD monitor casing
    Rectangle {
        id: shell
        x: 0
        y: 16
        width: root.width
        height: 112
        radius: 14
        color: root.themeState.surfaceColor
        border.width: 3
        border.color: "#182018"

        // Olive-green monochrome LCD screen inspired by the SPIRITS handheld
        Rectangle {
            anchors.fill: parent
            anchors.margins: 10
            radius: 8
            color: "#89A67B"
            border.width: 2.5
            border.color: "#182018"
            clip: true

            // Subtle LCD pixel scanlines
            Column {
                anchors.fill: parent
                spacing: 3
                opacity: 0.08
                Repeater {
                    model: 24
                    delegate: Rectangle {
                        width: parent.width
                        height: 1
                        color: "#182018"
                    }
                }
            }

            Column {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 4

                // Top status strip: SPIRITS // LOG + pixel battery icon
                Row {
                    width: parent.width
                    height: 16

                    Text {
                        width: parent.width - 34
                        anchors.verticalCenter: parent.verticalCenter
                        text: "SPIRITS" + (root.hostName !== "" ? (" // " + root.hostName.toUpperCase()) : " // MONITOR")
                        color: "#1E2B1E"
                        font.family: root.monoFont
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.4
                        elide: Text.ElideRight
                    }

                    // Pixel battery icon echoing the Game Boy screen
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Rectangle {
                            width: 26
                            height: 12
                            color: "transparent"
                            border.width: 2
                            border.color: "#1E2B1E"

                            Row {
                                anchors.centerIn: parent
                                spacing: 2
                                Rectangle { width: 4; height: 6; color: "#1E2B1E" }
                                Rectangle { width: 4; height: 6; color: "#1E2B1E" }
                                Rectangle { width: 4; height: 6; color: "#1E2B1E" }
                                Rectangle { width: 4; height: 6; color: "#1E2B1E"; opacity: 0.25 }
                            }
                        }

                        Rectangle {
                            width: 3
                            height: 6
                            anchors.verticalCenter: parent.verticalCenter
                            color: "#1E2B1E"
                        }
                    }
                }

                // Digital pixel-mono time
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.timeText
                    color: "#172217"
                    font.family: root.monoFont
                    font.pixelSize: 38
                    font.bold: true
                    font.letterSpacing: 2
                    lineHeight: 0.95
                }

                // Uppercase mono date
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.dateText
                    color: "#223222"
                    font.family: root.monoFont
                    font.pixelSize: 11
                    font.bold: true
                    font.letterSpacing: 1.5
                }
            }
        }
    }

    // Hand-inked moss tuft growing on top-left corner of the casing
    Image {
        x: 14
        y: -4
        width: 78
        height: 28
        source: "../../assets/ornaments/moss-tuft.svg"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
