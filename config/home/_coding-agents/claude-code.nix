{
  config,
  kodaLib,
  lib,
  pkgs,
  ...
}:
let
  koda = kodaLib;
  overlay = import ./local-overlay.nix { inherit lib pkgs; };
in
lib.mkIf (lib.elem "claude" config.my.coding-agents.agents) {
  programs.claude-code = {
    enable = true;
    # --settings layers over the read-only user settings, so the local file only adds or overrides.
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

  # Rainbow/subagent tokens stay on the "dark" preset: they need hue diversity.
  home.file.".claude/themes/koda.json".text = builtins.toJSON {
    name = "Koda Dark";
    base = "dark";
    overrides = {
      claude = koda.palette.const;
      claudeShimmer = koda.tints.shimmer;
      text = koda.palette.emphasis;
      inverseText = koda.palette.bg;
      inactive = koda.palette.keyword;
      inactiveShimmer = koda.palette.fg;
      subtle = koda.palette.comment;
      suggestion = koda.palette.const;
      permission = koda.palette.emphasis;
      permissionShimmer = koda.palette.fg;
      remember = koda.palette.const;

      success = koda.palette.emphasis;
      error = koda.palette.danger;
      warning = koda.palette.warning;
      warningShimmer = koda.tints.warningShimmer;
      merged = koda.palette.emphasis;

      promptBorder = koda.palette.dim;
      promptBorderShimmer = koda.palette.keyword;
      planMode = koda.palette.emphasis;
      autoAccept = koda.palette.warning;
      bashBorder = koda.palette.danger;
      ide = koda.palette.cyan;
      fastMode = koda.palette.cyan;
      fastModeShimmer = koda.palette.fg;

      diffAdded = koda.tints.diffAdded;
      diffRemoved = koda.tints.diffRemoved;
      diffAddedDimmed = koda.tints.diffAddedDimmed;
      diffRemovedDimmed = koda.tints.diffRemovedDimmed;
      diffAddedWord = koda.palette.const;
      diffRemovedWord = koda.palette.danger;

      userMessageBackground = koda.palette.line;
      userMessageBackgroundHover = koda.palette.dim;
      bashMessageBackgroundColor = koda.tints.bashMessageBackground;
      memoryBackgroundColor = koda.tints.memoryBackground;
      selectionBg = koda.palette.dim;

      rate_limit_fill = koda.palette.warning;
      rate_limit_empty = koda.palette.line;
      briefLabelYou = koda.palette.fg;
      briefLabelClaude = koda.palette.const;
    };
  };

  home.shellAliases.cc = "claude";
}
