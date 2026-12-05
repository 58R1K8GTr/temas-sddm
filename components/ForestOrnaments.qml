import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState

    readonly property bool isViridia: root.themeState.activeTheme === "viridia"

    // =========================================================================
    // VIRIDIA ORNAMENTS (Swaying moss lantern & glowing mushroom cluster)
    // =========================================================================
    Item {
        visible: root.isViridia
        anchors.fill: parent

        // Top-left hanging woodland lantern
        Item {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.leftMargin: 44
            width: 96
            height: 150

            // Soft lantern halo
            Rectangle {
                x: 16
                y: 48
                width: 64
                height: 64
                radius: 32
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
                source: "../assets/ornaments/moss-lantern.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
                transformOrigin: Item.Top

                SequentialAnimation on rotation {
                    loops: Animation.Infinite
                    NumberAnimation { from: -3.2; to: 3.2; duration: 3400; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 3.2; to: -3.2; duration: 3400; easing.type: Easing.InOutSine }
                }
            }
        }

        // Bottom-left glowing forest mushrooms
        Item {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.bottomMargin: 64
            anchors.leftMargin: 28
            width: 136
            height: 120
            visible: root.width >= 900

            Rectangle {
                x: 22
                y: 18
                width: 90
                height: 70
                radius: 35
                color: root.themeState.accentSecondaryColor
                opacity: 0.14

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.26; duration: 2600; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.10; duration: 2600; easing.type: Easing.InOutSine }
                }
            }

            Image {
                anchors.fill: parent
                source: "../assets/ornaments/mushroom-cluster.svg"
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
        }
    }

    // =========================================================================
    // SUBTLE FLOATING BUTTERFLY (shared light touch for both Aurelia & Viridia)
    // =========================================================================
    Item {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 126
        anchors.rightMargin: 72
        width: 40
        height: 34
        rotation: -14
        visible: root.width >= 760

        Image {
            anchors.fill: parent
            source: ColorManager.butterflySvg(root.themeState.accentColor)
            fillMode: Image.PreserveAspectFit
            opacity: 0.88
            smooth: true
        }

        SequentialAnimation on y {
            loops: Animation.Infinite
            NumberAnimation { to: 118; duration: 2400; easing.type: Easing.InOutSine }
            NumberAnimation { to: 126; duration: 2400; easing.type: Easing.InOutSine }
        }
    }
}
