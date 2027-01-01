import QtQuick 2.0
import "../../components"
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState
    property string gothicFont: "NocturnaGothic"
    property string serifFont: "Cinzel"
    property string bodyFont: "Liberation Serif"
    property bool use24h: true
    property string selectedSessionName: "Sessão padrão"
    property int selectedSessionIndex: 0
    property int sessionCount: 0
    property bool allowEmptyPassword: false
    property bool clearPasswordOnError: true

    // Live system status injected from NocturnaTheme
    property string batteryText: "Energia AC"
    property bool hasBattery: false
    property int batteryPercent: -1
    property bool batteryCharging: false
    property bool capsLockActive: false
    readonly property string keyboardLayoutName: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts
        && keyboard.layouts.length > 0 && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
        ? keyboard.layouts[keyboard.currentLayout].shortName
        : "Padrão"

    MountedDevices {
        id: mountedDevices
    }

    // Always display login username, never full name
    property int selectedUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property string selectedUser: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userName
        : ((typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : "")

    property bool showPassword: false
    property bool loggingIn: false
    property bool hasError: false
    property string statusMessage: ""
    property color statusColor: root.themeState.errorColor

    property string timeText: ""
    property string weekdayText: ""
    property string dateText: ""

    readonly property bool hasCapsLock: (typeof keyboard !== "undefined" && keyboard && keyboard.capsLock) || root.capsLockActive

    signal loginSubmitted(string username, string password)
    signal sessionPrevRequested()
    signal sessionNextRequested()

    // Preserves the exact 1344x756 (16:9) ratio of nocturna-login-frame.png
    width: 1120
    height: Math.round(width * (756 / 1344))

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

        var dias = ["Domingo", "Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado"]
        var meses = ["Jan", "Fev", "Mar", "Abr", "Mai", "Jun", "Jul", "Ago", "Set", "Out", "Nov", "Dez"]
        root.weekdayText = dias[now.getDay()]
        root.dateText = now.getDate() + " " + meses[now.getMonth()]
    }

    function focusPassword() {
        passwordInput.forceActiveFocus()
    }

    function prevUser() {
        if (userRepeater.count <= 1) {
            return
        }
        root.selectedUserIndex = (root.selectedUserIndex - 1 + userRepeater.count) % userRepeater.count
        root.clearStatus()
    }

    function nextUser() {
        if (userRepeater.count <= 1) {
            return
        }
        root.selectedUserIndex = (root.selectedUserIndex + 1) % userRepeater.count
        root.clearStatus()
    }

    function clearStatus() {
        root.hasError = false
        root.statusMessage = ""
    }

    function handleLoginFailed(msg) {
        root.loggingIn = false
        root.hasError = true
        root.statusColor = root.themeState.errorColor
        root.statusMessage = msg || "Chave recusada pela catedral."
        if (root.clearPasswordOnError) {
            passwordInput.text = ""
        }
        passwordInput.forceActiveFocus()
    }

    function handleLoginSucceeded() {
        root.loggingIn = false
        root.hasError = false
        root.statusColor = root.themeState.successColor
        root.statusMessage = "Portões da catedral abertos..."
    }

    function submitLogin() {
        var user = root.selectedUser
        var pass = passwordInput.text
        if (user === "") {
            root.hasError = true
            root.statusColor = root.themeState.errorColor
            root.statusMessage = "Nenhum usuário selecionado."
            return
        }
        if (!root.allowEmptyPassword && pass.length === 0) {
            root.hasError = true
            root.statusColor = root.themeState.warningColor
            root.statusMessage = "Insira sua palavra-chave."
            passwordInput.forceActiveFocus()
            return
        }
        root.clearStatus()
        root.loggingIn = true
        root.loginSubmitted(user, pass)
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.updateClock()
    }

    Repeater {
        id: userRepeater
        model: typeof userModel !== "undefined" ? userModel : null
        delegate: Item {
            property string userName: name || ""
        }
    }

    // User's painted Gothic cathedral triptych frame
    Image {
        anchors.fill: parent
        source: "../../assets/imagens_png/nocturna-login-frame.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    // =========================================================================
    // LEFT ARCH — TOP SLOT: DATA & HORA
    // =========================================================================
    Column {
        x: root.width * 0.14
        y: root.height * 0.60
        width: root.width * 0.145
        spacing: 2

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.timeText
            color: root.themeState.textColor
            font.family: root.gothicFont
            font.pixelSize: Math.max(18, Math.round(root.height * 0.056))
            lineHeight: 0.9
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.weekdayText + ", " + root.dateText
            color: root.themeState.accentColor
            font.family: root.serifFont
            font.pixelSize: Math.max(9, Math.round(root.height * 0.019))
            elide: Text.ElideRight
        }
    }

    // =========================================================================
    // LEFT ARCH — BOTTOM SLOT: BATERIA OR KEYBOARD LAYOUT
    // =========================================================================
    Column {
        x: root.width * 0.14
        y: root.height * 0.782
        width: root.width * 0.145
        spacing: 3

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.hasBattery ? "BATERIA" : "TECLADO"
            color: root.themeState.accentColor
            font.family: root.serifFont
            font.pixelSize: Math.max(9, Math.round(root.height * 0.018))
            font.weight: Font.DemiBold
            font.letterSpacing: 1.1
        }

        Text {
            width: parent.width
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            text: root.hasBattery ? root.batteryText : root.keyboardLayoutName
            color: root.hasBattery && root.batteryPercent <= 20 && !root.batteryCharging
                ? root.themeState.errorColor
                : root.themeState.textColor
            font.family: root.bodyFont
            font.pixelSize: Math.max(9, Math.round(root.height * 0.020))
            elide: Text.ElideRight
        }
    }

    // =========================================================================
    // CENTER ARCH — LOGIN USERNAME, PASSWORD (PNG), LOGIN BUTTON (PNG)
    // =========================================================================
    Column {
        x: root.width * 0.355
        y: root.height * 0.455
        width: root.width * 0.29
        spacing: Math.round(root.height * 0.022)

        // Login username + stylized Gothic diamond arrows to switch users
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            // Stylized Gothic left arrow
            Item {
                width: 22
                height: 22
                anchors.verticalCenter: parent.verticalCenter
                enabled: userRepeater.count > 1
                opacity: enabled ? (prevUMouse.containsMouse ? 1.0 : 0.85) : 0.30

                Canvas {
                    anchors.fill: parent
                    antialiasing: true
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = "#9EB8FF"
                        ctx.fillStyle = "rgba(158, 184, 255, 0.24)"
                        ctx.lineWidth = 1.4
                        ctx.beginPath()
                        ctx.moveTo(15, 3)
                        ctx.lineTo(5, 11)
                        ctx.lineTo(15, 19)
                        ctx.lineTo(11, 11)
                        ctx.closePath()
                        ctx.fill()
                        ctx.stroke()
                    }
                }

                MouseArea {
                    id: prevUMouse
                    anchors.fill: parent
                    enabled: parent.enabled
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.prevUser()
                        root.focusPassword()
                    }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.selectedUser || "viajante"
                color: root.themeState.textColor
                font.family: root.gothicFont
                font.pixelSize: Math.max(20, Math.round(root.height * 0.054))
            }

            // Stylized Gothic right arrow
            Item {
                width: 22
                height: 22
                anchors.verticalCenter: parent.verticalCenter
                enabled: userRepeater.count > 1
                opacity: enabled ? (nextUMouse.containsMouse ? 1.0 : 0.85) : 0.30

                Canvas {
                    anchors.fill: parent
                    antialiasing: true
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = "#9EB8FF"
                        ctx.fillStyle = "rgba(158, 184, 255, 0.24)"
                        ctx.lineWidth = 1.4
                        ctx.beginPath()
                        ctx.moveTo(7, 3)
                        ctx.lineTo(17, 11)
                        ctx.lineTo(7, 19)
                        ctx.lineTo(11, 11)
                        ctx.closePath()
                        ctx.fill()
                        ctx.stroke()
                    }
                }

                MouseArea {
                    id: nextUMouse
                    anchors.fill: parent
                    enabled: parent.enabled
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.nextUser()
                        root.focusPassword()
                    }
                }
            }
        }

        // Password input using user's nocturna-password-input.png
        Item {
            width: parent.width
            height: Math.round(width / 3.8)

            Image {
                anchors.fill: parent
                source: "../../assets/imagens_png/nocturna-password-input.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Item {
                x: parent.width * 0.09
                y: parent.height * 0.24
                width: parent.width * 0.82
                height: parent.height * 0.52

                TextInput {
                    id: passwordInput
                    anchors.left: parent.left
                    anchors.right: toggleVisText.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6

                    color: root.themeState.textColor
                    selectionColor: root.themeState.accentColor
                    selectedTextColor: root.themeState.accentTextColor
                    font.family: root.bodyFont
                    font.pixelSize: Math.max(13, Math.round(root.height * 0.026))
                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "◆"
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    enabled: !root.loggingIn

                    onTextChanged: {
                        if (root.hasError && text.length > 0) {
                            root.clearStatus()
                        }
                    }

                    Keys.onReturnPressed: root.submitLogin()
                    Keys.onEnterPressed: root.submitLogin()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Palavra-chave..."
                        color: "#99A6B1D1"
                        font.family: root.bodyFont
                        font.pixelSize: Math.max(12, Math.round(root.height * 0.024))
                        font.italic: true
                        visible: passwordInput.text.length === 0
                    }
                }

                Text {
                    id: toggleVisText
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.showPassword ? "Ocultar" : "Ver"
                    color: (root.showPassword || visMouse.containsMouse) ? root.themeState.accentColor : root.themeState.subtextColor
                    font.family: root.serifFont
                    font.pixelSize: Math.max(10, Math.round(root.height * 0.019))
                    font.weight: Font.Medium

                    MouseArea {
                        id: visMouse
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.showPassword = !root.showPassword
                            passwordInput.forceActiveFocus()
                        }
                    }
                }
            }
        }

        // Login button using user's nocturna-login-button.png
        Item {
            width: parent.width * 0.90
            height: Math.round(width / 3.0)
            anchors.horizontalCenter: parent.horizontalCenter
            opacity: root.loggingIn ? 0.72 : (loginMouse.pressed ? 0.86 : 1.0)
            scale: loginMouse.containsMouse && !loginMouse.pressed ? 1.02 : 1.0

            Image {
                anchors.fill: parent
                source: "../../assets/imagens_png/nocturna-login-button.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Text {
                anchors.centerIn: parent
                text: root.loggingIn ? "Abrindo..." : "Entrar"
                color: loginMouse.containsMouse ? "#FFFFFF" : root.themeState.textColor
                font.family: root.gothicFont
                font.pixelSize: Math.max(17, Math.round(root.height * 0.042))
                font.letterSpacing: 1.5
            }

            MouseArea {
                id: loginMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                enabled: !root.loggingIn
                onClicked: root.submitLogin()
            }
        }

        Text {
            visible: root.statusMessage !== ""
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.statusMessage
            color: root.statusColor
            font.family: root.bodyFont
            font.pixelSize: Math.max(11, Math.round(root.height * 0.022))
            font.weight: Font.Medium
        }
    }

    // =========================================================================
    // RIGHT ARCH — TOP SLOT: SESSÃO (with stylized Gothic arrows)
    // =========================================================================
    Column {
        x: root.width * 0.70
        y: root.height * 0.525
        width: root.width * 0.145
        spacing: 4

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: "SESSÃO"
            color: root.themeState.accentColor
            font.family: root.serifFont
            font.pixelSize: Math.max(9, Math.round(root.height * 0.017))
            font.letterSpacing: 1.1
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            // Stylized Gothic left arrow (session)
            Item {
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                enabled: root.sessionCount > 1
                opacity: enabled ? (prevSesMouse.containsMouse ? 1.0 : 0.85) : 0.30

                Canvas {
                    anchors.fill: parent
                    antialiasing: true
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = "#9EB8FF"
                        ctx.fillStyle = "rgba(158, 184, 255, 0.24)"
                        ctx.lineWidth = 1.3
                        ctx.beginPath()
                        ctx.moveTo(13, 3)
                        ctx.lineTo(4, 9)
                        ctx.lineTo(13, 15)
                        ctx.lineTo(9.5, 9)
                        ctx.closePath()
                        ctx.fill()
                        ctx.stroke()
                    }
                }

                MouseArea {
                    id: prevSesMouse
                    anchors.fill: parent
                    enabled: parent.enabled
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.sessionPrevRequested()
                        root.focusPassword()
                    }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, root.width * 0.095)
                text: root.selectedSessionName
                color: root.themeState.textColor
                font.family: root.bodyFont
                font.pixelSize: Math.max(10, Math.round(root.height * 0.020))
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }

            // Stylized Gothic right arrow (session)
            Item {
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                enabled: root.sessionCount > 1
                opacity: enabled ? (nextSesMouse.containsMouse ? 1.0 : 0.85) : 0.30

                Canvas {
                    anchors.fill: parent
                    antialiasing: true
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = "#9EB8FF"
                        ctx.fillStyle = "rgba(158, 184, 255, 0.24)"
                        ctx.lineWidth = 1.3
                        ctx.beginPath()
                        ctx.moveTo(5, 3)
                        ctx.lineTo(14, 9)
                        ctx.lineTo(5, 15)
                        ctx.lineTo(8.5, 9)
                        ctx.closePath()
                        ctx.fill()
                        ctx.stroke()
                    }
                }

                MouseArea {
                    id: nextSesMouse
                    anchors.fill: parent
                    enabled: parent.enabled
                    hoverEnabled: true
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.sessionNextRequested()
                        root.focusPassword()
                    }
                }
            }
        }
    }

    // =========================================================================
    // RIGHT ARCH — MIDDLE SLOT: USER-MOUNTED STORAGE
    // =========================================================================
    Column {
        x: root.width * 0.70
        y: root.height * 0.672
        width: root.width * 0.145
        spacing: 2

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: "MONTAGENS"
            color: root.themeState.accentColor
            font.family: root.serifFont
            font.pixelSize: Math.max(9, Math.round(root.height * 0.017))
            font.letterSpacing: 1.1
        }

        Repeater {
            model: mountedDevices.paths.slice(0, 3)
            delegate: Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: root.themeState.textColor
                font.family: root.bodyFont
                font.pixelSize: Math.max(8, Math.round(root.height * 0.016))
                elide: Text.ElideMiddle
            }
        }

        Text {
            visible: mountedDevices.readable && mountedDevices.paths.length === 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Nenhum volume externo"
            color: root.themeState.subtextColor
            font.family: root.bodyFont
            font.pixelSize: Math.max(8, Math.round(root.height * 0.016))
            elide: Text.ElideRight
        }
    }

    // =========================================================================
    // RIGHT ARCH — BOTTOM SLOT: CAPS LOCK
    // =========================================================================
    Column {
        x: root.width * 0.70
        y: root.height * 0.802
        width: root.width * 0.145
        spacing: 1

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: "CAPS LOCK"
            color: root.themeState.accentColor
            font.family: root.serifFont
            font.pixelSize: Math.max(8, Math.round(root.height * 0.016))
            font.letterSpacing: 1.0
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.hasCapsLock ? "Ativado" : "Desativado"
            color: root.hasCapsLock ? root.themeState.warningColor : root.themeState.subtextColor
            font.family: root.bodyFont
            font.pixelSize: Math.max(9, Math.round(root.height * 0.019))
            font.weight: root.hasCapsLock ? Font.Bold : Font.Normal
        }
    }
}
