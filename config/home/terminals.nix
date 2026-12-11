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

      herdrTheme = {
        background = c.base00;
        foreground = c.base05;
        selection = c.base02;
        cursor = c.base05;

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

      herdrDefaultLayout = {
        id = "root";
        type = "row";
        title = "Stylix";
        theme = "stylix";
        font = config.stylix.fonts.monospace.name;
        ui_font = config.stylix.fonts.sansSerif.name;
        font_size = 15;
        options = {
          pane_gaps = {
            kind = "choice";
            label = "Pane gaps";
            description = "Space between split panes.";
            default = "4";
            choices = [
              {
                value = "off";
                label = "Off";
              }
              {
                value = "4";
                label = "4";
              }
              {
                value = "8";
                label = "8";
              }
              {
                value = "12";
                label = "12";
              }
            ];
            set = {
              "4" = {
                sheet = {
                  background = "chrome";
                  corners = null;
                  gap = 4;
                  divider = null;
                };
                main = {
                  background = "chrome";
                  content = {
                    pane = {
                      gap = 4;
                      border = {
                        width = 1;
                        color = "border";
                      };
                      corners = {
                        radii = [
                          11
                          11
                          11
                          11
                        ];
                        outside = "chrome";
                      };
                    };
                  };
                };
                panel = {
                  background = "background";
                  corners = {
                    radii = [
                      11
                      11
                      11
                      11
                    ];
                    outside = "chrome";
                  };
                  padding = 0;
                };
              };
              "8" = {
                sheet = {
                  background = "chrome";
                  corners = null;
                  gap = 8;
                  divider = null;
                };
                main = {
                  background = "chrome";
                  content = {
                    pane = {
                      gap = 8;
                      border = {
                        width = 1;
                        color = "border";
                      };
                      corners = {
                        radii = [
                          11
                          11
                          11
                          11
                        ];
                        outside = "chrome";
                      };
                    };
                  };
                };
                panel = {
                  background = "background";
                  corners = {
                    radii = [
                      11
                      11
                      11
                      11
                    ];
                    outside = "chrome";
                  };
                  padding = 0;
                };
              };
              "12" = {
                sheet = {
                  background = "chrome";
                  corners = null;
                  gap = 12;
                  divider = null;
                };
                main = {
                  background = "chrome";
                  content = {
                    pane = {
                      gap = 12;
                      border = {
                        width = 1;
                        color = "border";
                      };
                      corners = {
                        radii = [
                          11
                          11
                          11
                          11
                        ];
                        outside = "chrome";
                      };
                    };
                  };
                };
                panel = {
                  background = "background";
                  corners = {
                    radii = [
                      11
                      11
                      11
                      11
                    ];
                    outside = "chrome";
                  };
                  padding = 0;
                };
              };
            };
          };
          sidebar_button = {
            kind = "choice";
            label = "Sidebar button";
            description = "What clicking the sidebar button does.";
            default = "rail";
            choices = [
              {
                value = "rail";
                label = "Fold to rail";
              }
              {
                value = "hide";
                label = "Hide";
              }
            ];
          };
          space_marks = {
            kind = "choice";
            label = "Space marks";
            description = "How spaces are marked in the sidebar.";
            default = "color";
            choices = [
              {
                value = "color";
                label = "Color";
              }
              {
                value = "letter";
                label = "Letter";
              }
            ];
          };
          helpers = {
            kind = "choice";
            label = "Helpers";
            description = "How an agent's helpers start in the agents list. Your own folds are kept.";
            default = "show";
            choices = [
              {
                value = "show";
                label = "Show";
              }
              {
                value = "folded";
                label = "Folded";
              }
            ];
          };
        };
        preview = "mods/sheet-tabs/preview.svg";
        titlebar = "none";
        traffic_lights = [
          12
          16
        ];
        background = "chrome";
        terminal_padding = [
          6
          18
        ];
        children = [
          {
            id = "sidebar";
            type = "column";
            size = {
              px = 268;
            };
            min = 44;
            max = 480;
            resizable = false;
            children = [
              {
                id = "sidebar-top";
                type = "block";
                size = {
                  px = 46;
                };
                window_drag = true;
                content = {
                  mod = "sheet-side";
                  props = {
                    part = "top";
                  };
                };
              }
              {
                id = "sidebar-lists";
                type = "column";
                divider = {
                  width = 1;
                  color = "border";
                  hover = "accent";
                  active = "accent";
                };
                children = [
                  {
                    id = "spaces";
                    type = "block";
                    size = {
                      weight = 1;
                    };
                    min = 90;
                    content = {
                      mod = "sheet-side";
                      props = {
                        part = "spaces";
                      };
                    };
                  }
                  {
                    id = "agents";
                    type = "block";
                    size = {
                      weight = 1;
                    };
                    min = 90;
                    content = {
                      mod = "sheet-side";
                      props = {
                        part = "agents";
                      };
                    };
                  }
                ];
              }
              {
                id = "sidebar-footer";
                type = "block";
                size = {
                  px = 32;
                };
                content = {
                  mod = "sheet-side";
                  props = {
                    part = "foot";
                  };
                };
              }
            ];
          }
          {
            id = "work";
            type = "column";
            resizable = false;
            children = [
              {
                id = "tabs";
                type = "block";
                size = {
                  px = 46;
                };
                window_drag = true;
                content = {
                  mod = "sheet-tabs";
                };
              }
              {
                id = "work-body";
                type = "row";
                resizable = false;
                children = [
                  {
                    id = "sheet-left-margin";
                    type = "row";
                    size = {
                      px = 8;
                    };
                    hidden = true;
                    children = [ ];
                  }
                  {
                    id = "sheet";
                    type = "row";
                    background = "background";
                    corners = {
                      radii = [
                        11
                        11
                        11
                        11
                      ];
                      outside = "chrome";
                    };
                    children = [
                      {
                        id = "main";
                        type = "block";
                        background = "border";
                        content = {
                          tab = "active";
                          pane = {
                            gap = 1;
                            background = "background";
                            border = {
                              width = 1;
                              color = "background";
                            };
                            focus = {
                              width = 1;
                              color = "border_focus";
                            };
                            focus_lone = true;
                            veil = 0.15;
                            lone = true;
                            header = {
                              content = {
                                mod = "sheet-pane";
                              };
                              program_background = true;
                              height = 32;
                            };
                          };
                        };
                      }
                      {
                        id = "panel";
                        type = "column";
                        hidden = true;
                        size = {
                          px = 368;
                        };
                        min = 280;
                        max = 900;
                        children = [
                          {
                            id = "panel-body";
                            type = "stack";
                            active = "files";
                            children = [
                              {
                                id = "files";
                                type = "block";
                                content = {
                                  mod = "files";
                                  props = {
                                    bare = true;
                                  };
                                };
                              }
                              {
                                id = "changes";
                                type = "block";
                                content = {
                                  mod = "changes";
                                  props = {
                                    bare = true;
                                  };
                                };
                              }
                            ];
                          }
                        ];
                        padding = [
                          1
                          0
                        ];
                      }
                    ];
                    divider = {
                      width = 1;
                      color = "border";
                    };
                  }
                  {
                    id = "sheet-right-margin";
                    type = "row";
                    size = {
                      px = 8;
                    };
                    children = [ ];
                  }
                ];
              }
              {
                id = "work-bottom";
                type = "row";
                size = {
                  px = 8;
                };
                children = [ ];
              }
            ];
          }
        ];
      };

      # The shipped Terminals layout hardcodes Graphite colors, which take
      # precedence over the selected theme. Keep its layout but use theme
      # tokens; the tabs bar is likewise a clone (_stylix-terminals-bar)
      # whose palette comes from theme tokens instead of Graphite hex.
      herdrTerminalsLayout = {
        id = "root";
        type = "column";
        title = "Stylix Terminals";
        titlebar = "none";
        traffic_lights = [
          16
          18
        ];
        theme = "stylix";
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
            content.mod = "stylix-terminals-bar";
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
      home.packages = [ pkgs.herdr-desktop ];

      xdg.configFile = {
        "herdr-app/themes/stylix.json".source = herdrJson "stylix" herdrTheme;
        "herdr-app/layouts/stylix.json".source = herdrJson "stylix" herdrDefaultLayout;
        "herdr-app/layouts/stylix-terminals.json".source =
          herdrJson "stylix-terminals" herdrTerminalsLayout;
        "herdr-app/mods/stylix-terminals-bar".source = ./_stylix-terminals-bar;
        "herdr/config.toml".source = (pkgs.formats.toml { }).generate "herdr-config.toml" {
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
    };
}
