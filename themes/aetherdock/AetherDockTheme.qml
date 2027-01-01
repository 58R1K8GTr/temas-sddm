import QtQuick 2.15
import "../../components"
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    FontLoader {
        id: cinzelFont
        source: "../../assets/fonts/Cinzel.ttf"
    }

    SystemStatus {
        id: sysStatus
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

    readonly property string serifFont: cinzelFont.status === FontLoader.Ready ? cinzelFont.name : "Cinzel"
    readonly property string uiFont: "Liberation Serif"

    readonly property bool enableAnimations: ColorManager.boolConfig(root.cfg, "enableAnimations", true)
    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.16)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool showKeyboardLayout: ColorManager.boolConfig(root.cfg, "showKeyboardLayout", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)

    readonly property bool hasCapsLock: (typeof keyboard !== "undefined" && keyboard && keyboard.capsLock) || sysStatus.capsLockActive

    property string osDisplayName: "ARCH LINUX"

    function detectOsName() {
        try {
            var xhr = new XMLHttpRequest()
            xhr.open("GET", "file:///etc/os-release", false)
            xhr.send()
            if (xhr.responseText) {
                var mPretty = xhr.responseText.match(/^PRETTY_NAME\s*=\s*"?([^"\n]+)"?/m)
                if (mPretty && mPretty[1]) {
                    root.osDisplayName = mPretty[1].trim().toUpperCase()
                    return
                }
                var mName = xhr.responseText.match(/^NAME\s*=\s*"?([^"\n]+)"?/m)
                if (mName && mName[1]) {
                    root.osDisplayName = mName[1].trim().toUpperCase()
                    return
                }
            }
        } catch (e) {}
    }

    Component.onCompleted: detectOsName()

    function focusPassword() {
        loginConsole.focusPassword()
    }

    function handleLoginFailed(msg) {
        loginConsole.handleLoginFailed(msg)
    }

    function handleLoginSucceeded() {
        loginConsole.handleLoginSucceeded()
    }

    // 1. Steampunk Skyship & Floating Citadel Wallpaper
    Image {
        anchors.fill: parent
        source: "../../assets/wallpapers/wallhaven-v9ove8_1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Subtle warm bronze atmospheric vignette
    Rectangle {
        anchors.fill: parent
        color: root.themeState ? root.themeState.bgColor : "#140D08"
        opacity: Math.min(0.30, root.overlayOpacity)
    }

    // 2. Interlocking Rotating Gears (accelerated on login) & Rising Furnace Embers
    AetherAtmosphere {
        anchors.fill: parent
        animationsEnabled: root.enableAnimations
        loginBoost: loginConsole.loggingIn
        sparkColor: root.themeState ? root.themeState.fireflyColor : "#FFB347"
        consoleX: loginConsole.x
        consoleY: loginConsole.y
        consoleW: loginConsole.width
        consoleH: loginConsole.height
    }

    // 3. Left Riveted Wood & Brass Login Console (balanced sleek proportion)
    AetherLoginConsole {
        id: loginConsole
        anchors.left: parent.left
        anchors.leftMargin: Math.round(root.width * 0.036)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Math.round(root.height * 0.06)
        width: Math.round(Math.min(root.width * 0.255, root.height * 0.44))
        height: Math.round(width * (832.0 / 1248.0))
        themeState: root.themeState
        serifFont: root.serifFont
        uiFont: root.uiFont
        allowEmptyPassword: root.allowEmptyPassword
        clearPasswordOnError: root.clearPasswordOnError
        capsLockActive: root.hasCapsLock
        animationsEnabled: root.enableAnimations

        onLoginSubmitted: function(username, password) {
            root.loginSubmitted(username, password)
        }
    }

    // 4. Bottom-Left Power Control Strip & Session Dial (compact & proportional)
    AetherPowerStrip {
        id: powerStrip
        anchors.horizontalCenter: loginConsole.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.042)
        width: Math.round(loginConsole.width * 0.82)
        height: Math.round(width * (512.0 / 2048.0))
        serifFont: root.serifFont
        selectedSessionName: root.selectedSessionName
        selectedSessionIndex: root.selectedSessionIndex
        sessionCount: root.sessionCount

        onSuspendRequested: root.suspendRequested()
        onRebootRequested: root.rebootRequested()
        onPowerOffRequested: root.powerOffRequested()
        onSessionPrevRequested: root.sessionPrevRequested()
        onSessionNextRequested: root.sessionNextRequested()
    }

    // 5. Top-Right Hanging Pocket-Watch & Barometer Clock
    AetherClockPanel {
        id: clockPanel
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.rightMargin: Math.round(root.width * 0.032)
        height: Math.round(root.height * 0.33)
        width: Math.round(height * (864.0 / 1152.0))
        themeState: root.themeState
        serifFont: root.serifFont
        uiFont: root.uiFont
        use24h: root.use24hClock
        hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
        keyboardLayout: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts && keyboard.currentLayout >= 0 && keyboard.currentLayout < keyboard.layouts.length)
            ? (keyboard.layouts[keyboard.currentLayout].shortName || "")
            : ""
        showKeyboardLayout: root.showKeyboardLayout
        animationsEnabled: root.enableAnimations
    }

    // 6. Bottom-Right Brass Nameplate (displays actual OS name cleanly inside inner brass recess)
    Item {
        id: footerPlate
        anchors.right: parent.right
        anchors.rightMargin: Math.round(root.width * 0.032)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.035)
        width: Math.round(Math.min(root.width * 0.20, 340))
        height: Math.round(width * (448.0 / 2240.0))

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/aetherdock-footer-nameplate.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Text {
            anchors.centerIn: parent
            width: Math.round(parent.width * 0.72)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.osDisplayName
            color: "#2B190A"
            font.family: root.serifFont
            font.pixelSize: Math.max(9, Math.round(footerPlate.height * 0.26))
            fontSizeMode: Text.Fit
            minimumPixelSize: 8
            font.bold: true
            font.letterSpacing: 1.2
            elide: Text.ElideRight
        }
    }
}
