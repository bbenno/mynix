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
    no-auth-ssh.acknowledge = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Must be set to true: confirms that anyone who can reach SSH gets in
        without credentials. Only for throwaway installers or isolated networks.
      '';
    };
    sshUser = lib.mkOption {
      type = lib.types.str;
      default = "root";
      description = "User whose password is emptied and who may log in over SSH without one.";
    };
  };

  config = {
    assertions = [
      {
        assertion = config.mynix.no-auth-ssh.acknowledge;
        message = "feature.no-auth-ssh disables SSH authentication for '${user}'. Set mynix.no-auth-ssh.acknowledge = true to accept this.";
      }
    ];
    warnings = [ "SSH login without credentials is enabled for '${user}'." ];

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
