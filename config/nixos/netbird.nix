{ ... }:
{
  config.my.features.nixos.netbird =
    { ... }:
    {
      services.netbird.clients.wt0 = {
        port = 51820;
        openInternalFirewall = true;
      };
      services.resolved.enable = true;
    };
}
