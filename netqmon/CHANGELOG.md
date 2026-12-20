# Changelog

## 1.2.1-1

- Add official NetQmon `icon.png` and `logo.png` for Home Assistant Add-on UI.
- Explicitly configure and log local SQLite database paths (`/data/netqmon.db`, `/data/netqmon-policies.db`, `/data/icon-cache.db`).

## 1.2.1

- Initial Home Assistant add-on wrapping `ghcr.io/jarvis2f/netqmon:v1.2.1` (`amd64` and `aarch64`).
- Persistent `/data` storage for SQLite control-plane DB, Parquet traffic archive, GeoIP databases, and auto-generated secrets.
- Configurable add-on options mapped to `NETQMON_*` environment variables.
