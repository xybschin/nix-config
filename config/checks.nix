{ config, lib, ... }:
{
  systems = lib.unique (lib.mapAttrsToList (_: host: host.system) config.my.hosts);

  perSystem =
    { pkgs, ... }:
    let
      mkCheck =
        name: errors:
        if errors == [ ] then
          pkgs.runCommand "${name}-ok" { } "touch $out"
        else
          pkgs.runCommand "${name}-failed" { failures = lib.concatStringsSep "\n" errors; } ''
            echo "${name} check failed:" >&2
            printf '%s\n' "$failures" >&2
            exit 1
          '';
    in
    {
      formatter = pkgs.nixfmt-rfc-style;

      # `includes` must stay a tree: `resolve` emits anonymous modules, so an aspect reached twice is applied twice.
      checks.aspect-tree =
        let
          namesOf =
            entry:
            let
              # An includes entry is a callable provider; the default functor is identity, so applying it yields the aspect.
              aspect =
                if entry ? name then
                  entry
                else
                  entry {
                    class = "nixos";
                    aspect-chain = [ ];
                  };
            in
            [ (aspect.name or "<anonymous>") ] ++ lib.concatMap namesOf (aspect.includes or [ ]);

          repeatsFor =
            hostName: host:
            let
              counts = lib.foldl' (acc: n: acc // { ${n} = (acc.${n} or 0) + 1; }) { } (namesOf host.aspect);
            in
            lib.mapAttrsToList (n: c: "${hostName}: aspect '${n}' is reached ${toString c} times") (
              lib.filterAttrs (_: c: c > 1) counts
            );
        in
        mkCheck "aspect-tree" (lib.concatLists (lib.mapAttrsToList repeatsFor config.my.hosts));

      # The Stylix scheme is a second, hand-kept copy of the palette.
      checks.theme =
        let
          palette = config.my.lib.koda.palette;

          slots = {
            base00 = "bg";
            base01 = "line";
            base02 = "dim";
            base03 = "comment";
            base04 = "keyword";
            base05 = "emphasis";
            base06 = "const";
            base07 = "emphasis";
            base08 = "danger";
            base09 = "const";
            base0A = "warning";
            base0B = "success";
            base0C = "cyan";
            base0D = "highlight";
            base0E = "pink";
            base0F = "danger";
          };

          yaml = builtins.readFile ./home/_stylix/koda-dark.yaml;
          yamlSlot =
            slot:
            let
              m = builtins.match ".*\n${slot}: \"([0-9a-fA-F]{6})\".*" yaml;
            in
            if m == null then null else "#" + lib.toLower (builtins.head m);
        in
        mkCheck "theme" (
          lib.concatLists (
            lib.mapAttrsToList (
              slot: name:
              lib.optional (
                yamlSlot slot != palette.${name}
              ) "koda-dark.yaml ${slot} is ${toString (yamlSlot slot)}, palette ${name} is ${palette.${name}}"
            ) slots
          )
        );
    };
}
