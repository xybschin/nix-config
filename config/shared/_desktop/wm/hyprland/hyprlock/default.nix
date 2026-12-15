{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Colours, radii and the avatar are eval-time state: colours from
  # Stylix's palette and radii from appearance.nix, the same single
  # sources colors.lua (wm-hyprland.nix) and quickshell's theme.json
  # consume; the avatar pinned from GitHub. The .conf.in templates carry
  # tokens for them; only @MONITOR@/@RESOLVER@ are left for the
  # launcher's runtime sed below.
  c = config.lib.stylix.colors;
  koda = (import ../../../../../_lib/koda.nix { inherit lib; }).palette;
  appearance = import ../../../../../_lib/appearance.nix;

  # GitHub profile picture for the lock-screen avatar (macOS-style,
  # above the password field). Pinned like other external assets in
  # this repo: if the GitHub picture changes, update the hash from the
  # build error. `name` keeps the ?size= query out of the store path.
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
          # Nested radius, mirroring Theme.radius (borderRadius / 2) in
          # quickshell. Hyprlock has no rounding_power: its corners are
          # plain circles, so the field takes borderRadius itself, as
          # quickshell's outer surfaces (radiusLg) and swaync do.
          (toString (appearance.borderRadius / 2))
          (toString appearance.borderRadius)
        ]
        (builtins.readFile src)
    );

  backgroundTemplate = renderTemplate "hyprlock-background.conf.in" ./background.conf.in;
  lockTemplate = renderTemplate "hyprlock-lock.conf.in" ./lock.conf.in;

  # Prints, as a single absolute path, the wallpaper hyprpaper is using for
  # one output. Kept a plain script so it stays directly testable:
  #   hyprlock-wallpaper --check [output]
  hyprlockWallpaper = pkgs.runCommand "hyprlock-wallpaper" { } ''
    install -Dm755 ${./hyprlock-wallpaper.sh} $out/bin/hyprlock-wallpaper
  '';

  # hyprlock reads one static config file, but two things that file needs are
  # runtime state: which outputs the active monitor profile has on, and which
  # wallpaper hyprpaper is showing on each of them. So `hyprlock` on PATH is
  # this launcher: it renders the config for the current layout into
  # $XDG_RUNTIME_DIR and execs the real hyprlock with it.
  #
  #   - every enabled output draws its own hyprpaper wallpaper
  #     (background.conf.in, one block per output)
  #   - the profile's first output, leftmost in the layout, carries the clock
  #     and the password field (lock.conf.in)
  #
  # With no layout info (hyprctl empty), everything falls back to empty
  # monitors: draw on every output, take the first wallpaper in hyprpaper.conf.
  hyprlock = pkgs.writeShellScriptBin "hyprlock" ''
    set -euo pipefail

    resolver="${hyprlockWallpaper}/bin/hyprlock-wallpaper"
    backgroundTemplate="${backgroundTemplate}"
    lockTemplate="${lockTemplate}"

    # Enabled outputs of the active monitor profile, leftmost first. Best
    # effort: outside Hyprland this stays empty and everything falls back.
    outputs=$(hyprctl monitors -j 2>/dev/null | jq -r 'sort_by(.x, .y, .name) | .[].name' 2>/dev/null || true)
    lockOutput=$(printf '%s\n' "$outputs" | head -n1)

    # render <template> <output>: template with its placeholders filled.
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
