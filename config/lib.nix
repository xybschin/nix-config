{ lib, ... }:
{
  config.my.lib = {
    koda = import ./_lib/koda.nix { inherit lib; };
    ipv4 = import ./_lib/ipv4.nix { inherit lib; };
  };
}
