import QtQuick 2.15

Item {
    id: root

    property bool animationsEnabled: true
    property bool loginBoost: false
    property color sparkColor: "#FFB347"

    // Bound to loginConsole geometry so gears stay meshed at any resolution
    property real consoleX: 60
    property real consoleY: 200
    property real consoleW: 580
    property real consoleH: 388

    property real speedMultiplier: loginBoost ? 3.5 : 1.0
    Behavior on speedMultiplier {
        NumberAnimation { duration: 450; easing.type: Easing.InOutQuad }
    }

    // Interlocking gear train: meshed gears rotate in opposite directions
    // with angular speeds inversely proportional to diameter.
    Timer {
        interval: 16
        running: root.animationsEnabled
        repeat: true
        onTriggered: {
            const step = 0.016 * root.speedMultiplier
            // Top-left train: g1 (1.0) -> g2 (0.68) & g3 (0.46)
            g1.rotation = (g1.rotation + 10.0 * step) % 360
            g2.rotation = (g2.rotation - 14.7 * step + 360) % 360
            g3.rotation = (g3.rotation - 21.7 * step + 360) % 360

            // Right/bottom-right train: g4 (1.0) -> g5 (0.68) -> g6 (0.46)
            g4.rotation = (g4.rotation + 11.0 * step) % 360
            g5.rotation = (g5.rotation - 16.2 * step + 360) % 360
            g6.rotation = (g6.rotation + 23.9 * step) % 360
        }
    }

    // 1. TOP-LEFT INTERLOCKING GEAR TRAIN
    Item {
        id: gearTrain
        anchors.fill: parent
        opacity: 0.85

        readonly property real d1: Math.round(root.consoleH * 0.44)
        readonly property real d2: Math.round(d1 * 0.68)
        readonly property real d3: Math.round(d1 * 0.46)

        readonly property real g1cx: root.consoleX + root.consoleW * 0.14
        readonly property real g1cy: root.consoleY + root.consoleH * 0.03

        Image {
            id: g1
            source: "../../assets/imagens_png/aetherdock-gear-large.png"
            width: gearTrain.d1
            height: width
            x: Math.round(gearTrain.g1cx - width / 2)
            y: Math.round(gearTrain.g1cy - height / 2)
            smooth: true
        }

        // Meshed to the right of g1 along top edge
        Image {
            id: g2
            source: "../../assets/imagens_png/aetherdock-gear-medium.png"
            width: gearTrain.d2
            height: width
            readonly property real dist12: (gearTrain.d1 + gearTrain.d2) * 0.43
            x: Math.round(gearTrain.g1cx + dist12 * 0.96 - width / 2)
            y: Math.round(gearTrain.g1cy + dist12 * 0.16 - height / 2)
            smooth: true
        }

        // Meshed below-left of g1 along left edge
        Image {
            id: g3
            source: "../../assets/imagens_png/aetherdock-gear-small.png"
            width: gearTrain.d3
            height: width
            readonly property real dist13: (gearTrain.d1 + gearTrain.d3) * 0.43
            x: Math.round(gearTrain.g1cx - dist13 * 0.72 - width / 2)
            y: Math.round(gearTrain.g1cy + dist13 * 0.68 - height / 2)
            smooth: true
        }

        // 2. RIGHT & BOTTOM-RIGHT INTERLOCKING GEAR TRAIN
        readonly property real d4: Math.round(root.consoleH * 0.40)
        readonly property real d5: Math.round(d4 * 0.68)
        readonly property real d6: Math.round(d4 * 0.46)

        readonly property real g4cx: root.consoleX + root.consoleW * 0.96
        readonly property real g4cy: root.consoleY + root.consoleH * 0.36

        Image {
            id: g4
            source: "../../assets/imagens_png/aetherdock-gear-large.png"
            width: gearTrain.d4
            height: width
            x: Math.round(gearTrain.g4cx - width / 2)
            y: Math.round(gearTrain.g4cy - height / 2)
            smooth: true
        }

        // Meshed below g4 on right edge
        Image {
            id: g5
            source: "../../assets/imagens_png/aetherdock-gear-medium.png"
            width: gearTrain.d5
            height: width
            readonly property real dist45: (gearTrain.d4 + gearTrain.d5) * 0.43
            x: Math.round(gearTrain.g4cx - dist45 * 0.18 - width / 2)
            y: Math.round(gearTrain.g4cy + dist45 * 0.96 - height / 2)
            smooth: true
        }

        // Meshed below-left of g5 at bottom-right corner
        Image {
            id: g6
            source: "../../assets/imagens_png/aetherdock-gear-small.png"
            width: gearTrain.d6
            height: width
            readonly property real dist56: (gearTrain.d5 + gearTrain.d6) * 0.43
            readonly property real g5cx: gearTrain.g4cx - ((gearTrain.d4 + gearTrain.d5) * 0.43) * 0.18
            readonly property real g5cy: gearTrain.g4cy + ((gearTrain.d4 + gearTrain.d5) * 0.43) * 0.96
            x: Math.round(g5cx - dist56 * 0.70 - width / 2)
            y: Math.round(g5cy + dist56 * 0.70 - height / 2)
            smooth: true
        }
    }

    // Rising warm furnace embers / steam motes
    Repeater {
        model: root.animationsEnabled ? 20 : 0
        delegate: Item {
            id: mote
            required property int index
            readonly property real baseX: ((index * 173) % 97) / 100.0
            readonly property real baseSize: 2.5 + (index % 4) * 1.4
            readonly property int dur: 5500 + (index % 6) * 1400

            x: Math.round(root.width * baseX)
            y: root.height + 20
            width: baseSize * 3
            height: width
            opacity: 0.0

            Rectangle {
                anchors.centerIn: parent
                width: mote.baseSize
                height: mote.baseSize
                radius: width / 2
                color: root.sparkColor
            }

            Rectangle {
                anchors.centerIn: parent
                width: mote.baseSize * 2.4
                height: width
                radius: width / 2
                color: root.sparkColor
                opacity: 0.25
            }

            SequentialAnimation {
                loops: Animation.Infinite
                running: root.animationsEnabled
                PauseAnimation { duration: (mote.index * 370) % 4200 }
                ParallelAnimation {
                    NumberAnimation {
                        target: mote
                        property: "y"
                        from: root.height + 16
                        to: root.height * 0.15
                        duration: mote.dur
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        target: mote
                        property: "x"
                        from: Math.round(root.width * mote.baseX)
                        to: Math.round(root.width * mote.baseX + ((mote.index % 2 === 0 ? 1 : -1) * 34))
                        duration: mote.dur
                        easing.type: Easing.InOutSine
                    }
                    SequentialAnimation {
                        NumberAnimation { target: mote; property: "opacity"; from: 0.0; to: 0.85; duration: mote.dur * 0.25 }
                        NumberAnimation { target: mote; property: "opacity"; from: 0.85; to: 0.55; duration: mote.dur * 0.5 }
                        NumberAnimation { target: mote; property: "opacity"; from: 0.55; to: 0.0; duration: mote.dur * 0.25 }
                    }
                }
            }
        }
    }
}
