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

    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.18)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool showUserAvatar: ColorManager.boolConfig(root.cfg, "showUserAvatar", true)
    readonly property bool ignoreDefaultFaceIcon: ColorManager.boolConfig(root.cfg, "ignoreDefaultFaceIcon", true)
    readonly property bool showKeyboardLayout: ColorManager.boolConfig(root.cfg, "showKeyboardLayout", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)
    readonly property int configuredCardWidth: ColorManager.intConfig(root.cfg, "cardWidth", 390)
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

    // All-green spores/fireflies fading in and out smoothly
    FirefliesLayer {
        anchors.fill: parent
        fireflyColor: root.themeState.fireflyColor
    }

    // Bold hand-inked lantern & glowing forest mushrooms matching the artist's style
    ViridiaOrnaments {
        anchors.fill: parent
        themeState: root.themeState
    }

    // Top-right keyboard layout pill in bold-inked retro style
    Rectangle {
        visible: root.showKeyboardLayout && typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 22
        height: 32
        width: layoutLabel.implicitWidth + 24
        radius: 8
        color: layoutMouse.containsMouse
            ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.94)
            : ColorManager.withAlpha(root.themeState.surfaceColor, 0.88)
        border.width: 2.5
        border.color: layoutMouse.containsMouse ? root.themeState.accentColor : "#182018"

        Text {
            id: layoutLabel
            anchors.centerIn: parent
            text: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
                ? ("KEY // " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase())
                : "KEY"
            color: root.themeState.textColor
            font.family: root.monoFont
            font.pixelSize: 10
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

    // Vertical stacked layout: retro SPIRITS LCD clock above handheld login console
    Column {
        anchors.centerIn: parent
        spacing: 14

        ViridiaClockWidget {
            anchors.horizontalCenter: parent.horizontalCenter
            themeState: root.themeState
            monoFont: root.monoFont
            use24h: root.use24hClock
            hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
            widgetWidth: root.cardWidth
        }

        ViridiaLoginConsole {
            id: loginConsole
            anchors.horizontalCenter: parent.horizontalCenter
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
    }

    // Bottom-left session pill in bold-inked cartridge style
    Rectangle {
        visible: root.sessionCount > 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 22
        height: 36
        width: sessionRow.implicitWidth + 22
        radius: 8
        color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.90)
        border.width: 2.5
        border.color: "#182018"

        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                visible: root.sessionCount > 1
                width: 22
                height: 22
                radius: 5
                anchors.verticalCenter: parent.verticalCenter
                color: prevSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.surfaceAltColor
                border.width: 1.5
                border.color: "#182018"

                Text {
                    anchors.centerIn: parent
                    text: "◀"
                    color: prevSesMouse.containsMouse ? root.themeState.accentTextColor : root.themeState.textColor
                    font.family: root.monoFont
                    font.pixelSize: 10
                }

                MouseArea {
                    id: prevSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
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
                visible: root.sessionCount > 1
                width: 22
                height: 22
                radius: 5
                anchors.verticalCenter: parent.verticalCenter
                color: nextSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.surfaceAltColor
                border.width: 1.5
                border.color: "#182018"

                Text {
                    anchors.centerIn: parent
                    text: "▶"
                    color: nextSesMouse.containsMouse ? root.themeState.accentTextColor : root.themeState.textColor
                    font.family: root.monoFont
                    font.pixelSize: 10
                }

                MouseArea {
                    id: nextSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.sessionNextRequested()
                        loginConsole.focusPassword()
                    }
                }
            }
        }
    }

    // Bottom-right power controls in bold-inked retro button style
    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 22
        spacing: 8

        Rectangle {
            visible: typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true
            height: 36
            width: suspTxt.implicitWidth + 22
            radius: 8
            color: suspMouse.containsMouse ? root.themeState.surfaceAltColor : ColorManager.withAlpha(root.themeState.surfaceColor, 0.90)
            border.width: 2.5
            border.color: suspMouse.containsMouse ? root.themeState.accentColor : "#182018"

            Text {
                id: suspTxt
                anchors.centerIn: parent
                text: "SLEEP"
                color: suspMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
                font.family: root.monoFont
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                id: suspMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.suspendRequested()
            }
        }

        Rectangle {
            visible: typeof sddm !== "undefined" && sddm ? sddm.canReboot : true
            height: 36
            width: rebTxt.implicitWidth + 22
            radius: 8
            color: rebMouse.containsMouse ? root.themeState.surfaceAltColor : ColorManager.withAlpha(root.themeState.surfaceColor, 0.90)
            border.width: 2.5
            border.color: rebMouse.containsMouse ? root.themeState.warningColor : "#182018"

            Text {
                id: rebTxt
                anchors.centerIn: parent
                text: "RESET"
                color: rebMouse.containsMouse ? root.themeState.warningColor : root.themeState.textColor
                font.family: root.monoFont
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                id: rebMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.rebootRequested()
            }
        }

        Rectangle {
            visible: typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true
            height: 36
            width: pwrTxt.implicitWidth + 22
            radius: 8
            color: pwrMouse.containsMouse ? root.themeState.surfaceAltColor : ColorManager.withAlpha(root.themeState.surfaceColor, 0.90)
            border.width: 2.5
            border.color: pwrMouse.containsMouse ? root.themeState.errorColor : "#182018"

            Text {
                id: pwrTxt
                anchors.centerIn: parent
                text: "POWER"
                color: pwrMouse.containsMouse ? root.themeState.errorColor : root.themeState.textColor
                font.family: root.monoFont
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                id: pwrMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.powerOffRequested()
            }
        }
    }
}
