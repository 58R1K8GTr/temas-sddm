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
        id: embeddedHandwritingFont
        source: "../../assets/fonts/Seagram_tfb.ttf"
    }
    FontLoader {
        id: embeddedFantasyFont
        source: "../../assets/fonts/Cinzel.ttf"
    }

    readonly property string handwritingFont: embeddedHandwritingFont.status === FontLoader.Ready
        ? embeddedHandwritingFont.name
        : "Liberation Serif"
    readonly property string fantasyFont: embeddedFantasyFont.status === FontLoader.Ready
        ? embeddedFantasyFont.name
        : "Liberation Serif"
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
    readonly property int cardWidth: Math.max(280, Math.min(configuredCardWidth, root.width - 48))

    function focusPassword() {
        loginCard.focusPassword()
    }

    function handleLoginFailed(msg) {
        loginCard.handleLoginFailed(msg)
    }

    function handleLoginSucceeded() {
        loginCard.handleLoginSucceeded()
    }

    // Permanent Aurelia wallpaper (cannot be overridden via theme.conf)
    Image {
        anchors.fill: parent
        source: "../../assets/wallpapers/wallhaven-ey5pro_1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    Rectangle {
        anchors.fill: parent
        color: root.themeState.bgColor
        opacity: root.overlayOpacity
    }

    // All-yellow fireflies fading in and out smoothly across the forest
    FirefliesLayer {
        anchors.fill: parent
        fireflyColor: root.themeState.fireflyColor
        animationsEnabled: root.enableAnimations
    }

    // Top-right gilded keyboard layout pill
    Rectangle {
        visible: root.showKeyboardLayout && typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 22
        height: 36
        width: layoutRow.implicitWidth + 26
        radius: 12
        color: layoutMouse.containsMouse
            ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.94)
            : ColorManager.withAlpha(root.themeState.surfaceColor, 0.88)
        border.width: 1.5
        border.color: layoutMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: 9
            color: "transparent"
            border.width: 1
            border.color: ColorManager.withAlpha(root.themeState.accentColor, layoutMouse.containsMouse ? 0.50 : 0.22)
        }

        Row {
            id: layoutRow
            anchors.centerIn: parent
            spacing: 7

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "✦"
                color: root.themeState.accentColor
                font.pixelSize: 10
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
                    ? ("Teclado: " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase())
                    : "Teclado"
                color: root.themeState.textColor
                font.family: root.fantasyFont
                font.pixelSize: 12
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
                loginCard.focusPassword()
            }
        }
    }

    // Loose handwritten notepad anchored top-left (leaves center wallpaper open)
    ParchmentNote {
        id: parchmentNote
        x: root.wideLayout ? 36 : Math.round((root.width - width) / 2)
        y: root.wideLayout ? 34 : Math.max(20, Math.round(root.height * 0.05))
        scale: root.wideLayout ? 0.92 : 0.84
        transformOrigin: Item.TopLeft
        themeState: root.themeState
        handwritingFont: root.handwritingFont
        fantasyFont: root.fantasyFont
        noteTitle: "Diário do Bosque"
        noteSubtitle: "Que a luz guie seus passos"
        noteRotation: -2.4
        use24h: root.use24hClock
        hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
    }

    // Login card anchored right-side vertically centered (leaves center wallpaper open)
    LoginCard {
        id: loginCard
        x: root.wideLayout ? (root.width - width - 42) : Math.round((root.width - width) / 2)
        y: root.wideLayout ? Math.round((root.height - height) / 2) : Math.min(root.height - height - 72, parchmentNote.y + parchmentNote.height * 0.84 + 16)
        themeState: root.themeState
        fantasyFont: root.fantasyFont
        uiFont: root.uiFont
        cardWidth: root.cardWidth
        cardRadius: 16
        surfaceOpacity: 0.90
        showUserAvatar: root.showUserAvatar
        ignoreDefaultFaceIcon: root.ignoreDefaultFaceIcon
        showOrnaments: true
        allowEmptyPassword: root.allowEmptyPassword
        clearPasswordOnError: root.clearPasswordOnError

        onLoginSubmitted: function(username, password) {
            root.loginSubmitted(username, password)
        }
    }

    // Bottom-left gilded session selector
    Rectangle {
        visible: root.sessionCount > 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 22
        height: 38
        width: sessionRow.implicitWidth + 24
        radius: 12
        color: ColorManager.withAlpha(root.themeState.surfaceColor, 0.88)
        border.width: 1.5
        border.color: root.themeState.borderColor

        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: 9
            color: "transparent"
            border.width: 1
            border.color: ColorManager.withAlpha(root.themeState.accentColor, 0.22)
        }

        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                visible: root.sessionCount > 1
                width: 24
                height: 24
                radius: 7
                anchors.verticalCenter: parent.verticalCenter
                color: prevSesMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                border.width: 1
                border.color: prevSesMouse.containsMouse ? root.themeState.accentColor : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "‹"
                    color: prevSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
                    font.family: root.uiFont
                    font.pixelSize: 15
                }

                MouseArea {
                    id: prevSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.sessionPrevRequested()
                        loginCard.focusPassword()
                    }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Sessão: " + root.selectedSessionName
                color: root.themeState.textColor
                font.family: root.fantasyFont
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            Rectangle {
                visible: root.sessionCount > 1
                width: 24
                height: 24
                radius: 7
                anchors.verticalCenter: parent.verticalCenter
                color: nextSesMouse.containsMouse ? root.themeState.surfaceAltColor : "transparent"
                border.width: 1
                border.color: nextSesMouse.containsMouse ? root.themeState.accentColor : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "›"
                    color: nextSesMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
                    font.family: root.uiFont
                    font.pixelSize: 15
                }

                MouseArea {
                    id: nextSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.sessionNextRequested()
                        loginCard.focusPassword()
                    }
                }
            }
        }
    }

    // Bottom-right gilded power controls
    PowerBar {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 22
        themeState: root.themeState
        uiFont: root.fantasyFont

        onSuspendClicked: root.suspendRequested()
        onRebootClicked: root.rebootRequested()
        onPowerOffClicked: root.powerOffRequested()
    }
}
