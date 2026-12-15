{
  appearance,
  config,
  kodaLib,
  lib,
  pkgs,
  ...
}:
let
  c = config.lib.stylix.colors;
  koda = kodaLib.palette;

  # Pinned: if the picture changes, update the hash. `name` keeps ?size= out of the store path.
  avatar = pkgs.fetchurl {
    name = "xybschin-avatar.png";
    url = "https://github.com/xybschin.png?size=256";
    hash = "sha256-mRK+Ev3Mrahp2oDbkh6BhVvSCDzM8Mf4HSR4MO7RKls=";
  };

  renderTemplate =
    name: src:
    pkgs.writeText name (
      builtins.replaceStrings
        [
          "@AVATAR@"
          "@BASE00@"
          "@BASE02@"
          "@BASE05@"
          "@BASE08@"
          "@BASE0A@"
          "@KODA_FG@"
          "@DOTS_RADIUS@"
          "@RADIUS@"
        ]
        [
          "${avatar}"
          c.base00
          c.base02
          c.base05
          c.base08
          c.base0A
          (lib.removePrefix "#" koda.fg)
          # Hyprlock has no rounding_power (corners are plain circles), so the field takes borderRadius.
          (toString (appearance.borderRadius / 2))
          (toString appearance.borderRadius)
        ]
        (builtins.readFile src)
    );

  backgroundTemplate = renderTemplate "hyprlock-background.conf.in" ./background.conf.in;
  lockTemplate = renderTemplate "hyprlock-lock.conf.in" ./lock.conf.in;

  hyprlockWallpaper = pkgs.runCommand "hyprlock-wallpaper" { } ''
    install -Dm755 ${./hyprlock-wallpaper.sh} $out/bin/hyprlock-wallpaper
  '';

  # Launcher: renders the config for the current layout into $XDG_RUNTIME_DIR, since outputs and wallpapers are runtime state.
  hyprlock = pkgs.writeShellScriptBin "hyprlock" ''
    set -euo pipefail

    resolver="${hyprlockWallpaper}/bin/hyprlock-wallpaper"
    backgroundTemplate="${backgroundTemplate}"
    lockTemplate="${lockTemplate}"

    # Best effort: outside Hyprland this stays empty and everything falls back.
    outputs=$(hyprctl monitors -j 2>/dev/null | jq -r 'sort_by(.x, .y, .name) | .[].name' 2>/dev/null || true)
    lockOutput=$(printf '%s\n' "$outputs" | head -n1)

    render() {
        sed -e "s|@MONITOR@|$2|g" -e "s|@RESOLVER@|$resolver|g" "$1"
    }

    configFile="''${XDG_RUNTIME_DIR:-''${TMPDIR:-/tmp}}/hyprlock.conf"
    {
        if [[ -n "$outputs" ]]; then
            for output in $outputs; do
                render "$backgroundTemplate" "$output"
            done
        else
            render "$backgroundTemplate" ""
        fi

        render "$lockTemplate" "$lockOutput"
    } > "$configFile"

    exec ${pkgs.hyprlock}/bin/hyprlock --config "$configFile" "$@"
  '';
in
{
  home.packages = [ hyprlock ];
}
