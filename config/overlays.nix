{ config, inputs, ... }:
{
  # Composed from every overlay registered under `my.overlays`; each one is
  # declared by its own file in config/overlays/, so adding an overlay means
  # adding a file and nothing else. Composition order is attribute order
  # (alphabetical); these overlays reach for base nixpkgs through `final`
  # or `prev` and none depends on another.
  flake.overlays.default = inputs.nixpkgs.lib.composeManyExtensions (
    builtins.attrValues config.my.overlays
  );
}
