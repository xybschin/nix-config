{ ... }:
{
  config.my.features.home.tmux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors.withHashtag;
      koda = (import ../_lib/koda.nix { inherit lib; }).palette;

      # koda.fg is the muted text fg: base08 is the red slot in
      # koda-dark.yaml (prefix-mode bg keeps it, as a distinct red pill).
      tmuxModeIndicatorConfig = ''
        set -g @mode_indicator_prefix_prompt ' TMUX '
        set -g @mode_indicator_copy_prompt ' COPY '
        set -g @mode_indicator_sync_prompt ' SYNC '
        set -g @mode_indicator_empty_prompt ' NORM '
        set -g @mode_indicator_prefix_mode_style 'bg=${c.base08},fg=black'
        set -g @mode_indicator_copy_mode_style 'bg=${c.base0C},fg=black'
        set -g @mode_indicator_sync_mode_style 'bg=${c.base0A},fg=black'
        set -g @mode_indicator_empty_mode_style 'bg=${c.base01},fg=${koda.fg}'
        run-shell ${pkgs.tmuxPlugins.mode-indicator}/share/tmux-plugins/mode-indicator/mode_indicator.tmux
      '';

      options = ''
        set-option -g terminal-overrides ',xterm-256color:Tc,tmux-256color:Tc'
        set-option -g set-titles on
        set-option -g set-titles-string "#W"
        set-option -g remain-on-exit off

        set -g set-clipboard on
        set -g pane-base-index 1
        set -g status on
        set -g status-interval 1
        set -g status-left-length 100
        set -g status-right-length 100
        set -g status-position bottom
        set -g status-style "fg=${c.base04},bg=${c.base00}"
        set -g status-left '#{tmux_mode_indicator}#[bg=${c.base0A},fg=black] #{user}@#H #[fg=${c.base04},bg=${c.base00}]'
        set -g status-right '#[fg=${c.base0C}]%Y-%m-%d #[fg=${c.base05}]%H:%M'
        set -g status-justify absolute-centre
        set -g @prefix_highlight_output_prefix "#[fg=black,bg=${c.base0A}]"
        set -g @prefix_highlight_output_suffix ""

        set -g pane-border-style 'fg=${c.base01}'
        set -g pane-active-border-style 'fg=${c.base04}'
        set -g pane-border-lines single
        set -g pane-border-indicators both
        set -g pane-border-status top
        set -g pane-border-format '#[fg=${c.base04},bg=${c.base00}] #{pane_index}: #{pane_title} #[default]'
        set -g allow-rename on

        setw -g window-status-separator " - "
        setw -g window-status-format "#[fg=${koda.fg},bg=${c.base01}] #I #[fg=${koda.fg},bg=${c.base00}] #W "
        setw -g window-status-current-format "#[fg=black,bg=${c.base0C}] #I #[fg=${c.base05},bg=${c.base00}] #W "
      '';

      bindings = ''
        unbind-key -a

        bind-key -T find-table w run-shell -b "${pkgs.tmuxPlugins.tmux-fzf}/share/tmux-plugins/tmux-fzf/scripts/window.sh switch"
        bind-key -T find-table s run-shell -b "${pkgs.tmuxPlugins.tmux-fzf}/share/tmux-plugins/tmux-fzf/scripts/session.sh switch"
        bind-key -T find-table q switch-client -T root
        bind-key f switch-client -T find-table

        bind ^C new-window -c "$HOME"
        bind R source-file ${config.xdg.configHome}/tmux/tmux.conf

        bind 0 select-window -t :0
        bind 1 select-window -t :1
        bind 2 select-window -t :2
        bind 3 select-window -t :3
        bind 4 select-window -t :4
        bind 5 select-window -t :5
        bind 6 select-window -t :6
        bind 7 select-window -t :7
        bind 8 select-window -t :8
        bind 9 select-window -t :9

        bind H previous-window
        bind L next-window
        bind ^A last-window

        bind z resize-pane -Z

        bind-key -r S-Up    resize-pane -U 5
        bind-key -r S-Down  resize-pane -D 5
        bind-key -r S-Left  resize-pane -L 5
        bind-key -r S-Right resize-pane -R 5

        bind -T resize Escape switch-client -T root
        bind -T resize Enter  switch-client -T root

        set -s user-keys[0] "\e[96~"
        set -s user-keys[1] "\e[97~"
        set -s user-keys[2] "\e[98~"
        set -s user-keys[3] "\e[99~"

        bind-key -n User0 select-pane -L
        bind-key -n User1 select-pane -D
        bind-key -n User2 select-pane -U
        bind-key -n User3 select-pane -R

        bind l refresh-client

        bind s split-window -h
        bind v split-window -v
        bind s split-window -h -c "#{pane_current_path}"
        bind v split-window -v -c "#{pane_current_path}"

        bind-key -n C-M-h select-pane -L
        bind-key -n C-M-j select-pane -D
        bind-key -n C-M-k select-pane -U
        bind-key -n C-M-l select-pane -R

        bind : command-prompt
        bind * setw synchronize-panes
        bind P set pane-border-status
        bind c kill-pane
        bind x swap-pane -D

        bind Enter copy-mode
        bind-key -n ^space copy-mode
        bind-key -T copy-mode-vi v send-keys -X begin-selection

        set -g @fzf-url-bind 'x'
      '';

      hooks = ''
        set-hook -g client-detached 'if -F "#{==:#{session_attached},0}" "run-shell \"tmux kill-session -t #{session_name}\""'
      '';
    in
    {
      stylix.targets.tmux.enable = false;

      programs.tmux = {
        enable = true;
        mouse = true;
        keyMode = "vi";
        baseIndex = 1;
        historyLimit = 1000000;
        escapeTime = 0;
        terminal = "tmux-256color";
        sensibleOnTop = true;

        plugins = with pkgs.tmuxPlugins; [
          sensible
          tmux-fzf
          fzf-tmux-url
        ];

        extraConfig = ''
          ${options}
          ${hooks}
          ${bindings}
          ${tmuxModeIndicatorConfig}
        '';
      };
    };
}
