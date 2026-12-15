{ ... }:
{
  config.my.aspects.usb-auto-mount.nixos = { pkgs, ... }: {
    services.udisks2.enable = true;
    services.gvfs.enable = true;

    environment.systemPackages = with pkgs; [
      ntfs3g
    ];
  };
}
