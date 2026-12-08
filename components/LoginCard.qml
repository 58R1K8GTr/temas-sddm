import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Rectangle {
    id: root

    required property var themeState
    property string fantasyFont: "Cinzel"
    property string uiFont: "Adwaita Sans"
    property int cardWidth: 390
    property int cardRadius: 16
    property real surfaceOpacity: 0.90
    property bool showUserAvatar: true
    property bool ignoreDefaultFaceIcon: true
    property bool showOrnaments: true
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
    implicitHeight: cardCol.implicitHeight + 60
    radius: root.cardRadius
    color: ColorManager.withAlpha(root.themeState.surfaceColor, root.surfaceOpacity)
    border.width: 1.5
    border.color: root.hasError ? root.themeState.errorColor : root.themeState.borderColor

    // Hidden image probe to load & measure user avatar before drawing inside circular Canvas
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
        root.statusMessage = root.themeState.activeTheme === "viridia"
            ? "Portal das águas verdes aberto..."
            : "Bem-vinda de volta ao bosque..."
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
            root.statusMessage = "Digite sua senha para abrir o portal."
            passwordInput.forceActiveFocus()
            return
        }
        root.clearStatus()
        root.loggingIn = true
        root.loginSubmitted(user, pass)
    }

    // Subtle inner frame line
    Rectangle {
        anchors.fill: parent
        anchors.margins: 7
        radius: Math.max(4, root.cardRadius - 5)
        color: "transparent"
        border.width: 1
        border.color: ColorManager.withAlpha(root.themeState.accentColor, 0.25)
    }

    // Four botanical filigree corners
    Item {
        visible: root.showOrnaments
        anchors.fill: parent

        Repeater {
            model: [
                { ax: 0, ay: 0, rot: 0 },
                { ax: 1, ay: 0, rot: 90 },
                { ax: 1, ay: 1, rot: 180 },
                { ax: 0, ay: 1, rot: 270 }
            ]
            delegate: Item {
                width: 34
                height: 34
                x: modelData.ax === 0 ? 6 : (parent.width - width - 6)
                y: modelData.ay === 0 ? 6 : (parent.height - height - 6)
                rotation: modelData.rot

                Image {
                    anchors.fill: parent
                    source: ColorManager.cornerFiligreeSvg(root.themeState.accentColor)
                    fillMode: Image.PreserveAspectFit
                    opacity: 0.78
                    smooth: true
                }
            }
        }

        // White forest blossom tucked at top-left edge
        Image {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.topMargin: -14
            anchors.leftMargin: -12
            width: 38
            height: 38
            source: "../assets/ornaments/blossom.svg"
            fillMode: Image.PreserveAspectFit
            rotation: -16
            smooth: true
        }
    }

    // Hidden repeater to read SDDM userModel roles cleanly
    Repeater {
        id: userRepeater
        model: typeof userModel !== "undefined" ? userModel : null
        delegate: Item {
            property string userName: name || ""
            property string userRealName: (typeof realName !== "undefined" && realName) ? realName : (name || "")
            property string userIcon: (typeof icon !== "undefined" && icon) ? icon : ""
        }
    }

    Column {
        id: cardCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 30
        spacing: 15

        // Ornamental header divider
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            Rectangle {
                width: 34
                height: 1
                anchors.verticalCenter: parent.verticalCenter
                color: root.themeState.accentColor
                opacity: 0.6
            }

            Text {
                text: root.themeState.activeTheme === "viridia"
                    ? "✦  SANTUÁRIO DOS ESPOROS  ✦"
                    : "✦  PORTAL DO BOSQUE  ✦"
                color: root.themeState.accentColor
                font.family: root.fantasyFont
                font.pixelSize: 10
                font.letterSpacing: 1.6
            }

            Rectangle {
                width: 34
                height: 1
                anchors.verticalCenter: parent.verticalCenter
                color: root.themeState.accentColor
                opacity: 0.6
            }
        }

        // User avatar + name selector
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            width: parent.width

            Rectangle {
                visible: root.showUserAvatar
                width: 78
                height: 78
                radius: 39
                anchors.horizontalCenter: parent.horizontalCenter
                color: root.themeState.surfaceAltColor
                border.width: 2
                border.color: root.themeState.accentColor

                // True circular clip via Canvas so user photos ALWAYS stay inside the circle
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
                        var r = Math.min(width, height) / 2
                        ctx.save()
                        ctx.beginPath()
                        ctx.arc(width / 2, height / 2, r, 0, Math.PI * 2)
                        ctx.closePath()
                        ctx.clip()

                        var scale = Math.max(width / iw, height / ih)
                        var dw = iw * scale
                        var dh = ih * scale
                        ctx.drawImage(src, (width - dw) / 2, (height - dh) / 2, dw, dh)
                        ctx.restore()
                    }
                }

                // Default theme avatar badge: ONLY shown when user has NO personal profile photo
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: width / 2
                    color: root.themeState.accentColor
                    visible: !avatarCanvas.visible

                    Text {
                        anchors.centerIn: parent
                        text: root.selectedRealName !== ""
                            ? root.selectedRealName.charAt(0).toUpperCase()
                            : (root.themeState.activeTheme === "viridia" ? "V" : "A")
                        color: root.themeState.accentTextColor
                        font.family: root.fantasyFont
                        font.pixelSize: 30
                        font.weight: Font.Bold
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10

                Rectangle {
                    visible: userRepeater.count > 1
                    width: 28
                    height: 28
                    radius: 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: prevUserMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                    border.width: 1
                    border.color: root.themeState.borderColor

                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: root.themeState.textColor
                        font.family: root.uiFont
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: prevUserMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.prevUser()
                            root.focusPassword()
                        }
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.selectedRealName || "Viajante"
                        color: root.themeState.textColor
                        font.family: root.fantasyFont
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                    }

                    Text {
                        visible: root.selectedUser !== "" && root.selectedUser !== root.selectedRealName
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "@" + root.selectedUser
                        color: root.themeState.subtextColor
                        font.family: root.uiFont
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    visible: userRepeater.count > 1
                    width: 28
                    height: 28
                    radius: 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: nextUserMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                    border.width: 1
                    border.color: root.themeState.borderColor

                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: root.themeState.textColor
                        font.family: root.uiFont
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: nextUserMouse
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

        // Password box
        Rectangle {
            id: passwordBox
            width: parent.width
            height: 46
            radius: 12
            color: root.themeState.surfaceAltColor
            border.width: passwordInput.activeFocus || root.hasError ? 2 : 1
            border.color: root.hasError
                ? root.themeState.errorColor
                : (passwordInput.activeFocus ? root.themeState.accentColor : root.themeState.borderColor)

            TextInput {
                id: passwordInput
                anchors.left: parent.left
                anchors.right: toggleVisBtn.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.leftMargin: 14
                anchors.rightMargin: 8

                color: root.themeState.textColor
                selectionColor: root.themeState.accentColor
                selectedTextColor: root.themeState.accentTextColor
                font.family: root.uiFont
                font.pixelSize: 15
                echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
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
                    text: "Palavra-chave..."
                    color: root.themeState.subtextColor
                    font.family: root.uiFont
                    font.pixelSize: 13
                    font.italic: true
                    visible: passwordInput.text.length === 0
                }
            }

            Rectangle {
                id: toggleVisBtn
                width: 44
                height: 28
                radius: 8
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: visMouse.containsMouse ? root.themeState.surfaceColor : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: root.showPassword ? "Ocultar" : "Ver"
                    color: root.showPassword ? root.themeState.accentColor : root.themeState.subtextColor
                    font.family: root.uiFont
                    font.pixelSize: 10
                    font.weight: Font.Medium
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

        // Caps Lock warning
        Rectangle {
            visible: typeof keyboard !== "undefined" && keyboard && keyboard.capsLock
            width: parent.width
            height: 28
            radius: 8
            color: root.themeState.surfaceAltColor
            border.width: 1
            border.color: root.themeState.warningColor

            Text {
                anchors.centerIn: parent
                text: "✦  Caps Lock ativado  ✦"
                color: root.themeState.warningColor
                font.family: root.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }

        // Login button
        Rectangle {
            id: loginBtn
            width: parent.width
            height: 44
            radius: 12
            color: root.themeState.accentColor
            opacity: root.loggingIn ? 0.72 : (loginMouse.pressed ? 0.85 : (loginMouse.containsMouse ? 0.94 : 1.0))

            Text {
                anchors.centerIn: parent
                text: root.loggingIn ? "Despertando..." : "Entrar"
                color: root.themeState.accentTextColor
                font.family: root.fantasyFont
                font.pixelSize: 14
                font.weight: Font.Bold
                font.letterSpacing: 1.4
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
            font.family: root.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }
}
