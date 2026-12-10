{ ... }:
{
  config.my.features.nixos.netbird =
    { hostUser, lib, ... }:
    {
      services.netbird.clients.wt0 = {
        port = 51820;
        openInternalFirewall = true;
      };
      # Top-level, not per-client: the client wrapper derivation reads
      # cfg.ui (top-level) when deciding to ship netbird-ui-wt0.
      # netbird-ui 0.83 claims org.kde.StatusNotifierWatcher and breaks
      # Waybar's tray (and loops with xembsni); vpn-tray replaces it.
      services.netbird.ui.enable = false;
      services.resolved.enable = true;

      # The hardened client restricts the daemon socket to its group; let
      # the host user reach it (netbird CLI, vpn-tray).
      users.users.${hostUser}.extraGroups = [ "netbird-wt0" ];

      # Foreground `netbird login` (also used by vpn-tray's session-extend)
      # reads the profile directory as the calling user, but the module
      # sets StateDirectoryMode=0700. Loosen to group-traversable and keep
      # daemon-created profile files (WireGuard keys) group-only.
      systemd.services.netbird-wt0.serviceConfig = {
        StateDirectoryMode = lib.mkForce "0750";
        UMask = "0027";
      };

      # Passwordless start/stop/restart of NetBird units for wheel in an
      # active local session. vpn-tray uses pkexec systemctl for service
      # actions; `netbird up/down` itself goes through the daemon socket.
      security.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (!(subject.local && subject.active && subject.isInGroup("wheel"))) {
            return polkit.Result.NOT_HANDLED;
          }
          var unit = action.lookup("unit") || "";
          if (action.id == "org.freedesktop.systemd1.manage-units" &&
              /^netbird(@[A-Za-z0-9_-]+|-[A-Za-z0-9_-]+)?\.service$/.test(unit) &&
              ["start", "stop", "restart"].indexOf(action.lookup("verb")) >= 0) {
            return polkit.Result.YES;
          }
          return polkit.Result.NOT_HANDLED;
        });
      '';
    };
}
