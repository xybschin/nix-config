{ ... }:
{
  config.my.overlays.curseforge =
    # Rolling upstream URL: the hash pins one build and rebuilds won't notice new ones.
    # Update: nix store prefetch-file --json https://curseforge.overwolf.com/downloads/curseforge-latest-linux.AppImage
    # Version: X-AppImage-Version in curseforge.desktop inside the AppImage.
    final: prev:
    let
      pname = "curseforge";
      version = "1.325.0-41594";

      src = final.fetchurl {
        url = "https://curseforge.overwolf.com/downloads/curseforge-latest-linux.AppImage";
        hash = "sha256-vJpsXJabVyp6Ge+NPRwoy7yNUtlsO5xG7I1MrqUW7zc=";
      };

      appimageContents = final.appimageTools.extract { inherit pname version src; };
    in
    {
      curseforge = final.appimageTools.wrapType2 {
        inherit pname version src;

        extraInstallCommands = ''
          install -m 444 -D ${appimageContents}/curseforge.desktop -t $out/share/applications
          substituteInPlace $out/share/applications/curseforge.desktop \
            --replace 'Exec=AppRun' 'Exec=curseforge'
          cp -r ${appimageContents}/usr/share/icons $out/share
        '';
      };
    };
}
