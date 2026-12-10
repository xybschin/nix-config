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
          background = c.base00;
          foreground = c.base05;
          terminal_foreground = c.base05;
          selection = c.base02;
          surface = c.base00;
          canvas = c.base00;
          chrome = c.base01;
          popover = c.base01;
          raised = c.base02;
          hover = c.base02;
          selected = c.base02;
          border = c.base02;
          border_focus = c.base03;
          input = c.base02;
          muted = c.base04;
          dim = c.base03;
          accent = c.base05;
          accent_foreground = c.base00;
          solid = c.base05;
          solid_foreground = c.base00;
          ring = c.base05;
          working = c.base0A;
          blocked = c.base08;
          done = c.base0B;
          idle = c.base04;
          unknown = c.base03;
        };
      };

      # The shipped Terminals layout hardcodes Graphite's blue-grey colours,
      # which take precedence over its selected theme. Keep the same layout but
      # use theme tokens so every surface follows the OpenCode palette.
      herdrLayout = {
        id = "root";
        type = "column";
        title = "OpenCode Terminals";
        titlebar = "none";
        traffic_lights = [
          16
          18
        ];
        theme = "opencode";
        font = config.stylix.fonts.monospace.name;
        ui_font = config.stylix.fonts.sansSerif.name;
        font_size = 15;
        background = "chrome";
        padding = [
          6
          6
        ];
        gap = 8;
        children = [
          {
            id = "tabs";
            type = "block";
            size.px = 38;
            window_drag = true;
            content.mod = "terminals-bar";
          }
          {
            id = "main";
            type = "block";
            content = {
              tab = "active";
              pane = {
                header = {
                  content.mod = "terminals-pane";
                  height = 38;
                };
                background = "background";
                border = {
                  width = 1;
                  color = "border";
                };
                focus = {
                  width = 1;
                  color = "border_focus";
                };
                radius = 12;
                gap = 8;
                lone = true;
              };
            };
          }
        ];
      };

      herdrJson =
        name: value:
        pkgs.runCommand "herdr-${name}.json"
          {
            nativeBuildInputs = [ pkgs.jq ];
            json = builtins.toJSON value;
          }
          ''
            jq . <<<"$json" > $out
          '';
    in
    {
      home.packages = [
        pkgs.herdr-desktop
      ];

      xdg.configFile = {
        "herdr-app/themes/opencode.json".source = herdrJson "opencode" herdrTheme;
        "herdr-app/layouts/opencode-terminals.json".source = herdrJson "opencode-terminals" herdrLayout;
      };
    };
}
