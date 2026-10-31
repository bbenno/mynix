{
  description = "Personal (Server-targeting) NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/?ref=nixos-25.11";
    srvos = {
      url = "github:nix-community/srvos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in
    (import ./. { inherit inputs; })
    // {
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
