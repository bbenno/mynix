{
  features.audited = ./features/audited.nix;
  features.auto-gc = ./features/auto-gc.nix;
  features.auto-optimise = ./features/auto-optimise.nix;
  features.auto-upgrade = ./features/auto-upgrade.nix;
  features.autologin = ./features/autologin.nix;
  features.no-auth-ssh = ./features/no_auth_ssh.nix;

  roles.router = ./roles/router.nix;
  roles.server = ./roles/server.nix;

  runtime.hetzner = ./runtime/hetzner.nix;
  runtime.virtual = ./runtime/virtual.nix;

  profile.cli = ./profile/cli.nix;
  profile.german = ./profile/german.nix;
  profile.modern = ./profile/modern.nix;
  profile.newby = ./profile/newby.nix;
}
