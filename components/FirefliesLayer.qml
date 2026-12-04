import QtQuick 2.0

Item {
    id: root

    required property var themeState

    readonly property var wispSpecs: [
        { rx: 0.12, ry: 0.28, sz: 7, dur: 5200, dx: 26, dy: -34, secondary: false },
        { rx: 0.22, ry: 0.72, sz: 5, dur: 6400, dx: -18, dy: -42, secondary: true },
        { rx: 0.34, ry: 0.18, sz: 6, dur: 4800, dx: 22, dy: -28, secondary: false },
        { rx: 0.44, ry: 0.84, sz: 8, dur: 7100, dx: 30, dy: -36, secondary: false },
        { rx: 0.58, ry: 0.24, sz: 5, dur: 5900, dx: -24, dy: -30, secondary: true },
        { rx: 0.68, ry: 0.76, sz: 7, dur: 6200, dx: 20, dy: -44, secondary: false },
        { rx: 0.78, ry: 0.36, sz: 9, dur: 5500, dx: -26, dy: -32, secondary: false },
        { rx: 0.86, ry: 0.64, sz: 6, dur: 6800, dx: -18, dy: -38, secondary: true },
        { rx: 0.18, ry: 0.54, sz: 4, dur: 4600, dx: 16, dy: -26, secondary: false },
        { rx: 0.88, ry: 0.22, sz: 5, dur: 5400, dx: -22, dy: -28, secondary: false },
        { rx: 0.08, ry: 0.82, sz: 6, dur: 6100, dx: 20, dy: -32, secondary: true },
        { rx: 0.62, ry: 0.12, sz: 4, dur: 5000, dx: 14, dy: -22, secondary: false }
    ]

    Repeater {
        model: root.wispSpecs
        delegate: Item {
            id: wisp
            property var spec: modelData
            property real driftX: 0
            property real driftY: 0
            property real glowOpacity: 0.25

            x: root.width * spec.rx + driftX
            y: root.height * spec.ry + driftY
            width: spec.sz * 3.2
            height: width
            opacity: glowOpacity

            // Soft outer halo
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: width
                radius: width / 2
                color: spec.secondary ? root.themeState.accentSecondaryColor : root.themeState.accentColor
                opacity: 0.24
            }

            // Bright core
            Rectangle {
                anchors.centerIn: parent
                width: spec.sz
                height: width
                radius: width / 2
                color: spec.secondary ? root.themeState.accentSecondaryColor : root.themeState.accentColor
                opacity: 0.92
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

            SequentialAnimation on glowOpacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0.85; duration: wisp.spec.dur * 0.55; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.22; duration: wisp.spec.dur * 0.55; easing.type: Easing.InOutSine }
            }
        }
    }
}
