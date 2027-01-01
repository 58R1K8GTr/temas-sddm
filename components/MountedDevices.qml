import QtQuick 2.0

Item {
    id: root
    visible: false

    property var paths: []
    property bool readable: false

    function refresh() {
        try {
            var xhr = new XMLHttpRequest()
            xhr.open("GET", "file:///proc/mounts")
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE) return
                if (xhr.status !== 0 && xhr.status !== 200) return
                if (!xhr.responseText || xhr.responseText.length === 0) return

                var found = []
                var lines = xhr.responseText.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var fields = lines[i].trim().split(/\s+/)
                    if (fields.length < 3) continue

                    var mountPath = fields[1]
                        .replace(/\\040/g, " ")
                        .replace(/\\011/g, "\t")
                        .replace(/\\134/g, "\\")
                    var source = fields[0]
                    var isUserMount = mountPath === "/mnt" || mountPath.indexOf("/mnt/") === 0
                        || mountPath === "/media" || mountPath.indexOf("/media/") === 0
                        || mountPath.indexOf("/run/media/") === 0
                    var isStorageDevice = source.indexOf("/dev/") === 0
                        || source.indexOf("UUID=") === 0
                        || source.indexOf("LABEL=") === 0
                        || source.indexOf("PARTUUID=") === 0

                    if (isUserMount && isStorageDevice && found.indexOf(mountPath) < 0) {
                        found.push(mountPath)
                    }
                }
                root.paths = found
                root.readable = true
            }
            xhr.send()
        } catch (e) {
            root.readable = false
        }
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }
}
