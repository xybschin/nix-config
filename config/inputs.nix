{ inputs, lib, ... }:
{
  # Inputs are declared by the module that uses them, and flake.nix is
  # generated from those declarations by `nix run .#write-flake`; `nix flake
  # check` fails when it is stale. What stays here is the flake's own
  # scaffolding, which belongs to no single feature, plus sops-nix, which
  # three features share.
  imports = [ inputs.flake-file.flakeModules.default ];

  flake-file.description = "NixOS Configuration";
  flake-file.outputs = "inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./config)";

  flake-file.inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";
    flake-file.url = lib.mkDefault "github:denful/flake-file";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
