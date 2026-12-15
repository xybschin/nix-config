{ lib, ... }:
{
  config.my.lib = {
    koda = import ./_lib/koda.nix { inherit lib; };
    appearance = import ./_lib/appearance.nix;
    ipv4 = import ./_lib/ipv4.nix { inherit lib; };
  };
}
