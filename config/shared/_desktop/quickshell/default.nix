{
  config,
  configRoot,
  kodaLib,
  pkgs,
  lib,
  ...
}:
let
  quickshellDir = "${configRoot}/config/shared/_desktop/quickshell/config";

  a = config.my.appearance;
  argb = role: kodaLib.render.argb a.colors.${role};

  theme = {
    radius = a.borderRadius;
    roundingPower = a.roundingPower;
    gapsOut = a.gapsOut;
    barHeight = a.barHeight;
    colors = {
      bg = argb "bg";
      bgWash = argb "bgWash";
      surface = argb "surface";
      border = argb "borderSoft";
      text = argb "text";
      textDim = argb "textDim";
      select = argb "select";
      textWarm = argb "textWarm";
      wash = argb "wash";
      accent = argb "accent";
    };
    font = {
      family = config.stylix.fonts.monospace.name;
      size = 12;
      tileFamily = "JetBrainsMono Nerd Font";
      tileSize = 18;
    };
    terminal = "ghostty";
  };
in
{
  home.packages = [ pkgs.quickshell ];

  xdg.configFile."quickshell".source = config.lib.file.mkOutOfStoreSymlink quickshellDir;
  xdg.configFile."koda/theme.json".text = builtins.toJSON theme;

  systemd.user.services.quickshell = {
    Unit = {
      Description = "quickshell";
      After = [ config.wayland.systemd.target ];
      PartOf = [ config.wayland.systemd.target ];
    };

    Service = {
      ExecStart = lib.getExe pkgs.quickshell;
      Environment = [ "QS_ICON_THEME=${config.stylix.icons.dark}" ];
      Restart = "always";
      RestartSec = "10";
    };

    Install.WantedBy = [ config.wayland.systemd.target ];
  };
}
