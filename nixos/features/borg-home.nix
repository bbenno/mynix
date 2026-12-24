# Daily borg backup of /home, authenticating with the host ssh key.
{ config, lib, ... }:
let
  cfg = config.mynix.borg-home;
in
{
  options.mynix.borg-home = {
    enable = lib.mkEnableOption "daily borg backup of /home";
    repository = lib.mkOption {
      type = lib.types.str;
      example = "ssh://u123456@u123456.your-storagebox.de:23/./host";
      description = "borg repository URL; register the host key's public part on the remote.";
    };
    passwordFile = lib.mkOption {
      type = lib.types.str;
      example = "/run/secrets/borg-password";
      description = "Runtime path of the repository passphrase.";
    };
    remotePath = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "borg-1.4";
      description = "borg executable on the remote, if not `borg`.";
    };
    exclude = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "/home/*/.cache"
        "/home/*/.local/share/Trash"
      ];
      description = "Patterns excluded from the backup.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.borgbackup.jobs.home = {
      paths = [ "/home" ];
      inherit (cfg) exclude;
      repo = cfg.repository;
      encryption = {
        mode = "repokey-blake2";
        passCommand = "cat ${cfg.passwordFile}";
      };
      environment.BORG_RSH = "ssh -i /etc/ssh/ssh_host_ed25519_key -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new";
      extraArgs = lib.optional (cfg.remotePath != null) "--remote-path=${cfg.remotePath}";
      compression = "zstd";
      startAt = lib.mkDefault "02:30";
      persistentTimer = true;
      prune.keep = {
        daily = 7;
        weekly = 4;
        monthly = 6;
      };
    };
  };
}
