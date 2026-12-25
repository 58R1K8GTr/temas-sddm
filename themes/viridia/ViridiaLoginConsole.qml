import QtQuick 2.0
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState
    property string monoFont: "Roboto Mono"
    property string uiFont: "Adwaita Sans"
    property int cardWidth: 390
    property bool showUserAvatar: true
    property bool ignoreDefaultFaceIcon: true
    property bool allowEmptyPassword: false
    property bool clearPasswordOnError: true

    property int selectedUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property string selectedUser: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userName
        : ((typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : "")
    property string selectedRealName: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userRealName
        : selectedUser
    property string selectedUserIcon: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userIcon
        : ""

    readonly property bool isCustomAvatarPath: ColorManager.isCustomUserIcon(root.selectedUserIcon, root.ignoreDefaultFaceIcon)
    readonly property string resolvedAvatarUrl: isCustomAvatarPath ? ColorManager.resolveImageUrl(root.selectedUserIcon) : ""
    readonly property bool hasCustomAvatar: resolvedAvatarUrl !== ""
        && avatarProbe.status === Image.Ready
        && avatarProbe.implicitWidth > 0
        && avatarProbe.implicitHeight > 0

    property bool showPassword: false
    property bool loggingIn: false
    property bool hasError: false
    property string statusMessage: ""
    property color statusColor: root.themeState.errorColor

    signal loginSubmitted(string username, string password)

    width: root.cardWidth
    implicitHeight: consoleBody.height + 16

    Image {
        id: avatarProbe
        visible: false
        source: root.resolvedAvatarUrl
        onSourceChanged: {
            avatarCanvas.canvasImageReady = false
            if (status === Image.Ready && root.resolvedAvatarUrl !== "") {
                avatarCanvas.loadImage(source)
            }
        }
        onStatusChanged: {
            if (status === Image.Ready && root.resolvedAvatarUrl !== "") {
                avatarCanvas.loadImage(source)
            } else if (status !== Image.Loading) {
                avatarCanvas.canvasImageReady = false
            }
            avatarCanvas.requestPaint()
        }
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
        root.statusMessage = msg || "CHAVE INVÁLIDA. TENTE NOVAMENTE."
        if (root.clearPasswordOnError) {
            passwordInput.text = ""
        }
        passwordInput.forceActiveFocus()
    }

    function handleLoginSucceeded() {
        root.loggingIn = false
        root.hasError = false
        root.statusColor = root.themeState.successColor
        root.statusMessage = "CARREGANDO SESSÃO..."
    }

    function submitLogin() {
        var user = root.selectedUser
        var pass = passwordInput.text
        if (user === "") {
            root.hasError = true
            root.statusColor = root.themeState.errorColor
            root.statusMessage = "NENHUM USUÁRIO ENCONTRADO."
            return
        }
        if (!root.allowEmptyPassword && pass.length === 0) {
            root.hasError = true
            root.statusColor = root.themeState.warningColor
            root.statusMessage = "INSIRA A SENHA PARA INICIAR."
            passwordInput.forceActiveFocus()
            return
        }
        root.clearStatus()
        root.loggingIn = true
        root.loginSubmitted(user, pass)
    }

    Repeater {
        id: userRepeater
        model: typeof userModel !== "undefined" ? userModel : null
        delegate: Item {
            property string userName: name || ""
            property string userRealName: (typeof realName !== "undefined" && realName) ? realName : (name || "")
            property string userIcon: (typeof icon !== "undefined" && icon) ? icon : ""
        }
    }

    // Hard offset hand-inked shadow
    Rectangle {
        x: 6
        y: 22
        width: consoleBody.width
        height: consoleBody.height
        radius: 16
        color: "#AA090F0A"
    }

    // Handheld console chassis
    Rectangle {
        id: consoleBody
        x: 0
        y: 16
        width: root.cardWidth
        height: innerCol.implicitHeight + 48
        radius: 16
        color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.94)
        border.width: 3
        border.color: root.hasError ? root.themeState.errorColor : "#182018"

        Column {
            id: innerCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: 24
            spacing: 14

            // Console top bar with LED indicator
            Row {
                width: parent.width
                height: 18

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    width: parent.width - 70

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.hasError ? root.themeState.errorColor : root.themeState.accentColor
                        border.width: 1.5
                        border.color: "#182018"
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "SPIRITS OS // LOGIN"
                        color: root.themeState.subtextColor
                        font.family: root.monoFont
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.5
                    }
                }

                // Decorative speaker vents matching handheld aesthetic
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            width: 12
                            height: 4
                            radius: 2
                            color: "#182018"
                            opacity: 0.75
                        }
                    }
                }
            }

            // Rounded-square cartridge portrait + user switcher
            Row {
                width: parent.width
                spacing: 14

                Rectangle {
                    visible: root.showUserAvatar
                    width: 68
                    height: 68
                    radius: 14
                    color: root.themeState.surfaceAltColor
                    border.width: 2.5
                    border.color: "#182018"

                    // True rounded-square clip via Canvas so custom user photos stay inside frame
                    Canvas {
                        id: avatarCanvas
                        property bool canvasImageReady: false
                        anchors.fill: parent
                        anchors.margins: 3
                        visible: root.hasCustomAvatar && canvasImageReady
                        antialiasing: true

                        Component.onCompleted: {
                            if (avatarProbe.status === Image.Ready && root.resolvedAvatarUrl !== "") {
                                loadImage(root.resolvedAvatarUrl)
                            }
                        }
                        onImageLoaded: {
                            canvasImageReady = isImageLoaded(root.resolvedAvatarUrl)
                            requestPaint()
                        }
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            var src = root.resolvedAvatarUrl
                            if (!root.hasCustomAvatar || !isImageLoaded(src)) {
                                return
                            }
                            var iw = avatarProbe.implicitWidth
                            var ih = avatarProbe.implicitHeight
                            if (iw <= 0 || ih <= 0) {
                                return
                            }
                            var r = 10
                            ctx.save()
                            ctx.beginPath()
                            ctx.moveTo(r, 0)
                            ctx.lineTo(width - r, 0)
                            ctx.quadraticCurveTo(width, 0, width, r)
                            ctx.lineTo(width, height - r)
                            ctx.quadraticCurveTo(width, height, width - r, height)
                            ctx.lineTo(r, height)
                            ctx.quadraticCurveTo(0, height, 0, height - r)
                            ctx.lineTo(0, r)
                            ctx.quadraticCurveTo(0, 0, r, 0)
                            ctx.closePath()
                            ctx.clip()

                            var scale = Math.max(width / iw, height / ih)
                            var dw = iw * scale
                            var dh = ih * scale
                            ctx.drawImage(src, (width - dw) / 2, (height - dh) / 2, dw, dh)
                            ctx.restore()
                        }
                    }

                    // Default Viridia badge ONLY when user has no personal photo
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 3
                        radius: 10
                        color: root.themeState.accentColor
                        visible: !avatarCanvas.visible

                        Text {
                            anchors.centerIn: parent
                            text: root.selectedUser !== ""
                                ? root.selectedUser.charAt(0).toUpperCase()
                                : "V"
                            color: root.themeState.accentTextColor
                            font.family: root.monoFont
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }
                }

                Column {
                    width: parent.width - (root.showUserAvatar ? 82 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        text: "JOGADOR"
                        color: root.themeState.subtextColor
                        font.family: root.monoFont
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1.4
                    }

                    Row {
                        width: parent.width
                        spacing: 8

                        // Stylized retro arrow button (previous user)
                        Rectangle {
                            width: 24
                            height: 24
                            radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            enabled: userRepeater.count > 1
                            opacity: enabled ? 1.0 : 0.35
                            color: prevUMouse.containsMouse && enabled ? root.themeState.accentColor : root.themeState.surfaceAltColor
                            border.width: 2
                            border.color: "#182018"

                            Text {
                                anchors.centerIn: parent
                                text: "◀"
                                color: prevUMouse.containsMouse && parent.enabled ? root.themeState.accentTextColor : root.themeState.textColor
                                font.family: root.monoFont
                                font.pixelSize: 10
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
                            width: parent.width - 64
                            text: root.selectedUser || "viajante"
                            color: root.themeState.textColor
                            font.family: root.monoFont
                            font.pixelSize: 17
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        // Stylized retro arrow button (next user)
                        Rectangle {
                            width: 24
                            height: 24
                            radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            enabled: userRepeater.count > 1
                            opacity: enabled ? 1.0 : 0.35
                            color: nextUMouse.containsMouse && enabled ? root.themeState.accentColor : root.themeState.surfaceAltColor
                            border.width: 2
                            border.color: "#182018"

                            Text {
                                anchors.centerIn: parent
                                text: "▶"
                                color: nextUMouse.containsMouse && parent.enabled ? root.themeState.accentTextColor : root.themeState.textColor
                                font.family: root.monoFont
                                font.pixelSize: 10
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
            }

            // Inset LCD-styled password slot
            Rectangle {
                width: parent.width
                height: 46
                radius: 10
                color: root.themeState.surfaceAltColor
                border.width: 2.5
                border.color: root.hasError
                    ? root.themeState.errorColor
                    : (passwordInput.activeFocus ? root.themeState.accentColor : "#182018")

                TextInput {
                    id: passwordInput
                    anchors.left: parent.left
                    anchors.right: visPill.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8

                    color: root.themeState.textColor
                    selectionColor: root.themeState.accentColor
                    selectedTextColor: root.themeState.accentTextColor
                    font.family: root.monoFont
                    font.pixelSize: 14
                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "▪"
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
                        text: "SENHA..."
                        color: root.themeState.subtextColor
                        font.family: root.monoFont
                        font.pixelSize: 12
                        visible: passwordInput.text.length === 0
                    }
                }

                Rectangle {
                    id: visPill
                    width: 56
                    height: 26
                    radius: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: visMouse.containsMouse ? root.themeState.surfaceColor : "transparent"
                    border.width: 1.5
                    border.color: root.showPassword ? root.themeState.accentColor : "#182018"

                    Text {
                        anchors.centerIn: parent
                        text: root.showPassword ? "OCULTAR" : "VER"
                        color: root.showPassword ? root.themeState.accentColor : root.themeState.subtextColor
                        font.family: root.monoFont
                        font.pixelSize: 9
                        font.bold: true
                    }

                    MouseArea {
                        id: visMouse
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

            // Caps Lock badge
            Rectangle {
                visible: typeof keyboard !== "undefined" && keyboard && keyboard.capsLock
                width: parent.width
                height: 26
                radius: 6
                color: root.themeState.surfaceAltColor
                border.width: 2
                border.color: root.themeState.warningColor

                Text {
                    anchors.centerIn: parent
                    text: "[!] CAPS LOCK ATIVADO"
                    color: root.themeState.warningColor
                    font.family: root.monoFont
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            // Tactile physical START button with ink shadow
            Item {
                width: parent.width
                height: 46

                Rectangle {
                    x: 3
                    y: 4
                    width: parent.width
                    height: 42
                    radius: 10
                    color: "#182018"
                }

                Rectangle {
                    id: startBtn
                    x: 0
                    y: btnMouse.pressed ? 2 : 0
                    width: parent.width
                    height: 42
                    radius: 10
                    color: root.themeState.accentColor
                    border.width: 2.5
                    border.color: "#182018"
                    opacity: root.loggingIn ? 0.75 : 1.0

                    Text {
                        anchors.centerIn: parent
                        text: root.loggingIn ? "CARREGANDO..." : "START // ENTRAR"
                        color: root.themeState.accentTextColor
                        font.family: root.monoFont
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 1.6
                    }

                    MouseArea {
                        id: btnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        enabled: !root.loggingIn
                        onClicked: root.submitLogin()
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
                font.family: root.monoFont
                font.pixelSize: 11
                font.bold: true
            }
        }
    }

    // Hand-inked moss tuft growing on top-right corner of the console
    Image {
        x: consoleBody.width - 96
        y: -4
        width: 82
        height: 28
        source: "../../assets/ornaments/moss-tuft.svg"
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
