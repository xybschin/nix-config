{ ... }:
{
  config.my.aspects.devenv.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.devenv ];
    };
}
