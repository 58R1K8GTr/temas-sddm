import QtQuick 2.0
import "../../components"
import "../../utils/ColorManager.js" as ColorManager

Item {
    id: root

    FontLoader {
        id: nocturnaGothic
        source: "../../assets/fonts/NocturnaGothic.otf"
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

    readonly property string gothicFont: nocturnaGothic.status === FontLoader.Ready ? nocturnaGothic.name : "Cinzel"
    readonly property string serifFont: "Cinzel"
    readonly property string bodyFont: "Liberation Serif"

    readonly property bool enableAnimations: ColorManager.boolConfig(root.cfg, "enableAnimations", true)
    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.22)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)

    property real fogTime: 0.0

    NumberAnimation on fogTime {
        running: root.enableAnimations
        from: 0.0
        to: 10000.0
        duration: 10000000
        loops: Animation.Infinite
    }

    function focusPassword() { loginPanel.focusPassword() }
    function handleLoginFailed(msg) { loginPanel.handleLoginFailed(msg) }
    function handleLoginSucceeded() { loginPanel.handleLoginSucceeded() }

    // Permanent Nocturna storm cathedral wallpaper
    Image {
        id: wallpaperImg
        anchors.fill: parent
        source: "../../assets/wallpapers/wallhaven-0wxo3r_1920x1080.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // ShaderEffectSource feeds ONLY the wallpaper into the volumetric fog shader
    ShaderEffectSource {
        id: wallpaperSource
        anchors.fill: parent
        sourceItem: wallpaperImg
        hideSource: root.enableAnimations
        live: true
    }

    // Animated volumetric storm fog shader revealing & hiding ONLY the wallpaper
    ShaderEffect {
        anchors.fill: parent
        visible: root.enableAnimations
        property variant uWallpaper: wallpaperSource
        property real uTime: root.fogTime
        property vector2d uResolution: Qt.vector2d(Math.max(1, width), Math.max(1, height))
        fragmentShader: Qt.resolvedUrl("fog.frag.qsb")
    }

    // Subtle dark storm vignette for moody Gothic depth
    Rectangle {
        anchors.fill: parent
        color: root.themeState.bgColor
        opacity: Math.min(0.32, root.overlayOpacity)
    }

    // Gothic storm atmosphere (user's raio.png lightning, sea mist, rain)
    NocturnaAtmosphere {
        anchors.fill: parent
        animationsEnabled: root.enableAnimations
    }

    // Center Gothic cathedral triptych login altar (uses nocturna-login-frame.png)
    NocturnaLoginPanel {
        id: loginPanel
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -18
        width: Math.max(760, Math.min(1220, root.width - 48, Math.round((root.height - 96) * (1344 / 756))))
        height: Math.round(width * (756 / 1344))
        themeState: root.themeState
        gothicFont: root.gothicFont
        serifFont: root.serifFont
        bodyFont: root.bodyFont
        use24h: root.use24hClock
        selectedSessionName: root.selectedSessionName
        selectedSessionIndex: root.selectedSessionIndex
        sessionCount: root.sessionCount
        allowEmptyPassword: root.allowEmptyPassword
        clearPasswordOnError: root.clearPasswordOnError
        internetText: sysStatus.internetText
        internetConnected: sysStatus.internetConnected
        batteryText: sysStatus.batteryText
        hasBattery: sysStatus.hasBattery
        batteryPercent: sysStatus.batteryPercent
        batteryCharging: sysStatus.batteryCharging
        capsLockActive: sysStatus.capsLockActive

        onLoginSubmitted: function(username, password) {
            root.loginSubmitted(username, password)
        }
        onSessionPrevRequested: root.sessionPrevRequested()
        onSessionNextRequested: root.sessionNextRequested()
    }

    // Bottom-center Gothic forged-iron power controls using user's nocturna-button.png
    Row {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 18
        spacing: 16

        Repeater {
            model: [
                { key: "suspend", label: "Suspender", can: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true), accent: root.themeState.accentColor },
                { key: "reboot",  label: "Reiniciar", can: (typeof sddm !== "undefined" && sddm ? sddm.canReboot : true),  accent: root.themeState.warningColor },
                { key: "power",   label: "Desligar",  can: (typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true), accent: root.themeState.errorColor }
            ]
            delegate: Item {
                id: pBtn
                property var btnData: modelData
                enabled: btnData.can
                opacity: enabled ? (pMouse.pressed ? 0.80 : 1.0) : 0.45
                width: 144
                height: 48
                scale: pMouse.containsMouse && !pMouse.pressed ? 1.03 : 1.0

                Image {
                    anchors.fill: parent
                    source: "../../assets/imagens_png/nocturna-button.png"
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 7

                    Canvas {
                        width: 13
                        height: 13
                        anchors.verticalCenter: parent.verticalCenter
                        property color drawColor: pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.accentColor
                        onDrawColorChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.strokeStyle = drawColor
                            ctx.fillStyle = drawColor
                            ctx.lineWidth = 1.5
                            ctx.lineCap = "round"

                            if (pBtn.btnData.key === "suspend") {
                                ctx.beginPath(); ctx.arc(6.5, 6.5, 4.5, 0.4, Math.PI * 1.65); ctx.stroke()
                                ctx.beginPath(); ctx.arc(9.0, 4.2, 1.0, 0, Math.PI * 2); ctx.fill()
                            } else if (pBtn.btnData.key === "reboot") {
                                ctx.beginPath(); ctx.arc(6.5, 6.5, 4.3, 0.3, Math.PI * 1.75); ctx.stroke()
                                ctx.beginPath(); ctx.moveTo(10.8, 2.3); ctx.lineTo(11.3, 5.5); ctx.lineTo(8.1, 5.0); ctx.stroke()
                            } else {
                                ctx.beginPath(); ctx.arc(6.5, 7, 4.3, -Math.PI * 0.32, Math.PI * 1.32); ctx.stroke()
                                ctx.beginPath(); ctx.moveTo(6.5, 1.5); ctx.lineTo(6.5, 6.0); ctx.stroke()
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: pBtn.btnData.label
                        color: pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.textColor
                        font.family: root.serifFont
                        font.pixelSize: 12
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
