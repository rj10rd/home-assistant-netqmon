#!/bin/sh
set -eu

OPTIONS_FILE="/data/options.json"
SECRET_FILE="/data/.ha_session_secret"
TOKEN_FILE="/data/.ha_enrollment_token"

mkdir -p /data

read_option() {
  key="$1"
  default="$2"
  if [ -f "$OPTIONS_FILE" ]; then
    val="$(jq -r --arg k "$key" 'if has($k) and .[$k] != null then (.[$k] | tostring) else "" end' "$OPTIONS_FILE")"
    if [ -n "$val" ]; then
      printf '%s' "$val"
      return
    fi
  fi
  printf '%s' "$default"
}

# 1. Session secret (>= 32 bytes required by netqmon-collector when UI is enabled)
session_secret="$(read_option "session_secret" "")"
if [ -z "$session_secret" ]; then
  if [ -s "$SECRET_FILE" ]; then
    session_secret="$(cat "$SECRET_FILE")"
  else
    session_secret="$(openssl rand -base64 32 | tr -d '\r\n')"
    printf '%s' "$session_secret" > "$SECRET_FILE"
    chmod 600 "$SECRET_FILE"
    echo "[ha-netqmon] Generated persistent session secret in $SECRET_FILE"
  fi
fi

if [ "${#session_secret}" -lt 32 ]; then
  echo "[ha-netqmon] ERROR: session_secret must be at least 32 characters (got ${#session_secret}). Clear it to auto-generate." >&2
  exit 1
fi

# 2. Agent enrollment token
enrollment_token="$(read_option "enrollment_token" "")"
if [ -z "$enrollment_token" ]; then
  if [ -s "$TOKEN_FILE" ]; then
    enrollment_token="$(cat "$TOKEN_FILE")"
    echo "[ha-netqmon] Using auto-generated enrollment token (use this in OpenWrt netqmon-agent): $enrollment_token"
  else
    enrollment_token="$(openssl rand -hex 24)"
    printf '%s' "$enrollment_token" > "$TOKEN_FILE"
    chmod 600 "$TOKEN_FILE"
    echo "[ha-netqmon] Generated enrollment token (use this in OpenWrt netqmon-agent): $enrollment_token"
  fi
fi

# 3. Remaining add-on options
hot_session_max_bytes="$(read_option "hot_session_max_bytes" "67108864")"
cold_disk_max_bytes="$(read_option "cold_disk_max_bytes" "4294967296")"
dpi_enabled="$(read_option "dpi_enabled" "true")"
classifier_update_channel="$(read_option "classifier_update_channel" "stable")"
traffic_behavior_enabled="$(read_option "traffic_behavior_enabled" "false")"
reset_traffic_data="$(read_option "reset_traffic_data" "false")"
log_level="$(read_option "log_level" "info")"

TRAFFIC_DIR="${NETQMON_TRAFFIC_DATA_DIR:-/data/netqmon.db.traffic}"
if [ "$reset_traffic_data" = "true" ] && [ -e "$TRAFFIC_DIR" ]; then
  rm -rf "${TRAFFIC_DIR}.corrupt"
  mv "$TRAFFIC_DIR" "${TRAFFIC_DIR}.corrupt"
  echo "[ha-netqmon] Moved $TRAFFIC_DIR to ${TRAFFIC_DIR}.corrupt (SQLite control plane & policies preserved). Turn reset_traffic_data back to false after startup."
fi

export NETQMON_SESSION_SECRET="$session_secret"
export NETQMON_COLLECTOR_ENROLLMENT_TOKEN="$enrollment_token"
export NETQMON_HOT_SESSION_MAX_BYTES="$hot_session_max_bytes"
export NETQMON_COLD_DISK_MAX_BYTES="$cold_disk_max_bytes"
export NETQMON_DPI_ENABLED="$dpi_enabled"
export NETQMON_CLASSIFIER_UPDATE_CHANNEL="$classifier_update_channel"
export NETQMON_TRAFFIC_BEHAVIOR_ENABLED="$traffic_behavior_enabled"
export RUST_LOG="$log_level"

# Local SQLite & Parquet storage + listener defaults (matching upstream Dockerfile.controller)
export NETQMON_STORAGE_BACKEND="${NETQMON_STORAGE_BACKEND:-local}"
export NETQMON_COLLECTOR_DATABASE_PATH="${NETQMON_COLLECTOR_DATABASE_PATH:-/data/netqmon.db}"
export NETQMON_COLLECTOR_POLICY_DB_PATH="${NETQMON_COLLECTOR_POLICY_DB_PATH:-/data/netqmon-policies.db}"
export NETQMON_ICON_CACHE_PATH="${NETQMON_ICON_CACHE_PATH:-/data/icon-cache.db}"
export NETQMON_COLLECTOR_MAC_DATASET_PATH="${NETQMON_COLLECTOR_MAC_DATASET_PATH:-/data/mac-prefixes.json}"
export NETQMON_COLLECTOR_GEO_DIR="${NETQMON_COLLECTOR_GEO_DIR:-/data/geo}"
export NETQMON_LICENSE_STATE_PATH="${NETQMON_LICENSE_STATE_PATH:-/data/license.json}"
export NETQMON_CLASSIFIER_COMPONENT_DIR="${NETQMON_CLASSIFIER_COMPONENT_DIR:-/data/components/classifierd}"
export NETQMON_UI_ADDR="${NETQMON_UI_ADDR:-0.0.0.0:3000}"
export NETQMON_COLLECTOR_PUBLIC_ADDR="${NETQMON_COLLECTOR_PUBLIC_ADDR:-0.0.0.0:8090}"
export NETQMON_COLLECTOR_INTERNAL_ADDR="${NETQMON_COLLECTOR_INTERNAL_ADDR:-127.0.0.1:8091}"

echo "[ha-netqmon] Starting NetQmon Controller (UI :3000, Agent Ingest :8090, Storage: $NETQMON_STORAGE_BACKEND, SQLite DB: $NETQMON_COLLECTOR_DATABASE_PATH, Log: $RUST_LOG)"

exec /usr/local/bin/netqmon-controller-entrypoint
