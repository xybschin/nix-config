{ ... }:
{
  # Rootful: services sit on a host-visible bridge with static IPs, which rootless netns cannot do.
  config.my.aspects.podman.nixos =
    { ... }:
    {
      virtualisation.podman = {
        enable = true;
        # No docker-compat socket: it would be a root-equivalent API.
        dockerSocket.enable = false;
        defaultNetwork.settings.dns_enabled = false;
      };
      virtualisation.oci-containers.backend = "podman";

      systemd.timers.podman-auto-update = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = [
            ""
            "Mon *-*-* 03:00:00"
          ];
          RandomizedDelaySec = 0;
          Persistent = true;
        };
      };
    };
}
