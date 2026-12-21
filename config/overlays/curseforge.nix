{ ... }:
{
  config.my.overlays.curseforge =
    final: prev:
    let
      pname = "curseforge";
      version = "1.341.0-45244.45244";

      src = final.fetchurl {
        url = "https://curseforge.overwolf.com/downloads/curseforge-latest-linux.AppImage";
        hash = "sha256-iYfGsOB3AY+8DWA88r1py60K2Z/dv8dI1QUY49JfGkI=";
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
