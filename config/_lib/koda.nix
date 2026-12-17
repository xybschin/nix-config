# Vendored from koda.nvim (lua/koda/palette/dark.lua, MIT).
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
  # base16 is a lossy projection: 16 slots for 25 names, and nothing carries
  # fg, info, orange, green or red. Reach past the scheme for those.
  # The chromatic slots deliberately diverge from upstream koda's monochrome
  # editor mapping (strings, functions and variables all collapse to white).
  # Stylix and friends read these slots semantically -- GTK
  # accent/destructive/success/warning, terminal ANSI -- so they carry koda's
  # extra hues instead. With white or grey there, accent and destructive
  # buttons rendered white-on-white (e.g. in Geary).
  # base05 is emphasis, not fg: it is the terminal foreground, which upstream
  # sets to #ffffff in extras/{ghostty,kitty,wezterm}, while the editor's
  # Normal fg is palette.fg. The two differ by design upstream.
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
  # A role is { hex; alpha; }. Each desktop surface takes a different format,
  # so render it here once rather than per adapter.
  alphaByte = a: byte (builtins.floor (a * 255 + 0.5));

  # toString renders 0.67 as "0.670000"; CSS takes either, humans review the short one.
  trimZeros =
    f:
    let
      m = builtins.match "([0-9]+\\.[0-9]*[1-9])0*" (toString f);
    in
    if m == null then toString f else builtins.head m;

  render = {
    # GTK/Waybar CSS: rgba() only when it is actually translucent.
    css =
      r:
      if r.alpha >= 1.0 then
        r.hex
      else
        "rgba(${lib.concatMapStringsSep ", " toString (rgb r.hex)}, ${trimZeros r.alpha})";

    # QML reads #AARRGGBB.
    argb = r: "#${alphaByte r.alpha}${lib.removePrefix "#" r.hex}";

    # hyprlock templates append their own alpha suffix to a bare rrggbb.
    bare = r: lib.removePrefix "#" r.hex;

    # Hyprland reads rgb(rrggbb).
    rgb = r: "rgb(${lib.removePrefix "#" r.hex})";
  };
in
{
  inherit
    palette
    mix
    rgb
    slots
    render
    ;

  # Fed to stylix.base16Scheme, which accepts an attrset of slots directly;
  # base16.nix strips the leading "#" itself.
  scheme = {
    scheme = "Koda Dark";
    author = "oskarnurm";
  }
  // lib.mapAttrs (_: name: palette.${name}) slots;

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
