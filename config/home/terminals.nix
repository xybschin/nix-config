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
    in
    {
      home.packages = [ pkgs.herdr-desktop ];

      xdg.configFile."herdr/config.toml".source = (pkgs.formats.toml { }).generate "herdr-config.toml" {
        # Herdr TUI palette from Stylix. herdr-app ignores config.toml.
        theme = {
          name = "catppuccin";
          custom = {
            panel_bg = c.base00;
            surface_dim = c.base00;
            sidebar_bg = c.base01;
            surface0 = c.base01;
            surface1 = c.base02;
            active_row_bg = c.base02;
            selection_bg = c.base0F;
            overlay0 = c.base03;
            overlay1 = c.base04;
            subtext0 = c.base04;
            text = c.base05;
            accent = c.base0D;
            red = c.base08;
            peach = c.base09;
            yellow = c.base0A;
            green = c.base0B;
            teal = c.base0C;
            blue = c.base0D;
            mauve = c.base0E;
          };
        };

        ui = {
          accent = c.base0D;
          sidebar_width = 28;
          sidebar_min_width = 20;
          sidebar_max_width = 36;
          sidebar_collapsed_mode = "compact";
          tab_bar_position = "bottom";
          hide_tab_bar_when_single_tab = true;
          pane_borders = "auto";
          pane_outer_borders = false;
          pane_gaps = true;
          pane_scrollbars = false;
          show_agent_labels_on_pane_borders = true;
          status_indicators = "symbols";
          agent_panel_sort = "priority";
          window_title = "{workspace} · {tab}";
          sidebar = {
            spaces = {
              row_gap = 1;
              rows = [
                [
                  "state_icon"
                  "workspace"
                ]
                [
                  {
                    token = "branch";
                    fg = c.base03;
                  }
                  "git_status"
                ]
              ];
            };
            agents = {
              row_gap = 0;
              rows = [
                [
                  "state_icon"
                  "agent"
                ]
                [
                  {
                    token = "workspace";
                    fg = c.base03;
                  }
                  {
                    token = "tab";
                    fg = c.base03;
                  }
                ]
              ];
            };
          };
        };
      };
    };
}
