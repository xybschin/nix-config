{ ... }:
{
  config.my.aspects.boot.nixos = { lib, ... }: {
    boot = {
      loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 3;
          consoleMode = "max";
        };
        timeout = lib.mkDefault 15;
      };

      # `plymouth-quit` is wired to multi-user.target: the splash ends before greetd starts, by design.
      # Theme is explicit so it does not depend on firmware BGRT.
      plymouth = {
        enable = true;
        theme = "spinner";
      };
      kernelParams = [ "quiet" ];
    };
  };
}
