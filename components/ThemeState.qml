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
    property color accentTextColor: "#462A00"
    property color errorColor: "#FFB4AB"
    property color warningColor: "#DEC2A2"
    property color successColor: "#BACD9F"

    // Fixed per-theme firefly/spore colors (yellow for Aurelia, green for Viridia)
    property color fireflyColor: "#FFD859"

    // Notepad colors (used only by Aurelia)
    property color notePaperColor: "#F7E9D1"
    property color notePaperLineColor: "#D7C9B3"
    property color noteInkColor: "#211A13"
    property color noteAccentInkColor: "#815512"

    function loadFromConfig(cfg) {
        var t = ColorManager.resolveActiveTheme(cfg)
        theme.activeTheme = t

        theme.bgColor = ColorManager.themeHex(cfg, t, "bgColor")
        theme.surfaceColor = ColorManager.themeHex(cfg, t, "surfaceColor")
        theme.surfaceAltColor = ColorManager.themeHex(cfg, t, "surfaceAltColor")
        theme.textColor = ColorManager.themeHex(cfg, t, "textColor")
        theme.subtextColor = ColorManager.themeHex(cfg, t, "subtextColor")
        theme.borderColor = ColorManager.themeHex(cfg, t, "borderColor")
        theme.accentColor = ColorManager.themeHex(cfg, t, "accentColor")
        theme.accentTextColor = ColorManager.themeHex(cfg, t, "accentTextColor")
        theme.errorColor = ColorManager.themeHex(cfg, t, "errorColor")
        theme.warningColor = ColorManager.themeHex(cfg, t, "warningColor")
        theme.successColor = ColorManager.themeHex(cfg, t, "successColor")

        theme.fireflyColor = (t === "viridia") ? "#7BE06B" : "#FFD859"
    }
}
