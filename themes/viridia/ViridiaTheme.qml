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

    readonly property string monoFont: "Roboto Mono"
    readonly property string uiFont: "Adwaita Sans"

    readonly property bool enableAnimations: ColorManager.boolConfig(root.cfg, "enableAnimations", true)
    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.18)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool showUserAvatar: ColorManager.boolConfig(root.cfg, "showUserAvatar", true)
    readonly property bool ignoreDefaultFaceIcon: ColorManager.boolConfig(root.cfg, "ignoreDefaultFaceIcon", true)
    readonly property bool showKeyboardLayout: ColorManager.boolConfig(root.cfg, "showKeyboardLayout", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)
    readonly property int configuredCardWidth: ColorManager.intConfig(root.cfg, "cardWidth", 360)
    readonly property int cardWidth: Math.max(300, Math.min(configuredCardWidth, root.width - 48))

    function focusPassword() {
        loginConsole.focusPassword()
    }

    function handleLoginFailed(msg) {
        loginConsole.handleLoginFailed(msg)
    }

    function handleLoginSucceeded() {
        loginConsole.handleLoginSucceeded()
    }

    // Permanent Viridia wallpaper (cannot be overridden via theme.conf)
    Image {
        anchors.fill: parent
        source: "../../assets/wallpapers/wallhaven-jexerw_1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    Rectangle {
        anchors.fill: parent
        color: root.themeState.bgColor
        opacity: root.overlayOpacity
    }

    // All-green fireflies fading in and out smoothly
    FirefliesLayer {
        anchors.fill: parent
        fireflyColor: root.themeState.fireflyColor
        animationsEnabled: root.enableAnimations
    }

    // Periodic wind gusts, wind-reactive falling leaves, and swaying ferns/plants
    ViridiaAtmosphere {
        anchors.fill: parent
        animationsEnabled: root.enableAnimations
    }

    // Top-right keyboard layout pill in bold-inked tactile cartridge style
    Item {
        visible: root.showKeyboardLayout && typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 22
        width: layoutLabel.implicitWidth + 30
        height: 36

        Rectangle {
            x: 3
            y: 4
            width: parent.width
            height: 32
            radius: 8
            color: "#AA090F0A"
        }

        Rectangle {
            x: 0
            y: layoutMouse.pressed ? 2 : 0
            width: parent.width
            height: 32
            radius: 8
            color: layoutMouse.containsMouse
                ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.96)
                : ColorManager.withAlpha(root.themeState.surfaceColor, 0.92)
            border.width: 2.5
            border.color: layoutMouse.containsMouse ? root.themeState.accentColor : "#182018"

            Text {
                id: layoutLabel
                anchors.centerIn: parent
                text: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
                    ? ("KEY // " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase())
                    : "KEY"
                color: layoutMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
                font.family: root.monoFont
                font.pixelSize: 11
                font.bold: true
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
                    loginConsole.focusPassword()
                }
            }
        }
    }

    // Retro SPIRITS LCD clock anchored top-left (leaves center Game Boy & stream open)
    ViridiaClockWidget {
        id: clockWidget
        x: root.wideLayout ? 34 : Math.round((root.width - width) / 2)
        y: root.wideLayout ? 28 : Math.max(20, Math.round(root.height * 0.05))
        themeState: root.themeState
        monoFont: root.monoFont
        use24h: root.use24hClock
        hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
        widgetWidth: root.wideLayout ? Math.min(340, root.cardWidth) : root.cardWidth
    }

    // Handheld login console anchored right-side vertically centered (leaves center open)
    ViridiaLoginConsole {
        id: loginConsole
        x: root.wideLayout ? (root.width - width - 38) : Math.round((root.width - width) / 2)
        y: root.wideLayout
            ? Math.round((root.height - height) / 2)
            : Math.min(root.height - height - 74, clockWidget.y + clockWidget.height + 16)
        themeState: root.themeState
        monoFont: root.monoFont
        uiFont: root.uiFont
        cardWidth: root.cardWidth
        showUserAvatar: root.showUserAvatar
        ignoreDefaultFaceIcon: root.ignoreDefaultFaceIcon
        allowEmptyPassword: root.allowEmptyPassword
        clearPasswordOnError: root.clearPasswordOnError

        onLoginSubmitted: function(username, password) {
            root.loginSubmitted(username, password)
        }
    }

    // Bottom-left session pill in bold-inked cartridge style with hard ink shadow
    Item {
        visible: root.sessionCount > 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 22
        width: sessionRow.implicitWidth + 26
        height: 40

        Rectangle {
            x: 3
            y: 4
            width: parent.width
            height: 36
            radius: 8
            color: "#AA090F0A"
        }

        Rectangle {
            x: 0
            y: 0
            width: parent.width
            height: 36
            radius: 8
            color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.92)
            border.width: 2.5
            border.color: "#182018"

            Row {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    width: 22
                    height: 22
                    radius: 5
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: root.sessionCount > 1
                    opacity: enabled ? 1.0 : 0.35
                    color: prevSesMouse.containsMouse && enabled ? root.themeState.accentColor : root.themeState.surfaceAltColor
                    border.width: 1.5
                    border.color: "#182018"

                    Text {
                        anchors.centerIn: parent
                        text: "◀"
                        color: prevSesMouse.containsMouse && parent.enabled ? root.themeState.accentTextColor : root.themeState.textColor
                        font.family: root.monoFont
                        font.pixelSize: 10
                    }

                    MouseArea {
                        id: prevSesMouse
                        anchors.fill: parent
                        enabled: parent.enabled
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            root.sessionPrevRequested()
                            loginConsole.focusPassword()
                        }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "CART // " + root.selectedSessionName.toUpperCase()
                    color: root.themeState.textColor
                    font.family: root.monoFont
                    font.pixelSize: 11
                    font.bold: true
                }

                Rectangle {
                    width: 22
                    height: 22
                    radius: 5
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: root.sessionCount > 1
                    opacity: enabled ? 1.0 : 0.35
                    color: nextSesMouse.containsMouse && enabled ? root.themeState.accentColor : root.themeState.surfaceAltColor
                    border.width: 1.5
                    border.color: "#182018"

                    Text {
                        anchors.centerIn: parent
                        text: "▶"
                        color: nextSesMouse.containsMouse && parent.enabled ? root.themeState.accentTextColor : root.themeState.textColor
                        font.family: root.monoFont
                        font.pixelSize: 10
                    }

                    MouseArea {
                        id: nextSesMouse
                        anchors.fill: parent
                        enabled: parent.enabled
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            root.sessionNextRequested()
                            loginConsole.focusPassword()
                        }
                    }
                }
            }
        }
    }

    // Bottom-right tactile hand-inked cartridge power controls
    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 22
        width: implicitWidth
        height: 40
        spacing: 10

        Repeater {
            model: [
                { key: "suspend", label: "SLEEP", can: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true), accent: root.themeState.accentColor },
                { key: "reboot",  label: "RESET", can: (typeof sddm !== "undefined" && sddm ? sddm.canReboot : true),  accent: root.themeState.warningColor },
                { key: "power",   label: "POWER", can: (typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true), accent: root.themeState.errorColor }
            ]
            delegate: Item {
                id: vBtn
                property var btnData: modelData
                enabled: btnData.can
                opacity: enabled ? 1.0 : 0.45
                width: vBtnRow.implicitWidth + 24
                height: 40

                // Hard ink drop shadow matching Viridia handheld chassis
                Rectangle {
                    x: 3
                    y: 4
                    width: parent.width
                    height: 36
                    radius: 8
                    color: "#AA090F0A"
                }

                Rectangle {
                    x: 0
                    y: vMouse.pressed ? 2 : 0
                    width: parent.width
                    height: 36
                    radius: 8
                    color: vMouse.containsMouse
                        ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.96)
                        : ColorManager.withAlpha(root.themeState.surfaceColor, 0.92)
                    border.width: 2.5
                    border.color: vMouse.containsMouse ? vBtn.btnData.accent : "#182018"

                    Row {
                        id: vBtnRow
                        anchors.centerIn: parent
                        spacing: 7

                        Canvas {
                            width: 13
                            height: 13
                            anchors.verticalCenter: parent.verticalCenter
                            property color iconCol: vMouse.containsMouse ? vBtn.btnData.accent : root.themeState.accentColor
                            onIconColChanged: requestPaint()

                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)
                                ctx.strokeStyle = iconCol
                                ctx.fillStyle = iconCol
                                ctx.lineWidth = 2.0
                                ctx.lineCap = "square"

                                if (vBtn.btnData.key === "suspend") {
                                    // Retro Z sleep glyph
                                    ctx.beginPath()
                                    ctx.moveTo(2, 3)
                                    ctx.lineTo(10, 3)
                                    ctx.lineTo(2, 10)
                                    ctx.lineTo(10, 10)
                                    ctx.stroke()
                                } else if (vBtn.btnData.key === "reboot") {
                                    // Square retro reset loop
                                    ctx.beginPath()
                                    ctx.moveTo(10, 4)
                                    ctx.lineTo(3, 4)
                                    ctx.lineTo(3, 10)
                                    ctx.lineTo(10, 10)
                                    ctx.lineTo(10, 7)
                                    ctx.stroke()
                                    ctx.fillRect(8, 2, 3, 3)
                                } else {
                                    // Power switch glyph
                                    ctx.beginPath()
                                    ctx.arc(6.5, 7, 4.2, -Math.PI * 0.3, Math.PI * 1.3)
                                    ctx.stroke()
                                    ctx.beginPath()
                                    ctx.moveTo(6.5, 1.5)
                                    ctx.lineTo(6.5, 6)
                                    ctx.stroke()
                                }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: vBtn.btnData.label
                            color: vMouse.containsMouse ? vBtn.btnData.accent : root.themeState.textColor
                            font.family: root.monoFont
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    MouseArea {
                        id: vMouse
                        anchors.fill: parent
                        enabled: vBtn.enabled
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (vBtn.btnData.key === "suspend") root.suspendRequested()
                            else if (vBtn.btnData.key === "reboot") root.rebootRequested()
                            else root.powerOffRequested()
                        }
                    }
                }
            }
        }
    }
}
