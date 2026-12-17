{ ... }:
{
  config.my.aspects.appearance.homeManager =
    {
      config,
      kodaLib,
      lib,
      ...
    }:
    let
      p = kodaLib.palette;
      role = hex: alpha: { inherit hex alpha; };
      opaque = hex: role hex 1.0;
    in
    {
      options.my.appearance = {
        borderRadius = lib.mkOption {
          type = lib.types.int;
          default = 14;
        };
        radiusSmall = lib.mkOption {
          type = lib.types.int;
          default = config.my.appearance.borderRadius / 2;
          defaultText = "borderRadius / 2";
          description = "Rounding for nested elements, which sit inside a borderRadius frame.";
        };
        roundingPower = lib.mkOption {
          type = lib.types.float;
          default = 4.0;
        };
        gapsIn = lib.mkOption {
          type = lib.types.int;
          default = 3;
        };
        gapsOut = lib.mkOption {
          type = lib.types.int;
          default = 6;
        };
        barHeight = lib.mkOption {
          type = lib.types.int;
          default = 48;
          description = "Waybar height in pixels; the quickshell ears are drawn to match it.";
        };

        colors = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                hex = lib.mkOption { type = lib.types.str; };
                alpha = lib.mkOption {
                  type = lib.types.either lib.types.int lib.types.float;
                  default = 1.0;
                };
              };
            }
          );
          description = ''
            The part each colour plays on a desktop surface. Every surface takes
            its colours from here by role, and kodaLib.render puts them in that
            surface's format. A colour only one surface needs is not a role:
            read it from the palette by name.
          '';
        };
      };

      config.my.appearance.colors = {
        bg = opaque p.bg;
        bgWash = role p.bg 0.67;
        surface = opaque p.line;
        surfaceWash = role p.line 0.53;
        border = opaque p.dim;
        borderSoft = role p.dim 0.53;
        wash = role p.emphasis 0.07;
        text = opaque p.fg;
        textBright = opaque p.emphasis;
        textDim = opaque p.keyword;
        accent = opaque p.warning;
        # const and warning share a hex upstream; the roles stay apart because
        # each names a different job, so one can change without the other.
        select = opaque p.const;
        textWarm = opaque p.const;
        critical = opaque p.danger;
      };
    };
}
