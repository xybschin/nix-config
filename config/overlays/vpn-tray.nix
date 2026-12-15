{ ... }:
{
  config.my.overlays.vpn-tray = final: prev: {
    vpn-tray = final.rustPlatform.buildRustPackage {
      pname = "vpn-tray";
      version = "3.0.0";

      src = final.fetchFromGitHub {
        owner = "jkocon";
        repo = "vpn-tray";
        rev = "9b9479caec1402289f95786bae037598ada8dacf";
        hash = "sha256-sSdIt914fJcUlo0bldI4evtSsQqF0gtvmCb1ZHcBNY4=";
      };

      # NixOS named NetBird clients are netbird-<name>.service with the daemon
      # socket at /var/run/netbird-<name>/sock; upstream only knows
      # netbird.service / netbird@<iface>.service.
      patches = [ ./vpn-tray-netbird-nixos.patch ];

      cargoHash = "sha256-s7QvNo/WAO0G4UTl7rqG/7yJsM1q4biU/mIN/geo+hE=";

      nativeBuildInputs = [ final.makeWrapper ];

      postInstall = ''
        # Runtime icons are looked up in <exe-dir>/icons (common::icon_dir).
        install -Dm644 icons/*.svg -t $out/bin/icons
        install -Dm644 vpn-tray.svg $out/share/icons/hicolor/scalable/apps/vpn-tray.svg
        install -Dm644 vpn-tray-launcher.desktop $out/share/applications/vpn-tray.desktop
        substituteInPlace $out/share/applications/vpn-tray.desktop \
          --replace-fail 'Exec=/usr/local/lib/vpn-tray/vpn-tray' "Exec=$out/bin/vpn-tray"

        # vpn-tray looks up a plain `netbird` CLI on PATH; NixOS only provides
        # per-client wrappers (netbird-wt0). Prepend a shim dir with a symlink.
        mkdir -p $out/libexec/vpn-tray-shim
        ln -s ${final.lib.getExe final.netbird} $out/libexec/vpn-tray-shim/netbird
        wrapProgram $out/bin/vpn-tray \
          --prefix PATH : $out/libexec/vpn-tray-shim
      '';

      meta = {
        description = "One system tray icon for Tailscale, Twingate, NetBird and WireGuard";
        homepage = "https://github.com/jkocon/vpn-tray";
        license = final.lib.licenses.mit;
        mainProgram = "vpn-tray";
      };
    };
  };
}
