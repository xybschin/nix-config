{ ... }:
{
  config.flake-file.inputs = {
    stylix.url = "github:nix-community/stylix";
    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  config.my.aspects.stylix.homeManager =
    {
      config,
      inputs,
      kodaLib,
      lib,
      pkgs,
      ...
    }:
    let
      sfPro = inputs.apple-fonts.packages.${pkgs.stdenv.hostPlatform.system}.sf-pro-variable;
    in
    {
      # Stylix only signals dark mode to GTK4; GTK3 apps otherwise load adw-gtk3's light stylesheet with dark colours grafted on.
      gtk.colorScheme = "dark";

      stylix = {
        enable = true;

        base16Scheme = kodaLib.scheme;
        polarity = "dark";
        overlays.enable = false;

        targets = {
          # Rofi is unused and stylix sets the deprecated programs.rofi.font.
          rofi.enable = false;

          gtk.extraCss = ''
            /* adw-gtk3 hardcodes light-theme assumptions in a few rules
               that break on this palette even in its dark stylesheet:
               message-dialog buttons, suggested-action white text,
               .terminal selection white text, and warning/error entry
               selection white text. Pair each surface with its *-fg
               colour (Stylix defines accent_fg/destructive_fg/... from
               base00, i.e. dark text on the light accent/status bg). */
            messagedialog.csd.background button,
            messagedialog.csd.background button:hover,
            messagedialog.csd.background button:active,
            messagedialog.csd.background button:checked {
              color: @window_fg_color;
            }
            messagedialog.csd.background button:backdrop,
            messagedialog.csd.background button:disabled {
              color: alpha(@window_fg_color, 0.5);
            }
            button.suggested-action,
            button.suggested-action:hover,
            button.suggested-action:active,
            button.suggested-action:checked {
              color: @accent_fg_color;
            }
            button.suggested-action:disabled {
              color: alpha(@window_fg_color, 0.5);
            }
            .osd button.suggested-action,
            .osd button.suggested-action:hover,
            .osd button.suggested-action:active,
            .osd button.suggested-action:checked {
              color: white;
            }
            .terminal text selection,
            .terminal text selection:focus {
              color: @accent_fg_color;
            }
            entry.error selection,
            headerbar entry.error selection,
            .titlebar entry.error selection {
              color: @error_fg_color;
            }
            entry.warning selection,
            headerbar entry.warning selection,
            .titlebar entry.warning selection {
              color: @warning_fg_color;
            }
            infobar selection {
              background-color: alpha(@accent_bg_color, 0.35);
            }
          '';
        };

        icons = {
          enable = true;
          package = pkgs.whitesur-icon-theme;
          light = "WhiteSur";
          dark = "WhiteSur";
        };

        cursor = {
          name = "macOS";
          package = pkgs.apple-cursor;
          size = 24;
        };

        fonts = {
          sansSerif = {
            package = sfPro;
            name = "SF Pro";
          };
          serif = {
            package = sfPro;
            name = "SF Pro";
          };
          monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font Mono";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
          sizes = {
            terminal = 12;
            applications = 12;
            desktop = 12;
            popups = 12;
          };
        };
      };

      home.pointerCursor.enable = lib.mkIf config.stylix.enable true;
    };
}
