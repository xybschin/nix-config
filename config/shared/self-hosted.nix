{ ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      self-hosted = {
        includes = with aspects; [
          server
          podman
          infra-network
          wireguard-server
          pihole
          traefik
        ];

        # Where WireGuard and infra meet: infra accepts the WireGuard interface.
        nixos =
          { config, ... }:
          {
            my.infra.vpnInterface = config.my.wireguard.server.interface;
          };
      };
    };
}
