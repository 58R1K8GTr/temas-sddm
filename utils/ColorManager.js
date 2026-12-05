.pragma library

var THEME_DEFAULTS = {
    aurelia: {
        backgroundImage: "wallhaven-ey5pro_1920x1080.png",
        bgColor: "#18120C",
        surfaceColor: "#251E17",
        surfaceAltColor: "#302921",
        textColor: "#EDE0D4",
        subtextColor: "#D3C4B4",
        borderColor: "#504539",
        accentColor: "#F6BC70",
        accentSecondaryColor: "#BACD9F",
        accentTextColor: "#462A00",
        errorColor: "#FFB4AB",
        warningColor: "#DEC2A2",
        successColor: "#BACD9F",
        notePaperColor: "#F7E9D1",
        notePaperLineColor: "#D7C9B3",
        noteInkColor: "#211A13",
        noteAccentInkColor: "#815512",
        noteTitle: "Diário do Bosque",
        noteSubtitle: "Que a luz guie seus passos"
    },
    viridia: {
        backgroundImage: "wallhaven-jexerw_1920x1080.png",
        bgColor: "#101711",
        surfaceColor: "#19231A",
        surfaceAltColor: "#233124",
        textColor: "#E7F0E2",
        subtextColor: "#9EB59A",
        borderColor: "#3F5841",
        accentColor: "#98D48B",
        accentSecondaryColor: "#F4F0DC",
        accentTextColor: "#101711",
        errorColor: "#E57C7C",
        warningColor: "#E9D38C",
        successColor: "#98D48B",
        notePaperColor: "#EDF3E6",
        notePaperLineColor: "#C8D8BE",
        noteInkColor: "#1F2E22",
        noteAccentInkColor: "#4A7347",
        noteTitle: "Crônicas dos Esporos",
        noteSubtitle: "Santuário das águas verdes"
    }
}

function rawConfig(cfg, key) {
    if (!cfg) {
        return ""
    }
    if (typeof cfg.stringValue === "function") {
        var v = cfg.stringValue(key)
        return (v !== undefined && v !== null) ? String(v) : ""
    }
    var raw = cfg[key]
    return (raw !== undefined && raw !== null) ? String(raw) : ""
}

function strConfig(cfg, key, fallback) {
    var v = rawConfig(cfg, key).trim()
    return v !== "" ? v : fallback
}

function intConfig(cfg, key, fallback) {
    var v = rawConfig(cfg, key).trim()
    if (v === "") {
        return fallback
    }
    var n = parseInt(v, 10)
    return isNaN(n) ? fallback : n
}

function realConfig(cfg, key, fallback) {
    var v = rawConfig(cfg, key).trim()
    if (v === "") {
        return fallback
    }
    var n = parseFloat(v)
    return isNaN(n) ? fallback : n
}

function boolConfig(cfg, key, fallback) {
    var v = rawConfig(cfg, key).trim().toLowerCase()
    if (v === "") {
        return fallback
    }
    if (v === "true" || v === "1" || v === "yes" || v === "on") {
        return true
    }
    if (v === "false" || v === "0" || v === "no" || v === "off") {
        return false
    }
    return fallback
}

function resolveActiveTheme(cfg) {
    var name = strConfig(cfg, "theme", "aurelia").toLowerCase()
    if (THEME_DEFAULTS[name]) {
        return name
    }
    return "aurelia"
}

function themeKey(themeName, fieldName) {
    return themeName + fieldName.charAt(0).toUpperCase() + fieldName.slice(1)
}

function themeStr(cfg, themeName, fieldName, fallback) {
    var globalVal = rawConfig(cfg, fieldName).trim()
    if (globalVal !== "") {
        return globalVal
    }
    var themedVal = rawConfig(cfg, themeKey(themeName, fieldName)).trim()
    if (themedVal !== "") {
        return themedVal
    }
    var preset = THEME_DEFAULTS[themeName] || THEME_DEFAULTS.aurelia
    if (preset && preset[fieldName] !== undefined) {
        return preset[fieldName]
    }
    return fallback
}

function isValidHex(value) {
    if (value === undefined || value === null) {
        return false
    }
    var s = String(value).trim()
    if (s.charAt(0) === "#") {
        s = s.slice(1)
    }
    return /^([0-9A-Fa-f]{3}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/.test(s)
}

function normalizeHex(value, fallback) {
    if (!isValidHex(value)) {
        return fallback || "#F6BC70"
    }
    var s = String(value).trim()
    if (s.charAt(0) === "#") {
        s = s.slice(1)
    }
    if (s.length === 3) {
        s = s.charAt(0) + s.charAt(0) +
            s.charAt(1) + s.charAt(1) +
            s.charAt(2) + s.charAt(2)
    }
    return "#" + s.toUpperCase()
}

function themeHex(cfg, themeName, fieldName, fallback) {
    var v = themeStr(cfg, themeName, fieldName, fallback)
    return normalizeHex(v, normalizeHex(fallback))
}

function withAlpha(hex, alpha) {
    var norm = normalizeHex(hex, "#000000").slice(1)
    if (norm.length === 8) {
        norm = norm.slice(2)
    }
    var a = Math.max(0, Math.min(255, Math.round(alpha * 255)))
    var aHex = (a < 16 ? "0" : "") + a.toString(16).toUpperCase()
    return "#" + aHex + norm
}

function resolveImageUrl(path) {
    if (!path) {
        return ""
    }
    var p = String(path).trim()
    if (p === "") {
        return ""
    }
    if (p.indexOf("://") !== -1) {
        return p
    }
    if (p.charAt(0) === "/") {
        return "file://" + p
    }
    return p
}

function isCustomUserIcon(iconPath, ignoreDefaultSddmFace) {
    if (!iconPath) {
        return false
    }
    var p = String(iconPath).trim()
    if (p === "") {
        return false
    }
    if (ignoreDefaultSddmFace) {
        // SDDM assigns /usr/share/sddm/faces/.face.icon when no personal avatar exists
        if (p.indexOf("/usr/share/sddm/faces/.face.icon") !== -1 || p === ".face.icon") {
            return false
        }
    }
    return true
}

function cornerFiligreeSvg(hexColor) {
    var c = normalizeHex(hexColor, "#F6BC70")
    var svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 80 80' fill='none'>" +
        "<path d='M8 72 L8 16 Q8 8 16 8 L72 8' stroke='" + c + "' stroke-width='2.4' stroke-linecap='round'/>" +
        "<path d='M16 56 L16 20 Q16 16 20 16 L56 16' stroke='" + c + "' stroke-width='1.4' stroke-linecap='round' opacity='0.8'/>" +
        "<path d='M8 38 C22 38, 28 28, 24 18 C16 20, 12 28, 8 38 Z' fill='" + c + "' opacity='0.88'/>" +
        "<path d='M38 8 C38 22, 28 28, 18 24 C20 16, 28 12, 38 8 Z' fill='" + c + "' opacity='0.88'/>" +
        "<circle cx='14' cy='14' r='3.2' fill='" + c + "'/>" +
        "</svg>"
    return "data:image/svg+xml;utf8," + encodeURIComponent(svg)
}

function butterflySvg(hexColor) {
    var c = normalizeHex(hexColor, "#F6BC70")
    var svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 56' fill='none'>" +
        "<path d='M31 24 C20 6, 4 10, 8 24 C10 31, 20 32, 31 28 Z' fill='" + c + "' opacity='0.92'/>" +
        "<path d='M33 24 C44 6, 60 10, 56 24 C54 31, 44 32, 33 28 Z' fill='" + c + "' opacity='0.92'/>" +
        "<path d='M31 30 C18 32, 12 44, 20 48 C27 50, 31 40, 31 30 Z' fill='" + c + "' opacity='0.74'/>" +
        "<path d='M33 30 C46 32, 52 44, 44 48 C37 50, 33 40, 33 30 Z' fill='" + c + "' opacity='0.74'/>" +
        "<rect x='30.5' y='18' width='3' height='20' rx='1.5' fill='" + c + "'/>" +
        "</svg>"
    return "data:image/svg+xml;utf8," + encodeURIComponent(svg)
}
