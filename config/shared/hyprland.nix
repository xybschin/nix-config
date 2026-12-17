{ ... }:
{
  config.my.aspects.hyprland.nixos =
    { pkgs, ... }:
    {
      # Without its own PAM service hyprlock falls back to /etc/pam.d/su.
      security.pam.services.hyprlock = { };

      programs.hyprland = {
        enable = true;
        withUWSM = true;
        xwayland.enable = true;
      };

      # The portal never reconnects if PipeWire restarts (Discord screen sharing
      # then times out), so tie it to PipeWire's lifecycle.
      systemd.user.services."xdg-desktop-portal" = {
        unitConfig = {
          PartOf = [
            "pipewire.service"
            "wireplumber.service"
          ];
          Requires = [
            "pipewire.service"
            "wireplumber.service"
          ];
          After = [
            "pipewire.service"
            "wireplumber.service"
          ];
        };
      };

      systemd.user.services."xdg-desktop-portal-hyprland" = {
        unitConfig = {
          PartOf = [
            "pipewire.service"
            "wireplumber.service"
          ];
          Requires = [
            "pipewire.service"
            "wireplumber.service"
          ];
          After = [
            "pipewire.service"
            "wireplumber.service"
          ];
        };
      };

      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings = {
          default_session = {
            command =
              let
                uwsm-session = pkgs.runCommand "tuigreet-sessions" { } ''
                  mkdir -p $out
                  ln -s ${pkgs.hyprland}/share/wayland-sessions/hyprland-uwsm.desktop $out/
                '';
              in
              "${pkgs.tuigreet}/bin/tuigreet --time --asterisks --remember --remember-session --sessions ${uwsm-session}";
            user = "greeter";
          };
        };
      };
    };

  config.my.aspects.hyprland.homeManager =
    {
      config,
      configRoot,
      kodaLib,
      pkgs,
      lib,
      ...
    }:
    let
      hyprDir = "${configRoot}/config/shared/_desktop/wm/hyprland/config";
      a = config.my.appearance;
    in
    {
      imports = [
        ./_desktop/hyprpaper
        ./_desktop/quickshell
        ./_desktop/wm/hyprland/hyprlock
      ];

      home.packages = with pkgs; [
        socat
        jq
        hyprcursor
        hyprshot
        hyprshutdown
        hyprpicker
      ];

      xdg.configFile."hypr/hyprland.lua".source =
        config.lib.file.mkOutOfStoreSymlink "${hyprDir}/hyprland.lua";
      xdg.configFile."hypr/env.lua".source = config.lib.file.mkOutOfStoreSymlink "${hyprDir}/env.lua";
      xdg.configFile."hypr/settings.lua".source =
        config.lib.file.mkOutOfStoreSymlink "${hyprDir}/settings.lua";
      xdg.configFile."hypr/binds.lua".source = config.lib.file.mkOutOfStoreSymlink "${hyprDir}/binds.lua";
      xdg.configFile."hypr/rules.lua".source = config.lib.file.mkOutOfStoreSymlink "${hyprDir}/rules.lua";
      xdg.configFile."hypr/alttab.lua".source =
        config.lib.file.mkOutOfStoreSymlink "${hyprDir}/alttab.lua";

      xdg.configFile."hypr/appearance.lua".text = ''
        -- Generated from my.appearance; do not edit.
        return {
          border_radius = ${toString a.borderRadius},
          rounding_power = ${toString a.roundingPower},
          gaps_in = ${toString a.gapsIn},
          gaps_out = ${toString a.gapsOut},
        }
      '';

      xdg.configFile."hypr/colors.lua".text = ''
        -- Generated from my.appearance; do not edit.
        return {
          border = "${kodaLib.render.rgb a.colors.border}",
          surface = "${kodaLib.render.rgb a.colors.surface}",
        }
      '';

      services.hyprpolkitagent.enable = true;
    };
}
