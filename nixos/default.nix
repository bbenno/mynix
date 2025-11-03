{
  feature.audited = ./features/audited.nix;
  feature.auto-gc = ./features/auto-gc.nix;
  feature.auto-optimise = ./features/auto-optimise.nix;
  feature.auto-upgrade = ./features/auto-upgrade.nix;
  feature.autologin = ./features/autologin.nix;
  feature.no-auth-ssh = ./features/no_auth_ssh.nix;

  role.router = ./roles/router.nix;
  role.server = ./roles/server.nix;

  runtime.hetzner = ./runtimes/hetzner.nix;
  runtime.virtual = ./runtimes/virtual.nix;
  runtime.proxmox-ct = ./runtimes/proxmox-ct.nix;

  profile.cli = ./profiles/cli.nix;
  profile.german = ./profiles/german.nix;
  profile.modern = ./profiles/modern.nix;
  profile.newby = ./profiles/newby.nix;
}
