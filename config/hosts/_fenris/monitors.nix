{ pkgs, gamingWorkspace, ... }:
{
  home.packages = [
    (pkgs.writeShellScriptBin "monitor-config" ''
      dir="''${XDG_STATE_HOME:-$HOME/.local/state}"
      file="$dir/hyprland-monitor-profile"
      mkdir -p "$dir"
      printf '%s\n' "''${1:-$(cat "$file" 2>/dev/null || echo dual)}" > "$file"
      hyprctl reload
      systemctl --user restart hyprpaper.service waybar.service
    '')
    (pkgs.runCommand "monitor-icons-font" { } ''
      install -Dm644 ${./MonitorIcons.ttf} $out/share/fonts/truetype/MonitorIcons.ttf
    '')
  ];

  xdg.configFile."hypr/monitors.lua".text =
    "GAMING_WORKSPACE = ${toString gamingWorkspace}\n" + builtins.readFile ./monitors.lua;
  xdg.configFile."koda/monitor-menu.json".source = ./monitor-menu.json;
}
