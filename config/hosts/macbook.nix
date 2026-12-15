{ config, ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      macbook.includes = with aspects; [
        workstation
        aerospace
      ];
    };

  config.my.hosts.macbook = {
    system = "aarch64-darwin";
    username = "bjarne";
    isWsl = false;
    aspect = config.my.aspects.macbook;

    darwin.configuration = { pkgs, ... }: {
      nix.enable = false;
      system.primaryUser = "bjarne";
      system.stateVersion = 7;

      users.users.bjarne = {
        shell = pkgs.zsh;
        home = "/Users/bjarne";
        createHome = true;
      };

      homebrew.casks = [
        "1password"
        "1password-cli"
        "brave-browser"
      ];
    };

    home.configuration = { pkgs, ... }: {
      my.coding-agents.agents = [ "opencode" ];

      # Hand-written hosts live outside the repo so they change without a rebuild.
      programs.ssh.includes = [ "~/.ssh/config.d/*" ];

      programs.ssh.settings.atlas = {
        hostname = "37.120.171.251";
        user = "root";
        identityFile = "~/.ssh/moonz@atlas.bjarneschindler.dev.pub";
        identitiesOnly = true;
      };

      home.packages = with pkgs; [
        discord
        obsidian
        python3
        nodejs
      ];
    };
  };
}
