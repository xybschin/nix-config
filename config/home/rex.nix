{ ... }:
{
  # Rex itself is installed manually. `force` replaces the init.lua the migration wrote.
  config.my.aspects.rex.homeManager = { ... }: {
    xdg.configFile."rex/init.lua" = {
      source = ./_rex/init.lua;
      force = true;
    };
  };
}
