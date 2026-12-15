{
  config,
  configRoot,
  lib,
  ...
}:
let
  wallpapersDir = "${configRoot}/config/shared/_desktop/hyprpaper/wallpapers";
in
{
  services.hyprpaper.enable = true;
  stylix.targets.hyprpaper.enable = false;
  home.file.wallpapers.source = config.lib.file.mkOutOfStoreSymlink "${wallpapersDir}";

  # Owned by the quickshell wallpaper bar at runtime (a store symlink would break its writes); seed `splash = false` here.
  home.activation.hyprpaperNoSplash = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    conf="${config.xdg.configHome}/hypr/hyprpaper.conf"
    mkdir -p "$(dirname "$conf")"
    touch "$conf"
    if ! grep -qE '^[[:space:]]*splash[[:space:]]*=' "$conf"; then
      { echo 'splash = false'; cat "$conf"; } > "$conf.tmp" && mv "$conf.tmp" "$conf"
    fi
  '';
}
