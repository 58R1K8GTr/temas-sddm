import QtQuick 2.0
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    FontLoader {
        id: nocturnaGothic
        source: "../../assets/fonts/NocturnaGothic.otf"
    }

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

    readonly property string gothicFont: nocturnaGothic.status === FontLoader.Ready ? nocturnaGothic.name : "Cinzel"
    readonly property string serifFont: "Cinzel"
    readonly property string bodyFont: "Liberation Serif"

    readonly property bool enableAnimations: ColorManager.boolConfig(root.cfg, "enableAnimations", true)
    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.22)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool showUserAvatar: ColorManager.boolConfig(root.cfg, "showUserAvatar", true)
    readonly property bool ignoreDefaultFaceIcon: ColorManager.boolConfig(root.cfg, "ignoreDefaultFaceIcon", true)
    readonly property bool showKeyboardLayout: ColorManager.boolConfig(root.cfg, "showKeyboardLayout", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)

    // Enlarged login panel so all Gothic ornaments fit comfortably inside
    readonly property int configuredWidth: ColorManager.intConfig(root.cfg, "cardWidth", 360)
    readonly property int panelWidth: Math.max(420, Math.min(Math.max(configuredWidth + 92, 452), root.width - 48))

    function focusPassword() { loginPanel.focusPassword() }
    function handleLoginFailed(msg) { loginPanel.handleLoginFailed(msg) }
    function handleLoginSucceeded() { loginPanel.handleLoginSucceeded() }

    // Permanent Nocturna storm cathedral wallpaper
    Image {
        anchors.fill: parent
        source: "../../assets/wallpapers/wallhaven-0wxo3r_1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Dark storm vignette for moody Gothic depth
    Rectangle {
        anchors.fill: parent
        color: root.themeState.bgColor
        opacity: Math.min(0.42, root.overlayOpacity + 0.08)
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#78060812" }
            GradientStop { position: 0.45; color: "#180B1022" }
            GradientStop { position: 1.0; color: "#88060812" }
        }
    }

    // Gothic storm atmosphere (user's raio.png lightning, sea mist, rain, gliding ravens)
    NocturnaAtmosphere {
        anchors.fill: parent
        animationsEnabled: root.enableAnimations
    }

    // Top-right Gothic keyboard layout pill
    Rectangle {
        visible: root.showKeyboardLayout && typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 22
        width: keyRow.implicitWidth + 24
        height: 36
        radius: 5
        color: layoutMouse.containsMouse
            ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.94)
            : ColorManager.withAlpha(root.themeState.surfaceColor, 0.88)
        border.width: 1.5
        border.color: layoutMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

        Row {
            id: keyRow
            anchors.centerIn: parent
            spacing: 7

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "◆"
                color: root.themeState.accentColor
                font.pixelSize: 10
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
                    ? ("Teclado: " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase())
                    : "Teclado"
                color: root.themeState.textColor
                font.family: root.serifFont
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }

        MouseArea {
            id: layoutMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 1) {
                    keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
                }
                loginPanel.focusPassword()
            }
        }
    }

    // Top-left Gothic clock shrine (leaves central cathedral spires open)
    NocturnaClockPanel {
        id: clockPanel
        x: root.wideLayout ? 34 : Math.round((root.width - width) / 2)
        y: root.wideLayout ? 28 : Math.max(16, Math.round(root.height * 0.03))
        themeState: root.themeState
        gothicFont: root.gothicFont
        serifFont: root.serifFont
        use24h: root.use24hClock
        hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
        panelWidth: root.wideLayout ? 326 : root.panelWidth
    }

    // Right-side enlarged Gothic login sanctuary
    NocturnaLoginPanel {
        id: loginPanel
        x: root.wideLayout ? (root.width - width - 38) : Math.round((root.width - width) / 2)
        y: root.wideLayout
            ? Math.round((root.height - height) / 2)
            : Math.min(root.height - height - 74, clockPanel.y + clockPanel.height + 12)
        themeState: root.themeState
        gothicFont: root.gothicFont
        serifFont: root.serifFont
        bodyFont: root.bodyFont
        panelWidth: root.panelWidth
        showUserAvatar: root.showUserAvatar
        ignoreDefaultFaceIcon: root.ignoreDefaultFaceIcon
        allowEmptyPassword: root.allowEmptyPassword
        clearPasswordOnError: root.clearPasswordOnError

        onLoginSubmitted: function(username, password) {
            root.loginSubmitted(username, password)
        }
    }

    // Bottom-left Gothic session selector
    Rectangle {
        visible: root.sessionCount > 0
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 22
        width: sessionRow.implicitWidth + 24
        height: 40
        radius: 5
        color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.90)
        border.width: 1.5
        border.color: root.themeState.borderColor

        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 10

            Rectangle {
                visible: root.sessionCount > 1
                width: 24
                height: 24
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: prevSesMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                border.width: 1
                border.color: prevSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

                Text {
                    anchors.centerIn: parent
                    text: "‹"
                    color: prevSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
                    font.pixelSize: 16
                }

                MouseArea {
                    id: prevSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.sessionPrevRequested()
                        loginPanel.focusPassword()
                    }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Sessão: " + root.selectedSessionName
                color: root.themeState.textColor
                font.family: root.serifFont
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Rectangle {
                visible: root.sessionCount > 1
                width: 24
                height: 24
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: nextSesMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                border.width: 1
                border.color: nextSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

                Text {
                    anchors.centerIn: parent
                    text: "›"
                    color: nextSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
                    font.pixelSize: 16
                }

                MouseArea {
                    id: nextSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.sessionNextRequested()
                        loginPanel.focusPassword()
                    }
                }
            }
        }
    }

    // Bottom-right Gothic power controls
    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 22
        spacing: 10

        Repeater {
            model: [
                { key: "suspend", label: "Suspender", can: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true), accent: root.themeState.accentColor },
                { key: "reboot",  label: "Reiniciar", can: (typeof sddm !== "undefined" && sddm ? sddm.canReboot : true),  accent: root.themeState.warningColor },
                { key: "power",   label: "Desligar",  can: (typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true), accent: root.themeState.errorColor }
            ]
            delegate: Rectangle {
                id: pBtn
                property var btnData: modelData
                enabled: btnData.can
                opacity: enabled ? 1.0 : 0.45
                height: 40
                width: btnRow.implicitWidth + 26
                radius: 5
                color: pMouse.containsMouse
                    ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.96)
                    : ColorManager.withAlpha(root.themeState.surfaceColor, 0.90)
                border.width: 1.5
                border.color: pMouse.containsMouse ? btnData.accent : root.themeState.borderColor

                Row {
                    id: btnRow
                    anchors.centerIn: parent
                    spacing: 8

                    Canvas {
                        id: iconCanvas
                        width: 14
                        height: 14
                        anchors.verticalCenter: parent.verticalCenter
                        property color drawColor: pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.accentColor
                        onDrawColorChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = drawColor
                            ctx.fillStyle = drawColor
                            ctx.lineWidth = 1.6
                            ctx.lineCap = "round"

                            if (pBtn.btnData.key === "suspend") {
                                ctx.beginPath()
                                ctx.arc(7, 7, 5, 0.4, Math.PI * 1.65)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(9.5, 4.5, 1.1, 0, Math.PI * 2)
                                ctx.fill()
                            } else if (pBtn.btnData.key === "reboot") {
                                ctx.beginPath()
                                ctx.arc(7, 7, 4.8, 0.3, Math.PI * 1.75)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(11.5, 2.5)
                                ctx.lineTo(12, 6)
                                ctx.lineTo(8.5, 5.5)
                                ctx.stroke()
                            } else {
                                ctx.beginPath()
                                ctx.arc(7, 7.5, 4.8, -Math.PI * 0.32, Math.PI * 1.32)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(7, 1.5)
                                ctx.lineTo(7, 6.5)
                                ctx.stroke()
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: pBtn.btnData.label
                        color: pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.textColor
                        font.family: root.serifFont
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                }

                MouseArea {
                    id: pMouse
                    anchors.fill: parent
                    enabled: pBtn.enabled
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (pBtn.btnData.key === "suspend") root.suspendRequested()
                        else if (pBtn.btnData.key === "reboot") root.rebootRequested()
                        else root.powerOffRequested()
                    }
                }
            }
        }
    }
}
