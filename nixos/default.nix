{ inputs, ... }:
let
  inherit (inputs) srvos;
in
rec {
  feature.audited = ./features/audited.nix;
  feature.auto-gc = ./features/auto-gc.nix;
  feature.auto-optimise = ./features/auto-optimise.nix;
  feature.auto-upgrade = ./features/auto-upgrade.nix;
  feature.autologin = ./features/autologin.nix;
  feature.networkmanager-wireguard = ./features/networkmanager-wireguard.nix;
  feature.alloy = ./features/alloy.nix;
  feature.user-files = ./features/user-files.nix;
  feature.yubikey-login = ./features/yubikey-login.nix;
  feature.office-fonts = ./features/office-fonts.nix;
  feature.always-on = ./features/always-on.nix;
  feature.wake-on-lan = ./features/wake-on-lan.nix;
  feature.borg-home = ./features/borg-home.nix;
  feature.borg-storagebox = ./features/borg-storagebox.nix;
  feature.sops = ./features/sops.nix;
  feature.no-auth-ssh = ./features/no-auth-ssh.nix;
  feature.nginx-hardening = ./features/nginx-hardening.nix;
  feature.php-mail = ./features/php-mail.nix;
  feature.plymouth-boot = ./features/plymouth-boot.nix;
  feature.cloud-init = {
    imports = [
      srvos.nixosModules.mixins-cloud-init
      ./features/cloud-init.nix
    ];
  };
  feature.systemd-boot = srvos.nixosModules.mixins-systemd-boot;

  installation = ./install/configuration.nix;
  install.disko-gpt = {
    imports = [
      installation
      ./install/disko-config.nix
    ];
  };
  install.hetzner-cloud = {
    imports = [
      installation
      ./install/hetzner-cloud.nix
      ./install/bios-only.nix
    ];
  };
  install.disko-gpt-limine = {
    imports = [
      install.disko-gpt
      ./install/limine.nix
    ];
  };
  install.hetzner-cloud-limine = {
    imports = [
      install.hetzner-cloud
      ./install/hetzner-cloud-esp.nix
      ./install/limine.nix
    ];
  };

  role.router = ./roles/router.nix;
  role.server = {
    imports = [
      srvos.nixosModules.server
      profile.cli
      feature.auto-gc
      feature.auto-optimise
      ./roles/server.nix
    ];
  };

  runtime.hetzner = {
    imports = [
      srvos.nixosModules.hardware-hetzner-cloud
      ./features/cloud-init.nix
      runtime.virtual
      ./runtimes/hetzner.nix
    ];
  };
  runtime.virtual = {
    imports = [
      feature.autologin
      ./runtimes/virtual.nix
    ];
  };
  runtime.proxmox-ct = {
    imports = [
      runtime.virtual
      ./runtimes/proxmox-ct.nix
    ];
  };
  runtime.proxmox-vm = {
    imports = [
      runtime.virtual
      ./runtimes/proxmox-vm.nix
    ];
  };

  profile.cli = ./profiles/cli.nix;
  profile.german = ./profiles/german.nix;
  profile.modern = {
    imports = [
      # Upstream broken??
      #srvos.nixosModules.mixins-mdns
      srvos.nixosModules.mixins-nix-experimental
      ./profiles/modern.nix
    ];
  };
  profile.newbie = {
    imports = [
      feature.auto-gc
      feature.auto-upgrade
      ./profiles/newbie.nix
    ];
  };
}
