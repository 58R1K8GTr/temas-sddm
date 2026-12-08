import QtQuick 2.0
import SddmComponents 2.0
import "components"
import "utils/ColorManager.js" as ColorManager

Item {
    id: root
    width: 1280
    height: 720

    LayoutMirroring.enabled: Qt.locale().textDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    // Embedded fantasy & handwriting fonts (work even as sddm system user)
    FontLoader {
        id: embeddedHandwritingFont
        source: "assets/fonts/Seagram_tfb.ttf"
    }
    FontLoader {
        id: embeddedFantasyFont
        source: "assets/fonts/Cinzel.ttf"
    }

    property var cfg: typeof config !== "undefined" ? config : null
    property string activeTheme: ColorManager.resolveActiveTheme(cfg)

    property string configuredHandwriting: ColorManager.strConfig(cfg, "handwritingFont", "")
    property string configuredFantasy: ColorManager.strConfig(cfg, "fantasyFont", "")
    property string handwritingFont: (configuredHandwriting !== "" && configuredHandwriting !== "Seagram tfb")
        ? configuredHandwriting
        : (embeddedHandwritingFont.status === FontLoader.Ready ? embeddedHandwritingFont.name : "Liberation Serif")
    property string fantasyFont: (configuredFantasy !== "" && configuredFantasy !== "Cinzel")
        ? configuredFantasy
        : (embeddedFantasyFont.status === FontLoader.Ready ? embeddedFantasyFont.name : "Liberation Serif")
    property string uiFont: ColorManager.strConfig(cfg, "uiFont", "Adwaita Sans")

    property string rawUserBackground: ColorManager.themeStr(cfg, activeTheme, "backgroundImage", "")
    property string rawDefaultBackground: ColorManager.strConfig(cfg, "defaultBackground", "assets/default-bg.png")
    property string userBackgroundImage: rawUserBackground === ""
        ? ""
        : (rawUserBackground.indexOf("://") !== -1
            ? rawUserBackground
            : (rawUserBackground.charAt(0) === "/" ? ("file://" + rawUserBackground) : Qt.resolvedUrl(rawUserBackground)))
    property string defaultBackgroundImage: rawDefaultBackground === ""
        ? ""
        : (rawDefaultBackground.indexOf("://") !== -1
            ? rawDefaultBackground
            : (rawDefaultBackground.charAt(0) === "/" ? ("file://" + rawDefaultBackground) : Qt.resolvedUrl(rawDefaultBackground)))
    property real overlayOpacity: ColorManager.realConfig(cfg, "overlayOpacity", 0.20)

    property string noteTitle: ColorManager.themeStr(cfg, activeTheme, "noteTitle", "Diário do Bosque")
    property string noteSubtitle: ColorManager.themeStr(cfg, activeTheme, "noteSubtitle", "Que a luz guie seus passos")
    property real noteRotation: ColorManager.realConfig(cfg, "noteRotation", -2.8)
    property bool use24hClock: ColorManager.boolConfig(cfg, "use24hClock", true)

    property bool showNotepadClock: ColorManager.boolConfig(cfg, "showNotepadClock", true)
    property bool showOrnaments: ColorManager.boolConfig(cfg, "showOrnaments", true)
    property bool showFireflies: ColorManager.boolConfig(cfg, "showFireflies", true)
    property bool showUserAvatar: ColorManager.boolConfig(cfg, "showUserAvatar", true)
    property bool ignoreDefaultFaceIcon: ColorManager.boolConfig(cfg, "ignoreDefaultFaceIcon", true)
    property bool showKeyboardLayout: ColorManager.boolConfig(cfg, "showKeyboardLayout", true)
    property bool allowEmptyPassword: ColorManager.boolConfig(cfg, "allowEmptyPassword", false)
    property bool clearPasswordOnError: ColorManager.boolConfig(cfg, "clearPasswordOnError", true)

    property int configuredCardWidth: ColorManager.intConfig(cfg, "cardWidth", 390)
    property int cardWidth: Math.max(280, Math.min(configuredCardWidth, width - 48))
    property int cardRadius: ColorManager.intConfig(cfg, "cardRadius", 16)
    property real surfaceOpacity: ColorManager.realConfig(cfg, "surfaceOpacity", 0.90)

    property bool wideLayout: root.width >= 920

    property int selectedSessionIndex: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property string selectedSessionName: (sessionRepeater.count > 0 && selectedSessionIndex >= 0 && selectedSessionIndex < sessionRepeater.count && sessionRepeater.itemAt(selectedSessionIndex))
        ? sessionRepeater.itemAt(selectedSessionIndex).sessionName
        : "Sessão padrão"

    ThemeState {
        id: themeState
    }

    Component.onCompleted: {
        themeState.loadFromConfig(root.cfg)
        loginCard.focusPassword()
    }

    Repeater {
        id: sessionRepeater
        model: typeof sessionModel !== "undefined" ? sessionModel : null
        delegate: Item {
            property string sessionName: name || ""
        }
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null

        function onLoginFailed() {
            loginCard.handleLoginFailed("Usuário ou palavra-chave incorretos.")
        }

        function onLoginSucceeded() {
            loginCard.handleLoginSucceeded()
        }

        function onInformationMessage(message) {
            loginCard.handleLoginFailed(message)
        }
    }

    // Wallpaper layer (only displays default image when active theme/user image is absent or invalid)
    WallpaperLayer {
        anchors.fill: parent
        themeState: themeState
        userBackgroundImage: root.userBackgroundImage
        defaultBackgroundImage: root.defaultBackgroundImage
        overlayOpacity: root.overlayOpacity
    }

    // Floating twinkling fireflies / forest spores
    FirefliesLayer {
        visible: root.showFireflies
        anchors.fill: parent
        themeState: themeState
    }

    // Theme-specific ornaments (Aurelia: light butterfly; Viridia: moss lantern + glowing mushrooms + butterfly)
    ForestOrnaments {
        visible: root.showOrnaments
        anchors.fill: parent
        themeState: themeState
    }

    // Top-right keyboard layout badge
    Rectangle {
        visible: root.showKeyboardLayout && typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.layouts.length > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 22
        height: 32
        width: layoutLabel.implicitWidth + 24
        radius: 10
        color: layoutMouse.containsMouse
            ? ColorManager.withAlpha(themeState.surfaceAltColor, 0.92)
            : ColorManager.withAlpha(themeState.surfaceColor, 0.84)
        border.width: 1
        border.color: layoutMouse.containsMouse ? themeState.accentColor : themeState.borderColor

        Text {
            id: layoutLabel
            anchors.centerIn: parent
            text: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
                ? ("Teclado: " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase())
                : "Teclado"
            color: themeState.subtextColor
            font.family: root.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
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

    // Main composition: loose handwritten notepad sheet + fantasy login grimoire
    Grid {
        anchors.centerIn: parent
        columns: root.wideLayout ? 2 : 1
        columnSpacing: 46
        rowSpacing: 24
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter

        ParchmentNote {
            id: parchmentNote
            visible: root.showNotepadClock
            themeState: themeState
            handwritingFont: root.handwritingFont
            fantasyFont: root.fantasyFont
            noteTitle: root.noteTitle
            noteSubtitle: root.noteSubtitle
            noteRotation: root.noteRotation
            use24h: root.use24hClock
            hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
        }

        LoginCard {
            id: loginCard
            themeState: themeState
            fantasyFont: root.fantasyFont
            uiFont: root.uiFont
            cardWidth: root.cardWidth
            cardRadius: root.cardRadius
            surfaceOpacity: root.surfaceOpacity
            showUserAvatar: root.showUserAvatar
            ignoreDefaultFaceIcon: root.ignoreDefaultFaceIcon
            showOrnaments: root.showOrnaments
            allowEmptyPassword: root.allowEmptyPassword
            clearPasswordOnError: root.clearPasswordOnError

            onLoginSubmitted: function(username, password) {
                if (typeof sddm !== "undefined" && sddm) {
                    sddm.login(username, password, root.selectedSessionIndex)
                }
            }
        }
    }

    // Bottom-left session selector
    Rectangle {
        visible: sessionRepeater.count > 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 22
        height: 34
        width: sessionRow.implicitWidth + 20
        radius: 10
        color: ColorManager.withAlpha(themeState.surfaceColor, 0.85)
        border.width: 1
        border.color: themeState.borderColor

        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                visible: sessionRepeater.count > 1
                width: 22
                height: 22
                radius: 6
                anchors.verticalCenter: parent.verticalCenter
                color: prevSesMouse.containsMouse ? themeState.surfaceAltColor : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "‹"
                    color: themeState.textColor
                    font.family: root.uiFont
                    font.pixelSize: 14
                }

                MouseArea {
                    id: prevSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedSessionIndex = (root.selectedSessionIndex - 1 + sessionRepeater.count) % sessionRepeater.count
                        loginCard.focusPassword()
                    }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Sessão: " + root.selectedSessionName
                color: themeState.textColor
                font.family: root.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            Rectangle {
                visible: sessionRepeater.count > 1
                width: 22
                height: 22
                radius: 6
                anchors.verticalCenter: parent.verticalCenter
                color: nextSesMouse.containsMouse ? themeState.surfaceAltColor : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "›"
                    color: themeState.textColor
                    font.family: root.uiFont
                    font.pixelSize: 14
                }

                MouseArea {
                    id: nextSesMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedSessionIndex = (root.selectedSessionIndex + 1) % sessionRepeater.count
                        loginCard.focusPassword()
                    }
                }
            }
        }
    }

    // Bottom-right power controls
    PowerBar {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 22
        themeState: themeState
        uiFont: root.uiFont

        onSuspendClicked: {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.suspend()
            }
        }
        onRebootClicked: {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.reboot()
            }
        }
        onPowerOffClicked: {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.powerOff()
            }
        }
    }
}
