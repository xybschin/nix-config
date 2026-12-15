# Vendored from koda.nvim (lua/koda/palette/dark.lua, MIT); `make check` asserts
# koda-dark.yaml agrees with it.
{ lib }:
let
  palette = {
    bg = "#101010";
    fg = "#b0b0b0";
    dim = "#474747";
    line = "#272727";
    keyword = "#777777";
    type = "#777777";
    operator = "#777777";
    comment = "#50585d";
    border = "#ffffff";
    emphasis = "#ffffff";
    func = "#ffffff";
    string = "#ffffff";
    char = "#ffffff";
    special = "#ffffff";
    const = "#d9ba73";
    highlight = "#458ee6";
    info = "#8ebeec";
    success = "#86cd82";
    warning = "#d9ba73";
    danger = "#ff7676";
    green = "#14ba19";
    orange = "#ff5733";
    red = "#701516";
    pink = "#f2a4db";
    cyan = "#5abfb5";
  };

  hexDigits = lib.stringToCharacters "0123456789abcdef";

  channel =
    hex: from:
    let
      digit = ch: lib.lists.findFirstIndex (d: d == ch) null hexDigits;
      at = i: digit (builtins.substring i 1 (lib.toLower hex));
    in
    at from * 16 + at (from + 1);

  rgb = hex: [
    (channel (lib.removePrefix "#" hex) 0)
    (channel (lib.removePrefix "#" hex) 2)
    (channel (lib.removePrefix "#" hex) 4)
  ];

  byte = n: (builtins.elemAt hexDigits (n / 16)) + (builtins.elemAt hexDigits (lib.mod n 16));

  mix =
    a: b: pct:
    "#"
    + lib.concatStrings (
      lib.zipListsWith (x: y: byte ((x * (100 - pct) + y * pct + 50) / 100)) (rgb a) (rgb b)
    );
in
{
  inherit palette mix rgb;

  tints = with palette; {
    rail = mix bg line 43;
    pop = mix bg line 83;
    edge = mix line dim 38;

    diffAdded = mix bg warning 15;
    diffAddedDimmed = mix bg warning 8;
    diffRemoved = mix bg danger 15;
    diffRemovedDimmed = mix bg danger 8;
    memoryBackground = mix bg warning 9;
    bashMessageBackground = mix bg danger 8;

    shimmer = mix warning emphasis 30;
    warningShimmer = mix warning danger 25;
  };
}
