{
  config,
  lib,
  inputs,
  ...
}:
let
  isDarwin = host: lib.hasSuffix "-darwin" host.system;

  # Everything a Home needs, independent of any System configuration.
  # `specialArgs` must stay separate from `modules`: features use `inputs`
  # inside `imports`.
  homeFor = host: {
    specialArgs = {
      inherit inputs;
      configRoot = config.my.configRoot;
      hostUser = host.username;
      isWsl = host.isWsl;
      gamingWorkspace = 10;
      inherit (config.my.lib) appearance;
      kodaLib = config.my.lib.koda;
    };
    modules = [
      {
        nixpkgs.overlays = [ inputs.self.overlays.default ];
        nixpkgs.config.allowUnfree = true;
        home.username = lib.mkDefault host.username;
        home.homeDirectory = lib.mkDefault (
          if isDarwin host then "/Users/${host.username}" else "/home/${host.username}"
        );
      }
    ]
    ++ (map (f: config.my.features.home.${f}) host.home.features)
    ++ host.home.extraModules
    ++ [ host.home.configuration ];
  };

  kindOf = host: if isDarwin host then "darwin" else "nixos";

  kinds = {
    nixos = {
      builder = inputs.nixpkgs.lib.nixosSystem;
      homeManager = inputs.home-manager.nixosModules.home-manager;
    };
    darwin = {
      builder = inputs.darwin.lib.darwinSystem;
      homeManager = inputs.home-manager.darwinModules.home-manager;
    };
  };

  mkSystem =
    _: host:
    let
      kind = kindOf host;
      hostKind = host.${kind};
      home = homeFor host;
    in
    kinds.${kind}.builder {
      system = host.system;
      specialArgs = {
        inherit inputs;
        hostUser = host.username;
        configRoot = config.my.configRoot;
        inherit (config.my.lib) ipv4;
        kodaLib = config.my.lib.koda;
      };
      modules = [
        {
          nixpkgs.overlays = [ inputs.self.overlays.default ];
          nixpkgs.config.allowUnfree = true;
        }
      ]
      ++ (map (f: config.my.features.${kind}.${f}) hostKind.features)
      ++ hostKind.extraModules
      ++ [
        hostKind.configuration
        kinds.${kind}.homeManager
        {
          home-manager = {
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = home.specialArgs;
            users.${host.username}.imports = home.modules;
          };
        }
      ];
    };

  hostsOfKind = kind: lib.filterAttrs (_: host: kindOf host == kind) config.my.hosts;
in
{
  # The two module sets every host configuration is built from.
  flake-file.inputs = {
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake = {
    nixosConfigurations = lib.mapAttrs mkSystem (hostsOfKind "nixos");
    darwinConfigurations = lib.mapAttrs mkSystem (hostsOfKind "darwin");
  };
}
