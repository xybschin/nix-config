{ ... }:
{
  config.my.aspects =
    { aspects, ... }:
    {
      base.includes = with aspects; [
        common
        global
        access-tokens
      ];
    };
}
