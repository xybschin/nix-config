{ ... }:
{
  config.my.aspects.global.homeManager =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.stylix.homeModules.stylix
        ./_global/fzf.nix
        ./_global/zsh.nix
        ./_global/nvim.nix
        ./_global/lazygit.nix
        ./_global/direnv.nix
        ./_global/ranger.nix
      ];

      stylix.base16Scheme = lib.mkDefault ./_stylix/koda-dark.yaml;

      home.packages =
        with pkgs;
        [
          git
          tree
          unzip
          gnumake
          gh
          jq
          htop
          tldr
        ]
        ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.systemctl-tui
        ];

      home.stateVersion = "26.05";
    };
}
