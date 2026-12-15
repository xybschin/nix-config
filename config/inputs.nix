{ inputs, lib, ... }:
{
  # flake.nix is generated from per-module input declarations (`nix run .#write-flake`); `nix flake check` fails when stale.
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
