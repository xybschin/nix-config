pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")

    FileView {
        id: file
        path: root.configHome + "/koda/theme.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }

    readonly property var data: {
        try {
            return JSON.parse(file.text())
        } catch (e) {
            console.warn("Theme: cannot read " + file.path + ": " + e)
            return { colors: {}, font: {}, radius: 0, terminal: "" }
        }
    }

    readonly property color bg: data.colors.bg
    readonly property color bgWash: data.colors.bgWash
    readonly property color surface: data.colors.surface
    readonly property color border: data.colors.border
    readonly property color text: data.colors.text
    readonly property color textDim: data.colors.textDim
    readonly property color select: data.colors.select
    readonly property color textWarm: data.colors.textWarm
    readonly property color wash: data.colors.wash
    readonly property color accent: data.colors.accent

    readonly property string fontFamily: data.font.family
    readonly property real fontSize: data.font.size
    readonly property string tileFontFamily: data.font.tileFamily
    readonly property real tileFontSize: data.font.tileSize

    readonly property string terminal: data.terminal

    readonly property int radiusLg: data.radius || 0
    readonly property int radius: Math.round(radiusLg / 2)

    readonly property int gapsOut: data.gapsOut || 0
    readonly property int barHeight: data.barHeight || 0

    // Fallback 4 matches settings.lua until theme.json is regenerated.
    readonly property real roundingPower: data.roundingPower || 4
}
