{ ... }:
{
  config.my.features.nixos.virtualisation =
    {
      pkgs,
      hostUser,
      ...
    }:
    {
      virtualisation.libvirtd = {
        enable = true;

        qemu = {
          package = pkgs.qemu_kvm;
          runAsRoot = true;
          swtpm.enable = true;
        };
      };

      virtualisation.spiceUSBRedirection.enable = true;

      # Windows Secure Boot: OVMF with Microsoft keys enrolled, exposed at a
      # store-independent path for the libvirt domain XML.
      systemd.tmpfiles.rules = [
        "d /var/lib/libvirt/ovmf 0755 root root -"
        "L+ /var/lib/libvirt/ovmf/OVMF_CODE.ms.fd - - - - ${pkgs.OVMFFull.fd}/FV/OVMF_CODE.ms.fd"
        "L+ /var/lib/libvirt/ovmf/OVMF_VARS.ms.fd - - - - ${pkgs.OVMFFull.fd}/FV/OVMF_VARS.ms.fd"
      ];

      users.groups.libvirtd.members = [ hostUser ];
      users.groups.kvm.members = [ hostUser ];

      environment.systemPackages = with pkgs; [
        gnome-boxes
        virt-manager
        swtpm
        tpm2-tools
        dnsmasq
        phodav
      ];
    };
}
