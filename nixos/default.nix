{
  features.autologin = ./features/autologin.nix;
  features.no-auth-ssh = ./features/no_auth_ssh.nix;

  roles.router = ./roles/router.nix;

  runtime.hetzner = ./runtime/hetzner.nix;
  runtime.virtual = ./runtime/virtual.nix;

  profile.server = ./profile/server.nix;
  profile.modern = ./profile/modern.nix;
  profile.newby = ./profile/newby.nix;
}
