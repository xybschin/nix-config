{ ... }:
{
  # Reached by WireGuard clients routing to the container IP; nothing is published to the host.
  config.my.aspects.pihole.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      traefikIp = config.my.infra.services.traefik.ip;
      seedHosts = ''[ "${traefikIp} pihole.bjarneschindler.dev", "${traefikIp} traefik.bjarneschindler.dev" ]'';
      seedMarker = "/var/lib/pihole/.dns-hosts-seeded";
    in
    {
      virtualisation.oci-containers.containers.pihole = {
        image = "docker.io/pihole/pihole:latest";
        labels."io.containers.autoupdate" = "registry";
        capabilities = {
          NET_ADMIN = true;
          SYS_TIME = true;
          SYS_NICE = true;
        };
        volumes = [ "/var/lib/pihole:/etc/pihole" ];
        environment = {
          TZ = "Europe/Berlin";
          FTLCONF_dns_listeningMode = "ALL";
          # IPv4 only: the infra network has no IPv6 (v6 upstream fails "Network unreachable").
          FTLCONF_dns_upstreams = "9.9.9.9;149.112.112.112";
          FTLCONF_webserver_port = "8080";
          # No FTLCONF_dns_hosts: FTLCONF_* vars make the setting read-only in the web UI.
        };
        # FTLCONF_* env overrides pihole.toml; password stays out of the nix store.
        environmentFiles = [ config.sops.templates."pihole.env".path ];
        extraOptions = [ "--pids-limit=512" ];
      };

      # Seed baseline records once (marker-guarded so UI edits survive); failure is non-fatal.
      systemd.services.podman-pihole.preStart = lib.mkAfter ''
        if [ ! -e ${seedMarker} ]; then
          if ${pkgs.podman}/bin/podman run --rm --network=none \
              --volume /var/lib/pihole:/etc/pihole \
              --entrypoint pihole-FTL \
              ${config.virtualisation.oci-containers.containers.pihole.image} \
              --config dns.hosts '${seedHosts}'; then
            touch ${seedMarker}
          else
            echo "pihole: seeding dns.hosts failed, continuing without" >&2
          fi
        fi
      '';

      sops.secrets.pihole_webserver_password = { };
      sops.templates."pihole.env".content = ''
        FTLCONF_webserver_api_password=${config.sops.placeholder.pihole_webserver_password}
      '';

      systemd.tmpfiles.rules = [ "d /var/lib/pihole 0755 root root -" ];

      my.infra.services.pihole = {
        ip = "10.0.2.2";
        vpnPorts = [
          {
            proto = "udp";
            port = 53;
          }
          {
            proto = "tcp";
            port = 53;
          }
        ];
      };
    };
}
