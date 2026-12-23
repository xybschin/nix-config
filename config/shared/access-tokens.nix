{ ... }:
{
  config.my.aspects.access-tokens.nixos =
    {
      config,
      inputs,
      lib,
      ...
    }:
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        defaultSopsFile = lib.mkDefault ../../secrets/secrets.yaml;
        age.keyFile = lib.mkDefault "/var/lib/sops-nix/key.txt";
        secrets.github_access_token = { };
        templates."nix-github-access-tokens.conf".content = ''
          access-tokens = github.com=${config.sops.placeholder.github_access_token}
        '';
      };

      nix.extraOptions = ''
        !include ${config.sops.templates."nix-github-access-tokens.conf".path}
      '';
    };
}
