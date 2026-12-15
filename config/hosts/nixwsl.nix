{
  config,
  inputs,
  ...
}:
{
  config.flake-file.inputs = {
    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    vscode-server.url = "github:nix-community/nixos-vscode-server";
  };

  config.my.aspects =
    { aspects, ... }:
    {
      nixwsl.includes = with aspects; [
        dev
        tmux
        dotnet
      ];
    };

  config.my.hosts.nixwsl = {
    system = "x86_64-linux";
    username = "dev";
    isWsl = true;
    aspect = config.my.aspects.nixwsl;

    nixos.extraModules = [
      inputs.nixos-wsl.nixosModules.wsl
      inputs.vscode-server.nixosModules.default
    ];
    nixos.configuration = { pkgs, ... }: {
      networking.hostName = "nixwsl";

      users.users.dev = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "docker"
        ];
        shell = pkgs.zsh;
        hashedPassword = "$y$j9T$NUUdJqm0TLbeSko6tfPww1$RQXYJ.jM17uWDkwmtlssASXcthw4MUo2Y9t.ixw63F9";
        linger = true;
      };

      services.vscode-server.enable = true;

      # Open files/URLs with the Windows default handler via explorer.exe.
      environment.systemPackages = [
        (pkgs.writeShellScriptBin "xdg-open" ''
          t="''${1:-.}"
          case "$t" in
            file://*) t="$(wslpath -aw "''${t#file://}")" ;;
            *://*|mailto:*) ;;
            *) t="$(wslpath -aw "$t")" ;;
          esac
          explorer.exe "$t"
          exit 0
        '')
      ];
      environment.sessionVariables.BROWSER = "xdg-open";

      wsl = {
        enable = true;
        wslConf.automount.root = "/mnt";
        defaultUser = "dev";
        # interop.register stays false: WSL2 already registers WSLInterop itself
        # and makes /proc/sys/fs/binfmt_misc read-only, so re-registering makes
        # systemd-binfmt.service fail on every switch.
      };

      services.logind.enable = true;
      security.sudo.wheelNeedsPassword = false;
      virtualisation.docker = {
        enable = true;
      };
    };

    home.configuration = { lib, pkgs, ... }: {
      stylix = {
        enable = true;
        autoEnable = false;
        targets = {
          fzf.enable = true;
          lazygit.enable = true;
        };
      };

      home.packages = with pkgs; [
        ducker
        htop
        python3
        nodejs
        bun
        (pkgs.writeShellScriptBin "code" "exec code.exe --remote \"wsl+\${WSL_DISTRO_NAME}\" \"$@\"")
      ];

      # mkBefore: keeps this ahead of $HOME/.dotnet/tools regardless of merge order.
      home.sessionPath = lib.mkBefore [ "$HOME/.bun/bin" ];

      home.shellAliases.op = "op.exe";

      home.sessionVariables = {
        NODE_USE_SYSTEM_CA = "1";
      };
    };
  };
}
