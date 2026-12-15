{ lib, inputs, ... }:
{
  config.flake-file.inputs.flake-aspects.url = "github:denful/flake-aspects";

  options.my = {
    lib = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = ''
        Pure helpers from config/_lib, shared through the registry so that
        features reach them by name instead of by relative path.
      '';
    };
    configRoot = lib.mkOption {
      type = lib.types.str;
      default =
        let
          env = builtins.getEnv "CONFIG_ROOT";
        in
        if env != "" then env else builtins.getEnv "PWD";
      description = "Path to the repo root (for out-of-store symlinks).";
    };
    overlays = lib.mkOption {
      type = lib.types.attrsOf lib.types.raw;
      default = { };
      description = ''
        Nixpkgs overlays, each registered by the file that defines it.
        config/overlays.nix composes them into flake.overlays.default.
      '';
    };
    aspects = lib.mkOption {
      type = (inputs.flake-aspects.lib lib).types.aspectsType { };
      default = { };
      description = ''
        The feature registry. One aspect is one feature; its `nixos`,
        `darwin` and `homeManager` attributes are that feature's module for
        each class, and `includes` names the aspects it is composed of.
        A host is built by resolving its aspect for a class, which flattens
        the include graph into `imports`.
      '';
    };
    hosts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            system = lib.mkOption { type = lib.types.str; };
            username = lib.mkOption { type = lib.types.str; };
            isWsl = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
            # The aspect value, not its name: a typo becomes a missing-attribute error
            # instead of silently dropping the host's whole feature set.
            aspect = lib.mkOption { type = lib.types.raw; };
            nixos = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  extraModules = lib.mkOption {
                    type = lib.types.listOf lib.types.deferredModule;
                    default = [ ];
                  };
                  configuration = lib.mkOption {
                    type = lib.types.deferredModule;
                    default = { };
                  };
                };
              };
              default = { };
            };
            darwin = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  extraModules = lib.mkOption {
                    type = lib.types.listOf lib.types.deferredModule;
                    default = [ ];
                  };
                  configuration = lib.mkOption {
                    type = lib.types.deferredModule;
                    default = { };
                  };
                };
              };
              default = { };
            };
            home = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  extraModules = lib.mkOption {
                    type = lib.types.listOf lib.types.deferredModule;
                    default = [ ];
                  };
                  configuration = lib.mkOption {
                    type = lib.types.deferredModule;
                    default = { };
                  };
                };
              };
              default = { };
            };
          };
        }
      );
      default = { };
    };
  };
}
