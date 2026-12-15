{ ... }:
{
  config.my.aspects."1password".homeManager =
    {
      config,
      pkgs,
      lib,
      isWsl ? false,
      ...
    }:
    let
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
      isNative = !isWsl && !isDarwin;

      onePassPath =
        if isWsl then
          "${config.home.homeDirectory}/.ssh/ssh-agent.sock"
        else if isDarwin then
          "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
        else
          "${config.home.homeDirectory}/.1password/agent.sock";

      # HM renders values verbatim; the macOS path has a space, so it needs its own quotes.
      identityAgent = if isDarwin then ''"${onePassPath}"'' else onePassPath;

      wslBridgeScript = pkgs.writeShellScript "1password-ssh-bridge" ''
        export SSH_AUTH_SOCK=$HOME/.ssh/ssh-agent.sock

        SSH_AGENT_WORKING=$(ssh-add -l >/dev/null 2>&1; echo $?)
        if [[ $SSH_AGENT_WORKING != "0" ]]; then
            kill $(ps -auxww | grep "[n]piperelay.exe -ei -s //./pipe/openssh-ssh-agent" | awk '{print $2}') >/dev/null 2>&1
        fi

        ALREADY_RUNNING=$(ps -auxww | grep -q "[n]piperelay.exe -ei -s //./pipe/openssh-ssh-agent"; echo $?)
        if [[ $ALREADY_RUNNING != "0" ]]; then

            if [[ -S $SSH_AUTH_SOCK ]]; then
                rm $SSH_AUTH_SOCK >/dev/null 2>&1
            fi
            # setsid so the bridge outlives the shell
            (setsid socat UNIX-LISTEN:$SSH_AUTH_SOCK,fork EXEC:"npiperelay.exe -ei -s //./pipe/openssh-ssh-agent",nofork &) >/dev/null 2>&1
        fi
      '';
    in
    {
      home.packages = lib.optionals isWsl [ pkgs.socat ];

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        includes = lib.optionals isWsl [ "~/.ssh/config.d/*" ];
        settings."*" = {
          inherit identityAgent;
        };
      };

      # Launchers may export an SSH_AUTH_SOCK for an empty agent, which ssh prefers over ssh_config.
      home.sessionVariables = lib.optionalAttrs (!isWsl) {
        SSH_AUTH_SOCK = onePassPath;
      };

      systemd.user.services."1password" = lib.optionalAttrs isNative {
        Unit = {
          Description = "1Password desktop app";
          After = "graphical-session.target";
          PartOf = "graphical-session.target";
        };
        Install = {
          WantedBy = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs._1password-gui}/bin/1password --silent";
          Restart = "on-failure";
          RestartSec = 3;
        };
      };

      programs.zsh.initContent = lib.optionalString isWsl ''
        source ${wslBridgeScript}
      '';
    };

  config.my.aspects."1password-gui".nixos = { hostUser, ... }: {
    programs._1password.enable = true;
    programs._1password-gui = {
      enable = true;
      polkitPolicyOwners = [ hostUser ];
    };

    environment.etc = {
      "1password/custom_allowed_browsers" = {
        text = ''
          brave
        '';
        mode = "0755";
      };
    };
  };
}
