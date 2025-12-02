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
      service_status = {
        SSH = "sshd";
        Accounts = "userborn";
        Firewall = firewallServices.${config.networking.firewall.backend};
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
