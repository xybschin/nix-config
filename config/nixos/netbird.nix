{ ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      # vpn-tray is inseparable: the module below disables netbird-ui, loosens perms and adds polkit for it.
      netbird.includes = with aspects; [ vpn-tray ];

      netbird.nixos =
        { hostUser, lib, ... }:
        {
          services.netbird.clients.wt0 = {
            port = 51820;
            openInternalFirewall = true;
            # autoStart maps to netbird's DisableAutoConnect: no profile connects with the daemon, only on demand.
            autoStart = false;
          };
          # Top-level: the wrapper reads cfg.ui. netbird-ui 0.83 breaks Waybar's tray; vpn-tray replaces it.
          services.netbird.ui.enable = false;
          services.resolved.enable = true;

          # The hardened client restricts the socket to its group.
          users.users.${hostUser}.extraGroups = [ "netbird-wt0" ];

          # `netbird login` runs as the user but the module sets StateDirectoryMode=0700; loosen it.
          systemd.services.netbird-wt0.serviceConfig = {
            StateDirectoryMode = lib.mkForce "0750";
            UMask = "0027";
          };

          # vpn-tray uses pkexec systemctl; `netbird up/down` goes via the daemon socket.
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
    };
}
