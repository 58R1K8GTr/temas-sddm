import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

Row {
    id: root
    width: implicitWidth
    height: implicitHeight

    required property var themeState
    property string uiFont: "Cinzel"

    signal suspendClicked()
    signal rebootClicked()
    signal powerOffClicked()

    spacing: 10

    Repeater {
        model: [
            { key: "suspend", label: "Suspender", can: (typeof sddm !== "undefined" && sddm ? sddm.canSuspend : true), accent: root.themeState.accentColor },
            { key: "reboot",  label: "Reiniciar", can: (typeof sddm !== "undefined" && sddm ? sddm.canReboot : true),  accent: root.themeState.warningColor },
            { key: "power",   label: "Desligar",  can: (typeof sddm !== "undefined" && sddm ? sddm.canPowerOff : true), accent: root.themeState.errorColor }
        ]

        delegate: Rectangle {
            id: pBtn
            property var btnData: modelData
            enabled: btnData.can
            opacity: enabled ? (pMouse.pressed ? 0.85 : 1.0) : 0.45
            height: 38
            width: btnRow.implicitWidth + 26
            radius: 12
            color: pMouse.containsMouse
                ? ColorManager.withAlpha(root.themeState.surfaceAltColor, 0.94)
                : ColorManager.withAlpha(root.themeState.surfaceColor, 0.88)
            border.width: 1.5
            border.color: pMouse.containsMouse ? btnData.accent : root.themeState.borderColor

            // Gilded inner hairline matching Aurelia's woodland grimoire card
            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                radius: 9
                color: "transparent"
                border.width: 1
                border.color: ColorManager.withAlpha(pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.accentColor, pMouse.containsMouse ? 0.55 : 0.22)
            }

            Row {
                id: btnRow
                anchors.centerIn: parent
                spacing: 8

                Canvas {
                    width: 14
                    height: 14
                    anchors.verticalCenter: parent.verticalCenter
                    property color iconCol: pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.accentColor
                    onIconColChanged: requestPaint()

                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = iconCol
                        ctx.fillStyle = iconCol
                        ctx.lineWidth = 1.6
                        ctx.lineCap = "round"

                        if (pBtn.btnData.key === "suspend") {
                            ctx.beginPath()
                            ctx.arc(7, 7, 5, 0.4, Math.PI * 1.65)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.arc(9.8, 4.2, 1.1, 0, Math.PI * 2)
                            ctx.fill()
                        } else if (pBtn.btnData.key === "reboot") {
                            ctx.beginPath()
                            ctx.arc(7, 7, 4.8, 0.3, Math.PI * 1.75)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.moveTo(11.5, 2.5)
                            ctx.lineTo(12, 6)
                            ctx.lineTo(8.5, 5.5)
                            ctx.stroke()
                        } else {
                            ctx.beginPath()
                            ctx.arc(7, 7.5, 4.8, -Math.PI * 0.32, Math.PI * 1.32)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.moveTo(7, 1.5)
                            ctx.lineTo(7, 6.5)
                            ctx.stroke()
                        }
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: pBtn.btnData.label
                    color: pMouse.containsMouse ? pBtn.btnData.accent : root.themeState.textColor
                    font.family: root.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            MouseArea {
                id: pMouse
                anchors.fill: parent
                enabled: pBtn.enabled
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (pBtn.btnData.key === "suspend") root.suspendClicked()
                    else if (pBtn.btnData.key === "reboot") root.rebootClicked()
                    else root.powerOffClicked()
                }
            }
        }
    }
}
