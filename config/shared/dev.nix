{ ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      dev.includes = with aspects; [
        base
        aspects."1password"
        coding-agents
        devenv
      ];
    };
}
