{ lib, ... }@args:
let
  enabled = args ? sops;
in
{
  # sops-nix comes from the consumer via specialArgs; without it this is a no-op.
  imports = lib.optional enabled args.sops.nixosModules.sops;

  config = lib.optionalAttrs enabled {
    sops.age.sshKeyPaths = lib.mkDefault [ "/etc/ssh/ssh_host_ed25519_key" ];
  };
}
