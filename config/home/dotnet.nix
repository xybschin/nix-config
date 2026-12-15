{ ... }:
{
  config.my.aspects.dotnet.homeManager =
    { pkgs, ... }:
    let
      dotnet = import ../_lib/dotnet.nix { inherit pkgs; };
    in
    {
      home.packages = [ dotnet ];

      home.sessionVariables = {
        DOTNET_ROOT = "${dotnet}/share/dotnet";
        DOTNET_CLI_TELEMETRY_OPTOUT = "1";
      };

      home.sessionPath = [ "$HOME/.dotnet/tools" ];
    };
}
