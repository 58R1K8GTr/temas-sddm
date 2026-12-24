import QtQuick 2.0
import "../../utils/ColorManager.js" as ColorManager

Rectangle {
    id: root

    required property var themeState
    property string gothicFont: "NocturnaGothic"
    property string serifFont: "Cinzel"
    property string bodyFont: "Liberation Serif"
    property int panelWidth: 452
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

    width: root.panelWidth
    implicitHeight: Math.max(576, contentCol.implicitHeight + 116)
    radius: 10
    color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.92)
    border.width: 2
    border.color: root.hasError ? root.themeState.errorColor : root.themeState.borderColor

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

    // =========================================================================
    // USER'S GOTHIC CORNER & EDGE ORNAMENTS INSIDE THE LOGIN PANEL
    // =========================================================================
    TintedOrnament {
        x: 12; y: 12; width: 66; height: 68
        source: "../../assets/ornaments/nocturna-login-left-top-border.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.85
    }
    TintedOrnament {
        x: parent.width - width - 12; y: 12; width: 68; height: 66
        source: "../../assets/ornaments/nocturna-login-right-top-border.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.85
    }
    TintedOrnament {
        x: 12; y: parent.height - height - 12; width: 68; height: 66
        source: "../../assets/ornaments/nocturna-login-left-bottom-border.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.85
    }
    TintedOrnament {
        x: parent.width - width - 12; y: parent.height - height - 12; width: 66; height: 68
        source: "../../assets/ornaments/nocturna-login-right-bottom-border.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.85
    }

    // Top & bottom center edge ornaments
    TintedOrnament {
        anchors.top: parent.top
        anchors.topMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        width: 210
        height: 42
        source: "../../assets/ornaments/nocturna-login-top-or-bottom-separator.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.72
    }
    TintedOrnament {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        width: 210
        height: 42
        source: "../../assets/ornaments/nocturna-login-top-or-bottom-separator.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.72
    }

    // Left & right center edge vertical ornaments
    TintedOrnament {
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 138
        source: "../../assets/ornaments/nocturna-login-left-or-right-separator.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.72
    }
    TintedOrnament {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 138
        source: "../../assets/ornaments/nocturna-login-left-or-right-separator.svg"
        tintColor: root.themeState.accentColor
        opacity: 0.72
    }

    // Hidden repeater to read SDDM userModel roles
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
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 52
        anchors.rightMargin: 52
        spacing: 12

        // User's carved Gothic header ornament
        TintedOrnament {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 204
            height: 58
            source: "../../assets/ornaments/nocturna-login-header-separator.svg"
            tintColor: root.themeState.accentColor
            opacity: 0.92
        }

        // Readable Gothic sanctuary title
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Catedral de Nocturna"
            color: root.themeState.accentColor
            font.family: root.gothicFont
            font.pixelSize: 23
            font.letterSpacing: 1.2
        }

        // Rose-window backdrop + fleur-de-lis circular border + user portrait
        Item {
            visible: root.showUserAvatar
            anchors.horizontalCenter: parent.horizontalCenter
            width: 158
            height: 146

            // Gothic rose window tracery behind the portrait
            TintedOrnament {
                anchors.centerIn: parent
                width: 154
                height: 154
                source: "../../assets/ornaments/nocturna-window-circle.svg"
                tintColor: root.themeState.accentColor
                opacity: 0.22
            }

            // User's ornate circular fleur-de-lis border around the portrait
            TintedOrnament {
                anchors.centerIn: parent
                width: 126
                height: 126
                source: "../../assets/ornaments/nocturna-login-image-border2.svg"
                tintColor: root.themeState.accentColor
                opacity: 0.92
            }

            Rectangle {
                anchors.centerIn: parent
                width: 84
                height: 84
                radius: 42
                color: root.themeState.surfaceAltColor
                border.width: 2
                border.color: root.themeState.accentColor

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

                // Default Gothic initial crest ONLY when user has no personal photo
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: width / 2
                    color: root.themeState.surfaceColor
                    visible: !avatarCanvas.visible

                    Text {
                        anchors.centerIn: parent
                        text: root.selectedRealName !== ""
                            ? root.selectedRealName.charAt(0).toUpperCase()
                            : "N"
                        color: root.themeState.accentColor
                        font.family: root.gothicFont
                        font.pixelSize: 38
                    }
                }
            }
        }

        // User name & switcher (large legible font)
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            Rectangle {
                visible: userRepeater.count > 1
                width: 30
                height: 30
                radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: prevUMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                border.width: 1
                border.color: prevUMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

                Text {
                    anchors.centerIn: parent
                    text: "‹"
                    color: root.themeState.textColor
                    font.pixelSize: 18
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

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.selectedRealName || "Viajante"
                    color: root.themeState.textColor
                    font.family: root.gothicFont
                    font.pixelSize: 28
                }

                Text {
                    visible: root.selectedUser !== "" && root.selectedUser !== root.selectedRealName
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "@" + root.selectedUser
                    color: root.themeState.subtextColor
                    font.family: root.bodyFont
                    font.pixelSize: 14
                }
            }

            Rectangle {
                visible: userRepeater.count > 1
                width: 30
                height: 30
                radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: nextUMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                border.width: 1
                border.color: nextUMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

                Text {
                    anchors.centerIn: parent
                    text: "›"
                    color: root.themeState.textColor
                    font.pixelSize: 18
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

        // User's Gothic spear/fleur-de-lis separator between user and password
        TintedOrnament {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 220
            height: 44
            source: "../../assets/ornaments/nocturna-login-top-or-bottom-separator.svg"
            tintColor: root.themeState.accentColor
            opacity: 0.85
        }

        // Password field (legible 16px serif text)
        Rectangle {
            width: parent.width
            height: 48
            radius: 6
            color: root.themeState.surfaceAltColor
            border.width: passwordInput.activeFocus || root.hasError ? 2 : 1.5
            border.color: root.hasError
                ? root.themeState.errorColor
                : (passwordInput.activeFocus ? root.themeState.accentColor : root.themeState.borderColor)

            TextInput {
                id: passwordInput
                anchors.left: parent.left
                anchors.right: toggleVisBtn.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.leftMargin: 16
                anchors.rightMargin: 8

                color: root.themeState.textColor
                selectionColor: root.themeState.accentColor
                selectedTextColor: root.themeState.accentTextColor
                font.family: root.bodyFont
                font.pixelSize: 16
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
                    color: root.themeState.subtextColor
                    font.family: root.bodyFont
                    font.pixelSize: 15
                    font.italic: true
                    visible: passwordInput.text.length === 0
                }
            }

            Rectangle {
                id: toggleVisBtn
                width: 66
                height: 30
                radius: 4
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: visMouse.containsMouse ? root.themeState.surfaceColor : "transparent"
                border.width: 1
                border.color: root.showPassword ? root.themeState.accentColor : root.themeState.borderColor

                Text {
                    anchors.centerIn: parent
                    text: root.showPassword ? "Ocultar" : "Ver"
                    color: root.showPassword ? root.themeState.accentColor : root.themeState.subtextColor
                    font.family: root.serifFont
                    font.pixelSize: 12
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
            height: 30
            radius: 4
            color: root.themeState.surfaceAltColor
            border.width: 1
            border.color: root.themeState.warningColor

            Text {
                anchors.centerIn: parent
                text: "◆  CAPS LOCK ATIVADO  ◆"
                color: root.themeState.warningColor
                font.family: root.serifFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
        }

        // Gothic login button
        Rectangle {
            id: loginBtn
            width: parent.width
            height: 48
            radius: 6
            color: loginMouse.containsMouse ? "#B5CAFF" : root.themeState.accentColor
            border.width: 1.5
            border.color: "#EBF0FF"
            opacity: root.loggingIn ? 0.72 : (loginMouse.pressed ? 0.88 : 1.0)

            Text {
                anchors.centerIn: parent
                text: root.loggingIn ? "Abrindo..." : "Entrar"
                color: root.themeState.accentTextColor
                font.family: root.gothicFont
                font.pixelSize: 21
                font.letterSpacing: 1.6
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
            font.pixelSize: 14
            font.weight: Font.Medium
        }
    }
}
