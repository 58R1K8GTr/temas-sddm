import QtQuick 2.0
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState
    property string gothicFont: "NocturnaGothic"
    property string serifFont: "Cinzel"
    property bool use24h: true
    property string hostName: ""
    property int panelWidth: 320

    property string timeText: ""
    property string dateText: ""

    width: root.panelWidth
    height: 186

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
        var meses = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"]
        root.dateText = dias[now.getDay()] + ", " + now.getDate() + " de " + meses[now.getMonth()]
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateClock()
    }

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 20
        radius: 10
        color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.88)
        border.width: 2
        border.color: root.themeState.borderColor
        clip: true

        // User's rose window tracery subtle backdrop
        TintedOrnament {
            anchors.centerIn: parent
            width: 146
            height: 146
            source: "../../assets/ornaments/nocturna-window-circle.svg"
            tintColor: root.themeState.accentColor
            opacity: 0.16
        }

        // Bottom edge Gothic ornament inside clock panel
        TintedOrnament {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            anchors.horizontalCenter: parent.horizontalCenter
            width: 180
            height: 36
            source: "../../assets/ornaments/nocturna-login-top-or-bottom-separator.svg"
            tintColor: root.themeState.accentColor
            opacity: 0.65
        }

        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -4
            spacing: 4

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.timeText
                color: root.themeState.textColor
                font.family: root.gothicFont
                font.pixelSize: 48
                lineHeight: 0.95
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.dateText
                color: root.themeState.accentColor
                font.family: root.serifFont
                font.pixelSize: 15
                font.letterSpacing: 0.6
            }

            Text {
                visible: root.hostName !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                text: "◆  " + root.hostName.toUpperCase() + "  ◆"
                color: root.themeState.subtextColor
                font.family: root.serifFont
                font.pixelSize: 12
                font.letterSpacing: 1.5
            }
        }
    }

    // User's carved header ornament crowning the clock shrine
    TintedOrnament {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: 180
        height: 52
        source: "../../assets/ornaments/nocturna-login-header-separator.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.92
    }
}
