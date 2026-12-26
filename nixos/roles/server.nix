{
  config,
  lib,
  pkgs,
  ...
}:
let
  firewallServices = {
    nftables = "nftables";
    iptables = "firewall";
    firewalld = "firewalld";
  };

  # Services shown in the MOTD: label, systemd unit, shown when enabled.
  svc = label: unit: enable: { inherit label unit enable; };

  detected =
    let
      inherit (config.services)
        alloy
        caddy
        fail2ban
        discourse
        grafana
        mattermost
        meilisearch
        mysql
        n8n
        nginx
        paperless
        postfix
        postgresql
        prometheus
        redis
        rustdesk-server
        stalwart
        tailscale
        vaultwarden
        wiki-js
        ;
      inherit (config.virtualisation) docker podman;
      hasWireguard = lib.any (n: n.netdevConfig.Kind or "" == "wireguard") (
        lib.attrValues config.systemd.network.netdevs
      );
    in
    [
      (svc "SSH" "sshd" true)
      (svc "Accounts" "userborn" true)
      (svc "Firewall" firewallServices.${config.networking.firewall.backend} true)
      (svc "WireGuard" "systemd-networkd" hasWireguard)
      (svc "Alloy" "alloy" alloy.enable)
      (svc "Caddy" "caddy" caddy.enable)
      (svc "Docker" "docker" docker.enable)
      (svc "Fail2ban" "fail2ban" fail2ban.enable)
      (svc "Discourse" "discourse" discourse.enable)
      (svc "Grafana" "grafana" grafana.enable)
      (svc "Mattermost" "mattermost" mattermost.enable)
      (svc "Meilisearch" "meilisearch" meilisearch.enable)
      (svc "MySQL" "mysql" mysql.enable)
      (svc "N8n" "n8n" n8n.enable)
      (svc "Nginx" "nginx" nginx.enable)
      (svc "Paperless" "paperless-web" paperless.enable)
      (svc "Tika" "tika" paperless.enable)
      (svc "Podman" "podman" podman.enable)
      (svc "Prometheus" "prometheus" prometheus.enable)
      (svc "Postfix" "postfix" postfix.enable)
      (svc "PostgreSQL" "postgresql" postgresql.enable)
      (svc "Storagebox Exporter" "prometheus-storagebox-exporter" prometheus.exporters.storagebox.enable)
      (svc "Rustdesk" "rustdesk-signal" rustdesk-server.enable)
      (svc "Stalwart" "stalwart" stalwart.enable)
      (svc "Tailscale" "tailscaled" tailscale.enable)
      (svc "Vaultwarden" "vaultwarden" vaultwarden.enable)
      (svc "Wiki.js" "wiki-js" wiki-js.enable)
      (svc "Sops" "sops-install-secrets" (builtins.hasAttr "sops" config))
    ]
    ++ lib.mapAttrsToList (
      name: _: svc "PHP-FPM ${name}" "phpfpm-${name}" true
    ) config.services.phpfpm.pools
    ++ lib.mapAttrsToList (
      name: s: svc "Redis ${name}" (if name == "" then "redis" else "redis-${name}") s.enable
    ) config.services.redis.servers
    ++ lib.optionals (!config.networking.wireguard.useNetworkd) (
      lib.mapAttrsToList (
        name: _: svc "WireGuard ${name}" "wireguard-${name}" true
      ) config.networking.wireguard.interfaces
    );
in
{
  options.mynix.motd.services = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    example = {
      "My App" = "myapp";
    };
    description = "Additional MOTD service status entries, label to systemd unit.";
  };

  config = {

    programs.htop.enable = true;

    programs.mosh.enable = true;

    programs.rust-motd = {
      enable = true;
      settings = {
        banner = {
          color = lib.mkDefault "light_red";
          command = "${lib.getExe pkgs.hostname} | ${lib.getExe pkgs.figlet} -f slant";
        };
        service_status =
          lib.listToAttrs (map (s: lib.nameValuePair s.label s.unit) (lib.filter (s: s.enable) detected))
          // config.mynix.motd.services;
        uptime.prefix = "Up";
        filesystems = {
          root = "/";
        };
        memory.swap_pos = if lib.length config.swapDevices == 0 then "none" else "below";
        last_run = { };
        load_avg = {
          format = "Load (1, 5, 15 min.): {one:.02}, {five:.02}, {fifteen:.02}";
        };
      };
    };

    # keep the database from being the OOM killer's first pick
    systemd.services.mysql.serviceConfig.OOMScoreAdjust = lib.mkIf config.services.mysql.enable (
      lib.mkDefault (-500)
    );

    boot.tmp.useTmpfs = lib.mkDefault true;

    # srvos/systemd cap the journal at 10% of the disk (max 4G)
    services.journald.settings.Journal.SystemMaxUse = lib.mkDefault "500M";

    # keep the boot menu short; older generations stay in the store until GC
    boot.loader.grub.configurationLimit = lib.mkDefault 5;
    boot.loader.limine.maxGenerations = lib.mkDefault 5;
    boot.loader.systemd-boot.configurationLimit = lib.mkDefault 5;
  };
}
