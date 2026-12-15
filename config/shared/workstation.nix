{ ... }:
{
  # Class-agnostic: `desktop` includes this, not the other way round.
  config.my.aspects =
    { aspects, ... }:
    {
      workstation.includes = with aspects; [
        dev
        git-identity
        rex
      ];
    };
}
