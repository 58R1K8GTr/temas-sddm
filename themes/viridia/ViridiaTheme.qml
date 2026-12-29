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
    readonly property real overlayOpacity: ColorManager.realConfig(root.cfg, "overlayOpacity", 0.14)
    readonly property bool use24hClock: ColorManager.boolConfig(root.cfg, "use24hClock", true)
    readonly property bool showUserAvatar: ColorManager.boolConfig(root.cfg, "showUserAvatar", true)
    readonly property bool ignoreDefaultFaceIcon: ColorManager.boolConfig(root.cfg, "ignoreDefaultFaceIcon", true)
    readonly property bool showKeyboardLayout: ColorManager.boolConfig(root.cfg, "showKeyboardLayout", true)
    readonly property bool allowEmptyPassword: ColorManager.boolConfig(root.cfg, "allowEmptyPassword", false)
    readonly property bool clearPasswordOnError: ColorManager.boolConfig(root.cfg, "clearPasswordOnError", true)

    SystemStatus {
        id: sysStatus
    }

    function focusPassword() {
        leftPanel.focusPassword()
    }

    function handleLoginFailed(msg) {
        leftPanel.handleLoginFailed(msg)
    }

    function handleLoginSucceeded() {
        leftPanel.handleLoginSucceeded()
    }

    // Permanent Viridia wallpaper (center Game Boy & stream remain open!)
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

    // Left illustrated frame: login leaf chamber + power buttons + system status leaf bars
    ViridiaLeftPanel {
        id: leftPanel
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: Math.round(height * (800.0 / 1235.0))
        themeState: root.themeState
        monoFont: root.monoFont
        uiFont: root.uiFont
        allowEmptyPassword: root.allowEmptyPassword
        clearPasswordOnError: root.clearPasswordOnError
        showUserAvatar: root.showUserAvatar
        ignoreDefaultFaceIcon: root.ignoreDefaultFaceIcon

        onLoginSubmitted: function(username, password) { root.loginSubmitted(username, password) }
        onSuspendRequested: root.suspendRequested()
        onRebootRequested: root.rebootRequested()
        onPowerOffRequested: root.powerOffRequested()
    }

    // Right-top hanging lantern: date/time + relevant host/keyboard/capslock plaque
    ViridiaLanternPanel {
        anchors.top: parent.top
        anchors.right: parent.right
        height: Math.round(root.height * 0.45)
        width: Math.round(height * (960.0 / 1029.0))
        themeState: root.themeState
        monoFont: root.monoFont
        uiFont: root.uiFont
        use24h: root.use24hClock
        hostName: typeof sddm !== "undefined" && sddm ? sddm.hostName : ""
        showKeyboardLayout: root.showKeyboardLayout
        capsLockActive: sysStatus.capsLockActive

        onFocusPasswordRequested: leftPanel.focusPassword()
    }

    // Right-bottom spirit branch: DE/WM Session selector (replaces SPIRITS OS text)
    Item {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Math.round(root.height * 0.34)
        width: Math.round(height * (1376.0 / 734.0))

        Image {
            anchors.fill: parent
            source: "../../assets/imagens_png/viridia-right-bottom-spirit-branch.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        // DE / WM Session selector nestled in the bottom-right dark moss area
        Rectangle {
            visible: root.sessionCount > 0
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 18
            anchors.bottomMargin: 16
            width: Math.max(190, sessionRow.implicitWidth + 24)
            height: 44
            radius: 12
            color: "#D8162017"
            border.width: 2
            border.color: "#4F6B4B"

            Row {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    visible: root.sessionCount > 1
                    width: 24
                    height: 24
                    radius: 6
                    anchors.verticalCenter: parent.verticalCenter
                    color: prevSesMouse.containsMouse ? "#98D48B" : "#253426"
                    border.width: 1
                    border.color: "#557450"

                    Text {
                        anchors.centerIn: parent
                        text: "◀"
                        color: prevSesMouse.containsMouse ? "#101711" : "#E8F2E2"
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
                            leftPanel.focusPassword()
                        }
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "SESSÃO • DE / WM"
                        color: "#98D48B"
                        font.family: root.monoFont
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1.0
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.selectedSessionName
                        color: "#F0F8EB"
                        font.family: root.uiFont
                        font.pixelSize: 12
                        font.bold: true
                    }
                }

                Rectangle {
                    visible: root.sessionCount > 1
                    width: 24
                    height: 24
                    radius: 6
                    anchors.verticalCenter: parent.verticalCenter
                    color: nextSesMouse.containsMouse ? "#98D48B" : "#253426"
                    border.width: 1
                    border.color: "#557450"

                    Text {
                        anchors.centerIn: parent
                        text: "▶"
                        color: nextSesMouse.containsMouse ? "#101711" : "#E8F2E2"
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
                            leftPanel.focusPassword()
                        }
                    }
                }
            }
        }
    }
}
