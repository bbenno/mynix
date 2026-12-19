# MyNix

Library of NixOS modules for servers, no hosts.
Opinionated and personal, published as-is: no support, no stability guarantees.
Supported NixOS version: 26.05.

Everything is a NixOS module. The groups below only name the intent; modules import each other, and the module system merges them into one configuration.

![Examples of modules importing modules: role.server imports profile.cli, feature.auto-gc and srvos server; runtime.hetzner imports runtime.virtual, which imports feature.autologin, and the srvos Hetzner hardware module](assets/layers.svg)

## Usage

```nix
{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.zst";
    mynix.url = "github:bbenno/mynix";
    mynix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, mynix, ... }: {
    nixosConfigurations.web = nixpkgs.lib.nixosSystem {
      modules = [
        mynix.nixosModules.role.server
        mynix.nixosModules.runtime.hetzner
        mynix.nixosModules.profile.german
        { mynix.runtime.hetzner.ipv6Address = "2001:db8::1/64"; }
      ];
    };
  };
}
```

Modules are grouped by what they mean for a host:

| Group | Meaning | Page |
| --- | --- | --- |
| `role` | What the machine does; pulls in profiles and features | [Roles](roles.md) |
| `runtime` | Where it runs | [Runtimes](runtimes.md) |
| `profile` | Opinionated defaults for a class of use | [Profiles](profiles.md) |
| `feature` | One self-contained behaviour | [Features](features.md) |
| `install` | Disk layout and bootloader for installation | [Install](install.md) |

All options live under `mynix.*`, see the [option reference](options.md).
Defaults use `lib.mkDefault`, so a host overrides them with a plain assignment.

## Optional inputs

`feature.sops` and `install.*` use sops-nix and disko only if the consumer passes them as `specialArgs`:

```nix
nixpkgs.lib.nixosSystem {
  specialArgs = { inherit (inputs) sops disko; };
  # ...
}
```

mynix itself depends only on nixpkgs and srvos.
