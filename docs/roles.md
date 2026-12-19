# Roles

A role describes what a machine does and pulls in the profiles and features that belong to it.

## `role.server`

srvos server baseline plus [`profile.cli`](profiles.md#profilecli), [`feature.auto-gc`](features.md#featureauto-gc) and [`feature.auto-optimise`](features.md#featureauto-optimise).

- MOTD (rust-motd) with banner, uptime, load, memory and a service status list.
  The list shows every enabled service it knows (nginx, postgresql, docker, tailscale, one `PHP-FPM <pool>` per pool, ...).
  Add your own with `mynix.motd.services."Label" = "unit"`.
- `htop`, `mosh`, `/tmp` on tmpfs, journal capped at 500 MiB, five boot generations.

## `role.router`

IP forwarding, `nftables`, no redirects.
With `mynix.router.filterForward = true` the firewall drops forwarded traffic by default; open paths in `networking.firewall.filterForward` rules.
`rp_filter` stays at the distro default, strict mode breaks asymmetric routing.
