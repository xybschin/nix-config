{ ... }:
{
  # BlueZ L2CAP needs CAP_NET_ADMIN (setcap wrapper) or AirPods control silently fails.
  config.my.aspects.librepods.nixos = { hostUser, ... }: {
    programs.librepods.enable = true;

    users.groups.librepods.members = [ hostUser ];
  };
}
