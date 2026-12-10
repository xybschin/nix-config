{
  pkgs,
  config,
  lib,
  ...
}:

{
  options.my.mangohud.enable = lib.mkEnableOption "MangoHud performance overlay";

  config = lib.mkIf config.my.mangohud.enable {
    programs.mangohud = {
      enable = true;
      enableSessionWide = true;
      settings = {
        fps = true;
        cpu_stats = true;
        gpu_stats = true;
        ram = true;
        vram = true;
        toggle_hud = "Shift_R+F12";
      };
    };
  };
}
