# Borg jobs to a Hetzner Storage Box with a pinned host key and a weekly
# `borg check --verify-data` per repository.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mynix.borg-storagebox;
  host = "${cfg.account}.your-storagebox.de";
  borgEnv = {
    BORG_RSH = "ssh -i ${cfg.sshKeyFile}";
    BORG_PASSCOMMAND = "cat ${cfg.passphraseFile}";
  };
  mkJob =
    name: job:
    {
      doInit = true;
      inherit (cfg) archiveBaseName;
      encryption = {
        mode = "repokey-blake2";
        passCommand = borgEnv.BORG_PASSCOMMAND;
      };
      environment = { inherit (borgEnv) BORG_RSH; };
      extraArgs = [ "--remote-path=${cfg.remotePath}" ];
      extraCreateArgs = [ "--exclude-caches" ];
      compression = "auto,zstd";
      persistentTimer = true;
      prune.keep = {
        daily = 7;
        weekly = 4;
        monthly = 6;
      };
      repo = "ssh://${cfg.account}@${host}:23/./${name}";
    }
    // job;
  repoCheck = name: {
    description = "Verify BorgBackup repository ${name}";
    startAt = "Sun *-*-* 05:00:00";
    environment = borgEnv // {
      BORG_REPO = config.services.borgbackup.jobs.${name}.repo;
      BORG_REMOTE_PATH = cfg.remotePath;
    };
    serviceConfig = {
      Type = "oneshot";
      CPUSchedulingPolicy = "idle";
      IOSchedulingClass = "idle";
      ExecStart = "${lib.getExe pkgs.borgbackup} check --verify-data";
    };
  };
in
{
  options.mynix.borg-storagebox = {
    account = lib.mkOption {
      type = lib.types.str;
      example = "u123456-sub1";
      description = "Storage Box (sub)account user name.";
    };
    archiveBaseName = lib.mkOption {
      type = lib.types.str;
      default = config.networking.hostName;
      defaultText = lib.literalExpression "config.networking.hostName";
      description = "Archive name prefix; must not be empty.";
    };
    passphraseFile = lib.mkOption {
      type = lib.types.str;
      example = "/run/secrets/borg-passphrase";
      description = "Runtime path of the repository passphrase.";
    };
    sshKeyFile = lib.mkOption {
      type = lib.types.str;
      example = "/run/secrets/borg-ssh-key";
      description = "Runtime path of the private SSH key registered on the Storage Box.";
    };
    remotePath = lib.mkOption {
      type = lib.types.str;
      default = "borg-1.4";
      description = "borg executable on the Storage Box.";
    };
    jobs = lib.mkOption {
      type = lib.types.attrsOf lib.types.attrs;
      default = { };
      description = "`services.borgbackup.jobs` attributes by repository name; at least `paths`.";
    };
  };

  config = lib.mkIf (cfg.jobs != { }) {
    programs.ssh.knownHosts.storagebox = {
      hostNames = [ "[${host}]:23" ];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIICf9svRenC/PLKIL9nk6K/pxQgoiFC41wTNvoIncOxs";
    };

    services.borgbackup.jobs = lib.mapAttrs mkJob cfg.jobs;

    systemd.services = lib.mapAttrs' (
      name: _: lib.nameValuePair "borgbackup-check-${name}" (repoCheck name)
    ) cfg.jobs;

    systemd.timers = lib.mapAttrs' (
      name: _: lib.nameValuePair "borgbackup-check-${name}" { timerConfig.Persistent = true; }
    ) cfg.jobs;
  };
}
