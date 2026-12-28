import QtQuick 2.0

Row {
    id: root

    property real percentage: 0.0 // 0..100
    property int leafCount: 10
    property real leafSize: 24

    spacing: -1

    readonly property int filledCount: Math.max(0, Math.min(leafCount, Math.round((percentage / 100.0) * leafCount)))

    Repeater {
        model: root.leafCount
        delegate: Item {
            width: root.leafSize
            height: Math.round(root.leafSize * 0.56)

            readonly property bool isFilled: index < root.filledCount

            Image {
                anchors.fill: parent
                source: "../../assets/imagens_png/viridia-login-button-leaf.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                opacity: parent.isFilled ? 0.96 : 0.18
            }
        }
    }
}
