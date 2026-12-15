# The Koda palette: the named colours of koda.nvim's dark theme, vendored
# from https://github.com/oskarnurm/koda.nvim (lua/koda/palette/dark.lua,
# MIT). Every tool takes its colours from here by name; koda-dark.yaml
# (the Stylix scheme) is the 16-slot projection of it and `make check`
# asserts the two agree.
#
# `tints` are colours koda has no name for (diff backgrounds, panel
# shades), computed from palette colours at a fixed ratio.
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

  # `pct` percent of the way from `a` to `b` (0 = a, 100 = b), rounded.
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
    # Chrome surfaces just above bg (rex-rune's rail/pop/edge).
    rail = mix bg line 43;
    pop = mix bg line 83;
    edge = mix line dim 38;

    # Diff and message backgrounds in the warning / danger family.
    diffAdded = mix bg warning 15;
    diffAddedDimmed = mix bg warning 8;
    diffRemoved = mix bg danger 15;
    diffRemovedDimmed = mix bg danger 8;
    memoryBackground = mix bg warning 9;
    bashMessageBackground = mix bg danger 8;

    # Brighter warning accents (claude-code shimmer).
    shimmer = mix warning emphasis 30;
    warningShimmer = mix warning danger 25;
  };
}
