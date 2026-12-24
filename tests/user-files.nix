{
  name = "user-files";

  nodes.machine =
    { pkgs, ... }:
    {
      imports = [ ../nixos/features/user-files.nix ];
      mynix.userFiles.".config/demo/demo.conf" = pkgs.writeText "demo.conf" "demo\n";
      users.users.alice = {
        isNormalUser = true;
        linger = true; # starts the user manager without a login
      };
      environment.etc."owner-less.conf".text = ''
        C /home/alice/owner-less 0600 - - - ${pkgs.writeText "source" "x\n"}
      '';
    };

  testScript = ''
    machine.wait_for_unit("user@1000.service")
    as_alice = "runuser -u alice -- env XDG_RUNTIME_DIR=/run/user/1000 "

    with subtest("copied at login, owned by the user"):
        machine.wait_until_succeeds("test -f /home/alice/.config/demo/demo.conf")
        machine.succeed("test \"$(stat -c '%U %G %a' /home/alice/.config/demo/demo.conf)\" = 'alice users 600'")
        machine.succeed(as_alice + "systemctl --user is-active systemd-tmpfiles-setup.service")

    with subtest("a first run succeeds"):
        machine.succeed("rm /home/alice/.config/demo/demo.conf")
        machine.succeed(as_alice + "systemd-tmpfiles --user --create /etc/profiles/per-user/alice/etc/xdg/user-tmpfiles.d/mynix-files.conf")

    with subtest("without an owner the copy fails"):
        machine.fail(as_alice + "systemd-tmpfiles --user --create /etc/owner-less.conf")

    with subtest("no files for system users"):
        machine.fail("test -e /etc/profiles/per-user/root/etc/xdg/user-tmpfiles.d/mynix-files.conf")
  '';
}
