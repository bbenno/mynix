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
in
{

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
        let
          inherit (lib) optionalAttrs any;
          hasWireguard = any (n: n.netdevConfig.Kind or "" == "wireguard") (
            lib.attrValues config.systemd.network.netdevs
          );
          inherit (config.services)
            alloy
            grafana
            mattermost
            mysql
            n8n
            nginx
            paperless
            postfix
            postgresql
            prometheus
            rustdesk-server
            vaultwarden
            wiki-js
            ;

          inherit (config.virtualisation)
            docker
            podman
            ;
        in
        {
          SSH = "sshd";
          Accounts = "userborn";
          Firewall = firewallServices.${config.networking.firewall.backend};
        }
        // optionalAttrs hasWireguard {
          "WireGuard" = "systemd-networkd";
        }
        // optionalAttrs alloy.enable {
          "Alloy" = "alloy";
        }
        // optionalAttrs docker.enable {
          "Docker" = "docker";
        }
        // optionalAttrs grafana.enable {
          "Grafana" = "grafana";
        }
        // optionalAttrs mattermost.enable {
          "Mattermost" = "mattermost";
        }
        // optionalAttrs mysql.enable {
          "MySQL" = "mysql";
        }
        // optionalAttrs n8n.enable {
          "N8n" = "n8n";
        }
        // optionalAttrs nginx.enable {
          "Nginx" = "nginx";
        }
        // optionalAttrs paperless.enable {
          "Paperless" = "paperless-web";
          "Tika" = "tika";
        }
        // optionalAttrs podman.enable {
          "Podman" = "podman";
        }
        // optionalAttrs postfix.enable {
          "Postfix" = "postfix";
        }
        // optionalAttrs postgresql.enable {
          "PostgreSQL" = "postgresql";
        }
        // optionalAttrs prometheus.exporters.storagebox.enable {
          "Storagebox Exporter" = "prometheus-storagebox-exporter";
        }
        // optionalAttrs rustdesk-server.enable {
          "Rustdesk" = "rustdesk-signal";
        }
        // optionalAttrs vaultwarden.enable {
          "Vaultwarden" = "vaultwarden";
        }
        // optionalAttrs wiki-js.enable {
          "Wiki.js" = "wiki-js";
        }
        // optionalAttrs (builtins.hasAttr "sops" config) {
          "Sops" = "sops-install-secrets";
        };
      uptime.prefix = "Up";
      filesystems = {
        root = "/";
      };
      memory.swap_pos = if lib.length config.swapDevices == 0 then "none" else "below";
      #fail_2_ban.jails = lib.optionals config.services.fail2ban.enable (lib.remove "DEFAULT" (lib.attrNames config.services.fail2ban.jails));
      last_run = { };
      load_avg = {
        format = "Load (1, 5, 15 min.): {one:.02}, {five:.02}, {fifteen:.02}";
      };
    };
  };

  boot.tmp.useTmpfs = lib.mkDefault true;

  # srvos/systemd cap the journal at 10% of the disk (max 4G)
  services.journald.settings.Journal.SystemMaxUse = lib.mkDefault "500M";

  # keep the boot menu short; older generations stay in the store until GC
  boot.loader.grub.configurationLimit = lib.mkDefault 5;
  boot.loader.systemd-boot.configurationLimit = lib.mkDefault 5;
}
