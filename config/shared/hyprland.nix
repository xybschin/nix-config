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
      appearance,
      config,
      configRoot,
      kodaLib,
      pkgs,
      lib,
      ...
    }:
    let
      hyprDir = "${configRoot}/config/shared/_desktop/wm/hyprland/config";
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
        -- Generated from config/_lib/appearance.nix; do not edit.
        return {
          border_radius = ${toString appearance.borderRadius},
          rounding_power = ${toString appearance.roundingPower},
          gaps_in = ${toString appearance.gapsIn},
          gaps_out = ${toString appearance.gapsOut},
        }
      '';

      xdg.configFile."hypr/colors.lua".text =
        let
          c = config.lib.stylix.colors.withHashtag;
          rgb = color: "rgb(${lib.removePrefix "#" color})";
          koda = kodaLib.palette;
        in
        ''
                    local M = {}
                    M.base00 = "${rgb c.base00}"
                    M.base01 = "${rgb c.base01}"
                    M.base02 = "${rgb c.base02}"
                    M.base03 = "${rgb c.base03}"
                    M.base04 = "${rgb c.base04}"
                    M.base05 = "${rgb c.base05}"
                    M.base06 = "${rgb c.base06}"
                    M.base07 = "${rgb c.base07}"
                    M.base08 = "${rgb c.base08}"
                    M.base09 = "${rgb c.base09}"
                    M.base0A = "${rgb c.base0A}"
                    M.base0B = "${rgb c.base0B}"
                    M.base0C = "${rgb c.base0C}"
                    M.base0D = "${rgb c.base0D}"
                    M.base0E = "${rgb c.base0E}"
                    M.base0F = "${rgb c.base0F}"
                    M.koda = {
          ${lib.concatStringsSep "\n" (lib.mapAttrsToList (n: v: "            ${n} = \"${rgb v}\",") koda)}
                    }
                    return M
        '';

      services.hyprpolkitagent.enable = true;
    };
}
