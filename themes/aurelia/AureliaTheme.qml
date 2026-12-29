import QtQuick 2.0
import "../../components"
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    property var themeState: null
    property var cfg: null
    property int selectedSessionIndex: 0
    property string selectedSessionName: "Sessão padrão"
    property int sessionCount: 0
    property bool wideLayout: true

    signal sessionPrevRequested()
    signal sessionNextRequested()
    signal loginSubmitted(string username, string password)
    signal suspendRequested()
    signal rebootRequested()
    signal powerOffRequested()

    FontLoader {
        id: embeddedFantasyFont
        source: "../../assets/fonts/Cinzel.ttf"
    }

    SystemStatus {
        id: sysStatus
    }

    readonly property string fantasyFont: embeddedFantasyFont.status === FontLoader.Ready
        ? embeddedFantasyFont.name
        : "Liberation Serif"
    readonly property string uiFont: "Adwaita Sans"

    readonly property bool enableAnimations: ColorManager.boolConfig(root.cfg, "enableAnimations", true)
    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.14)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)

    // User state from SDDM userModel (always display login username, never full name)
    property int selectedUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property string selectedUser: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userName
        : ((typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : "")

    property bool showPassword: false
    property bool loggingIn: false
    property bool hasError: false
    property string statusMessage: ""
    property color statusColor: "#FFB4AB"

    property string weekdayText: ""
    property string shortDateText: ""
    property string timeText: ""

    readonly property int frameSize: Math.max(440, Math.min(620, root.height - 28, root.width - 48))
    readonly property bool hasCapsLock: (typeof keyboard !== "undefined" && keyboard && keyboard.capsLock) || sysStatus.capsLockActive

    readonly property string sessionProtocol: {
        var s = (root.selectedSessionName || "").toLowerCase()
        if (s.indexOf("wayland") !== -1 || s.indexOf("hypr") !== -1 || s.indexOf("sway") !== -1 || s.indexOf("river") !== -1 || s.indexOf("niri") !== -1 || s.indexOf("plasma") !== -1) {
            return "Wayland"
        }
        if (s.indexOf("x11") !== -1 || s.indexOf("xorg") !== -1 || s.indexOf("i3") !== -1 || s.indexOf("bspwm") !== -1 || s.indexOf("dwm") !== -1 || s.indexOf("xfce") !== -1) {
            return "X11"
        }
        return ""
    }

    function updateClock() {
        var now = new Date()
        var hours = now.getHours()
        var minutes = now.getMinutes()
        var minStr = (minutes < 10 ? "0" : "") + minutes

        if (root.use24hClock) {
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
        root.weekdayText = dias[now.getDay()]
        root.shortDateText = now.getDate() + " " + meses[now.getMonth()] + " • " + root.timeText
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
        root.statusColor = root.themeState ? root.themeState.errorColor : "#FFB4AB"
        root.statusMessage = msg || "Senha incorreta. Tente novamente."
        if (root.clearPasswordOnError) {
            passwordInput.text = ""
        }
        passwordInput.forceActiveFocus()
    }

    function handleLoginSucceeded() {
        root.loggingIn = false
        root.hasError = false
        root.statusColor = root.themeState ? root.themeState.successColor : "#BACD9F"
        root.statusMessage = "Sessão iniciada."
    }

    function submitLogin() {
        var user = root.selectedUser
        var pass = passwordInput.text
        if (user === "") {
            root.hasError = true
            root.statusColor = root.themeState ? root.themeState.errorColor : "#FFB4AB"
            root.statusMessage = "Nenhum usuário selecionado."
            return
        }
        if (!root.allowEmptyPassword && pass.length === 0) {
            root.hasError = true
            root.statusColor = root.themeState ? root.themeState.warningColor : "#F6C86E"
            root.statusMessage = "Digite sua senha para continuar."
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

    // Permanent Aurelia woodland wallpaper
    Image {
        anchors.fill: parent
        source: "../../assets/wallpapers/wallhaven-ey5pro_1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#141009"
        opacity: root.overlayOpacity
    }

    // All-yellow fireflies fading in and out smoothly across the forest
    FirefliesLayer {
        anchors.fill: parent
        fireflyColor: root.themeState ? root.themeState.fireflyColor : "#FFD859"
        animationsEnabled: root.enableAnimations
    }

    // =========================================================================
    // LEFT THEMED INFO BOX (ornaments ONLY on the info box, NOT full screen)
    // =========================================================================
    Rectangle {
        visible: root.wideLayout
        anchors.left: parent.left
        anchors.leftMargin: 32
        anchors.verticalCenter: parent.verticalCenter
        width: 248
        height: 236
        radius: 12
        color: "#CC1D150D"
        border.width: 1.5
        border.color: "#99C99D4E"

        // User's botanical corner ornaments framing ONLY this info box
        Image {
            anchors.fill: parent
            anchors.margins: 4
            source: "../../assets/imagens_png/aurelia-information-ornaments.png"
            fillMode: Image.Stretch
            opacity: 0.90
            smooth: true
        }

        Column {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            // Session selector (switch xfce, gnome, bspwm, etc.)
            Column {
                width: parent.width
                spacing: 5

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "SESSÃO"
                    color: "#F6C86E"
                    font.family: root.fantasyFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.6
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8

                    // Stylized golden arrow (previous session)
                    Item {
                        width: 22
                        height: 22
                        anchors.verticalCenter: parent.verticalCenter
                        enabled: root.sessionCount > 1
                        opacity: enabled ? (prevSesMouse.containsMouse ? 1.0 : 0.85) : 0.30

                        Canvas {
                            anchors.fill: parent
                            antialiasing: true
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = "#F6C86E"
                                ctx.fillStyle = "rgba(246, 200, 110, 0.25)"
                                ctx.lineWidth = 1.5
                                ctx.beginPath()
                                ctx.moveTo(15, 4)
                                ctx.lineTo(6, 11)
                                ctx.lineTo(15, 18)
                                ctx.lineTo(12, 11)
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
                        width: Math.min(implicitWidth, 126)
                        text: root.selectedSessionName
                        color: "#FFF1CF"
                        font.family: root.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }

                    // Stylized golden arrow (next session)
                    Item {
                        width: 22
                        height: 22
                        anchors.verticalCenter: parent.verticalCenter
                        enabled: root.sessionCount > 1
                        opacity: enabled ? (nextSesMouse.containsMouse ? 1.0 : 0.85) : 0.30

                        Canvas {
                            anchors.fill: parent
                            antialiasing: true
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = "#F6C86E"
                                ctx.fillStyle = "rgba(246, 200, 110, 0.25)"
                                ctx.lineWidth = 1.5
                                ctx.beginPath()
                                ctx.moveTo(7, 4)
                                ctx.lineTo(16, 11)
                                ctx.lineTo(7, 18)
                                ctx.lineTo(10, 11)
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

                Text {
                    visible: root.sessionProtocol !== ""
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.sessionProtocol
                    color: "#CBB894"
                    font.family: root.uiFont
                    font.pixelSize: 11
                }
            }

            Rectangle {
                width: parent.width * 0.72
                height: 1
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#55E8B657"
            }

            // Caps Lock status (kept as requested)
            Column {
                width: parent.width
                spacing: 4

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "CAPS LOCK"
                    color: "#F6C86E"
                    font.family: root.fantasyFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.6
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.hasCapsLock ? "Ativado" : "Desativado"
                    color: root.hasCapsLock ? "#FFE082" : "#D8C6A2"
                    font.family: root.uiFont
                    font.pixelSize: 13
                    font.weight: root.hasCapsLock ? Font.Bold : Font.Normal
                }
            }
        }
    }

    // =========================================================================
    // CENTER PAINTED LOGIN SHRINE (ALL controls fit comfortably INSIDE frame)
    // =========================================================================
    Item {
        id: loginFrame
        anchors.centerIn: parent
        width: root.frameSize
        height: root.frameSize

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/aurelia-login-frame.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        // Strict interior safe area: x 20%..80%, y 31%..85%
        Item {
            id: safeArea
            x: parent.width * 0.20
            y: parent.height * 0.31
            width: parent.width * 0.60
            height: parent.height * 0.54

            Column {
                anchors.centerIn: parent
                width: parent.width
                spacing: Math.max(5, Math.round(safeArea.height * 0.028))

                // Greeting
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Bem-vindo de volta"
                    color: "#EBDCB8"
                    font.family: root.fantasyFont
                    font.pixelSize: Math.max(12, Math.round(safeArea.height * 0.044))
                    font.letterSpacing: 0.7
                    opacity: 0.94
                }

                // Login username + stylized golden user-switch arrows + username ornaments
                Item {
                    width: parent.width
                    height: Math.max(38, Math.round(safeArea.height * 0.15))

                    Image {
                        anchors.centerIn: parent
                        width: parent.width * 1.02
                        height: width * 0.24
                        source: "../../assets/imagens_png/aurelia-username-ornaments.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        opacity: 0.92
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 10

                        // Stylized golden left arrow (switch user)
                        Item {
                            width: 24
                            height: 24
                            anchors.verticalCenter: parent.verticalCenter
                            enabled: userRepeater.count > 1
                            opacity: enabled ? (prevUMouse.containsMouse ? 1.0 : 0.88) : 0.32

                            Canvas {
                                anchors.fill: parent
                                antialiasing: true
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = "#FFE08F"
                                    ctx.fillStyle = "rgba(246, 200, 110, 0.32)"
                                    ctx.lineWidth = 1.6
                                    ctx.beginPath()
                                    ctx.moveTo(16, 4)
                                    ctx.lineTo(6, 12)
                                    ctx.lineTo(16, 20)
                                    ctx.lineTo(12.5, 12)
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
                            color: "#FFF2D2"
                            font.family: root.fantasyFont
                            font.pixelSize: Math.max(18, Math.round(safeArea.height * 0.088))
                            font.weight: Font.Bold
                            font.letterSpacing: 0.6
                        }

                        // Stylized golden right arrow (switch user)
                        Item {
                            width: 24
                            height: 24
                            anchors.verticalCenter: parent.verticalCenter
                            enabled: userRepeater.count > 1
                            opacity: enabled ? (nextUMouse.containsMouse ? 1.0 : 0.88) : 0.32

                            Canvas {
                                anchors.fill: parent
                                antialiasing: true
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = "#FFE08F"
                                    ctx.fillStyle = "rgba(246, 200, 110, 0.32)"
                                    ctx.lineWidth = 1.6
                                    ctx.beginPath()
                                    ctx.moveTo(8, 4)
                                    ctx.lineTo(18, 12)
                                    ctx.lineTo(8, 20)
                                    ctx.lineTo(11.5, 12)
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
                }

                // Password field using aurelia-password-input.png (KEEPS "✦" mask!)
                Item {
                    width: parent.width * 0.96
                    height: Math.min(Math.round(safeArea.height * 0.27), Math.round(width / 3.0))
                    anchors.horizontalCenter: parent.horizontalCenter

                    Image {
                        anchors.fill: parent
                        source: "../../assets/imagens_png/aurelia-password-input.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }

                    // Pulled inward so placeholder & typed symbols stay clear of the carved bark border
                    Item {
                        x: parent.width * 0.20
                        y: parent.height * 0.28
                        width: parent.width * 0.60
                        height: parent.height * 0.44

                        TextInput {
                            id: passwordInput
                            anchors.left: parent.left
                            anchors.right: eyeBtn.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 10
                            anchors.rightMargin: 6

                            color: "#FFF1CF"
                            selectionColor: "#E8B657"
                            selectedTextColor: "#26190C"
                            font.family: root.uiFont
                            font.pixelSize: 15
                            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                            // Preserved original Aurelia password mask symbol!
                            passwordCharacter: "✦"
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
                                text: "Senha..."
                                color: "#90D8C6A2"
                                font.family: root.uiFont
                                font.pixelSize: 13
                                font.italic: true
                                visible: passwordInput.text.length === 0
                            }
                        }

                        Item {
                            id: eyeBtn
                            width: 26
                            height: 26
                            anchors.right: parent.right
                            anchors.rightMargin: 2
                            anchors.verticalCenter: parent.verticalCenter

                            Canvas {
                                anchors.centerIn: parent
                                width: 19
                                height: 13
                                antialiasing: true
                                property bool shown: root.showPassword
                                property bool hovered: eyeMouse.containsMouse
                                onShownChanged: requestPaint()
                                onHoveredChanged: requestPaint()

                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.clearRect(0, 0, width, height)
                                    ctx.strokeStyle = (shown || hovered) ? "#F6C86E" : "#CBB894"
                                    ctx.fillStyle = (shown || hovered) ? "#F6C86E" : "#CBB894"
                                    ctx.lineWidth = 1.4
                                    ctx.lineCap = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(2, 6.5)
                                    ctx.quadraticCurveTo(9.5, 0, 17, 6.5)
                                    ctx.quadraticCurveTo(9.5, 13, 2, 6.5)
                                    ctx.stroke()
                                    ctx.beginPath()
                                    ctx.arc(9.5, 6.5, 2.2, 0, Math.PI * 2)
                                    ctx.fill()
                                    if (shown) {
                                        ctx.beginPath()
                                        ctx.moveTo(3, 11)
                                        ctx.lineTo(16, 2)
                                        ctx.stroke()
                                    }
                                }
                            }

                            MouseArea {
                                id: eyeMouse
                                anchors.fill: parent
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

                // Login button using aurelia-login-button.png
                Item {
                    width: parent.width * 0.88
                    height: Math.round(safeArea.height * 0.21)
                    anchors.horizontalCenter: parent.horizontalCenter
                    opacity: root.loggingIn ? 0.72 : (loginMouse.pressed ? 0.86 : 1.0)
                    scale: loginMouse.containsMouse && !loginMouse.pressed ? 1.02 : 1.0

                    Image {
                        anchors.fill: parent
                        source: "../../assets/imagens_png/aurelia-login-button.png"
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -2
                        text: root.loggingIn ? "Entrando..." : "Entrar  →"
                        color: "#FFF8E6"
                        font.family: root.fantasyFont
                        font.pixelSize: Math.max(13, Math.round(safeArea.height * 0.052))
                        font.weight: Font.Bold
                        font.letterSpacing: 1.2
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

                // Prominent highlighted power buttons fitted INSIDE the wooden frame
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8

                    Repeater {
                        model: [
                            { key: "power",   label: "Desligar",  can: (typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true), accent: "#FF9F96", border: "#B9675E" },
                            { key: "reboot",  label: "Reiniciar", can: (typeof sddm !== "undefined" && sddm ? sddm.canReboot : true),   accent: "#FFD476", border: "#C49742" },
                            { key: "suspend", label: "Suspender", can: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true),  accent: "#C8E08C", border: "#7F9B4E" }
                        ]
                        delegate: Rectangle {
                            id: pBtn
                            property var info: modelData
                            enabled: info.can
                            opacity: enabled ? (pMouse.pressed ? 0.80 : 1.0) : 0.42
                            height: Math.max(28, Math.round(safeArea.height * 0.10))
                            width: Math.min(104, Math.floor((safeArea.width - 20) / 3))
                            radius: 8
                            color: pMouse.containsMouse ? "#E8342616" : "#D421170E"
                            border.width: 1.5
                            border.color: pMouse.containsMouse ? info.accent : info.border

                            Row {
                                anchors.centerIn: parent
                                spacing: 4

                                Canvas {
                                    width: 12
                                    height: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    property color col: pBtn.info.accent
                                    onColChanged: requestPaint()
                                    onPaint: {
                                        var ctx = getContext("2d")
                                        ctx.clearRect(0, 0, width, height)
                                        ctx.strokeStyle = col
                                        ctx.fillStyle = col
                                        ctx.lineWidth = 1.5
                                        ctx.lineCap = "round"
                                        if (pBtn.info.key === "power") {
                                            ctx.beginPath(); ctx.arc(6, 6.5, 4, -Math.PI * 0.32, Math.PI * 1.32); ctx.stroke()
                                            ctx.beginPath(); ctx.moveTo(6, 1.5); ctx.lineTo(6, 5.5); ctx.stroke()
                                        } else if (pBtn.info.key === "reboot") {
                                            ctx.beginPath(); ctx.arc(6, 6, 4, 0.3, Math.PI * 1.75); ctx.stroke()
                                            ctx.beginPath(); ctx.moveTo(9.8, 2); ctx.lineTo(10.3, 5); ctx.lineTo(7.3, 4.6); ctx.stroke()
                                        } else {
                                            ctx.beginPath(); ctx.arc(6, 6, 4.1, 0.4, Math.PI * 1.65); ctx.stroke()
                                            ctx.beginPath(); ctx.arc(8.5, 3.8, 0.9, 0, Math.PI * 2); ctx.fill()
                                        }
                                    }
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: pBtn.info.label
                                    color: pMouse.containsMouse ? pBtn.info.accent : "#FFF1CF"
                                    font.family: root.uiFont
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }

                            MouseArea {
                                id: pMouse
                                anchors.fill: parent
                                enabled: pBtn.enabled
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (pBtn.info.key === "power") root.powerOffRequested()
                                    else if (pBtn.info.key === "reboot") root.rebootRequested()
                                    else root.suspendRequested()
                                }
                            }
                        }
                    }
                }

                Text {
                    visible: root.statusMessage !== ""
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.statusMessage
                    color: root.statusColor
                    font.family: root.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }
            }
        }
    }

    // =========================================================================
    // RIGHT THEMED INFO BOX (ornaments ONLY on the info box, NOT full screen)
    // =========================================================================
    Rectangle {
        visible: root.wideLayout
        anchors.right: parent.right
        anchors.rightMargin: 32
        anchors.verticalCenter: parent.verticalCenter
        width: 248
        height: 264
        radius: 12
        color: "#CC1D150D"
        border.width: 1.5
        border.color: "#99C99D4E"

        // User's botanical corner ornaments framing ONLY this info box
        Image {
            anchors.fill: parent
            anchors.margins: 4
            source: "../../assets/imagens_png/aurelia-information-ornaments.png"
            fillMode: Image.Stretch
            opacity: 0.90
            smooth: true
        }

        Column {
            anchors.fill: parent
            anchors.margins: 26
            spacing: 12

            // Live clock & date
            Column {
                width: parent.width
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "DATA & HORA"
                    color: "#F6C86E"
                    font.family: root.fantasyFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.weekdayText
                    color: "#F2E6CC"
                    font.family: root.uiFont
                    font.pixelSize: 12
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.shortDateText
                    color: "#FFE099"
                    font.family: root.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
            }

            Rectangle {
                width: parent.width * 0.72
                height: 1
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#55E8B657"
            }

            // Internet connection
            Column {
                width: parent.width
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "INTERNET"
                    color: "#F6C86E"
                    font.family: root.fantasyFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: sysStatus.internetText
                    color: sysStatus.internetConnected ? "#C8E08C" : "#FFB4AB"
                    font.family: root.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            Rectangle {
                width: parent.width * 0.72
                height: 1
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#55E8B657"
            }

            // Battery / power
            Column {
                width: parent.width
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "BATERIA"
                    color: "#F6C86E"
                    font.family: root.fantasyFont
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: sysStatus.batteryText
                    color: sysStatus.hasBattery && sysStatus.batteryPercent <= 20 && !sysStatus.batteryCharging
                        ? "#FFB4AB"
                        : "#F2E6CC"
                    font.family: root.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
    }

    // Compact clock fallback on narrow screens
    Text {
        visible: !root.wideLayout
        anchors.top: parent.top
        anchors.topMargin: 18
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.shortDateText
        color: "#FFE099"
        font.family: root.fantasyFont
        font.pixelSize: 15
    }
}
