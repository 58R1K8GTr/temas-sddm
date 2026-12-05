import QtQuick 2.0

Item {
    id: root

    required property var themeState

    readonly property var wispSpecs: [
        { rx: 0.07, ry: 0.22, sz: 6, dur: 4200, pause: 600,  dx: 22,  dy: -30, maxOp: 0.92, secondary: false },
        { rx: 0.13, ry: 0.44, sz: 4, dur: 5100, pause: 1100, dx: -16, dy: -26, maxOp: 0.85, secondary: true  },
        { rx: 0.18, ry: 0.75, sz: 7, dur: 4700, pause: 400,  dx: 24,  dy: -38, maxOp: 0.95, secondary: false },
        { rx: 0.24, ry: 0.14, sz: 5, dur: 3900, pause: 900,  dx: -18, dy: -24, maxOp: 0.88, secondary: false },
        { rx: 0.28, ry: 0.60, sz: 8, dur: 5600, pause: 700,  dx: 20,  dy: -32, maxOp: 0.90, secondary: true  },
        { rx: 0.33, ry: 0.88, sz: 5, dur: 4400, pause: 1300, dx: 14,  dy: -28, maxOp: 0.82, secondary: false },
        { rx: 0.38, ry: 0.32, sz: 4, dur: 3700, pause: 500,  dx: -20, dy: -22, maxOp: 0.86, secondary: false },
        { rx: 0.43, ry: 0.11, sz: 6, dur: 4900, pause: 1000, dx: 18,  dy: -26, maxOp: 0.92, secondary: true  },
        { rx: 0.47, ry: 0.78, sz: 7, dur: 5300, pause: 800,  dx: -22, dy: -34, maxOp: 0.94, secondary: false },
        { rx: 0.52, ry: 0.46, sz: 4, dur: 4100, pause: 1400, dx: 16,  dy: -20, maxOp: 0.78, secondary: false },
        { rx: 0.56, ry: 0.21, sz: 6, dur: 4600, pause: 650,  dx: -24, dy: -30, maxOp: 0.90, secondary: true  },
        { rx: 0.61, ry: 0.86, sz: 5, dur: 3800, pause: 950,  dx: 20,  dy: -32, maxOp: 0.88, secondary: false },
        { rx: 0.65, ry: 0.14, sz: 7, dur: 5400, pause: 550,  dx: 14,  dy: -24, maxOp: 0.92, secondary: false },
        { rx: 0.69, ry: 0.64, sz: 4, dur: 4300, pause: 1200, dx: -16, dy: -28, maxOp: 0.84, secondary: true  },
        { rx: 0.74, ry: 0.38, sz: 8, dur: 5000, pause: 750,  dx: -26, dy: -34, maxOp: 0.95, secondary: false },
        { rx: 0.78, ry: 0.80, sz: 6, dur: 4500, pause: 1050, dx: 18,  dy: -36, maxOp: 0.89, secondary: false },
        { rx: 0.82, ry: 0.24, sz: 5, dur: 3600, pause: 850,  dx: -20, dy: -26, maxOp: 0.86, secondary: true  },
        { rx: 0.86, ry: 0.54, sz: 7, dur: 5200, pause: 450,  dx: -18, dy: -32, maxOp: 0.94, secondary: false },
        { rx: 0.90, ry: 0.16, sz: 4, dur: 4000, pause: 1150, dx: 12,  dy: -22, maxOp: 0.82, secondary: false },
        { rx: 0.93, ry: 0.71, sz: 6, dur: 4800, pause: 600,  dx: -22, dy: -30, maxOp: 0.90, secondary: true  },
        { rx: 0.09, ry: 0.86, sz: 5, dur: 4400, pause: 1250, dx: 18,  dy: -28, maxOp: 0.86, secondary: true  },
        { rx: 0.15, ry: 0.09, sz: 6, dur: 5100, pause: 500,  dx: 16,  dy: -24, maxOp: 0.90, secondary: false },
        { rx: 0.30, ry: 0.49, sz: 4, dur: 3500, pause: 950,  dx: -14, dy: -22, maxOp: 0.80, secondary: false },
        { rx: 0.50, ry: 0.92, sz: 6, dur: 4700, pause: 700,  dx: 20,  dy: -26, maxOp: 0.88, secondary: true  },
        { rx: 0.72, ry: 0.52, sz: 5, dur: 4200, pause: 1350, dx: -18, dy: -24, maxOp: 0.85, secondary: false },
        { rx: 0.84, ry: 0.88, sz: 7, dur: 5500, pause: 650,  dx: -14, dy: -34, maxOp: 0.93, secondary: false },
        { rx: 0.95, ry: 0.39, sz: 4, dur: 3900, pause: 900,  dx: -16, dy: -26, maxOp: 0.84, secondary: true  },
        { rx: 0.05, ry: 0.56, sz: 7, dur: 5300, pause: 800,  dx: 22,  dy: -30, maxOp: 0.92, secondary: false }
    ]

    Repeater {
        model: root.wispSpecs
        delegate: Item {
            id: wisp
            property var spec: modelData
            property real driftX: 0
            property real driftY: 0
            property real glowOpacity: 0.0
            property real pulseScale: 0.7

            x: root.width * spec.rx + driftX
            y: root.height * spec.ry + driftY
            width: spec.sz * 3.6
            height: width
            opacity: glowOpacity
            scale: pulseScale

            // Soft outer halo
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: width
                radius: width / 2
                color: spec.secondary ? root.themeState.accentSecondaryColor : root.themeState.accentColor
                opacity: 0.26
            }

            // Mid warm ring
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.58
                height: width
                radius: width / 2
                color: spec.secondary ? root.themeState.accentSecondaryColor : root.themeState.accentColor
                opacity: 0.45
            }

            // Bright core
            Rectangle {
                anchors.centerIn: parent
                width: spec.sz
                height: width
                radius: width / 2
                color: spec.secondary ? root.themeState.accentSecondaryColor : root.themeState.accentColor
                opacity: 0.96
            }

            SequentialAnimation on driftX {
                loops: Animation.Infinite
                NumberAnimation { to: wisp.spec.dx; duration: wisp.spec.dur; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: wisp.spec.dur; easing.type: Easing.InOutSine }
            }

            SequentialAnimation on driftY {
                loops: Animation.Infinite
                NumberAnimation { to: wisp.spec.dy; duration: wisp.spec.dur * 0.9; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: wisp.spec.dur * 0.9; easing.type: Easing.InOutSine }
            }

            // Appear and disappear smoothly like twinkling fireflies
            SequentialAnimation on glowOpacity {
                loops: Animation.Infinite
                PauseAnimation { duration: wisp.spec.pause }
                NumberAnimation { from: 0.0; to: wisp.spec.maxOp; duration: wisp.spec.dur * 0.45; easing.type: Easing.InOutSine }
                PauseAnimation { duration: Math.round(wisp.spec.pause * 0.45) }
                NumberAnimation { from: wisp.spec.maxOp; to: 0.0; duration: wisp.spec.dur * 0.45; easing.type: Easing.InOutSine }
                PauseAnimation { duration: Math.round(wisp.spec.pause * 0.6) }
            }

            SequentialAnimation on pulseScale {
                loops: Animation.Infinite
                PauseAnimation { duration: wisp.spec.pause }
                NumberAnimation { from: 0.65; to: 1.15; duration: wisp.spec.dur * 0.45; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.15; to: 0.65; duration: wisp.spec.dur * 0.45; easing.type: Easing.InOutSine }
            }
        }
    }
}
