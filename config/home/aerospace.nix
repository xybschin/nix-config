{ ... }:
{
  config.my.aspects.aerospace.homeManager =
    { lib, ... }:
    let
      mainMod = "alt";

      workspaces = builtins.genList (i: i + 1) 10;
      workspaceKey = ws: if ws == 10 then "0" else toString ws;
      workspaceBinds = builtins.listToAttrs (
        builtins.concatMap (
          ws:
          let
            key = workspaceKey ws;
          in
          [
            {
              name = "${mainMod}-${key}";
              value = "workspace ${toString ws}";
            }
            {
              name = "${mainMod}-shift-${key}";
              value = "move-node-to-workspace ${toString ws}";
            }
          ]
        ) workspaces
      );
    in
    {
      programs.aerospace = {
        enable = true;

        launchd = {
          enable = true;
          keepAlive = true;
        };

        settings = {
          config-version = 2;

          # Small gaps, similar to fenris hyprland (gaps_in=1, gaps_out=2).
          gaps = {
            inner.horizontal = 4;
            inner.vertical = 4;
            outer.left = 4;
            outer.bottom = 4;
            outer.top = 4;
            outer.right = 4;
          };

          on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];

          mode.main.binding = workspaceBinds // {
            # Focus (mirrors SUPER + h/j/k/l)
            "${mainMod}-h" = "focus left";
            "${mainMod}-j" = "focus down";
            "${mainMod}-k" = "focus up";
            "${mainMod}-l" = "focus right";

            # Move windows (mirrors SUPER + SHIFT + h/j/k/l)
            "${mainMod}-shift-h" = "move left";
            "${mainMod}-shift-j" = "move down";
            "${mainMod}-shift-k" = "move up";
            "${mainMod}-shift-l" = "move right";

            # Window/session actions
            "${mainMod}-q" = "close";
            "${mainMod}-f" = "fullscreen";
            "${mainMod}-t" = "layout floating tiling";
            "${mainMod}-o" = "layout tiles horizontal vertical";
            "${mainMod}-shift-c" = "balance-sizes";

            # App shortcuts (mirrors fenris binds)
            "${mainMod}-enter" = "exec-and-forget open -a Rex";
            "${mainMod}-b" = "exec-and-forget open -a \"Brave Browser\"";

            # Resize mode
            "${mainMod}-shift-r" = "mode resize";

            # Workspace navigation
            "${mainMod}-tab" = "workspace-back-and-forth";
          };

          mode.resize.binding = {
            h = "resize width -50";
            j = "resize height +50";
            k = "resize height -50";
            l = "resize width +50";
            enter = "mode main";
            esc = "mode main";
          };
        };
      };
    };
}
