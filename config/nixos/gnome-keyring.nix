{ ... }:
{
  config.my.aspects.gnome-keyring.nixos = { pkgs, ... }: {
    services.gnome.gnome-keyring.enable = true;

    environment.systemPackages = with pkgs; [ seahorse ];
  };
}
