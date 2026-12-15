{ ... }:
{
  # No nixpkgs follows: overriding it changes the derivation hashes and misses the binary cache.
  config.flake-file.inputs.rex-rune.url = "github:shuv1337/rex-rune";

  config.my.aspects."rex-rune".nixos.nix.settings = {
    extra-substituters = [ "https://rex-rune.cachix.org" ];
    extra-trusted-public-keys = [
      "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E="
    ];
  };

  config.my.aspects."rex-rune".homeManager =
    {
      inputs,
      kodaLib,
      pkgs,
      ...
    }:
    let
      # Koda palette, not Stylix base16, which has no slot for fg, info, orange, green.
      # rail/pop/edge are tints just above bg: Koda's coarse line/dim steps made blurred popovers a bright grey slab.
      koda = kodaLib;
      p = koda.palette // {
        inherit (koda.tints) rail pop edge;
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
      home.packages = [ inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default ];

      xdg.configFile."rex-rune/themes/koda.toml".source = theme;
    };
}
