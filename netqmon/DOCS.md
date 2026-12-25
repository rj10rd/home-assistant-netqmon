# NetQmon Controller Add-on

Self-hosted network observability and OpenWrt eBPF traffic policy controller for [NetQmon](https://netqmon.com).

## Configuration

| Option | Default | Description |
| --- | --- | --- |
| `enrollment_token` | *(auto-generated)* | Shared token used by your OpenWrt `netqmon-agent` to enroll with the Controller. If left blank, a random token is generated and printed in the add-on **Log** tab on first startup. |
| `session_secret` | *(auto-generated)* | Secret (at least 32 characters) used to sign Web UI session cookies. Leave blank to auto-generate and persist in `/data/.ha_session_secret`. |
| `hot_session_max_bytes` | `67108864` (64 MiB) | In-memory hot flow session budget. Raise to `268435456` (256 MiB) if you have a busy gateway and see `503 CapacityExhausted`. |
| `cold_disk_max_bytes` | `4294967296` (4 GiB) | Maximum Parquet cold archive size on `/data`. |
| `dpi_enabled` | `true` | Enables embedded nDPI protocol classification. |
| `classifier_update_channel` | `stable` | Rule update channel (`stable`, `beta`, or `dev`). |
| `traffic_behavior_enabled` | `false` | Enables experimental 10-minute sliding-window behavior analysis. |
| `reset_traffic_data` | `false` | One-time recovery: moves `/data/netqmon.db.traffic` to `.corrupt` if traffic replay fails, preserving SQLite databases (`/data/netqmon.db`, `/data/netqmon-policies.db`). Disable again after startup. |
| `log_level` | `info` | `RUST_LOG` verbosity (`error`, `warn`, `info`, `debug`, `trace`). |

## Connecting Your OpenWrt Router

1. Install and start this add-on in Home Assistant.
2. Open the **Log** tab if you left `enrollment_token` blank and copy the generated token (or use the token you configured).
3. Click **Open Web UI** (port `3000`) to complete the initial admin setup, then go to **Settings → Update GeoIP & ASN Database**.
4. On your OpenWrt router (in LuCI under **Services → NetQmon**, or `/etc/netqmon/agent.toml` / UCI), point `controller_url` to your Home Assistant host on port `8090`:

```toml
controller_url = "http://<HOME_ASSISTANT_IP>:8090"
token = "<YOUR_ENROLLMENT_TOKEN>"
allow_insecure_policy_ws = true
```

5. Restart the agent on OpenWrt (`/etc/init.d/netqmon restart`) and verify connectivity with `netqmon-agent doctor`.

## Storage (Local SQLite + Parquet)

This add-on runs NetQmon's `local` storage backend (no external ClickHouse server required), persisting everything on Home Assistant's add-on `/data` volume:

- `/data/netqmon.db` — SQLite control-plane database (sites, gateways, devices, users, settings, DNS observations)
- `/data/netqmon-policies.db` — SQLite traffic policy database
- `/data/icon-cache.db` — SQLite remote icon cache
- `/data/netqmon.db.traffic/` — Local traffic journal and Parquet archive

## Embedding in a Home Assistant Dashboard

Because NetQmon's Web Console uses root-relative SPA routing (`/netqmon`, `/api/*`), it runs on port `3000` rather than Home Assistant Ingress. You can embed it in a Home Assistant dashboard using a **Webpage** card or **Webpage Dashboard** pointing to `http://<HOME_ASSISTANT_IP>:3000`.
