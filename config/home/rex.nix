{ ... }:
{
  config.flake-file.inputs.rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";

  config.my.aspects.rex.homeManager =
    { inputs, pkgs, ... }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      # The app is installed by hand on darwin, and services.rex fails to build there.
      services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

      # `force` replaces the init.lua the migration wrote.
      xdg.configFile."rex/init.lua" = {
        source = ./_rex/init.lua;
        force = true;
      };
    };
}
