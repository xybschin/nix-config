{ config, lib, ... }:
{
  systems = lib.unique (lib.mapAttrsToList (_: host: host.system) config.my.hosts);

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-rfc-style;
    };
}
