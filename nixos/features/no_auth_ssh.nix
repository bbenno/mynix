{
  config,
  lib,
  ...
}:
let
  user = config.mynix.sshUser;
in
{
  options.mynix = {
    sshUser = lib.mkOption {
      type = lib.types.str;
      default = "root";
    };
  };

  config = {
    services.openssh = {
      enable = true;
      settings = {
        PermitEmptyPasswords = "yes";
        PasswordAuthentication = true;
      }
      // lib.optionalAttrs (user == "root") {
        PermitRootLogin = lib.mkForce "yes";
      };
    };

    users.users.${user}.hashedPassword = "";
    security.pam.services.sshd.allowNullPassword = true;
    security.pam.services.ssh.allowNullPassword = true;
  };
}
