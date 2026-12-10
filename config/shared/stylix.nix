{ ... }:
{
  config.my.features.home."shared.stylix" =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      sfPro = inputs.apple-fonts.packages.${pkgs.stdenv.hostPlatform.system}.sf-pro-variable;
    in
    {
      stylix = {
        enable = true;

        # base16Scheme = "${pkgs.base16-schemes}/share/themes/kanagawa-dragon.yaml";
        base16Scheme = ./_stylix/opencode.yaml;
        polarity = "dark";
        overlays.enable = false;

        targets = {
          # Rofi is unused, and stylix still sets the deprecated
          # programs.rofi.font instead of programs.rofi.settings.font.
          rofi.enable = false;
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
