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

    property var cfg: typeof config !== "undefined" ? config : null
    property string activeTheme: ColorManager.resolveActiveTheme(cfg)
    property bool wideLayout: root.width >= 920

    property int selectedSessionIndex: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property string selectedSessionName: (sessionRepeater.count > 0 && selectedSessionIndex >= 0 && selectedSessionIndex < sessionRepeater.count && sessionRepeater.itemAt(selectedSessionIndex))
        ? sessionRepeater.itemAt(selectedSessionIndex).sessionName
        : "Sessão padrão"

    ThemeState {
        id: themeState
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
            if (themeLoader.item && themeLoader.item.handleLoginFailed) {
                themeLoader.item.handleLoginFailed("Usuário ou palavra-chave incorretos.")
            }
        }

        function onLoginSucceeded() {
            if (themeLoader.item && themeLoader.item.handleLoginSucceeded) {
                themeLoader.item.handleLoginSucceeded()
            }
        }

        function onInformationMessage(message) {
            if (themeLoader.item && themeLoader.item.handleLoginFailed) {
                themeLoader.item.handleLoginFailed(message)
            }
        }
    }

    Loader {
        id: themeLoader
        anchors.fill: parent

        onLoaded: {
            if (item && item.focusPassword) {
                item.focusPassword()
            }
        }
    }

    Binding {
        target: themeLoader.item
        property: "selectedSessionIndex"
        value: root.selectedSessionIndex
        when: themeLoader.status === Loader.Ready
    }

    Binding {
        target: themeLoader.item
        property: "selectedSessionName"
        value: root.selectedSessionName
        when: themeLoader.status === Loader.Ready
    }

    Binding {
        target: themeLoader.item
        property: "sessionCount"
        value: sessionRepeater.count
        when: themeLoader.status === Loader.Ready
    }

    Binding {
        target: themeLoader.item
        property: "wideLayout"
        value: root.wideLayout
        when: themeLoader.status === Loader.Ready
    }

    Connections {
        target: themeLoader.item

        function onSessionPrevRequested() {
            if (sessionRepeater.count > 0) {
                root.selectedSessionIndex = (root.selectedSessionIndex - 1 + sessionRepeater.count) % sessionRepeater.count
            }
        }

        function onSessionNextRequested() {
            if (sessionRepeater.count > 0) {
                root.selectedSessionIndex = (root.selectedSessionIndex + 1) % sessionRepeater.count
            }
        }

        function onLoginSubmitted(username, password) {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.login(username, password, root.selectedSessionIndex)
            }
        }

        function onSuspendRequested() {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.suspend()
            }
        }

        function onRebootRequested() {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.reboot()
            }
        }

        function onPowerOffRequested() {
            if (typeof sddm !== "undefined" && sddm) {
                sddm.powerOff()
            }
        }
    }

    Component.onCompleted: {
        themeState.loadFromConfig(root.cfg)
        var targetUrl = root.activeTheme === "viridia"
            ? "themes/viridia/ViridiaTheme.qml"
            : (root.activeTheme === "nocturna"
                ? "themes/nocturna/NocturnaTheme.qml"
                : (root.activeTheme === "aetherdock"
                    ? "themes/aetherdock/AetherDockTheme.qml"
                    : "themes/aurelia/AureliaTheme.qml"))
        themeLoader.setSource(targetUrl, {
            "themeState": themeState,
            "cfg": root.cfg,
            "selectedSessionIndex": root.selectedSessionIndex,
            "selectedSessionName": root.selectedSessionName,
            "sessionCount": sessionRepeater.count,
            "wideLayout": root.wideLayout
        })
    }
}
