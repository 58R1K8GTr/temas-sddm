import QtQuick 2.0

Item {
    id: root

    required property var themeState

    // Top-left hand-inked mossy lantern swaying gently
    Item {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: 42
        width: 96
        height: 150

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
                NumberAnimation { to: 0.30; duration: 2200; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.12; duration: 2200; easing.type: Easing.InOutSine }
            }
        }

        Image {
            anchors.fill: parent
            source: "../../assets/ornaments/moss-lantern.svg"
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

    // Bottom-left hand-inked glowing mushroom cluster
    Item {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.bottomMargin: 66
        anchors.leftMargin: 28
        width: 140
        height: 124
        visible: root.width >= 820

        Rectangle {
            x: 24
            y: 18
            width: 92
            height: 74
            radius: 37
            color: root.themeState.accentColor
            opacity: 0.15

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0.28; duration: 2600; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.10; duration: 2600; easing.type: Easing.InOutSine }
            }
        }

        Image {
            anchors.fill: parent
            source: "../../assets/ornaments/mushroom-cluster.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
    }
}
