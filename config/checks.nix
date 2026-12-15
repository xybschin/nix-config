{ config, lib, ... }:
{
  # The systems to instantiate `perSystem` for, taken from the hosts that
  # are actually declared: adding a host of a new architecture needs no
  # edit here.
  systems = lib.unique (lib.mapAttrsToList (_: host: host.system) config.my.hosts);

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-rfc-style;

      # The Koda palette and the Stylix scheme that projects it must agree.
      # Pure, unlike the scripts/theme-check.nix it replaces: the palette
      # comes from the registry rather than from `builtins.getFlake`.
      checks.theme =
        let
          koda = config.my.lib.koda;
          isHex = s: builtins.match "#[0-9a-f]{6}" s != null;

          # Each Stylix slot and the Koda palette name it projects.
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

          yaml = builtins.readFile ./shared/_stylix/koda-dark.yaml;
          yamlSlot =
            slot:
            let
              m = builtins.match ".*\n${slot}: \"([0-9a-fA-F]{6})\".*" yaml;
            in
            if m == null then null else "#" + lib.toLower (builtins.head m);

          slotErrors = lib.mapAttrsToList (
            slot: name:
            let
              got = yamlSlot slot;
            in
            lib.optionalString (
              got != koda.palette.${name}
            ) "koda-dark.yaml ${slot} is ${toString got}, palette ${name} is ${koda.palette.${name}}"
          ) slots;

          hexErrors =
            lib.mapAttrsToList (
              n: v: lib.optionalString (!isHex v) "palette.${n} is not a hex colour: ${v}"
            ) koda.palette
            ++ lib.mapAttrsToList (
              n: v: lib.optionalString (!isHex v) "tints.${n} is not a hex colour: ${v}"
            ) koda.tints;

          mixErrors = lib.optional (
            koda.mix "#000000" "#ffffff" 50 != "#808080"
          ) "mix #000000 #ffffff 50 gave ${koda.mix "#000000" "#ffffff" 50}, expected #808080";

          errors = lib.filter (e: e != "") (slotErrors ++ hexErrors ++ mixErrors);
        in
        if errors == [ ] then
          pkgs.runCommand "theme-ok" { } "touch $out"
        else
          pkgs.runCommand "theme-failed" { failures = lib.concatStringsSep "\n" errors; } ''
            echo "theme check failed:" >&2
            printf '%s\n' "$failures" >&2
            exit 1
          '';
    };
}
