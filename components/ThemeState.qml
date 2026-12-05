import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

QtObject {
    id: theme

    property string activeTheme: "aurelia"

    property color bgColor: "#18120C"
    property color surfaceColor: "#251E17"
    property color surfaceAltColor: "#302921"
    property color textColor: "#EDE0D4"
    property color subtextColor: "#D3C4B4"
    property color borderColor: "#504539"
    property color accentColor: "#F6BC70"
    property color accentSecondaryColor: "#BACD9F"
    property color accentTextColor: "#462A00"
    property color errorColor: "#FFB4AB"
    property color warningColor: "#DEC2A2"
    property color successColor: "#BACD9F"

    property color notePaperColor: "#F7E9D1"
    property color notePaperLineColor: "#D7C9B3"
    property color noteInkColor: "#211A13"
    property color noteAccentInkColor: "#815512"

    function loadFromConfig(cfg) {
        var t = ColorManager.resolveActiveTheme(cfg)
        theme.activeTheme = t

        theme.bgColor = ColorManager.themeHex(cfg, t, "bgColor", "#18120C")
        theme.surfaceColor = ColorManager.themeHex(cfg, t, "surfaceColor", "#251E17")
        theme.surfaceAltColor = ColorManager.themeHex(cfg, t, "surfaceAltColor", "#302921")
        theme.textColor = ColorManager.themeHex(cfg, t, "textColor", "#EDE0D4")
        theme.subtextColor = ColorManager.themeHex(cfg, t, "subtextColor", "#D3C4B4")
        theme.borderColor = ColorManager.themeHex(cfg, t, "borderColor", "#504539")
        theme.accentColor = ColorManager.themeHex(cfg, t, "accentColor", "#F6BC70")
        theme.accentSecondaryColor = ColorManager.themeHex(cfg, t, "accentSecondaryColor", "#BACD9F")
        theme.accentTextColor = ColorManager.themeHex(cfg, t, "accentTextColor", "#462A00")
        theme.errorColor = ColorManager.themeHex(cfg, t, "errorColor", "#FFB4AB")
        theme.warningColor = ColorManager.themeHex(cfg, t, "warningColor", "#DEC2A2")
        theme.successColor = ColorManager.themeHex(cfg, t, "successColor", "#BACD9F")

        theme.notePaperColor = ColorManager.themeHex(cfg, t, "notePaperColor", "#F7E9D1")
        theme.notePaperLineColor = ColorManager.themeHex(cfg, t, "notePaperLineColor", "#D7C9B3")
        theme.noteInkColor = ColorManager.themeHex(cfg, t, "noteInkColor", "#211A13")
        theme.noteAccentInkColor = ColorManager.themeHex(cfg, t, "noteAccentInkColor", "#815512")
    }
}
