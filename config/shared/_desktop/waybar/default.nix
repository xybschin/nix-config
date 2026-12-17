{
  config,
  gamingWorkspace,
  kodaLib,
  lib,
  pkgs,
  ...
}:
let
  qs = lib.getExe' pkgs.quickshell "qs";
  a = config.my.appearance;
  css = role: kodaLib.render.css a.colors.${role};
in
{
  home.packages = with pkgs; [
    playerctl
  ];

  stylix.targets.waybar.enable = false;

  programs.waybar = {
    systemd.enable = true;
    enable = true;
    settings = [
      {
        position = "bottom";
        layer = "bottom";
        margin = "0";
        height = a.barHeight;
        modules-left = [
          "custom/nixos"
          "hyprland/workspaces"
          "hyprland/window"
        ];
        modules-right = [
          "wireplumber#source"
          "wireplumber"
          "network"
          "memory"
          "cpu"
          "clock"
          "tray"
          "custom/notification"
          "custom/monitor"
          "custom/power"
        ];
        "hyprland/workspaces" = {
          format = "{icon}";
          all-outputs = true;
          warp-on-scroll = false;
          persistent-workspaces."${toString gamingWorkspace}" = [ ];
          format-icons."${toString gamingWorkspace}" = "󰸳";
        };
        clock = {
          format = "{:%Y-%m-%d %H:%M}";
          tooltip = false;
        };
        cpu = {
          format = "CPU {usage}%";
          tooltip = false;
        };
        memory = {
          format = "MEM {}%";
        };
        network = {
          format-ethernet = "({ifname}) DOWN {bandwidthDownBits} UP {bandwidthUpBits}";
          tooltip-format = "{ifname} via {gwaddr}";
          format-linked = "{ifname} NO IP";
          format-disconnected = "DISCONNECTED";
          interval = 4;
        };
        wireplumber = {
          format = "SNK {volume}%";
          format-muted = "SNK 0%";
          on-click = "pwvucontrol";
          on-click-middle = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        "wireplumber#source" = {
          node-type = "Audio/Source";
          format = "SRC {volume}%";
          format-muted = "SRC 0%";
          on-click = "pwvucontrol";
          on-click-middle = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        };
        "custom/nixos" = {
          format = "";
          tooltip = false;
          on-click = "qs ipc call launcher toggle";
        };
        "custom/power" = {
          format = "󰐥";
          tooltip = false;
          on-click = "${qs} ipc call powermenu toggle";
        };
        "custom/monitor" = {
          format = "󰍺";
          tooltip = false;
          on-click = "${qs} ipc call monitormenu toggle";
        };
        "hyprland/window" = {
          format = "{}";
          separate-outputs = true;
        };
        tray = {
          icon-size = 16;
          spacing = 8;
        };
        "custom/notification" = {
          "tooltip" = true;
          "format" = "{icon}";
          "format-icons" = {
            "notification" = "󱅫";
            "none" = "󰂜";
            "dnd-notification" = "󰂠";
            "dnd-none" = "󰪓";
            "inhibited-notification" = "󰂛";
            "inhibited-none" = "󰪑";
            "dnd-inhibited-notification" = "󰂛";
            "dnd-inhibited-none" = "󰪑";
          };
          "return-type" = "json";
          "exec-if" = "which swaync-client";
          "exec" = "swaync-client -swb";
          "on-click" = "swaync-client -t -sw";
          "on-click-right" = "swaync-client -d -sw";
          "escape" = true;
        };
      }
    ];

    style =
      let
        koda = kodaLib.palette;
      in
      ''
        @define-color bg          ${css "bg"};
        @define-color text        ${css "textBright"};
        @define-color text-dim    ${css "textDim"};
        @define-color select      ${css "select"};
        @define-color wash        ${css "wash"};
        @define-color border-soft ${css "borderSoft"};
        /* Bluetooth state is waybar's alone, so it reads the palette by name. */
        @define-color off         ${koda.comment};
        @define-color connected   ${koda.cyan};

        window#waybar, tooltip {
            background: @bg;
            color: @text;
        }

        menu, .menu, .context-menu {
            margin: 0;
            padding: 0;
        }

        * {
            font-family: "${config.stylix.fonts.monospace.name}";
            font-size: 14px;
        }

        button {
            border: none;
            border-radius: 0;
        }

        button:hover {
            background: inherit;
        }

        #custom-nixos {
            margin: 2px 21px;
            font-size: 24px;
            color: @text-dim;
        }

        #window {
            margin-left: 24px;
        }

        #bluetooth.disabled,
        #bluetooth.off {
            color: @off;
        }

        #bluetooth.connected {
            color: @connected;
        }

        #workspaces button,
        .modules-right > widget > *
        {
            color: @text-dim;
            background: @bg;
            border: 1px solid @border-soft;
            border-radius: ${toString a.radiusSmall}px;
            padding: 0 10px;
            margin: 6px 2px 6px 0px;
        }

        .modules-right > widget > * {
            color: @text;
        }

        #workspaces button.active,
        #workspaces button.active
        {
            background: @wash;
            color: @select;
        }

        .modules-right > widget:last-child > * {
            margin-right: 4;
        }

        #custom-power,
        #custom-monitor,
        #custom-notification {
            font-size: 20px;
        }
      '';
  };

  xdg.configFile."waybar/scripts".source = config.lib.file.mkOutOfStoreSymlink ./scripts;
}
