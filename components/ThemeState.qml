import QtQuick 2.0
import "../utils/ColorManager.js" as ColorManager

QtObject {
    id: theme

    property color bgColor: "#1D1813"
    property color surfaceColor: "#26201A"
    property color surfaceAltColor: "#342C24"
    property color textColor: "#F2E8D9"
    property color subtextColor: "#C4B49C"
    property color borderColor: "#5A4A39"
    property color accentColor: "#F6BC70"
    property color accentSecondaryColor: "#8BA870"
    property color accentTextColor: "#1D1813"
    property color errorColor: "#E06C75"
    property color warningColor: "#F0C674"
    property color successColor: "#98C379"

    property color notePaperColor: "#F4EBD9"
    property color notePaperLineColor: "#D8CBB2"
    property color noteInkColor: "#3A2B20"
    property color noteAccentInkColor: "#8C4A2F"

    function loadFromConfig(cfg) {
        theme.bgColor = ColorManager.hexConfig(cfg, "bgColor", "#1d1813")
        theme.surfaceColor = ColorManager.hexConfig(cfg, "surfaceColor", "#26201a")
        theme.surfaceAltColor = ColorManager.hexConfig(cfg, "surfaceAltColor", "#342c24")
        theme.textColor = ColorManager.hexConfig(cfg, "textColor", "#f2e8d9")
        theme.subtextColor = ColorManager.hexConfig(cfg, "subtextColor", "#c4b49c")
        theme.borderColor = ColorManager.hexConfig(cfg, "borderColor", "#5a4a39")
        theme.accentColor = ColorManager.hexConfig(cfg, "accentColor", "#f6bc70")
        theme.accentSecondaryColor = ColorManager.hexConfig(cfg, "accentSecondaryColor", "#8ba870")
        theme.accentTextColor = ColorManager.hexConfig(cfg, "accentTextColor", "#1d1813")
        theme.errorColor = ColorManager.hexConfig(cfg, "errorColor", "#e06c75")
        theme.warningColor = ColorManager.hexConfig(cfg, "warningColor", "#f0c674")
        theme.successColor = ColorManager.hexConfig(cfg, "successColor", "#98c379")

        theme.notePaperColor = ColorManager.hexConfig(cfg, "notePaperColor", "#f4ebd9")
        theme.notePaperLineColor = ColorManager.hexConfig(cfg, "notePaperLineColor", "#d8cbb2")
        theme.noteInkColor = ColorManager.hexConfig(cfg, "noteInkColor", "#3a2b20")
        theme.noteAccentInkColor = ColorManager.hexConfig(cfg, "noteAccentInkColor", "#8c4a2f")
    }
}
