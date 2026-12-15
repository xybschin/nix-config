import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// Ears rounding Waybar's corners: an Lp arc matching Hyprland's rounding_power, not a circle.
Scope {
    id: root

    // Waybar height: `height` in ../waybar/default.nix.
    readonly property int barH: 48
    readonly property color c: "#FF101010"
    // Lp arc radius: gapsOut + effective window radius (radius * power / 2).
    readonly property real r1: Theme.gapsOut + Theme.radiusLg * Theme.roundingPower / 2
    // Single cubic approximating the Lp arc, through its diagonal point.
    readonly property real cubicPull: (8 * Math.pow(2, -1 / Theme.roundingPower) - 4) / 3

    component Ear: PanelWindow {
        property bool flip: false

        anchors {
            bottom: true
            left: !flip
            right: flip
        }
        margins.bottom: root.barH
        exclusionMode: ExclusionMode.Ignore
        // Waybar's namespace, so Hyprland applies the same blur rule (rules.lua).
        WlrLayershell.namespace: "waybar"
        implicitWidth: root.r1
        implicitHeight: root.r1
        color: "transparent"
        mask: Region {} // click-through

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            transform: Scale { xScale: flip ? -1 : 1; origin.x: root.r1 / 2 }
            ShapePath {
                fillColor: root.c
                strokeWidth: 0
                startX: 0
                startY: 0
                PathLine { x: 0; y: root.r1 }
                PathLine { x: root.r1; y: root.r1 }
                PathCubic {
                    control1X: (1 - root.cubicPull) * root.r1; control1Y: root.r1
                    control2X: 0; control2Y: root.cubicPull * root.r1
                    x: 0; y: 0
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        Scope {
            required property var modelData

            Ear { screen: modelData }
            Ear { screen: modelData; flip: true }
        }
    }
}
