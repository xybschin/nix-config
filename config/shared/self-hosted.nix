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

        # Where WireGuard and infra meet: peers get infra DNS/subnet routed, and infra accepts the WireGuard interface.
        nixos =
          { config, ... }:
          {
            my.wireguard.server = {
              clientDns = config.my.infra.services.pihole.ip;
              clientRoutes = [ config.my.infra.subnet ];
            };
            my.infra.vpnInterface = config.my.wireguard.server.interface;
          };
      };
    };
}
