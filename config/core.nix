{ lib, ... }:
{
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
    features = {
      nixos = lib.mkOption {
        type = lib.types.attrsOf lib.types.deferredModule;
        default = { };
      };
      home = lib.mkOption {
        type = lib.types.attrsOf lib.types.deferredModule;
        default = { };
      };
      darwin = lib.mkOption {
        type = lib.types.attrsOf lib.types.deferredModule;
        default = { };
      };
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
            nixos = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  features = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                  };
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
            };
            darwin = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  features = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                  };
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
            };
            home = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  features = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                  };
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
            };
          };
        }
      );
      default = { };
    };
  };
}
