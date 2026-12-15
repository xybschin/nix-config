{ config, ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      fenris.includes = with aspects; [
        desktop
        gaming
        librepods
        razer
        v4l2loopback
        lfbw
        virtualisation
        podman
        wireguard
        netbird
        aspects."rex-rune"
      ];
    };

  config.my.hosts.fenris = {
    system = "x86_64-linux";
    username = "moonz";
    isWsl = false;
    aspect = config.my.aspects.fenris;

    nixos.extraModules = [ ./_fenris/hardware.nix ];
    nixos.configuration = { pkgs, ... }: {
      networking = {
        firewall.allowedTCPPorts = [ 22 ];
        networkmanager.enable = true;
        hostName = "fenris";
      };
      # rex-rune cache: https://github.com/shuv1337/rex-rune/blob/master/docs/nix.md#binary-cache-cachix
      nix.settings = {
        extra-substituters = [ "https://rex-rune.cachix.org" ];
        extra-trusted-public-keys = [
          "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E="
        ];
      };

      programs.nm-applet.enable = true;
      services.openssh.enable = true;

      boot.kernelParams = [
        "amd_pstate=active"
        "nvme_core.default_ps_max_latency_us=0"
        "pcie_aspm=off"
        "pcie_port_pm=off"
        "usbcore.autosuspend=-1"
      ];

      users.users.moonz = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "docker"
          "gamemode"
          "networkmanager"
          "openrazer"
          "video"
          "render"
          "lpadmin"
        ];
        shell = pkgs.zsh;
        hashedPassword = "$y$j9T$NUUdJqm0TLbeSko6tfPww1$RQXYJ.jM17uWDkwmtlssASXcthw4MUo2Y9t.ixw63F9";
      };

      boot.extraModprobeConfig = "options hid_apple fnmode=2";

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      environment.systemPackages = with pkgs; [
        geary
        nvme-cli
        smartmontools
      ];

      services.fwupd.enable = true;
    };

    home.extraModules = [ ./_fenris/monitors.nix ];
    home.configuration =
      {
        pkgs,
        ...
      }:
      {
        my.coding-agents.agents = [ "opencode" ];

        programs.ssh.includes = [ "~/.ssh/config.d/*" ];
        programs.ssh.settings = {
          atlas = {
            hostname = "37.120.171.251";
            user = "root";
            identityFile = "~/.ssh/moonz@atlas.bjarneschindler.dev.pub";
            identitiesOnly = true;
          };
        };

        services.lfbw = {
          enable = true;
          settings = {
            background = "file=${./_fenris/webcam-backgrounds/1.mp4}";
            fps = 25;
            threshold = 75;
          };
        };

        home.packages = with pkgs; [
          obsidian
          signal-desktop
          python3
          nodejs
          tigervnc
        ];

        stylix.targets.hyprland.enable = false;
        xdg.configFile."hypr/settings.user.lua".source = ./_fenris/hyprland-user/settings.user.lua;
        xdg.configFile."hypr/autostart.user.lua".source = ./_fenris/hyprland-user/autostart.user.lua;
        xdg.configFile."hypr/binds.user.lua".source = ./_fenris/hyprland-user/binds.user.lua;
        xdg.configFile."hypr/rules.user.lua".source = ./_fenris/hyprland-user/rules.user.lua;
      };
  };
}
