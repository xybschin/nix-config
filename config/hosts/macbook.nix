{ ... }:
{
  config.my.hosts.macbook = {
    system = "aarch64-darwin";
    username = "bjarne";
    isWsl = false;

    darwin.features = [
      "common"
    ];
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

    home.features = [
      "global"
      "git-identity"
      "1password"
      "coding-agents"
      "devenv"
      "workmux"
      "aerospace"
      "rex"
      "rex-rune"
    ];
    home.configuration = { pkgs, ... }: {
      my.coding-agents.agents = [ "opencode" ];

      # Hand-written hosts live in ~/.ssh/config.d/ (outside the repo) so they
      # can change without a rebuild; Nix still owns ~/.ssh/config itself.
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
