{ ... }:
{
  config.my.features.home.terminals =
    {
      config,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors.withHashtag;

      # Herdr reads themes/<name>.json: a terminal palette plus optional token
      # overrides. Set every UI token so its chrome follows the OpenCode palette
      # instead of being derived from the background alone.
      herdrTheme = {
        background = c.base00;
        foreground = c.base05;
        selection = c.base02;
        cursor = c.base05;

        # Standard base16 terminal colours: normal colours use base08-base0E,
        # with base03/base07 framing the bright palette as black and white.
        ansi = [
          c.base00
          c.base08
          c.base0B
          c.base0A
          c.base0D
          c.base0E
          c.base0C
          c.base05
          c.base03
          c.base08
          c.base0B
          c.base0A
          c.base0D
          c.base0E
          c.base0C
          c.base07
        ];

        colors = {
          foreground = c.base05;
          surface = c.base00;
          canvas = c.base00;
          chrome = c.base01;
          popover = c.base01;
          raised = c.base02;
          hover = c.base02;
          selected = c.base02;
          border = c.base02;
          input = c.base02;
          muted = c.base04;
          dim = c.base03;
          accent = c.base0D;
          accent_foreground = c.base00;
          solid = c.base05;
          solid_foreground = c.base00;
          ring = c.base0D;
          working = c.base0A;
          blocked = c.base08;
          done = c.base0B;
          idle = c.base04;
          unknown = c.base03;
        };
      };
    in
    {
      programs.ghostty = {
        enable = true;
        package = if pkgs.stdenv.hostPlatform.isDarwin then null else pkgs.ghostty;
        enableZshIntegration = true;
        settings = {
          window-decoration = "server";
          macos-titlebar-style = "hidden";
          window-padding-x = 4;
          window-padding-y = 4;
          confirm-close-surface = false;
          bell-features = "no-attention,no-title,no-system,no-border";
          keybind = "ctrl+enter=unbind";
        };
      };

      programs.kitty = {
        enable = true;
      };

      home.packages = [
        pkgs.herdr-desktop
      ];

      # Pick opencode in Settings > Look; Herdr only reads theme files, and it
      # writes its own settings.json, so the theme choice stays out of Nix.
      xdg.configFile."herdr-app/themes/opencode.json".source =
        pkgs.runCommand "herdr-opencode.json"
          {
            nativeBuildInputs = [ pkgs.jq ];
            json = builtins.toJSON herdrTheme;
          }
          ''
            jq . <<<"$json" > $out
          '';
    };
}
