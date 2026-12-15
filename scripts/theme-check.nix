# Assertions on the Koda palette module (config/_lib/koda.nix) and on the
# Stylix scheme that projects it. Evaluates to a list of failure messages;
# empty means ok. Run by scripts/check-theme.sh.
let
  lib = (builtins.getFlake (toString ../.)).inputs.nixpkgs.lib;
  koda = import ../config/_lib/koda.nix { inherit lib; };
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

  yaml = builtins.readFile ../config/shared/_stylix/koda-dark.yaml;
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
    lib.optionalString (got != koda.palette.${name})
      "koda-dark.yaml ${slot} is ${toString got}, palette ${name} is ${koda.palette.${name}}"
  ) slots;

  hexErrors = lib.mapAttrsToList (
    n: v: lib.optionalString (!isHex v) "palette.${n} is not a hex colour: ${v}"
  ) koda.palette
  ++ lib.mapAttrsToList (
    n: v: lib.optionalString (!isHex v) "tints.${n} is not a hex colour: ${v}"
  ) koda.tints;

  mixErrors = lib.optional (
    koda.mix "#000000" "#ffffff" 50 != "#808080"
  ) "mix #000000 #ffffff 50 gave ${koda.mix "#000000" "#ffffff" 50}, expected #808080";
in
lib.filter (e: e != "") (slotErrors ++ hexErrors ++ mixErrors)
