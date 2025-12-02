{ inputs, ... }:
rec {
  modules.nixos = import ./nixos { inherit inputs; };

  nixosModules = modules.nixos;
}
