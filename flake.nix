{
  description = "Personal (Server-targeting) NixOS configuration";


  #nixConfig.extra-substituters = [ "https://nix-community.cachix.org" ];
  #nixConfig.extra-trusted-public-keys = [
  #  "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  #];

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable-small";
    srvos.url = "github:nix-community/srvos";
    nixpkgs.follows = "srvos/nixpkgs";
  };

  outputs = { self, nixpkgs, srvos }: (import ./.) // {
    # packages.x86_64-linux.default = ...
  };
}
