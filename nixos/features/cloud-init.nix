# srvos' cloud-init mixin lets cloud-init write /etc/systemd/network/10-cloud-init-*.network.
# These sort before NixOS' own 40-*.network and hide static routes or addresses
# declared in the host config. Hosts with static networking set
# `mynix.cloud-init.network = false`.
{ config, lib, ... }:
{
  options.mynix.cloud-init.network = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Let cloud-init configure the network interfaces (srvos default).";
  };

  # `services.cloud-init.network.enable` only toggles systemd.network; cloud-init itself
  # must be told to skip network rendering.
  config.services.cloud-init = lib.mkIf (!config.mynix.cloud-init.network) {
    network.enable = lib.mkForce false;
    settings.network.config = "disabled";
  };
}
