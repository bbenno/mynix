{
  description = "Personal (Server-targeting) NixOS configuration";


  #nixConfig.extra-substituters = [ "https://nix-community.cachix.org" ];
  #nixConfig.extra-trusted-public-keys = [
  #  "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  #];

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/?ref=nixos-25.11";
    srvos = {
      url = "github:nix-community/srvos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, ... }@inputs: (import ./. { inherit inputs; }) // {
    # packages.x86_64-linux.default = ...
  };
}
