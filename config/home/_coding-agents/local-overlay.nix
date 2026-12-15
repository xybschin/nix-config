{ lib, pkgs }:
# Machine-local settings in ~/.config/coding-agents/local/ (never written by Nix), read on every launch.
# A variable already set by `env` or the caller wins over `secretEnv`.
let
  dir = "$HOME/.config/coding-agents/local";
in
{
  inherit dir;

  wrap =
    {
      package,
      bin,
      prelude ? "",
      secretEnv ? { },
    }:
    let
      exportSecrets = lib.concatStrings (
        lib.mapAttrsToList (var: path: ''
          if [ -z "''${${var}-}" ] && [ -r "${path}" ]; then
            ${var}="$(<"${path}")"
            export ${var}
          fi
        '') secretEnv
      );
      launcher = pkgs.writeShellScript "${bin}-local-overlay" ''
        if [ -f "${dir}/env" ]; then
          set -a
          . "${dir}/env"
          set +a
        fi
        ${exportSecrets}
        ${prelude}
        exec ${lib.getExe' package bin} "$@"
      '';
    in
    pkgs.symlinkJoin {
      name = "${package.name}-local-overlay";
      paths = [ package ];
      inherit (package) meta;
      postBuild = ''
        rm "$out/bin/${bin}"
        ln -s ${launcher} "$out/bin/${bin}"
      '';
    };
}
