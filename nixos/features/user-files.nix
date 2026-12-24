# Files every normal user gets once and may change afterwards.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  files = config.mynix.userFiles;
  # The owner is explicit: `C` otherwise keeps root's from the store and fails with EPERM.
  copyOnce = user: group: target: source: [
    "d ${dirOf target} 0700 - - -"
    "C ${target} 0600 ${user} ${group} - ${source}"
    "z ${target} 0600 - - -" # the copy keeps the read-only mode of the store file
  ];
in
{
  options.mynix.userFiles = lib.mkOption {
    type = lib.types.attrsOf lib.types.path;
    default = { };
    description = "Sources copied into each normal user's home, keyed by the path relative to it.";
  };

  # Per user, as the rules name their owner. Extending the user type avoids recursing over `users.users`.
  options.users.users = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { name, config, ... }:
        {
          config.packages = lib.mkIf (config.isNormalUser && files != { }) [
            (pkgs.writeTextDir "etc/xdg/user-tmpfiles.d/mynix-files.conf" (
              lib.concatLines (
                lib.unique (
                  lib.concatLists (lib.mapAttrsToList (target: copyOnce name config.group "%h/${target}") files)
                )
              )
            ))
          ];
        }
      )
    );
  };
}
