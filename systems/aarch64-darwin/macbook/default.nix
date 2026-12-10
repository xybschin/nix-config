{
  pkgs,
  ...
}:

{
  snowfallorg.users.bjarne = {
    home.enable = true;
  };

  users.users.bjarne = {
    shell = pkgs.zsh;
  };

  homebrew.casks = [
    "zen-browser"
  ];
}
