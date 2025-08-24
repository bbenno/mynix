{
  config,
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
        Firewall = if config.networking.nftables.enable then "nftables" else "firewall";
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

  boot.tmp.useTmpfs = true;
}
