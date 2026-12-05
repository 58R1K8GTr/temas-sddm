import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState
    property string handwritingFont: "Seagram tfb"
    property string fantasyFont: "Cinzel"
    property string noteTitle: "Diário do Bosque"
    property string noteSubtitle: "Que a luz guie seus passos"
    property real noteRotation: -2.8
    property bool use24h: true
    property string hostName: ""

    property string timeText: ""
    property string weekdayText: ""
    property string dateText: ""

    width: 316
    height: 294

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

        var dias = [
            "Domingo", "Segunda-feira", "Terça-feira",
            "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado"
        ]
        var meses = [
            "janeiro", "fevereiro", "março", "abril", "maio", "junho",
            "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"
        ]
        root.weekdayText = dias[now.getDay()]
        root.dateText = now.getDate() + " de " + meses[now.getMonth()] + " de " + now.getFullYear()
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateClock()
    }

    // Tilted loose parchment sheet container
    Item {
        id: sheetWrapper
        anchors.fill: parent
        anchors.topMargin: 18
        rotation: root.noteRotation

        // Soft paper drop shadow
        Rectangle {
            x: 8
            y: 10
            width: paperSheet.width
            height: paperSheet.height
            radius: 10
            color: "#55000000"
        }

        // Loose notepad paper
        Rectangle {
            id: paperSheet
            width: parent.width
            height: parent.height - 18
            radius: 10
            color: root.themeState.notePaperColor
            border.width: 1
            border.color: root.themeState.notePaperLineColor
            clip: true

            // Perforated notepad top holes
            Row {
                anchors.top: parent.top
                anchors.topMargin: 10
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16

                Repeater {
                    model: 11
                    delegate: Rectangle {
                        width: 7
                        height: 7
                        radius: 3.5
                        color: root.themeState.bgColor
                        opacity: 0.45
                        border.width: 1
                        border.color: root.themeState.notePaperLineColor
                    }
                }
            }

            // Tear perforation line
            Rectangle {
                anchors.top: parent.top
                anchors.topMargin: 24
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: root.themeState.notePaperLineColor
            }

            // Vertical margin rule (classic notebook sheet)
            Rectangle {
                x: 34
                anchors.top: parent.top
                anchors.topMargin: 24
                anchors.bottom: parent.bottom
                width: 1.5
                color: root.themeState.noteAccentInkColor
                opacity: 0.35
            }

            // Horizontal ruled lines
            Column {
                anchors.top: parent.top
                anchors.topMargin: 54
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 27

                Repeater {
                    model: 8
                    delegate: Rectangle {
                        width: parent.width
                        height: 1
                        color: root.themeState.notePaperLineColor
                        opacity: 0.85
                    }
                }
            }

            // Handwritten notepad content
            Column {
                anchors.top: parent.top
                anchors.topMargin: 36
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 44
                anchors.rightMargin: 20
                spacing: 8

                Text {
                    width: parent.width
                    text: root.noteTitle + (root.hostName !== "" ? "  •  " + root.hostName : "")
                    color: root.themeState.noteAccentInkColor
                    font.family: root.fantasyFont
                    font.pixelSize: 11
                    font.letterSpacing: 1.1
                    elide: Text.ElideRight
                }

                // Handwritten time
                Text {
                    width: parent.width
                    text: root.timeText
                    color: root.themeState.noteInkColor
                    font.family: root.handwritingFont
                    font.pixelSize: 56
                    lineHeight: 0.95
                }

                // Handwritten weekday
                Text {
                    width: parent.width
                    text: root.weekdayText + ","
                    color: root.themeState.noteInkColor
                    font.family: root.handwritingFont
                    font.pixelSize: 22
                    elide: Text.ElideRight
                }

                // Handwritten full date
                Text {
                    width: parent.width
                    text: root.dateText
                    color: root.themeState.noteInkColor
                    font.family: root.handwritingFont
                    font.pixelSize: 20
                    elide: Text.ElideRight
                }

                // Little handwritten footnote
                Text {
                    width: parent.width
                    topPadding: 6
                    text: "~ " + root.noteSubtitle + " ~"
                    color: root.themeState.noteAccentInkColor
                    font.family: root.handwritingFont
                    font.pixelSize: 16
                    elide: Text.ElideRight
                    opacity: 0.9
                }
            }

            // Delicate pressed butterfly ink stamp on bottom-right of the note
            Image {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: 16
                anchors.bottomMargin: 14
                width: 30
                height: 26
                source: ColorManager.butterflySvg(root.themeState.noteAccentInkColor)
                fillMode: Image.PreserveAspectFit
                rotation: 12
                opacity: 0.62
                smooth: true
            }
        }

        // Wax seal pinning the loose sheet at the top-right corner (themed per activeTheme)
        Image {
            anchors.top: paperSheet.top
            anchors.right: paperSheet.right
            anchors.topMargin: -14
            anchors.rightMargin: 22
            width: 44
            height: 44
            source: root.themeState.activeTheme === "viridia"
                ? "../assets/ornaments/fern-seal.svg"
                : "../assets/ornaments/wax-seal.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Image {
            anchors.top: paperSheet.top
            anchors.left: paperSheet.left
            anchors.topMargin: -10
            anchors.leftMargin: 12
            width: 34
            height: 34
            source: "../assets/ornaments/blossom.svg"
            fillMode: Image.PreserveAspectFit
            rotation: -18
            smooth: true
        }
    }
}
