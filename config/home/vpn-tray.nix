{ ... }:
{
  config.my.aspects.vpn-tray.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        vpn-tray
        kdePackages.kdialog
        libnotify
      ];

      # netbird-ui hijacks StatusNotifierWatcher, emptying Waybar's tray; mask its autostart.
      xdg.configFile."autostart/netbird.desktop" = {
        force = true;
        text = ''
          [Desktop Entry]
          Type=Application
          Hidden=true
        '';
      };

      # The first-activation backup would be parsed by xdg-autostart as a live entry.
      home.activation.removeNetbirdAutostartBackup = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        rm -f "$HOME/.config/autostart/netbird.desktop.backup"
      '';

      systemd.user.services.vpn-tray = {
        Unit = {
          Description = "VPN tray icon (NetBird)";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };

        Service = {
          # Plain launch: socket dir is group-only (netbird-wt0, via extraGroups); sg fails under systemd --user.
          ExecStart = "${lib.getExe pkgs.vpn-tray} --only netbird";
          Restart = "on-failure";
          RestartSec = 2;
          # Patched daemon_addr() honours NB_DAEMON_ADDR; pinned for fenris's named client.
          Environment = [ "NB_DAEMON_ADDR=unix:///var/run/netbird-wt0/sock" ];
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
