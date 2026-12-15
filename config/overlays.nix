{ config, inputs, ... }:
{
  # Composed in attribute (alphabetical) order; no overlay depends on another.
  flake.overlays.default = inputs.nixpkgs.lib.composeManyExtensions (
    builtins.attrValues config.my.overlays
  );
}
