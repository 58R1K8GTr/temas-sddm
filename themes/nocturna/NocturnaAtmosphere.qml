import QtQuick 2.0

Item {
    id: root
    clip: true

    property bool animationsEnabled: true
    property real flashAlpha: 0.0
    property real mistShift: 0.0

    // =========================================================================
    // 1. PERIODIC STORM LIGHTNING USING USER'S TRANSPARENT RAIO.PNG
    // =========================================================================
    SequentialAnimation {
        running: root.animationsEnabled
        loops: Animation.Infinite

        PauseAnimation { duration: 6400 }
        NumberAnimation { target: root; property: "flashAlpha"; from: 0.0; to: 0.25; duration: 90 }
        NumberAnimation { target: root; property: "flashAlpha"; from: 0.25; to: 0.04; duration: 110 }
        NumberAnimation { target: root; property: "flashAlpha"; from: 0.04; to: 0.19; duration: 85 }
        NumberAnimation { target: root; property: "flashAlpha"; from: 0.19; to: 0.0; duration: 540; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 4200 }
    }

    // Subtle cold storm sky illumination
    Rectangle {
        anchors.fill: parent
        color: "#A8C4FF"
        opacity: root.animationsEnabled ? root.flashAlpha : 0.0
    }

    // User's lightning image flashing across the upper storm clouds
    Image {
        id: stormBolt
        x: Math.round(root.width * 0.12)
        y: -8
        width: Math.round(root.width * 0.36)
        height: Math.round(root.height * 0.44)
        source: "../../assets/imagens_png/raio.png"
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: root.animationsEnabled && root.flashAlpha > 0.01
        opacity: Math.min(0.95, root.flashAlpha * 3.8)
    }

    // =========================================================================
    // 2. DRIFTING NOCTURNAL MIST ALONG LOWER CLIFFS
    // =========================================================================
    SequentialAnimation {
        running: root.animationsEnabled
        loops: Animation.Infinite
        NumberAnimation { target: root; property: "mistShift"; from: -40; to: 40; duration: 9000; easing.type: Easing.InOutSine }
        NumberAnimation { target: root; property: "mistShift"; from: 40; to: -40; duration: 9000; easing.type: Easing.InOutSine }
    }

    Rectangle {
        x: root.mistShift - 60
        anchors.bottom: parent.bottom
        width: parent.width + 120
        height: parent.height * 0.26
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#000B1022" }
            GradientStop { position: 0.55; color: "#281C2747" }
            GradientStop { position: 1.0; color: "#88070912" }
        }
    }

    // =========================================================================
    // 3. COLD STORM RAIN
    // =========================================================================
    readonly property var rainSpecs: [
        { rx: 0.05, dur: 1700, pause: 100,  len: 28, op: 0.22 },
        { rx: 0.12, dur: 1450, pause: 600,  len: 22, op: 0.18 },
        { rx: 0.19, dur: 1850, pause: 300,  len: 32, op: 0.24 },
        { rx: 0.27, dur: 1550, pause: 900,  len: 24, op: 0.19 },
        { rx: 0.34, dur: 1650, pause: 450,  len: 30, op: 0.21 },
        { rx: 0.42, dur: 1400, pause: 1100, len: 20, op: 0.17 },
        { rx: 0.49, dur: 1750, pause: 250,  len: 28, op: 0.23 },
        { rx: 0.56, dur: 1500, pause: 750,  len: 24, op: 0.20 },
        { rx: 0.63, dur: 1900, pause: 150,  len: 34, op: 0.22 },
        { rx: 0.71, dur: 1600, pause: 850,  len: 26, op: 0.18 },
        { rx: 0.79, dur: 1450, pause: 500,  len: 22, op: 0.20 },
        { rx: 0.87, dur: 1800, pause: 1000, len: 30, op: 0.23 },
        { rx: 0.94, dur: 1550, pause: 350,  len: 25, op: 0.19 }
    ]

    Item {
        anchors.fill: parent
        visible: root.animationsEnabled

        Repeater {
            model: root.rainSpecs
            delegate: Rectangle {
                id: drop
                property var spec: modelData
                property real fallDrift: 0

                x: root.width * spec.rx + fallDrift
                y: -40
                width: 1.4
                height: spec.len
                radius: 1
                rotation: 12
                color: "#B4C8FF"
                opacity: spec.op

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: drop.spec.pause }
                    NumberAnimation { target: drop; property: "y"; from: -40; to: root.height + 40; duration: drop.spec.dur; easing.type: Easing.Linear }
                }

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: drop.spec.pause }
                    NumberAnimation { target: drop; property: "fallDrift"; from: 0; to: -75; duration: drop.spec.dur; easing.type: Easing.Linear }
                }
            }
        }
    }

    // =========================================================================
    // 4. DISTANT FLYING RAVENS IN THE NIGHT SKY
    // =========================================================================
    readonly property var ravenSpecs: [
        { rx: 0.10, ry: 0.24, sz: 42, dur: 9200,  dx: 90,  dy: -24, beatDur: 520 },
        { rx: 0.18, ry: 0.18, sz: 32, dur: 10600, dx: 110, dy: -18, beatDur: 460 },
        { rx: 0.06, ry: 0.31, sz: 28, dur: 11800, dx: 80,  dy: -28, beatDur: 580 }
    ]

    Repeater {
        model: root.ravenSpecs
        delegate: Item {
            id: raven
            property var spec: modelData
            property real glideX: 0
            property real glideY: 0
            property real wingY: 1.0

            x: root.width * spec.rx + glideX
            y: root.height * spec.ry + glideY
            width: spec.sz
            height: spec.sz * 0.55
            opacity: 0.78

            Image {
                anchors.fill: parent
                source: "../../assets/ornaments/nocturna-raven.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
                transform: Scale {
                    origin.x: raven.width / 2
                    origin.y: raven.height / 2
                    yScale: raven.wingY
                }
            }

            SequentialAnimation {
                running: root.animationsEnabled
                loops: Animation.Infinite
                NumberAnimation { target: raven; property: "glideX"; to: raven.spec.dx; duration: raven.spec.dur; easing.type: Easing.InOutSine }
                NumberAnimation { target: raven; property: "glideX"; to: 0; duration: raven.spec.dur; easing.type: Easing.InOutSine }
            }

            SequentialAnimation {
                running: root.animationsEnabled
                loops: Animation.Infinite
                NumberAnimation { target: raven; property: "glideY"; to: raven.spec.dy; duration: raven.spec.dur * 0.8; easing.type: Easing.InOutSine }
                NumberAnimation { target: raven; property: "glideY"; to: 0; duration: raven.spec.dur * 0.8; easing.type: Easing.InOutSine }
            }

            SequentialAnimation {
                running: root.animationsEnabled
                loops: Animation.Infinite
                NumberAnimation { target: raven; property: "wingY"; from: 1.0; to: 0.45; duration: raven.spec.beatDur; easing.type: Easing.InOutSine }
                NumberAnimation { target: raven; property: "wingY"; from: 0.45; to: 1.0; duration: raven.spec.beatDur; easing.type: Easing.InOutSine }
            }
        }
    }
}
