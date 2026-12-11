import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// Corner "ears" above Waybar's top corners, making the square-cornered
// bar look rounded. Hyprland rounds window corners with an Lp curve
// (rounding_power; 2 is a circle) at an effective radius of
// borderRadius * roundingPower / 2, centred inset from the window's
// nominal corner. An ear arc with the same centre and exponent, radius
// gapsOut larger, stays gapsOut away from the window corner all the way
// round — a plain circle (the power-2 case) pinches into the window
// along the diagonal once power > 2. All values come from appearance.nix
// via Theme.
Scope {
    id: root

    // Waybar height: `height` in ../waybar/default.nix.
    readonly property int barH: 48
    readonly property color c: "#FF101010"
    // Ear size = Lp arc radius, centred on the ear window's top-right
    // corner (the window corner's centre): gapsOut + effective radius.
    // At power 4 / radius 14 / gapsOut 6: 6 + 14 * 4 / 2 = 34.
    readonly property real r1: Theme.gapsOut + Theme.radiusLg * Theme.roundingPower / 2
    // Single-cubic approximation of the Lp arc: controls pulled along the
    // end tangents by this fraction of r1 so the curve passes through the
    // Lp diagonal point (sub-pixel deviation at these values).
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
        // Share Waybar's namespace so Hyprland applies the same layer
        // blur rule to the ear as to the bar (rules.lua: "waybar").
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
                // Lp arc back to (0, 0), approximated by one cubic (see
                // cubicPull); tangent horizontal at (r1, r1), vertical
                // at (0, 0), matching the bar top and screen edge.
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
