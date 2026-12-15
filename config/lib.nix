{ lib, ... }:
{
  # The pure helpers under config/_lib, published on the registry. Features
  # take them as module args (see config/outputs.nix) rather than importing
  # them by relative path, so a file can move without rewriting its imports.
  config.my.lib = {
    koda = import ./_lib/koda.nix { inherit lib; };
    appearance = import ./_lib/appearance.nix;
    ipv4 = import ./_lib/ipv4.nix { inherit lib; };
  };
}
