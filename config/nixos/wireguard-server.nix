{ ... }:
{
  config.my.aspects.wireguard-server.nixos =
    {
      config,
      ipv4,
      lib,
      ...
    }:
    let
      cfg = config.my.wireguard.server;

      peers = builtins.fromJSON (builtins.readFile cfg.peersFile);
      usedNames = map (p: p.name) peers;
      usedAddresses = map (p: p.address) peers;

      pskPrefix = "wireguard_psk_";
      pskKey = name: "${pskPrefix}${name}";
      # sops keeps key names in cleartext, so presence is checkable here.
      secretsText = "\n" + builtins.readFile config.sops.defaultSopsFile;
      hasPsk = name: lib.hasInfix "\n${pskKey name}:" secretsText;

      validName = n: builtins.match "[a-z0-9][a-z0-9_-]*" n != null;
      validAddress = a: ipv4.isIpv4 a && ipv4.inSubnet cfg.subnet a && a != cfg.serverAddress;

    in
    {
      options.my.wireguard.server = {
        interface = lib.mkOption {
          type = lib.types.str;
          default = "wg0";
        };
        subnet = lib.mkOption {
          type = lib.types.str;
          default = "10.0.3.0/24";
          description = "Tunnel subnet (IPv4 CIDR).";
        };
        serverAddress = lib.mkOption {
          type = lib.types.str;
          default = "10.0.3.1";
          description = "The server's own tunnel address.";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 51820;
        };
        peersFile = lib.mkOption {
          type = lib.types.path;
          description = "JSON registry of peers.";
        };
      };

      config = {
        assertions = [
          {
            assertion = ipv4.isIpv4 cfg.serverAddress && ipv4.inSubnet cfg.subnet cfg.serverAddress;
            message = "wireguard-server: serverAddress ${cfg.serverAddress} is not inside ${cfg.subnet}.";
          }
          {
            assertion = lib.length usedNames == lib.length (lib.unique usedNames);
            message = "wireguard-server: peer names must be unique.";
          }
          {
            assertion = lib.length usedAddresses == lib.length (lib.unique usedAddresses);
            message = "wireguard-server: peer addresses must be unique.";
          }
        ]
        ++ map (p: {
          assertion = validName p.name && validAddress p.address && hasPsk p.name;
          message = "wireguard-server: peer `${p.name}` needs a name of a-z, 0-9, _ and -, an address inside ${cfg.subnet} (not ${cfg.serverAddress}), and a `${pskKey p.name}` key in sops.";
        }) peers;

        networking.wireguard = {
          enable = true;
          interfaces.${cfg.interface} = {
            ips = [ "${cfg.serverAddress}/${toString (ipv4.prefixOf cfg.subnet)}" ];
            listenPort = cfg.port;
            privateKeyFile = config.sops.secrets.wireguard_private_key.path;
            peers = map (p: {
              inherit (p) publicKey;
              presharedKeyFile = config.sops.secrets.${pskKey p.name}.path;
              allowedIPs = [ "${p.address}/32" ] ++ (p.lan or [ ]);
            }) peers;
          };
        };

        # Port is open on the WAN; the interface is trusted so clients reach local services.
        networking.firewall = {
          allowedUDPPorts = [ cfg.port ];
          trustedInterfaces = [ cfg.interface ];
          extraForwardRules = ''
            iifname "${cfg.interface}" oifname "${cfg.interface}" accept
          '';
        };

        sops.secrets = {
          wireguard_private_key = { };
        }
        // lib.listToAttrs (map (p: lib.nameValuePair (pskKey p.name) { }) peers);
      };
    };
}
