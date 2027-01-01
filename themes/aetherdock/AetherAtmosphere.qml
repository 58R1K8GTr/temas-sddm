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
            // Top-left cluster: large (1.0) -> medium (0.62) & small (0.38)
            g1.rotation = (g1.rotation + 9.0 * step) % 360
            g2.rotation = (g2.rotation - 14.5 * step + 360) % 360
            g3.rotation = (g3.rotation - 23.6 * step + 360) % 360

            // Right & bottom-right cluster: large (1.0) -> medium (0.62) -> small (0.38)
            g4.rotation = (g4.rotation + 9.5 * step) % 360
            g5.rotation = (g5.rotation - 15.3 * step + 360) % 360
            g6.rotation = (g6.rotation + 25.0 * step) % 360

            // Top-right corner cluster: medium -> small
            g7.rotation = (g7.rotation + 14.0 * step) % 360
            g8.rotation = (g8.rotation - 22.8 * step + 360) % 360

            // Bottom-left cluster: medium -> small
            g9.rotation = (g9.rotation - 13.5 * step + 360) % 360
            g10.rotation = (g10.rotation + 22.0 * step) % 360
        }
    }

    // INTERLOCKING GEAR TRAINS (distinct Large / Medium / Small proportions around login console)
    Item {
        id: gearTrain
        anchors.fill: parent
        opacity: 0.88

        // True visual scale hierarchy: Large = 1.00, Medium = 0.62, Small = 0.38
        readonly property real dLarge:  Math.round(root.consoleH * 0.48)
        readonly property real dMedium: Math.round(dLarge * 0.62)
        readonly property real dSmall:  Math.round(dLarge * 0.38)

        // 1. TOP-LEFT CLUSTER
        readonly property real g1cx: root.consoleX + root.consoleW * 0.14
        readonly property real g1cy: root.consoleY + root.consoleH * 0.02

        Image {
            id: g1
            source: "../../assets/imagens_png/aetherdock-gear-large.png"
            width: gearTrain.dLarge
            height: width
            x: Math.round(gearTrain.g1cx - width / 2)
            y: Math.round(gearTrain.g1cy - height / 2)
            smooth: true
        }

        Image {
            id: g2
            source: "../../assets/imagens_png/aetherdock-gear-medium.png"
            width: gearTrain.dMedium
            height: width
            readonly property real dist12: (gearTrain.dLarge + gearTrain.dMedium) * 0.44
            x: Math.round(gearTrain.g1cx + dist12 * 0.96 - width / 2)
            y: Math.round(gearTrain.g1cy + dist12 * 0.14 - height / 2)
            smooth: true
        }

        Image {
            id: g3
            source: "../../assets/imagens_png/aetherdock-gear-small.png"
            width: gearTrain.dSmall
            height: width
            readonly property real dist13: (gearTrain.dLarge + gearTrain.dSmall) * 0.44
            x: Math.round(gearTrain.g1cx - dist13 * 0.72 - width / 2)
            y: Math.round(gearTrain.g1cy + dist13 * 0.68 - height / 2)
            smooth: true
        }

        // 2. RIGHT & BOTTOM-RIGHT CLUSTER
        readonly property real g4cx: root.consoleX + root.consoleW * 0.96
        readonly property real g4cy: root.consoleY + root.consoleH * 0.38

        Image {
            id: g4
            source: "../../assets/imagens_png/aetherdock-gear-large.png"
            width: gearTrain.dLarge
            height: width
            x: Math.round(gearTrain.g4cx - width / 2)
            y: Math.round(gearTrain.g4cy - height / 2)
            smooth: true
        }

        Image {
            id: g5
            source: "../../assets/imagens_png/aetherdock-gear-medium.png"
            width: gearTrain.dMedium
            height: width
            readonly property real dist45: (gearTrain.dLarge + gearTrain.dMedium) * 0.44
            x: Math.round(gearTrain.g4cx - dist45 * 0.16 - width / 2)
            y: Math.round(gearTrain.g4cy + dist45 * 0.96 - height / 2)
            smooth: true
        }

        Image {
            id: g6
            source: "../../assets/imagens_png/aetherdock-gear-small.png"
            width: gearTrain.dSmall
            height: width
            readonly property real dist56: (gearTrain.dMedium + gearTrain.dSmall) * 0.44
            readonly property real g5cx: gearTrain.g4cx - ((gearTrain.dLarge + gearTrain.dMedium) * 0.44) * 0.16
            readonly property real g5cy: gearTrain.g4cy + ((gearTrain.dLarge + gearTrain.dMedium) * 0.44) * 0.96
            x: Math.round(g5cx - dist56 * 0.68 - width / 2)
            y: Math.round(g5cy + dist56 * 0.72 - height / 2)
            smooth: true
        }

        // 3. TOP-RIGHT EDGE CLUSTER (Medium + Small)
        readonly property real g7cx: root.consoleX + root.consoleW * 0.86
        readonly property real g7cy: root.consoleY + root.consoleH * 0.01

        Image {
            id: g7
            source: "../../assets/imagens_png/aetherdock-gear-medium.png"
            width: gearTrain.dMedium
            height: width
            x: Math.round(gearTrain.g7cx - width / 2)
            y: Math.round(gearTrain.g7cy - height / 2)
            smooth: true
        }

        Image {
            id: g8
            source: "../../assets/imagens_png/aetherdock-gear-small.png"
            width: gearTrain.dSmall
            height: width
            readonly property real dist78: (gearTrain.dMedium + gearTrain.dSmall) * 0.44
            x: Math.round(gearTrain.g7cx - dist78 * 0.96 - width / 2)
            y: Math.round(gearTrain.g7cy - dist78 * 0.14 - height / 2)
            smooth: true
        }

        // 4. BOTTOM-LEFT EDGE CLUSTER (Medium + Small)
        readonly property real g9cx: root.consoleX + root.consoleW * 0.16
        readonly property real g9cy: root.consoleY + root.consoleH * 0.98

        Image {
            id: g9
            source: "../../assets/imagens_png/aetherdock-gear-medium.png"
            width: gearTrain.dMedium
            height: width
            x: Math.round(gearTrain.g9cx - width / 2)
            y: Math.round(gearTrain.g9cy - height / 2)
            smooth: true
        }

        Image {
            id: g10
            source: "../../assets/imagens_png/aetherdock-gear-small.png"
            width: gearTrain.dSmall
            height: width
            readonly property real dist910: (gearTrain.dMedium + gearTrain.dSmall) * 0.44
            x: Math.round(gearTrain.g9cx + dist910 * 0.94 - width / 2)
            y: Math.round(gearTrain.g9cy + dist910 * 0.16 - height / 2)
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
