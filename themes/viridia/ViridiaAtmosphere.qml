import QtQuick 2.0

Item {
    id: root
    clip: true

    property bool animationsEnabled: true

    // Invisible periodic wind state drives the leaves without drawing wind ribbons.
    property real windStrength: 0.0
    property real windDirection: 1.0

    onAnimationsEnabledChanged: {
        if (!animationsEnabled) {
            windStrength = 0.0
        }
    }

    // =========================================================================
    // 1. PERIODIC WIND GUST CONTROLLER ("vento batendo de tempos em tempos")
    // =========================================================================
    SequentialAnimation {
        id: gustCycle
        running: root.animationsEnabled
        loops: Animation.Infinite

        PauseAnimation { duration: 3600 }

        ParallelAnimation {
            ScriptAction { script: root.windDirection = Math.random() < 0.5 ? -1.0 : 1.0 }
            SequentialAnimation {
                NumberAnimation {
                    target: root
                    property: "windStrength"
                    from: 0.0
                    to: 1.0
                    duration: 1100
                    easing.type: Easing.OutCubic
                }
                // Hold the sideways push long enough for the leaves to travel with it.
                PauseAnimation { duration: 3200 }
                NumberAnimation {
                    target: root
                    property: "windStrength"
                    from: 1.0
                    to: 0.0
                    duration: 2600
                    easing.type: Easing.InOutQuad
                }
            }
        }
        PauseAnimation { duration: 1400 }
    }

    // =========================================================================
    // 3. FALLING LEAVES REACTING TO WIND ("folhas movem conforme o vento")
    // =========================================================================
    readonly property var leafSpecs: [
        { rx: 0.06, sz: 15, dur: 8500,  pause: 200,  dx: 82,  gustPush: 135, rotA: -18, rotB: 42, rotPause: 700,  rotDur: 2100, swayPause: 350,  swayDur: 1450, swayA: -18, swayB: 27, source: "../../assets/ornaments/viridia-leaf-green.svg" },
        { rx: 0.16, sz: 26, dur: 10800, pause: 1800, dx: -95, gustPush: 165, rotA: 12,  rotB: -54, rotPause: 2500, rotDur: 2900, swayPause: 1800, swayDur: 2100, swayA: 18,  swayB: -30, source: "../../assets/ornaments/viridia-leaf-lime.svg" },
        { rx: 0.27, sz: 19, dur: 7600,  pause: 900,  dx: 120, gustPush: 120, rotA: -16, rotB: 68, rotPause: 1300, rotDur: 1700, swayPause: 900,  swayDur: 1750, swayA: -28, swayB: 13, source: "../../assets/ornaments/viridia-leaf-green.svg" },
        { rx: 0.38, sz: 30, dur: 12500, pause: 3100, dx: -75, gustPush: 190, rotA: 16,  rotB: -38, rotPause: 3600, rotDur: 3300, swayPause: 2700, swayDur: 2450, swayA: 12,  swayB: -24, source: "../../assets/ornaments/viridia-leaf-yellow.svg" },
        { rx: 0.49, sz: 22, dur: 9200,  pause: 1400, dx: 105, gustPush: 145, rotA: -22, rotB: 52, rotPause: 1900, rotDur: 2300, swayPause: 1700, swayDur: 1900, swayA: -12, swayB: 30, source: "../../assets/ornaments/viridia-leaf-lime.svg" },
        { rx: 0.58, sz: 17, dur: 8100,  pause: 4200, dx: -115, gustPush: 130, rotA: 10,  rotB: -62, rotPause: 4800, rotDur: 1800, swayPause: 4200, swayDur: 1550, swayA: 26,  swayB: -15, source: "../../assets/ornaments/viridia-leaf-amber.svg" },
        { rx: 0.67, sz: 28, dur: 11600, pause: 600,  dx: 74,  gustPush: 180, rotA: -14, rotB: 34, rotPause: 1100, rotDur: 3100, swayPause: 500,  swayDur: 2250, swayA: -22, swayB: 16, source: "../../assets/ornaments/viridia-leaf-green.svg" },
        { rx: 0.77, sz: 20, dur: 8900,  pause: 2500, dx: -130, gustPush: 115, rotA: 18,  rotB: -48, rotPause: 2900, rotDur: 1950, swayPause: 2400, swayDur: 1650, swayA: 14,  swayB: -28, source: "../../assets/ornaments/viridia-leaf-yellow.svg" },
        { rx: 0.85, sz: 24, dur: 9700,  pause: 1100, dx: 95,  gustPush: 150, rotA: -18, rotB: 58, rotPause: 1600, rotDur: 2750, swayPause: 1250, swayDur: 2050, swayA: -26, swayB: 11, source: "../../assets/ornaments/viridia-leaf-lime.svg" },
        { rx: 0.12, sz: 18, dur: 8300,  pause: 3600, dx: -105, gustPush: 125, rotA: 14,  rotB: -36, rotPause: 3900, rotDur: 2200, swayPause: 3300, swayDur: 1800, swayA: 22,  swayB: -12, source: "../../assets/ornaments/viridia-leaf-amber.svg" }
    ]

    Item {
        anchors.fill: parent
        visible: root.animationsEnabled

        Repeater {
            model: root.leafSpecs
            delegate: Item {
                id: leaf
                property var spec: modelData
                property real baseX: root.width * spec.rx
                property real baseDrift: 0
                property real flutterX: 0
                property real baseRot: 0

                // Wind gust pushes leaves sideways & tilts them horizontally
                x: baseX + baseDrift + flutterX + (root.windStrength * root.windDirection * spec.gustPush)
                y: -46
                width: spec.sz
                height: spec.sz * 0.75
                rotation: baseRot + (root.windStrength * 34)
                opacity: 0.0

                Image {
                    anchors.fill: parent
                    source: leaf.spec.source
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: leaf.spec.pause }
                    NumberAnimation { target: leaf; property: "y"; from: -46; to: root.height + 46; duration: leaf.spec.dur; easing.type: Easing.Linear }
                }

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: leaf.spec.pause }
                    NumberAnimation { target: leaf; property: "baseDrift"; from: 0; to: leaf.spec.dx; duration: leaf.spec.dur; easing.type: Easing.OutQuad }
                }

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: leaf.spec.swayPause }
                    NumberAnimation { target: leaf; property: "flutterX"; from: leaf.spec.swayA; to: leaf.spec.swayB; duration: leaf.spec.swayDur; easing.type: Easing.InOutSine }
                    NumberAnimation { target: leaf; property: "flutterX"; from: leaf.spec.swayB; to: leaf.spec.swayA; duration: leaf.spec.swayDur; easing.type: Easing.InOutSine }
                }

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: leaf.spec.rotPause }
                    NumberAnimation { target: leaf; property: "baseRot"; from: leaf.spec.rotA; to: leaf.spec.rotB; duration: leaf.spec.rotDur; easing.type: Easing.InOutSine }
                    NumberAnimation { target: leaf; property: "baseRot"; from: leaf.spec.rotB; to: leaf.spec.rotA; duration: leaf.spec.rotDur; easing.type: Easing.InOutSine }
                }

                SequentialAnimation {
                    running: root.animationsEnabled
                    loops: Animation.Infinite
                    PauseAnimation { duration: leaf.spec.pause }
                    NumberAnimation { target: leaf; property: "opacity"; from: 0.0; to: 0.90; duration: 700 }
                    PauseAnimation { duration: leaf.spec.dur - 1500 }
                    NumberAnimation { target: leaf; property: "opacity"; from: 0.90; to: 0.0; duration: 800 }
                }
            }
        }
    }

}
