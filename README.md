# NetQmon Home Assistant Add-on Repository

This repository packages the **NetQmon Controller** (`ghcr.io/jarvis2f/netqmon`) as a Home Assistant App (Add-on) so you can collect telemetry from `netqmon-agent` running on your OpenWrt router and monitor clients, applications, flows, destinations, and traffic policies alongside Home Assistant.

## Included Add-ons

- **[NetQmon Controller](./netqmon/README.md)** (`netqmon`): Self-hosted NetQmon Controller with Web UI (`:3000`) and OpenWrt Agent ingestion endpoint (`:8090`).

## Installation

### Option 1: Local Add-on (Fastest for testing)

1. Copy the [`netqmon/`](./netqmon) folder into your Home Assistant `/addons/` directory (so you have `/addons/netqmon/config.yaml`).
2. In Home Assistant, go to **Settings → Apps (Add-ons) → Add-on Store** (or **Install app**).
3. Click the three-dot menu (**⋮**) in the top right → **Check for updates** (or reload).
4. Scroll down to **Local add-ons**, select **NetQmon Controller**, and click **Install**.

### Option 2: Git Repository

1. Push this directory (`home-assistant-netqmon`) to a GitHub repository.
2. In Home Assistant, go to **Settings → Apps (Add-ons) → Add-on Store → ⋮ → Repositories**.
3. Paste your repository URL and click **Add**.
4. Install **NetQmon Controller** from the store.

## Automated Updates

This repository includes [`.github/workflows/update-netqmon.yml`](.github/workflows/update-netqmon.yml), which checks `jarvis2f/netqmon` daily for new stable releases, verifies the multi-arch container image on `ghcr.io`, and bumps `netqmon/build.yaml`, `netqmon/config.yaml`, `netqmon/Dockerfile`, and `netqmon/CHANGELOG.md` automatically.

When an update is pushed, Home Assistant will show an **Update** available for **NetQmon Controller**.
