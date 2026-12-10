{ ... }:
{
  config.my.features.home.vpn-tray =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # kdialog: dialogs (errors, profile names, confirmations);
      # libnotify: notify-send for notifications.
      home.packages = with pkgs; [
        vpn-tray
        kdePackages.kdialog
        libnotify
      ];

      # netbird-ui writes ~/.config/autostart/netbird.desktop itself and
      # hijacks org.kde.StatusNotifierWatcher, emptying Waybar's tray.
      # Mask it; vpn-tray (a plain StatusNotifierItem client) replaces it.
      xdg.configFile."autostart/netbird.desktop" = {
        force = true;
        text = ''
          [Desktop Entry]
          Type=Application
          Hidden=true
        '';
      };

      # Clobbering the original autostart file on first activation left a
      # netbird.desktop.backup behind, which the xdg-autostart generator
      # happily parses as a live entry for the bare netbird-ui binary.
      home.activation.removeNetbirdAutostartBackup =
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          rm -f "$HOME/.config/autostart/netbird.desktop.backup"
        '';

      systemd.user.services.vpn-tray = {
        Unit = {
          Description = "VPN tray icon (NetBird)";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };

        Service = {
          # Plain launch: the daemon socket dir is group-only
          # (netbird-wt0), granted via extraGroups in the NixOS netbird
          # feature and picked up at login. (sg wrappers don't work under
          # systemd --user: NoNewPrivileges makes setgroups fail.)
          ExecStart = "${lib.getExe pkgs.vpn-tray} --only netbird";
          Restart = "on-failure";
          RestartSec = 2;
          # Pinned for fenris's named client; patched daemon_addr() honours
          # NB_DAEMON_ADDR before falling back to unit-based detection.
          Environment = [ "NB_DAEMON_ADDR=unix:///var/run/netbird-wt0/sock" ];
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
