import QtQuick 2.0
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState
    property string monoFont: "Roboto Mono"
    property string uiFont: "Adwaita Sans"
    property bool allowEmptyPassword: false
    property bool clearPasswordOnError: true
    property bool showUserAvatar: true
    property bool ignoreDefaultFaceIcon: true

    signal loginSubmitted(string username, string password)
    signal suspendRequested()
    signal rebootRequested()
    signal powerOffRequested()

    property int selectedUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property string selectedUser: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userName
        : ((typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : "")
    property string selectedRealName: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userRealName
        : selectedUser

    property bool showPassword: false
    property bool loggingIn: false
    property bool hasError: false
    property string statusMessage: "Bem-vindo de volta"
    property color statusColor: "#D8E8D0"

    // Optional live /proc stats (works when QML_XHR_ALLOW_FILE_READ=1; falls back cleanly otherwise)
    property bool hasLiveStats: false
    property real cpuPercent: 0
    property real ramPercent: 0
    property real batteryPercent: -1
    property real prevIdle: 0
    property real prevTotal: 0
    property real dayProgress: 0

    function focusPassword() {
        passwordInput.forceActiveFocus()
    }

    function prevUser() {
        if (userRepeater.count <= 1) return
        root.selectedUserIndex = (root.selectedUserIndex - 1 + userRepeater.count) % userRepeater.count
        root.clearStatus()
    }

    function nextUser() {
        if (userRepeater.count <= 1) return
        root.selectedUserIndex = (root.selectedUserIndex + 1) % userRepeater.count
        root.clearStatus()
    }

    function clearStatus() {
        root.hasError = false
        root.statusMessage = "Bem-vindo de volta"
        root.statusColor = "#D8E8D0"
    }

    function handleLoginFailed(msg) {
        root.loggingIn = false
        root.hasError = true
        root.statusColor = root.themeState.errorColor
        root.statusMessage = msg || "Senha incorreta. Tente novamente."
        if (root.clearPasswordOnError) {
            passwordInput.text = ""
        }
        passwordInput.forceActiveFocus()
    }

    function handleLoginSucceeded() {
        root.loggingIn = false
        root.hasError = false
        root.statusColor = root.themeState.successColor
        root.statusMessage = "Iniciando sessão..."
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
            root.statusMessage = "Digite sua senha para entrar."
            passwordInput.forceActiveFocus()
            return
        }
        root.loggingIn = true
        root.hasError = false
        root.statusColor = "#D8E8D0"
        root.statusMessage = "Autenticando..."
        root.loginSubmitted(user, pass)
    }

    function readLocalText(url, cb) {
        try {
            var xhr = new XMLHttpRequest()
            xhr.open("GET", url)
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    if (xhr.responseText && xhr.responseText.length > 0) {
                        cb(xhr.responseText)
                    }
                }
            }
            xhr.send()
        } catch (e) {}
    }

    function refreshSystemMetrics() {
        var now = new Date()
        root.dayProgress = ((now.getHours() * 60 + now.getMinutes()) / 1440.0) * 100.0

        readLocalText("file:///proc/meminfo", function(txt) {
            var totalMatch = txt.match(/MemTotal:\s+(\d+)/)
            var availMatch = txt.match(/MemAvailable:\s+(\d+)/)
            if (totalMatch && availMatch) {
                var total = parseInt(totalMatch[1], 10)
                var avail = parseInt(availMatch[1], 10)
                if (total > 0) {
                    root.ramPercent = Math.round(((total - avail) / total) * 100)
                    root.hasLiveStats = true
                }
            }
        })

        readLocalText("file:///proc/stat", function(txt) {
            var first = txt.split("\n")[0]
            var parts = first.trim().split(/\s+/)
            if (parts.length >= 5 && parts[0] === "cpu") {
                var idle = parseInt(parts[4], 10) + (parts.length > 5 ? parseInt(parts[5], 10) : 0)
                var tot = 0
                for (var i = 1; i < Math.min(parts.length, 8); i++) {
                    tot += parseInt(parts[i], 10)
                }
                if (root.prevTotal > 0 && tot > root.prevTotal) {
                    var dt = tot - root.prevTotal
                    var di = idle - root.prevIdle
                    root.cpuPercent = Math.max(1, Math.min(100, Math.round(((dt - di) / dt) * 100)))
                    root.hasLiveStats = true
                }
                root.prevTotal = tot
                root.prevIdle = idle
            }
        })

        readLocalText("file:///sys/class/power_supply/BAT0/capacity", function(txt) {
            var cap = parseInt(txt.trim(), 10)
            if (!isNaN(cap)) {
                root.batteryPercent = Math.max(0, Math.min(100, cap))
            }
        })
    }

    Component.onCompleted: refreshSystemMetrics()

    Timer {
        interval: 400
        running: root.visible
        repeat: false
        onTriggered: root.refreshSystemMetrics()
    }

    Timer {
        interval: 2500
        running: root.visible
        repeat: true
        onTriggered: root.refreshSystemMetrics()
    }

    Repeater {
        id: userRepeater
        model: typeof userModel !== "undefined" ? userModel : null
        delegate: Item {
            property string userName: name || ""
            property string userRealName: (typeof realName !== "undefined" && realName) ? realName : (name || "")
        }
    }

    // Main left illustrated frame (800x1235 ratio)
    Image {
        id: frameImg
        anchors.fill: parent
        source: "../../assets/imagens_png/viridia-left-panel-frame.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    // =========================================================================
    // TOP TRANSLUCENT LEAF CHAMBER: LOGIN FORM + POWER BUTTONS
    // =========================================================================
    Item {
        x: Math.round(root.width * 0.04)
        y: Math.round(root.height * 0.095)
        width: Math.round(root.width * 0.66)
        height: Math.round(root.height * 0.34)

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Math.round(parent.height * 0.04)
            width: parent.width * 0.88
            spacing: Math.max(8, Math.round(root.height * 0.012))

            // Username row flanked by viridia-username-sparkless-ornament + user switcher arrows
            Item {
                width: parent.width
                height: Math.max(30, Math.round(root.height * 0.036))

                Image {
                    anchors.centerIn: parent
                    width: parent.width * 0.86
                    height: parent.height * 1.45
                    source: "../../assets/imagens_png/viridia-username-sparkless-ornament.png"
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        visible: userRepeater.count > 1
                        width: 22
                        height: 22
                        radius: 6
                        anchors.verticalCenter: parent.verticalCenter
                        color: prevUMouse.containsMouse ? "#5598D48B" : "#33182018"
                        border.width: 1
                        border.color: "#98D48B"

                        Text {
                            anchors.centerIn: parent
                            text: "◀"
                            color: "#EAF5E3"
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: prevUMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.prevUser()
                                root.focusPassword()
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (root.selectedUser || "viajante").toUpperCase()
                        color: "#F3FAEE"
                        font.family: root.uiFont
                        font.pixelSize: Math.max(16, Math.round(root.height * 0.024))
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    Rectangle {
                        visible: userRepeater.count > 1
                        width: 22
                        height: 22
                        radius: 6
                        anchors.verticalCenter: parent.verticalCenter
                        color: nextUMouse.containsMouse ? "#5598D48B" : "#33182018"
                        border.width: 1
                        border.color: "#98D48B"

                        Text {
                            anchors.centerIn: parent
                            text: "▶"
                            color: "#EAF5E3"
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: nextUMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.nextUser()
                                root.focusPassword()
                            }
                        }
                    }
                }
            }

            // Subtitle / status message
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.statusMessage
                color: root.statusColor
                font.family: root.uiFont
                font.pixelSize: Math.max(11, Math.round(root.height * 0.014))
            }

            // Wooden trough password input (viridia-password-input-bg.png)
            Item {
                width: parent.width
                height: Math.max(40, Math.round(root.height * 0.052))

                Image {
                    anchors.fill: parent
                    source: "../../assets/imagens_png/viridia-password-input-bg.png"
                    fillMode: Image.Stretch
                    smooth: true
                }

                // Lock icon inside the left groove (clear of the bark decoration)
                Canvas {
                    x: Math.round(parent.width * 0.105)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -1
                    width: 15
                    height: 15
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = "#DDEBD6"
                        ctx.fillStyle = "#DDEBD6"
                        ctx.lineWidth = 1.6
                        ctx.beginPath()
                        ctx.arc(7.5, 5, 3, Math.PI, 0)
                        ctx.stroke()
                        ctx.fillRect(4, 6.5, 7, 6)
                    }
                }

                TextInput {
                    id: passwordInput
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: Math.round(parent.width * 0.18)
                    anchors.rightMargin: Math.round(parent.width * 0.19)
                    anchors.topMargin: Math.round(parent.height * 0.21)
                    anchors.bottomMargin: Math.round(parent.height * 0.23)

                    color: "#F3FAEE"
                    selectionColor: "#98D48B"
                    selectedTextColor: "#142014"
                    font.family: root.monoFont
                    font.pixelSize: Math.max(13, Math.round(root.height * 0.016))
                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "●"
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
                        color: "#A4B89D"
                        font.family: root.uiFont
                        font.pixelSize: Math.max(12, Math.round(root.height * 0.015))
                        visible: passwordInput.text.length === 0
                    }
                }

                // Eye toggle inside the right groove (clear of the bark decoration)
                Item {
                    x: Math.round(parent.width * 0.825)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -1
                    width: 24
                    height: 24

                    Canvas {
                        anchors.centerIn: parent
                        width: 18
                        height: 12
                        property bool active: root.showPassword
                        onActiveChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = active ? "#98D48B" : "#D4E3CD"
                            ctx.fillStyle = active ? "#98D48B" : "#D4E3CD"
                            ctx.lineWidth = 1.5
                            ctx.beginPath()
                            ctx.moveTo(1, 6)
                            ctx.quadraticCurveTo(9, 0, 17, 6)
                            ctx.quadraticCurveTo(9, 12, 1, 6)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.arc(9, 6, 2.3, 0, Math.PI * 2)
                            ctx.fill()
                        }
                    }

                    MouseArea {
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

            // Glowing leaf login button (viridia-login-button-leaf.png)
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.round(parent.width * 0.56)
                height: Math.round(width / 3.0)
                opacity: root.loggingIn ? 0.72 : (loginMouse.pressed ? 0.86 : (loginMouse.containsMouse ? 1.0 : 0.94))
                scale: loginMouse.containsMouse ? 1.03 : 1.0

                Behavior on scale { NumberAnimation { duration: 120 } }

                Image {
                    anchors.fill: parent
                    source: "../../assets/imagens_png/viridia-login-button-leaf.png"
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1
                    text: root.loggingIn ? "ENTRANDO..." : "ENTRAR  →"
                    color: "#FFFFFF"
                    font.family: root.uiFont
                    font.pixelSize: Math.max(12, Math.round(root.height * 0.016))
                    font.bold: true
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
        }
    }

    // Power buttons tucked cleanly beneath the leaf chamber (matching mockup)
    Row {
        x: Math.round(root.width * 0.07)
        y: Math.round(root.height * 0.415)
        spacing: Math.max(12, Math.round(root.width * 0.032))

        Repeater {
            model: [
                { key: "power",   label: "Desligar",  can: (typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true), accent: root.themeState.errorColor },
                { key: "reboot",  label: "Reiniciar", can: (typeof sddm !== "undefined" && sddm ? sddm.canReboot : true),  accent: root.themeState.warningColor },
                { key: "suspend", label: "Suspender", can: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true), accent: root.themeState.accentColor }
            ]
            delegate: Item {
                id: pWrap
                property var btnData: modelData
                enabled: btnData.can
                opacity: enabled ? 1.0 : 0.45
                width: pItem.implicitWidth
                height: Math.max(22, pItem.implicitHeight)

                Row {
                    id: pItem
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    Canvas {
                        width: 14
                        height: 14
                        anchors.verticalCenter: parent.verticalCenter
                        property color col: pMouse.containsMouse ? pWrap.btnData.accent : "#E4F0DE"
                        onColChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = col
                            ctx.fillStyle = col
                            ctx.lineWidth = 1.6
                            ctx.lineCap = "round"
                            if (pWrap.btnData.key === "suspend") {
                                ctx.beginPath()
                                ctx.arc(7, 7, 5, 0.4, Math.PI * 1.65)
                                ctx.stroke()
                            } else if (pWrap.btnData.key === "reboot") {
                                ctx.beginPath()
                                ctx.arc(7, 7, 4.6, 0.3, Math.PI * 1.75)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(11, 2.5); ctx.lineTo(11.5, 6); ctx.lineTo(8, 5.5)
                                ctx.stroke()
                            } else {
                                ctx.beginPath()
                                ctx.arc(7, 7.5, 4.6, -Math.PI * 0.32, Math.PI * 1.32)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(7, 1.5); ctx.lineTo(7, 6.2)
                                ctx.stroke()
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: pWrap.btnData.label
                        color: pMouse.containsMouse ? pWrap.btnData.accent : "#EAF5E3"
                        font.family: root.uiFont
                        font.pixelSize: Math.max(11, Math.round(root.height * 0.015))
                        font.weight: Font.Medium
                    }
                }

                MouseArea {
                    id: pMouse
                    anchors.fill: parent
                    enabled: pWrap.enabled
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (pWrap.btnData.key === "suspend") root.suspendRequested()
                        else if (pWrap.btnData.key === "reboot") root.rebootRequested()
                        else root.powerOffRequested()
                    }
                }
            }
        }
    }

    // =========================================================================
    // BOTTOM DARK-MOSS CHAMBER: REAL SYSTEM STATUS WITH LEAF PERCENTAGE BARS
    // =========================================================================
    Column {
        x: Math.round(root.width * 0.05)
        y: Math.round(root.height * 0.755)
        width: Math.round(root.width * 0.56)
        spacing: Math.max(6, Math.round(root.height * 0.011))

        Text {
            text: "STATUS DO SISTEMA"
            color: "#F0F8EB"
            font.family: root.uiFont
            font.pixelSize: Math.max(12, Math.round(root.height * 0.016))
            font.bold: true
            font.letterSpacing: 1.0
        }

        // CPU row with leaf bar (shown when live /proc stats are available)
        Row {
            visible: root.hasLiveStats
            spacing: 8
            Text {
                width: 96
                anchors.verticalCenter: parent.verticalCenter
                text: "CPU  • " + Math.round(root.cpuPercent) + "%"
                color: "#D8E8D0"
                font.family: root.monoFont
                font.pixelSize: Math.max(10, Math.round(root.height * 0.013))
            }
            LeafProgressBar {
                anchors.verticalCenter: parent.verticalCenter
                percentage: root.cpuPercent
                leafCount: 10
                leafSize: Math.max(20, Math.round(root.height * 0.025))
            }
        }

        // RAM row with leaf bar (shown when live /proc stats are available)
        Row {
            visible: root.hasLiveStats
            spacing: 8
            Text {
                width: 96
                anchors.verticalCenter: parent.verticalCenter
                text: "RAM  • " + Math.round(root.ramPercent) + "%"
                color: "#D8E8D0"
                font.family: root.monoFont
                font.pixelSize: Math.max(10, Math.round(root.height * 0.013))
            }
            LeafProgressBar {
                anchors.verticalCenter: parent.verticalCenter
                percentage: root.ramPercent
                leafCount: 10
                leafSize: Math.max(20, Math.round(root.height * 0.025))
            }
        }

        // Battery row with leaf bar (if laptop battery exists)
        Row {
            visible: root.batteryPercent >= 0
            spacing: 8
            Text {
                width: 96
                anchors.verticalCenter: parent.verticalCenter
                text: "BAT  • " + Math.round(root.batteryPercent) + "%"
                color: "#D8E8D0"
                font.family: root.monoFont
                font.pixelSize: Math.max(10, Math.round(root.height * 0.013))
            }
            LeafProgressBar {
                anchors.verticalCenter: parent.verticalCenter
                percentage: root.batteryPercent
                leafCount: 10
                leafSize: Math.max(20, Math.round(root.height * 0.025))
            }
        }

        // Fallback Day Progress leaf bar when /proc file read is disabled in SDDM
        Row {
            visible: !root.hasLiveStats
            spacing: 8
            Text {
                width: 96
                anchors.verticalCenter: parent.verticalCenter
                text: "DIA  • " + Math.round(root.dayProgress) + "%"
                color: "#D8E8D0"
                font.family: root.monoFont
                font.pixelSize: Math.max(10, Math.round(root.height * 0.013))
            }
            LeafProgressBar {
                anchors.verticalCenter: parent.verticalCenter
                percentage: root.dayProgress
                leafCount: 10
                leafSize: Math.max(20, Math.round(root.height * 0.025))
            }
        }

        Text {
            text: "USUÁRIOS • " + userRepeater.count + "   |   HOST • " + (typeof sddm !== "undefined" && sddm && sddm.hostName ? sddm.hostName : "linux")
            color: "#BDD1B5"
            font.family: root.monoFont
            font.pixelSize: Math.max(10, Math.round(root.height * 0.013))
            elide: Text.ElideRight
            width: parent.width
        }
    }
}
