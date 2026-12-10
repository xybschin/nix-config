{ ... }:
{
  config.my.features.home."1password" =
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

      # home-manager renders directive values verbatim, so the macOS socket path
      # (which contains "Group Containers") must carry its own quotes to survive
      # ssh_config's whitespace splitting.
      identityAgent = if isDarwin then ''"${onePassPath}"'' else onePassPath;

      # Sourced in every interactive shell. Checks if the bridge is healthy via
      # ssh-add, restarts socat if broken. Uses setsid so it outlives the shell.
      # Only used on WSL.
      wslBridgeScript = pkgs.writeShellScript "1password-ssh-bridge" ''
        # Code extracted from https://stuartleeks.com/posts/wsl-ssh-key-forward-to-windows/

        # Configure ssh forwarding
        export SSH_AUTH_SOCK=$HOME/.ssh/ssh-agent.sock

        # need `ps -ww` to get non-truncated command for matching
        # use square brackets to generate a regex match for the process we want but that doesn't match the grep command running it!

        SSH_AGENT_WORKING=$(ssh-add -l >/dev/null 2>&1; echo $?)
        if [[ $SSH_AGENT_WORKING != "0" ]]; then
            kill $(ps -auxww | grep "[n]piperelay.exe -ei -s //./pipe/openssh-ssh-agent" | awk '{print $2}') >/dev/null 2>&1
        fi

        ALREADY_RUNNING=$(ps -auxww | grep -q "[n]piperelay.exe -ei -s //./pipe/openssh-ssh-agent"; echo $?)
        if [[ $ALREADY_RUNNING != "0" ]]; then

            if [[ -S $SSH_AUTH_SOCK ]]; then
                # not expecting the socket to exist as the forwarding command isn't running (http://www.tldp.org/LDP/abs/html/fto.html)
                rm $SSH_AUTH_SOCK >/dev/null 2>&1
            fi
            # setsid to force new session to keep running
            # set socat to listen on $SSH_AUTH_SOCK and forward to npiperelay which then forwards to openssh-ssh-agent on windows
            (setsid socat UNIX-LISTEN:$SSH_AUTH_SOCK,fork EXEC:"npiperelay.exe -ei -s //./pipe/openssh-ssh-agent",nofork &) >/dev/null 2>&1
        fi
      '';
    in
    {
      home.packages = lib.optionals isWsl [ pkgs.socat ];

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        # WSL instances are throwaway/per-machine: let them add hand-written
        # hosts in ~/.ssh/config.d/ without touching the Nix-managed config.
        includes = lib.optionals isWsl [ "~/.ssh/config.d/*" ];
        settings."*" = {
          inherit identityAgent;
        };
      };

      # Terminals (Rex) and other launchers may export an SSH_AUTH_SOCK that
      # points at an empty agent; ssh and ssh-add prefer it over ssh_config, so
      # point every shell that is not WSL (which bridges via its own socket) at
      # 1Password. WSL sets SSH_AUTH_SOCK in the bridge script instead.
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
}
