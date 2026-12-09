{ ... }:
{
  # The Rex app itself is installed manually; only its configuration is
  # managed here. `force` replaces the plain init.lua that the migration
  # wrote, so the symlink wins on the first switch.
  config.my.features.home.rex = { ... }: {
    xdg.configFile."rex/init.lua" = {
      source = ./_rex/init.lua;
      force = true;
    };
  };
}
