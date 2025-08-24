{
  lib,
  pkgs,
  srvos,
  ...
}:
{
  imports = [
    srvos.nixosModules.server
    ../profiles/cli.nix
    ../features/auto-gc.nix
    ../features/auto-optimise.nix
    ../features/auto-upgrade.nix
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
      service_status = {
        SSH = "sshd";
      };
      uptime.prefix = "Up";
      filesystems = {
        root = "/";
      };
      memory.swap_pos = "below";
      last_run = { };
    };
  };

  boot.tmp.useTmpfs = true;
}
