{ ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      desktop.includes = with aspects; [
        workstation
        stylix
        hyprland
        audio
        bluetooth
        boot
        brave-browser
        gnome-keyring
        usb-auto-mount
        printing
        localsend
        aspects."1password-gui"
        hypridle
        aspects."xdg-mime-apps"
        vscode
        xembsni
        vpn-tray
      ];

      desktop.nixos =
        {
          pkgs,
          ...
        }:
        {
          services.xserver.xkb = {
            layout = "us";
            variant = "";
          };

          console.keyMap = "us";
          networking.networkmanager.enable = true;

          security.polkit.enable = true;

          zramSwap.enable = true;

          programs.appimage = {
            enable = true;
            binfmt = true;
          };

          environment.systemPackages = with pkgs; [
            gparted
            gnumake
            wl-clipboard
          ];

          programs.dconf.enable = true;

          boot.consoleLogLevel = 0;
        };

      desktop.homeManager =
        {
          appearance,
          config,
          kodaLib,
          pkgs,
          lib,
          ...
        }:
        let
          c = config.lib.stylix.colors;
          koda = kodaLib.palette;
          rgba = base: a: "rgba(${c."${base}-rgb-r"}, ${c."${base}-rgb-g"}, ${c."${base}-rgb-b"}, ${a})";
          radius = toString appearance.borderRadius;
          gapIn = toString appearance.gapsIn;
          gapOut = toString appearance.gapsOut;
        in
        {
          imports = [
            ./_desktop/waybar
            ./_desktop/font.nix
            ./_desktop/brave-browser.nix
            ./_desktop/wayland-env.nix
            ./_desktop/hyprpaper
          ];

          stylix.targets.swaync.enable = false;

          home.packages = with pkgs; [
            nautilus
            # Provides org.gnome.Settings, which Nautilus's Settings actions need on a non-GNOME session.
            gnome-control-center
            feh
            zathura
            vlc
          ];

          services.swaync = {
            enable = true;
            settings = {
              positionX = "right";
              positionY = "top";
              layer = "overlay";
              control-center-layer = "top";
              layer-shell = true;
              cssPriority = "application";
              "image-visibility" = "never";
              notification-2fa-action = true;
              notification-inline-replies = false;
              notification-body-image-height = 100;
              notification-body-image-width = 200;
              widgets = [ "notifications" ];
            };

            style = lib.mkAfter ''
              @define-color bg ${rgba "base00" "0.67"};
              @define-color surface ${rgba "base01" "0.53"};
              /* Outer surfaces use Hyprland's active border (1px solid
                 base02, settings.lua col.active_border); nested elements
                 keep the softer border-hi. */
              @define-color border #${c.base02};
              @define-color border-hi ${rgba "base02" "0.53"};
              @define-color border-solid #${c.base02};
              /* Slots follow the Waybar/Quickshell semantic mapping:
                 base05 = fg and ~7% highlight wash, base0A = accent,
                 base08 = destructive/error (not every scheme's base0F). */
              @define-color hover ${rgba "base05" "0.07"};
              /* Koda fg: base08 is the red destructive/error slot in
                 koda-dark.yaml, not a text fg. */
              @define-color text ${koda.fg};
              @define-color bright #${c.base05};
              @define-color muted #${c.base04};
              @define-color accent #${c.base0A};
              @define-color critical #${c.base08};
              @define-color base #${c.base00};
              @define-color slider #${c.base01};
              @define-color bg-solid #${c.base00};
              @define-color surface-solid #${c.base01};

              * {
                all: unset;
                font-family: "${config.stylix.fonts.monospace.name}";
                transition: 0.3s;
                font-size: 0.9rem;
              }

              /* ---------- Floating notifications ---------- */

              /* On the window root, not .notification-background: GTK does not
                 compute a blur region for the cards nested in the list, while
                 Hyprland clips this window-wide region to the cards using the
                 layer rule's ignore_alpha stencil. */
              .floating-notifications.background {
                backdrop-filter: blur(30px);
              }

              /* Outer (horizontal, to the screen edge) = gaps_out;
                 inner (vertical, between stacked cards) = gaps_in. */
              .floating-notifications.background .notification-row { padding: ${gapIn}px ${gapOut}px; }

              .floating-notifications.background .notification-row .notification-background {
                border-radius: ${radius}px;
                background-color: @bg;
                color: @text;
                border: none;
              }

              .floating-notifications.background .notification-row .notification-background .notification {
                padding: 0.5rem;
                border-radius: ${radius}px;
                border: 1px solid @border;
              }

              .floating-notifications.background .notification-row .notification-background .notification.critical {
                border: 1px solid @critical;
              }

              .floating-notifications.background .notification-row .notification-background .notification .notification-content .summary {
                margin: 0.5rem;
                color: @bright;
                font-weight: bold;
              }

              .floating-notifications.background .notification-row .notification-background .notification .notification-content .body {
                margin: 0.5rem;
                color: @muted;
              }

              .floating-notifications.background .notification-row .notification-background .notification > *:last-child > * {
                min-height: 3rem;
              }

              .notification-action {
                border-radius: ${radius}px;
                color: @muted;
                background-color: @base;
                border: 1px solid @hover;
                padding: 0 10px;
                margin: 0.25rem 2px 0 0;
              }
              .notification-action:hover { background-color: @hover; color: @bright; }
              .notification-action:active { background-color: @hover; color: @accent; }

              .floating-notifications.background .notification-row .notification-background .close-button {
                margin: 0.5rem;
                padding: 0.25rem;
                border-radius: ${radius}px;
                color: @base;
                background-color: @critical;
              }

              .floating-notifications.background .notification-row .notification-background .close-button:hover {
                color: @bright;
              }

              .floating-notifications.background .notification-row .notification-background .close-button:active {
                background-color: @accent;
                color: @base;
              }

              /* ---------- Control center ---------- */

              .control-center {
                border-radius: ${radius}px;
                margin: ${gapOut}px;
                background-color: @bg;
                color: @text;
                padding: 1rem;
                border: 1px solid @border;
                /* GTK4 surfaces advertise ext-background-effect-v1, which makes
                   Hyprland ignore layer-rule blur for them. Request the blur from
                   CSS instead. */
                backdrop-filter: blur(30px);
              }

              .control-center .widget-title {
                color: @accent;
                font-weight: bold;
              }

              .control-center .widget-title button {
                border-radius: ${radius}px;
                color: @text;
                background-color: @surface;
                border: 1px solid @border-hi;
                padding: 0.5rem;
              }

              .control-center .widget-title button:hover {
                background-color: @hover;
                color: @accent;
              }

              .control-center .widget-title button:active { background-color: @border-solid; }

              .control-center .notification-row .notification-background {
                border-radius: ${radius}px;
                margin: 0.5rem 0;
                background-color: @surface-solid;
                color: @text;
                border: none;
              }

              .control-center .notification-row .notification-background .notification {
                padding: 0.5rem;
                border-radius: ${radius}px;
                border: 1px solid @border-hi;
              }

              .control-center .notification-row .notification-background .notification.critical {
                border: 1px solid @critical;
              }

              .control-center .notification-row .notification-background .notification .notification-content {
                color: @text;
              }

              .control-center .notification-row .notification-background .notification .notification-content .summary {
                margin: 0.5rem;
                color: @bright;
                font-weight: bold;
              }

              .control-center .notification-row .notification-background .notification .notification-content .body {
                margin: 0.5rem;
                color: @muted;
              }

              .control-center .notification-row .notification-background .notification > *:last-child > * {
                min-height: 3rem;
              }

              .control-center .notification-row .notification-background .notification > *:last-child > * .notification-action {
                border-radius: ${radius}px;
                color: @text;
                background-color: @bg-solid;
                border: 1px solid @border-hi;
              }

              .control-center .notification-row .notification-background .notification > *:last-child > * .notification-action:hover {
                background-color: @hover;
                color: @accent;
              }

              .control-center .notification-row .notification-background .notification > *:last-child > * .notification-action:active {
                background-color: @border-solid;
              }

              .control-center .notification-row .notification-background .close-button {
                margin: 0.5rem;
                padding: 0.25rem;
                border-radius: ${radius}px;
                color: @base;
                background-color: @critical;
              }

              .control-center .notification-row .notification-background .close-button:hover {
                color: @bright;
              }

              .control-center .notification-row .notification-background .close-button:active {
                background-color: @accent;
                color: @base;
              }

              /* ---------- Progress ---------- */

              progressbar,
              progress,
              trough {
                border-radius: ${radius}px;
              }

              .notification.critical progress { background-color: @critical; }

              .notification.low progress,
              .notification.normal progress {
                background-color: @accent;
              }

              trough { background-color: @surface; }

              .control-center trough { background-color: @border-solid; }

              /* ---------- DND ---------- */

              .control-center-dnd {
                margin: 1rem 0;
                border-radius: ${radius}px;
              }

              .control-center-dnd slider {
                background: @slider;
                border-radius: ${radius}px;
              }

              .widget-dnd { color: @muted; }

              .widget-dnd > switch {
                border-radius: ${radius}px;
                background: @surface;
                border: 1px solid @border-hi;
              }

              .widget-dnd > switch:checked slider { background: @accent; }

              .widget-dnd > switch slider {
                background: @muted;
                border-radius: ${radius}px;
                margin: 0.25rem;
              }

              /* App icons removed: themed/app icons have inconsistent
                 internal padding (padded symbolic glyphs vs full-bleed
                 app icons), so they never line up with the summary text.
                 The primary-image slot is hidden by image-visibility=never
                 in settings; this hides the badge shown when both a body
                 image and an app icon are present. Selector mirrors
                 swaync's default stylesheet chain so it wins on
                 specificity; bare .app-icon covers widgets without a
                 .notification-default-action wrapper. No display:none:
                 unsupported property makes this parser drop the block. */
              .app-icon,
              .notification-row .notification-background .notification .notification-default-action .notification-content .app-icon {
                opacity: 0;
                -gtk-icon-size: 1px;
                min-width: 0;
                min-height: 0;
                margin: 0;
              }

            '';
          };

          services.udiskie = {
            enable = true;
            notify = false;
          };

          dconf.settings = {
            "org/gnome/desktop/media-handling" = {
              automount = true;
              automount-open = false;
            };
          };
        };
    };
}
