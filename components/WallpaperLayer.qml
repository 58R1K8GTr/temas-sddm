import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Item {
    id: root

    required property var themeState
    property string userBackgroundImage: ""
    property string defaultBackgroundImage: "assets/default-bg.png"
    property real overlayOpacity: 0.22

    readonly property string resolvedUserSource: ColorManager.resolveImageUrl(root.userBackgroundImage)
    readonly property string resolvedDefaultSource: ColorManager.resolveImageUrl(root.defaultBackgroundImage)
    readonly property bool hasValidUserImage: resolvedUserSource !== "" && userImg.status === Image.Ready

    // Fallback solid color only if neither image is ready yet
    Rectangle {
        anchors.fill: parent
        color: root.themeState.bgColor
    }

    // Default theme wallpaper: ONLY loaded/visible when user has NO valid image
    Image {
        id: defaultImg
        anchors.fill: parent
        source: !root.hasValidUserImage ? root.resolvedDefaultSource : ""
        fillMode: Image.PreserveAspectCrop
        visible: !root.hasValidUserImage && status === Image.Ready
        asynchronous: true
        smooth: true
    }

    // User custom wallpaper from theme.conf: ONLY visible when loaded cleanly
    Image {
        id: userImg
        anchors.fill: parent
        source: root.resolvedUserSource
        fillMode: Image.PreserveAspectCrop
        visible: root.hasValidUserImage
        asynchronous: true
        smooth: true
    }

    // Gentle atmosphere tint controlled by theme.conf
    Rectangle {
        anchors.fill: parent
        color: root.themeState.bgColor
        opacity: root.overlayOpacity
    }
}
