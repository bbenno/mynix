# PHP mail() via msmtp to a loopback-only postfix. The setgid postdrop wrapper
# hangs under the NoNewPrivileges hardening of phpfpm units.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mynix.php-mail;
in
{
  options.mynix.php-mail = {
    enable = lib.mkEnableOption "outbound-only local postfix and msmtp as PHP sendmail_path";
    pools = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "www" ];
      description = "`services.phpfpm.pools` that send mail through msmtp.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.postfix = {
      enable = true;
      settings.main = {
        inet_interfaces = lib.mkDefault "loopback-only";
        mydestination = lib.mkDefault "";
        disable_vrfy_command = lib.mkDefault true;
      };
    };

    services.phpfpm.pools = lib.genAttrs cfg.pools (_: {
      phpOptions = ''
        sendmail_path = "${lib.getExe pkgs.msmtp} --host=localhost --port=25 --tls=off --timeout=10 --read-envelope-from -t"
      '';
    });
  };
}
