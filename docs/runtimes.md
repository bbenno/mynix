# Runtimes

A runtime describes where the machine runs.

## `runtime.virtual`

Base of all virtual runtimes: QEMU guest profile, [`feature.autologin`](features.md#featureautologin) and cloud-init settings that leave users and hostname to the declarative config.

## `runtime.hetzner`

Hetzner Cloud vServer: srvos hardware module, `runtime.virtual`, cloud-init and the Hetzner DNS resolvers.
`mynix.runtime.hetzner.ipv6Address` sets the static IPv6 address and the `fe80::1` gateway, because router advertisements only provide the route.
Private-network NICs stay with cloud-init.

## `runtime.proxmox-ct`

Proxmox LXC container: `runtime.virtual` plus the nixpkgs LXC profile.
Privileged, no sandbox, network and fstrim left to the host, SSH open, cached DNS.

## `runtime.proxmox-vm`

Proxmox VM image: `runtime.virtual` plus the nixpkgs Proxmox image module (4 GiB RAM, OVMF, 20 GiB disk).
