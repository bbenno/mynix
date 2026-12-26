# Features

One self-contained behaviour each. Most are inert until their option is set.

## `feature.alloy`

Grafana Alloy behind `mynix.alloy.enable`: base config with the Grafana Cloud endpoints plus the chosen [snippets](alloy.md).
Prometheus exporters on localhost are scraped via `mynix.alloy.exporters.<name>.{port,interval}`.
The API key comes from `mynix.alloy.environmentFile` at runtime, for example a sops secret path.
Host-specific components go into `mynix.alloy.extraConfig`, appended verbatim.

## `feature.always-on`

Disables suspend, hibernate and hybrid sleep.

## `feature.audited`

auditd with the audit subsystem enabled.

## `feature.auto-gc`

Scheduled garbage collection of generations older than `mynix.gc-retention` (default 14 days), daily at 05:00.

## `feature.auto-optimise`

Weekly Nix store optimisation (Mondays, 01:30).

## `feature.auto-upgrade`

`system.autoUpgrade` Monday to Thursday at 03:00 with a randomised delay.
Reboots only inside 02:00 to 05:00, unless overridden.

## `feature.autologin`

Console and display-manager autologin for `mynix.ttyUser` (default `root`).

## `feature.borg-home`

Daily borg backup of `/home` behind `mynix.borg-home.enable` (02:30, persistent timer, keeps 7 daily, 4 weekly, 6 monthly).
Authenticates with the host's ed25519 key; `repository`, `passwordFile` (runtime path) and optionally `remotePath` and `exclude` are options.

## `feature.borg-storagebox`

Borg jobs to a Hetzner Storage Box, defined in `mynix.borg-storagebox.jobs.<repo>` (any `services.borgbackup.jobs` attributes, at least `paths`).
Pins the Storage Box host key, keeps 7 daily, 4 weekly, 6 monthly and verifies each repository weekly (`borg check --verify-data`, Sunday 05:00).
`account`, `passphraseFile` and `sshKeyFile` (runtime paths) are required.

## `feature.cloud-init`

srvos cloud-init mixin.
Its generated `10-cloud-init-*.network` units sort before NixOS' own and hide static routes or addresses of the host config.
Hosts with static networking set `mynix.cloud-init.network = false`.

## `feature.networkmanager-wireguard`

`mynix.networkmanager-wireguard.profiles.<name>` declares a WireGuard tunnel as NetworkManager profile (never the default route) that connects while one of its `users` is logged in.
Key, preshared key and address come from the dotenv `environmentFile` at runtime as `WG_<NAME>_PRIVATE_KEY`, `_PSK` and `_ADDRESS`.

## `feature.nginx-hardening`

Layer-7 DoS baseline for nginx behind `mynix.nginx.hardening.enable`: rate and connection zones, slowloris timeouts, a bad user-agent map.
Zones are prefixed `mynix_`. Virtual hosts opt in:

```nginx
limit_req zone=mynix_perip burst=40 nodelay;
limit_conn mynix_perip_conn 50;
if ($mynix_bad_ua) { return 444; }
```

## `feature.office-fonts`

Liberation, Carlito and Caladea (metric-compatible with Arial, Times New Roman, Courier New, Calibri, Cambria) and Liberation as default sans, serif and monospace.

## `feature.php-mail`

PHP `mail()` through msmtp to a loopback-only postfix.
Enable with `mynix.php-mail.enable` and list the `services.phpfpm.pools` that should use it in `mynix.php-mail.pools`.

## `feature.plymouth-boot`

Silent boot with a Plymouth splash theme and quiet kernel parameters.

## `feature.sops`

sops-nix with the SSH host key as age identity (`/etc/ssh/ssh_host_ed25519_key`).
Needs `sops` in `specialArgs`, otherwise the module does nothing.

## `feature.no-auth-ssh`

!!! warning
    Anyone who can reach SSH gets in without credentials.
    Use it only for throwaway installers or isolated networks.

Empties the password of `mynix.sshUser` (default `root`) and allows SSH login with it.
Evaluation fails unless `mynix.no-auth-ssh.acknowledge = true`, and a warning stays on afterwards.

## `feature.systemd-boot`

srvos systemd-boot mixin.

## `feature.user-files`

`mynix.userFiles."<path relative to home>" = <source>` copies the source once into the home of every normal user, writable and owned by them.
Uses user `systemd-tmpfiles` rules, so it runs at login and never overwrites later changes.

## `feature.wake-on-lan`

Wake-on-LAN (magic packet) on NetworkManager's wired connections, as `mkDefault`. The firmware has to allow it too.

## `feature.yubikey-login`

U2F as a `sufficient` PAM factor for `login`, `lightdm` and `sudo`, with touch prompt; pcscd and the YubiKey udev rules.
Users register keys with `pamu2fcfg` (`~/.config/Yubico/u2f_keys`).

