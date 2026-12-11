{ ... }:
{
  config.my.features.home."rex-rune" =
    {
      lib,
      pkgs,
      ...
    }:
    let
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;

      # Koda Dark palette from koda.nvim
      # (lua/koda/palette/dark.lua). Pinned rather than derived from the
      # Stylix base16 scheme: the koda-dark.yaml conversion drops the
      # highlight/info/success/pink/cyan tokens and maps danger to a grey,
      # while dark.lua keeps them as the soft, muted hues below.
      # Saved ID is `custom:koda`; the [terminal] section is the paired
      # terminal theme used when the terminal theme follows chrome. The
      # ANSI mapping follows upstream's foot extra for this palette.
      #
      # Chrome surfaces sit just above `bg`, as in upstream's built-ins
      # (Charcoal Atelier: ground #161616, popover #262626): the tab and
      # session pickers are a blurred `popover` panel, so Koda's coarse
      # `line`/`dim` steps made them read as a bright grey slab. `rail`
      # and `pop` interpolate bg->line, and `line`/`dim` are reused one
      # step up as the raised surface and strong border.
      p = {
        bg = "#101010";
        fg = "#b0b0b0";
        dim = "#474747";
        line = "#272727";
        rail = "#1a1a1a";
        pop = "#232323";
        edge = "#333333";
        keyword = "#777777";
        emphasis = "#ffffff";
        const = "#d9ba73";
        warning = "#d9ba73";
        danger = "#ff7676";
        success = "#86cd82";
        info = "#8ebeec";
        highlight = "#458ee6";
        orange = "#ff5733";
        green = "#14ba19";
        pink = "#f2a4db";
        cyan = "#5abfb5";
      };

      theme = (pkgs.formats.toml { }).generate "rex-rune-koda.toml" {
        name = "Koda Dark";
        appearance = "dark";
        ground = p.bg;
        card = p.bg;
        sidebar = p.rail;
        popover = p.pop;
        ink = p.fg;
        muted = p.keyword;
        accent = p.const;
        accent2 = p.info;
        live = p.success;
        warning = p.warning;
        danger = p.danger;
        on_accent = p.bg;
        terminal_selection = p.line;
        border_subtle = p.edge;
        border_strong = p.dim;
        surface_raised = p.line;

        terminal = {
          background = p.bg;
          foreground = p.fg;
          cursor = p.fg;
          cursor_text = p.bg;
          selection_background = p.line;
          selection_foreground = p.fg;
          ansi = [
            p.bg
            p.danger
            p.success
            p.warning
            p.info
            p.pink
            p.cyan
            p.fg
            p.dim
            p.orange
            p.green
            p.emphasis
            p.highlight
            p.pink
            p.cyan
            p.emphasis
          ];
        };
      };
    in
    {
      # Themes live in themes/ beside workspace.json: XDG config home on
      # Linux, Application Support on macOS.
      xdg.configFile = lib.optionalAttrs (!isDarwin) {
        "rex-rune/themes/koda.toml".source = theme;
      };
      home.file = lib.optionalAttrs isDarwin {
        "Library/Application Support/rex-rune/themes/koda.toml".source = theme;
      };
    };
}
