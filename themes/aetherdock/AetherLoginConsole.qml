import QtQuick 2.15

Item {
    id: root

    property var themeState: null
    property string serifFont: "Cinzel"
    property string uiFont: "Liberation Serif"
    property bool allowEmptyPassword: false
    property bool clearPasswordOnError: true
    property bool capsLockActive: false
    property bool animationsEnabled: true

    property int selectedUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property string selectedUser: (userRepeater.count > 0 && selectedUserIndex >= 0 && selectedUserIndex < userRepeater.count && userRepeater.itemAt(selectedUserIndex))
        ? userRepeater.itemAt(selectedUserIndex).userName
        : ((typeof userModel !== "undefined" && userModel && userModel.lastUser) ? userModel.lastUser : "user")

    property bool showPassword: false
    property bool loggingIn: false
    property bool hasError: false
    property string statusMessage: ""
    property bool leverPulled: false

    signal loginSubmitted(string username, string password)

    Repeater {
        id: userRepeater
        model: typeof userModel !== "undefined" ? userModel : null
        delegate: Item {
            property string userName: name || ""
        }
    }

    function focusPassword() {
        passwordInput.forceActiveFocus()
    }

    function triggerLogin() {
        if (root.loggingIn) return
        if (!root.allowEmptyPassword && passwordInput.text.length === 0) {
            handleLoginFailed("INSIRA A CHAVE DE ACESSO")
            return
        }
        root.hasError = false
        root.statusMessage = ""
        root.loggingIn = true
        root.leverPulled = true
        submitDelay.restart()
    }

    function handleLoginFailed(msg) {
        root.loggingIn = false
        root.leverPulled = false
        root.hasError = true
        root.statusMessage = msg || "FALHA NA AUTENTICAÇÃO"
        if (root.clearPasswordOnError) {
            passwordInput.text = ""
        }
        if (root.animationsEnabled) {
            shakeAnim.restart()
            sparkFlashAnim.restart()
        }
        errorSparkTimer.restart()
        passwordInput.forceActiveFocus()
    }

    function handleLoginSucceeded() {
        root.loggingIn = false
        root.hasError = false
        root.statusMessage = "ACESSO AUTORIZADO"
    }

    Timer {
        id: submitDelay
        interval: 220
        onTriggered: root.loginSubmitted(root.selectedUser, passwordInput.text)
    }

    Timer {
        id: errorSparkTimer
        interval: 2400
        onTriggered: root.hasError = false
    }

    // Console container with horizontal shake transform on auth failure
    Item {
        id: shakeContainer
        anchors.fill: parent
        property real shakeOffset: 0
        transform: Translate { x: shakeContainer.shakeOffset }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shakeContainer; property: "shakeOffset"; to: 12; duration: 45 }
            NumberAnimation { target: shakeContainer; property: "shakeOffset"; to: -11; duration: 50 }
            NumberAnimation { target: shakeContainer; property: "shakeOffset"; to: 9; duration: 45 }
            NumberAnimation { target: shakeContainer; property: "shakeOffset"; to: -7; duration: 45 }
            NumberAnimation { target: shakeContainer; property: "shakeOffset"; to: 4; duration: 40 }
            NumberAnimation { target: shakeContainer; property: "shakeOffset"; to: 0; duration: 40 }
        }

        // Main riveted wood & brass console frame (1248x832)
        Image {
            id: consoleFrame
            anchors.fill: parent
            source: "../../assets/imagens_png/aetherdock-login-console-frame.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        readonly property real px: consoleFrame.x + (consoleFrame.width - consoleFrame.paintedWidth) / 2
        readonly property real py: consoleFrame.y + (consoleFrame.height - consoleFrame.paintedHeight) / 2
        readonly property real pw: consoleFrame.paintedWidth
        readonly property real ph: consoleFrame.paintedHeight

        // 1. TOP BRASS NAMEPLATE -> USERNAME SELECTOR
        Item {
            id: userPlate
            x: Math.round(shakeContainer.px + shakeContainer.pw * 0.31)
            y: Math.round(shakeContainer.py + shakeContainer.ph * 0.145)
            width: Math.round(shakeContainer.pw * 0.44)
            height: Math.round(shakeContainer.ph * 0.13)

            Row {
                anchors.centerIn: parent
                spacing: 12

                Text {
                    visible: userRepeater.count > 1
                    anchors.verticalCenter: parent.verticalCenter
                    text: "◀"
                    color: "#3A2310"
                    font.pixelSize: Math.max(10, Math.round(userPlate.height * 0.28))
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (userRepeater.count > 0) {
                                root.selectedUserIndex = (root.selectedUserIndex - 1 + userRepeater.count) % userRepeater.count
                            }
                        }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.selectedUser.toUpperCase()
                    color: "#281709"
                    font.family: root.serifFont
                    font.pixelSize: Math.max(12, Math.round(userPlate.height * 0.40))
                    font.bold: true
                    font.letterSpacing: 1.5
                }

                Text {
                    visible: userRepeater.count > 1
                    anchors.verticalCenter: parent.verticalCenter
                    text: "▶"
                    color: "#3A2310"
                    font.pixelSize: Math.max(10, Math.round(userPlate.height * 0.28))
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (userRepeater.count > 0) {
                                root.selectedUserIndex = (root.selectedUserIndex + 1) % userRepeater.count
                            }
                        }
                    }
                }
            }
        }

        // 2. EDISON CAPSLOCK BULB (screw base seated cleanly inside socket at cx=0.858, cy=0.252)
        Item {
            id: bulbSocket
            width: Math.round(shakeContainer.pw * 0.132)
            height: width
            x: Math.round(shakeContainer.px + shakeContainer.pw * 0.858 - width / 2)
            y: Math.round(shakeContainer.py + shakeContainer.ph * 0.252 - height / 2)

            Image {
                anchors.fill: parent
                source: "../../assets/imagens_png/aetherdock-caps-bulb-off.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: !root.capsLockActive
            }

            Image {
                id: bulbOnImg
                anchors.fill: parent
                source: "../../assets/imagens_png/aetherdock-caps_bulb_on.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: root.capsLockActive
                opacity: 1.0

                SequentialAnimation on opacity {
                    running: root.capsLockActive && root.animationsEnabled
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.78; to: 1.0; duration: 950; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.0; to: 0.78; duration: 950; easing.type: Easing.InOutSine }
                }
            }
        }

        // 3. VACUUM-TUBE PASSWORD INPUT (fitted seamlessly across BOTH brass collars of the cutout)
        Item {
            id: tubeSlot
            width: Math.round(shakeContainer.pw * 0.785)
            height: Math.round(width * (512.0 / 2048.0))
            x: Math.round(shakeContainer.px + shakeContainer.pw * 0.532 - width / 2)
            y: Math.round(shakeContainer.py + shakeContainer.ph * 0.476 - height / 2)

            Image {
                anchors.fill: parent
                source: "../../assets/imagens_png/aetherdock-password-tube-input.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            // Warm glowing filament overlay: shown whenever there is text in the password input
            Image {
                id: tubeGlow
                anchors.fill: parent
                source: "../../assets/imagens_png/aetherdock-tube-glow-focus.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                property real pulseVal: 1.0
                opacity: passwordInput.text.length > 0 ? pulseVal : 0.0
                Behavior on opacity { NumberAnimation { duration: 220 } }

                SequentialAnimation on pulseVal {
                    running: passwordInput.text.length > 0 && root.animationsEnabled
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.72; to: 1.0; duration: 1100; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.0; to: 0.72; duration: 1100; easing.type: Easing.InOutSine }
                }
            }

            // Error electric sparks overlay with fast flash burst
            Image {
                id: errorSparks
                anchors.fill: parent
                source: "../../assets/imagens_png/aetherdock-error-sparks.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                opacity: 0.0

                SequentialAnimation {
                    id: sparkFlashAnim
                    NumberAnimation { target: errorSparks; property: "opacity"; from: 0.0; to: 1.0; duration: 70 }
                    NumberAnimation { target: errorSparks; property: "opacity"; to: 0.35; duration: 90 }
                    NumberAnimation { target: errorSparks; property: "opacity"; to: 1.0; duration: 70 }
                    PauseAnimation { duration: 900 }
                    NumberAnimation { target: errorSparks; property: "opacity"; to: 0.0; duration: 450 }
                }
            }

            // Glass chamber TextInput (centered cleanly between brass end-caps)
            Item {
                x: Math.round(parent.width * 0.285)
                y: Math.round(parent.height * 0.27)
                width: Math.round(parent.width * 0.49)
                height: Math.round(parent.height * 0.46)

                TextInput {
                    id: passwordInput
                    anchors.fill: parent
                    anchors.rightMargin: 22
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    color: "#2E1A0A"
                    selectionColor: "#D48832"
                    selectedTextColor: "#FFF5E0"
                    font.family: root.serifFont
                    font.pixelSize: Math.max(10, Math.round(parent.height * 0.38))
                    font.bold: true
                    clip: true

                    Text {
                        visible: passwordInput.text.length === 0
                        anchors.centerIn: parent
                        text: "PALAVRA-CHAVE"
                        color: "#7A5834"
                        opacity: 0.72
                        font.family: root.serifFont
                        font.pixelSize: Math.max(8, Math.round(parent.height * 0.30))
                        font.letterSpacing: 1.2
                    }

                    Keys.onReturnPressed: root.triggerLogin()
                    Keys.onEnterPressed: root.triggerLogin()
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.showPassword ? "◉" : "◎"
                    color: "#5E3C1D"
                    font.pixelSize: 12
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -5
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.showPassword = !root.showPassword
                    }
                }
            }
        }

        // Status message between tube and lever
        Text {
            visible: root.statusMessage.length > 0
            anchors.horizontalCenter: tubeSlot.horizontalCenter
            y: Math.round(shakeContainer.py + shakeContainer.ph * 0.595)
            text: root.statusMessage
            color: root.hasError ? "#FF8B6B" : "#F5D28C"
            font.family: root.serifFont
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 1.0
        }

        // 4. MECHANICAL PULL-LEVER LOGIN BUTTON (rosette & T-bracket aligned exact rim-to-rim)
        Item {
            id: leverBtn
            width: Math.round(shakeContainer.pw * 0.71)
            height: Math.round(width * (576.0 / 873.0))
            x: Math.round(shakeContainer.px + shakeContainer.pw * 0.576 - width / 2)
            y: Math.round(shakeContainer.py + shakeContainer.ph * 0.758 - height * 0.515)

            Image {
                anchors.fill: parent
                source: (root.leverPulled || leverMouse.pressed)
                    ? "../../assets/imagens_png/aetherdock-login_lever_pressed.png"
                    : "../../assets/imagens_png/aetherdock-login_lever_button.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            MouseArea {
                id: leverMouse
                anchors.fill: parent
                anchors.topMargin: Math.round(parent.height * 0.18)
                anchors.bottomMargin: Math.round(parent.height * 0.28)
                cursorShape: Qt.PointingHandCursor
                onClicked: root.triggerLogin()
            }
        }
    }
}
