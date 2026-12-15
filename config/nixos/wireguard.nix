{ ... }:
{
  config.my.aspects.wireguard.nixos =
    { pkgs, ... }:
    {
      networking.wireguard.enable = true;
      environment.systemPackages = [ pkgs.wireguard-tools ];
    };
}
