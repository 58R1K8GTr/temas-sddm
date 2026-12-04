import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState

    // Top-left mossy branch + hanging cloth spirit charm
    Item {
        anchors.top: parent.top
        anchors.left: parent.left
        width: 340
        height: 240

        Image {
            id: leftBranch
            anchors.top: parent.top
            anchors.left: parent.left
            width: 320
            height: 160
            source: "../assets/ornaments/branch-vine.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
            opacity: 0.92
        }

        // Dangling forest spirit doll swaying softly from the branch
        Image {
            id: spiritCharm
            x: 158
            y: 34
            width: 68
            height: 114
            source: "../assets/ornaments/spirit-charm.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
            transformOrigin: Item.Top

            SequentialAnimation on rotation {
                loops: Animation.Infinite
                NumberAnimation { from: -4.0; to: 4.0; duration: 3200; easing.type: Easing.InOutSine }
                NumberAnimation { from: 4.0; to: -4.0; duration: 3200; easing.type: Easing.InOutSine }
            }
        }
    }

    // Top-right mirrored mossy branch
    Item {
        anchors.top: parent.top
        anchors.right: parent.right
        width: 320
        height: 160

        Image {
            anchors.fill: parent
            source: "../assets/ornaments/branch-vine.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
            opacity: 0.88
            transform: Scale {
                origin.x: 160
                xScale: -1
            }
        }
    }

    // Bottom-left luminous forest spirit fox/squirrel perched near the corner
    Item {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.bottomMargin: 64
        anchors.leftMargin: 28
        width: 144
        height: 120
        visible: root.width >= 900

        // Ambient golden tail glow
        Rectangle {
            x: 68
            y: 16
            width: 68
            height: 68
            radius: 34
            color: root.themeState.accentColor
            opacity: 0.16

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0.28; duration: 2200; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.12; duration: 2200; easing.type: Easing.InOutSine }
            }
        }

        Image {
            anchors.fill: parent
            source: "../assets/ornaments/spirit-fox.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
    }

    // Floating forest butterfly near upper-right area
    Item {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 132
        anchors.rightMargin: 74
        width: 42
        height: 36
        rotation: -14
        visible: root.width >= 760

        Image {
            anchors.fill: parent
            source: ColorManager.butterflySvg(root.themeState.accentColor)
            fillMode: Image.PreserveAspectFit
            opacity: 0.90
            smooth: true
        }

        SequentialAnimation on y {
            loops: Animation.Infinite
            NumberAnimation { to: 124; duration: 2400; easing.type: Easing.InOutSine }
            NumberAnimation { to: 132; duration: 2400; easing.type: Easing.InOutSine }
        }
    }
}
