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
  imports = [
    ../profiles/cli.nix
    ../features/auto-gc.nix
    ../features/auto-optimise.nix
  ];

  environment.systemPackages = [
    pkgs.rsync
  ];

  programs.htop.enable = true;
  programs.mosh.enable = true;
  programs.rust-motd = {
    enable = true;
    settings = {
      banner = {
        color = "light_red";
        command = "${lib.getExe pkgs.hostname} | ${lib.getExe pkgs.figlet} -f slant";
      };
      service_status =
        let
          inherit (lib) optionalAttrs;
          inherit (config.services)
            alloy
            grafana
            mattermost
            n8n
            nginx
            paperless
            postgresql
            prometheus
            rustdesk-server
            vaultwarden
            wiki-js
            ;
        in
        {
          SSH = "sshd";
          Accounts = "userborn";
          Firewall = firewallServices.${config.networking.firewall.backend};
        }
        // optionalAttrs alloy.enable {
          "Alloy" = "alloy";
        }
        // optionalAttrs nginx.enable {
          "Nginx" = "nginx";
        }
        // optionalAttrs grafana.enable {
          "Grafana" = "grafana";
        }
        // optionalAttrs mattermost.enable {
          "Mattermost" = "mattermost";
        }
        // optionalAttrs n8n.enable {
          "N8n" = "n8n";
        }
        // optionalAttrs paperless.enable {
          "Paperless" = "paperless-web";
          "Tika" = "tika";
        }
        // optionalAttrs paperless.enable {
          "PostgreSQL" = "postgresql";
        }
        // optionalAttrs rustdesk-server.enable {
          "Rustdesk" = "rustdesk-signal";
        }
        // optionalAttrs prometheus.exporters.storagebox.enable {
          "Storagebox Exporter" = "prometheus-storagebox-exporter";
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
}
