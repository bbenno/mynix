# Install

Disk layout and bootloader for installing a host, for example with `nixos-anywhere`.
These modules need disko in `specialArgs`, see [optional inputs](index.md#optional-inputs).

## `install.disko-gpt`

GRUB with EFI (installed as removable), SSH enabled, and the disko GPT layout.

## `install.hetzner-cloud`

Single-disk disko layout for a Hetzner Cloud vServer (`/dev/sda`: BIOS boot partition plus ext4 root) and BIOS-only GRUB.
