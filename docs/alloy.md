# Alloy snippets

`nixos/share/alloy/*.alloy` are [Grafana Alloy](https://grafana.com/docs/alloy/) snippets for Grafana Cloud, to be concatenated into one config.
They are plain files, not NixOS modules.

`base.alloy` holds the remote write targets and must be included.
Substitute `@prometheusUrl@`, `@prometheusUser@`, `@lokiUrl@` and `@lokiUser@`; the key is read from the environment variable `GCLOUD_RW_API_KEY`, for example from a sops-managed environment file.

| Snippet | Collects |
| --- | --- |
| `linux.alloy` | node exporter metrics |
| `linux-logs.alloy` | journal and `/var/log` files |
| `check.alloy` | Alloy self-metrics |
| `nginx.alloy` | nginx exporter on `localhost:9113` |
| `postgres.alloy` | PostgreSQL metrics and `/var/log/postgresql/postgres.log` |
| `exporter.alloy` | any Prometheus exporter on localhost, see below |

## Exporter template

`exporter.alloy` is instantiated once per exporter. Substitute:

| Placeholder | Meaning |
| --- | --- |
| `@name@` | unique name, also the job suffix, for example `ping_exporter` |
| `@port@` | exporter port on localhost |
| `@interval@` | scrape interval, for example `30s` |

The flake check `alloy` renders all snippets together and runs `alloy validate` on the result.
