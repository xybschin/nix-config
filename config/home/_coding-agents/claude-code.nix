{
  config,
  lib,
  pkgs,
  ...
}:
let
  c = config.lib.stylix.colors.withHashtag;
  koda = import ../../_lib/koda.nix { inherit lib; };
  overlay = import ./local-overlay.nix { inherit lib pkgs; };
in
lib.mkIf (lib.elem "claude" config.my.coding-agents.agents) {
  programs.claude-code = {
    enable = true;
    # --settings layers on top of the read-only user settings, so the local
    # file only adds or overrides keys.
    package = overlay.wrap {
      package = pkgs.claude-code;
      bin = "claude";
      secretEnv.CONTEXT7_API_KEY = config.sops.secrets.context7_api_key.path;
      prelude = ''
        if [ -f "${overlay.dir}/claude/settings.json" ]; then
          set -- --settings "${overlay.dir}/claude/settings.json" "$@"
        fi
      '';
    };
    enableMcpIntegration = true;
    # Claude expands ${VAR} in headers; the wrapper exports the sops secret.
    mcpServers.context7 = {
      url = "https://mcp.context7.com/mcp";
      headers.CONTEXT7_API_KEY = "\${CONTEXT7_API_KEY}";
    };
    settings = {
      includeCoAuthoredBy = false;
      theme = "custom:koda";
      statusLine = {
        type = "command";
        command = "~/.claude/statusline-koda.sh";
      };
    };
  };

  home.file.".claude/statusline-koda.sh" = {
    source = pkgs.replaceVars ./scripts/statusline-koda.sh (
      lib.mapAttrs (_: hex: lib.concatMapStringsSep ";" toString (koda.rgb hex)) {
        CONST = koda.palette.const;
        KEYWORD = koda.palette.keyword;
        COMMENT = koda.palette.comment;
        EMPHASIS = koda.palette.emphasis;
        DANGER = koda.palette.danger;
      }
    );
    executable = true;
  };

  # Koda Dark terminal theme (base16 tokens from koda-dark.yaml; tokens
  # with no base16 slot take koda palette colours or derived tints in the
  # same amber/red family, e.g. diff line backgrounds). Rainbow/subagent
  # tokens are left on the "dark" base preset since they need real hue
  # diversity to stay functionally distinguishable. The shimmer tokens use
  # koda.palette.fg rather than base08, which is the red slot.
  home.file.".claude/themes/koda.json".text = builtins.toJSON {
    name = "Koda Dark";
    base = "dark";
    overrides = {
      claude = c.base0A;
      claudeShimmer = koda.tints.shimmer;
      text = c.base05;
      inverseText = c.base00;
      inactive = c.base04;
      inactiveShimmer = koda.palette.fg;
      subtle = c.base03;
      suggestion = c.base0A;
      permission = c.base07;
      permissionShimmer = koda.palette.fg;
      remember = c.base0A;

      success = c.base07;
      error = c.base0F;
      warning = c.base0A;
      warningShimmer = koda.tints.warningShimmer;
      merged = c.base07;

      promptBorder = c.base02;
      promptBorderShimmer = c.base04;
      planMode = c.base07;
      autoAccept = c.base0A;
      bashBorder = c.base0F;
      ide = c.base0C;
      fastMode = c.base0C;
      fastModeShimmer = koda.palette.fg;

      diffAdded = koda.tints.diffAdded;
      diffRemoved = koda.tints.diffRemoved;
      diffAddedDimmed = koda.tints.diffAddedDimmed;
      diffRemovedDimmed = koda.tints.diffRemovedDimmed;
      diffAddedWord = c.base0A;
      diffRemovedWord = c.base0F;

      userMessageBackground = c.base01;
      userMessageBackgroundHover = c.base02;
      bashMessageBackgroundColor = koda.tints.bashMessageBackground;
      memoryBackgroundColor = koda.tints.memoryBackground;
      selectionBg = c.base02;

      rate_limit_fill = c.base0A;
      rate_limit_empty = c.base01;
      briefLabelYou = koda.palette.fg;
      briefLabelClaude = c.base0A;
    };
  };

  home.shellAliases.cc = "claude";
}
