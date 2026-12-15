{ ... }:
{
  config.my.overlays.claude-code =
    # Newest release, resolved impurely at eval time. CLAUDE_CODE_VERSION pins a
    # version, or "nixpkgs" keeps nixpkgs' version (no network).
    final: prev:
    let
      releaseBase = "https://downloads.claude.ai/claude-code-releases";

      pinned = builtins.getEnv "CLAUDE_CODE_VERSION";

      version =
        if pinned == "" then
          final.lib.removeSuffix "\n" (
            builtins.readFile (builtins.fetchurl { url = "${releaseBase}/latest"; })
          )
        else
          pinned;

      manifest = builtins.fromJSON (
        builtins.readFile (builtins.fetchurl { url = "${releaseBase}/${version}/manifest.zst.json"; })
      );

      platformKey = "${final.stdenv.hostPlatform.node.platform}-${final.stdenv.hostPlatform.node.arch}";

      platform = manifest.platforms.${platformKey};
    in
    {
      claude-code =
        if pinned == "nixpkgs" then
          prev.claude-code
        else
          prev.claude-code.overrideAttrs (old: {
            inherit version;
            name = "claude-code-${version}";
            src = final.fetchurl {
              url = "${releaseBase}/${version}/${platformKey}/${platform.binary}";
              sha256 = platform.checksum;
            };
          });
    };
}
