import QtQuick 2.0

// Reads real local Linux status (battery & internet) safely from /sys & /proc.
// Falls back cleanly if the environment blocks file:// XMLHttpRequest reads.
Item {
    id: root
    visible: false

    property bool hasBattery: false
    property int batteryPercent: -1
    property string batteryRawStatus: ""
    property bool batteryCharging: false
    property string batteryText: "Energia AC"

    property bool internetConnected: false
    property string internetType: ""
    property string internetText: "Verificando..."
    property bool statusAvailable: false

    // Real Caps Lock LED state (works on Wayland where keyboard.capsLock is often stuck false)
    property bool capsLockActive: false
    property string capsLockLedPath: ""
    property bool capsLockSearched: false

    readonly property var netCandidates: [
        { name: "wlp2s0", type: "Wi-Fi" },
        { name: "wlp1s0", type: "Wi-Fi" },
        { name: "wlp3s0", type: "Wi-Fi" },
        { name: "wlp4s0", type: "Wi-Fi" },
        { name: "wlan0",  type: "Wi-Fi" },
        { name: "wlan1",  type: "Wi-Fi" },
        { name: "eth0",   type: "Cabo" },
        { name: "eno1",   type: "Cabo" },
        { name: "eno2",   type: "Cabo" },
        { name: "enp0s3", type: "Cabo" },
        { name: "enp1s0", type: "Cabo" },
        { name: "enp2s0", type: "Cabo" },
        { name: "enp3s0", type: "Cabo" },
        { name: "enp4s0", type: "Cabo" },
        { name: "enp5s0", type: "Cabo" }
    ]

    readonly property var batteryCandidates: ["BAT0", "BAT1", "BAT2"]

    function readTextSync(path) {
        try {
            var xhr = new XMLHttpRequest()
            xhr.open("GET", "file://" + path, false)
            xhr.send()
            if (xhr.status === 0 || xhr.status === 200) {
                var txt = (xhr.responseText || "").trim()
                if (txt.length > 0) {
                    return txt
                }
            }
        } catch (e) {
            return ""
        }
        return ""
    }

    function refresh() {
        var foundAny = false

        // 1. Battery status
        var foundBat = false
        for (var i = 0; i < root.batteryCandidates.length; i++) {
            var bat = root.batteryCandidates[i]
            var capStr = readTextSync("/sys/class/power_supply/" + bat + "/capacity")
            if (capStr !== "") {
                var pct = parseInt(capStr, 10)
                if (!isNaN(pct)) {
                    foundBat = true
                    foundAny = true
                    root.hasBattery = true
                    root.batteryPercent = Math.max(0, Math.min(100, pct))
                    var st = readTextSync("/sys/class/power_supply/" + bat + "/status")
                    root.batteryRawStatus = st
                    var stLow = st.toLowerCase()
                    root.batteryCharging = (stLow === "charging" || stLow === "full")
                    if (stLow === "charging") {
                        root.batteryText = root.batteryPercent + "% • Carregando"
                    } else if (stLow === "full") {
                        root.batteryText = root.batteryPercent + "% • Completa"
                    } else {
                        root.batteryText = root.batteryPercent + "% • Bateria"
                    }
                    break
                }
            }
        }
        if (!foundBat) {
            root.hasBattery = false
            root.batteryPercent = -1
            root.batteryCharging = false
            root.batteryText = "Conectado à tomada"
        }

        // 2. Network / Internet status
        var upType = ""
        for (var j = 0; j < root.netCandidates.length; j++) {
            var cand = root.netCandidates[j]
            var state = readTextSync("/sys/class/net/" + cand.name + "/operstate").toLowerCase()
            if (state === "up") {
                foundAny = true
                upType = cand.type
                break
            } else if (state === "down" || state === "dormant" || state === "lowerlayerdown") {
                foundAny = true
            }
        }

        if (upType !== "") {
            root.internetConnected = true
            root.internetType = upType
            root.internetText = upType + " • Conectado"
        } else if (foundAny) {
            root.internetConnected = false
            root.internetType = ""
            root.internetText = "Sem conexão"
        } else {
            root.internetConnected = false
            root.internetType = ""
            root.internetText = "Indisponível"
        }

        root.statusAvailable = foundAny
    }

    function refreshCapsLock() {
        var foundPath = root.capsLockLedPath
        if (foundPath === "" && !root.capsLockSearched) {
            root.capsLockSearched = true
            for (var k = 0; k < 20; k++) {
                var p = "/sys/class/leds/input" + k + "::capslock/brightness"
                var v = readTextSync(p)
                if (v !== "") {
                    foundPath = p
                    root.capsLockLedPath = p
                    break
                }
            }
        }
        if (foundPath !== "") {
            var val = readTextSync(foundPath)
            if (val !== "") {
                root.capsLockActive = (parseInt(val, 10) > 0)
            }
        }
    }

    Component.onCompleted: {
        refresh()
        refreshCapsLock()
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    // Fast polling for instant Caps Lock feedback on Wayland
    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: root.refreshCapsLock()
    }
}
