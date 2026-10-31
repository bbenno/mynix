{
  config,
  lib,
  ...
}:
let
  user = config.mynix.ttyUser;
in
{
  options.mynix = {
    ttyUser = lib.mkOption {
      type = lib.types.str;
      default = "root";
      description = "User logged in automatically on the console.";
    };
  };

  config = {
    services.getty.autologinUser = user;

    services.displayManager.autoLogin.enable = true;
  };
}
