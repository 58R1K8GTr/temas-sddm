import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Row {
    id: root

    required property var themeState
    property string uiFont: "Adwaita Sans"

    signal suspendClicked()
    signal rebootClicked()
    signal powerOffClicked()

    spacing: 8

    Rectangle {
        visible: typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true
        height: 34
        width: suspendText.implicitWidth + 24
        radius: 10
        color: suspendMouse.containsMouse
            ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.92)
            : ColorManager.withAlpha(root.themeState.surfaceColor, 0.85)
        border.width: 1
        border.color: suspendMouse.containsMouse ? root.themeState.accentColor : root.themeState.borderColor

        Text {
            id: suspendText
            anchors.centerIn: parent
            text: "Suspender"
            color: suspendMouse.containsMouse ? root.themeState.accentColor : root.themeState.textColor
            font.family: root.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
        }

        MouseArea {
            id: suspendMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.suspendClicked()
        }
    }

    Rectangle {
        visible: typeof sddm !== "undefined" && sddm ? sddm.canReboot : true
        height: 34
        width: rebootText.implicitWidth + 24
        radius: 10
        color: rebootMouse.containsMouse
            ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.92)
            : ColorManager.withAlpha(root.themeState.surfaceColor, 0.85)
        border.width: 1
        border.color: rebootMouse.containsMouse ? root.themeState.warningColor : root.themeState.borderColor

        Text {
            id: rebootText
            anchors.centerIn: parent
            text: "Reiniciar"
            color: rebootMouse.containsMouse ? root.themeState.warningColor : root.themeState.textColor
            font.family: root.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
        }

        MouseArea {
            id: rebootMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.rebootClicked()
        }
    }

    Rectangle {
        visible: typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true
        height: 34
        width: powerText.implicitWidth + 24
        radius: 10
        color: powerMouse.containsMouse
            ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.92)
            : ColorManager.withAlpha(root.themeState.surfaceColor, 0.85)
        border.width: 1
        border.color: powerMouse.containsMouse ? root.themeState.errorColor : root.themeState.borderColor

        Text {
            id: powerText
            anchors.centerIn: parent
            text: "Desligar"
            color: powerMouse.containsMouse ? root.themeState.errorColor : root.themeState.textColor
            font.family: root.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
        }

        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.powerOffClicked()
        }
    }
}
