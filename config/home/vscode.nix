{ ... }:
{
  config.my.aspects.vscode.homeManager =
    { config, pkgs, ... }:
    let
      fonts = config.stylix.fonts;

      px = fonts.sizes.terminal * 4.0 / 3.0;

      vscodeWithPasswordStore = pkgs.vscode.override {
        commandLineArgs = "--password-store=gnome-libsecret";
      };
    in
    {
      # Do not wrap in `pkgs.vscode-with-extensions`: it hard-codes `--extensions-dir`,
      # so VS Code ignores extensions Home Manager links into `~/.vscode/extensions`.

      # Stylix's target sets workbench.colorTheme = "Stylix" (not overridable per key),
      # so theme here and mirror its font settings below.
      stylix.targets.vscode.enable = false;

      programs.vscode = {
        enable = true;
        package = vscodeWithPasswordStore;
        profiles.default = {
          extensions = with pkgs.vscode-extensions; [
            vscodevim.vim
            bbenoist.nix
            davidseptimus.armada-theme
            catppuccin.catppuccin-vsc-icons
          ];
          userSettings = (import ./_vscode/settings.nix) // {
            # VS Code only activates a theme named by an id the extension contributes.
            "workbench.colorTheme" = "Armada";
            "workbench.iconTheme" = "catppuccin-mocha";

            "editor.fontFamily" = fonts.monospace.name;
            "editor.inlayHints.fontFamily" = fonts.monospace.name;
            "editor.inlineSuggest.fontFamily" = fonts.monospace.name;
            "scm.inputFontFamily" = fonts.monospace.name;
            "debug.console.fontFamily" = fonts.monospace.name;
            "chat.editor.fontFamily" = fonts.monospace.name;
            "markdown.preview.fontFamily" = fonts.sansSerif.name;
            "chat.fontFamily" = fonts.sansSerif.name;
            "notebook.markup.fontFamily" = fonts.sansSerif.name;

            "editor.fontSize" = px;
            "debug.console.fontSize" = px;
            "markdown.preview.fontSize" = px;
            "terminal.integrated.fontSize" = px;
            "chat.editor.fontSize" = px;
            "editor.minimap.sectionHeaderFontSize" = px * 9.0 / 14.0;
            "scm.inputFontSize" = px * 13.0 / 14.0;
            "screencastMode.fontSize" = px * 56.0 / 14.0;
          };
        };
      };
    };
}
