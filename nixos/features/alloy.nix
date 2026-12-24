# Grafana Alloy shipping host metrics and logs to Grafana Cloud.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mynix.alloy;
  dir = ../share/alloy;
  base = pkgs.replaceVars "${dir}/base.alloy" {
    prometheusUrl = cfg.prometheus.url;
    prometheusUser = cfg.prometheus.user;
    lokiUrl = cfg.loki.url;
    lokiUser = cfg.loki.user;
  };
  configFile = pkgs.runCommand "config.alloy" { } ''
    cat ${base} ${lib.concatMapStringsSep " " (s: "${dir}/${s}.alloy") cfg.snippets} > $out
  '';
in
{
  options.mynix.alloy = {
    enable = lib.mkEnableOption "Grafana Alloy pushing to Grafana Cloud";
    environmentFile = lib.mkOption {
      type = lib.types.str;
      example = "/run/secrets/alloy";
      description = "Runtime path of a dotenv file defining `GCLOUD_RW_API_KEY`.";
    };
    snippets = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "linux"
        "linux-logs"
      ];
      description = "Names of the `nixos/share/alloy` snippets appended to the base config.";
    };
    prometheus = {
      url = lib.mkOption {
        type = lib.types.str;
        description = "Remote-write endpoint.";
      };
      user = lib.mkOption {
        type = lib.types.str;
        description = "Basic-auth user (stack ID).";
      };
    };
    loki = {
      url = lib.mkOption {
        type = lib.types.str;
        description = "Loki push endpoint.";
      };
      user = lib.mkOption {
        type = lib.types.str;
        description = "Basic-auth user (stack ID).";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.alloy = {
      enable = true;
      configPath = configFile;
    };
    systemd.services.alloy.serviceConfig.EnvironmentFile = cfg.environmentFile;
  };
}
