rec {
  modules.nixos = import ./nixos;

  nixosModules = modules.nixos;
}
