#!/usr/bin/env bash
set -euo pipefail

# ─── Defaults ────────────────────────────────────────────────────────────────
export GNP_TZ="${GNP_TZ:-Europe/Paris}"
export GNP_PUID="${GNP_PUID:-1000}"
export GNP_PGID="${GNP_PGID:-1000}"

export GNP_FACTORIO_VERSION="${GNP_FACTORIO_VERSION:-stable}"
export GNP_FACTORIO_DOWNLOAD_URL="${GNP_FACTORIO_DOWNLOAD_URL:-https://www.factorio.com/get-download/stable/headless/linux64}"
export GNP_GAME_UPDATE="${GNP_GAME_UPDATE:-true}"

export GNP_SERVER_NAME="${GNP_SERVER_NAME:-GNP Factorio Server}"
export GNP_SERVER_DESCRIPTION="${GNP_SERVER_DESCRIPTION:-Serveur Factorio propulsé par GameNodePanel}"
export GNP_SERVER_PASSWORD="${GNP_SERVER_PASSWORD:-}"
export GNP_MAX_PLAYERS="${GNP_MAX_PLAYERS:-0}"
export GNP_GAME_PORT="${GNP_GAME_PORT:-34197}"

export GNP_PUBLIC_SERVER="${GNP_PUBLIC_SERVER:-false}"
export GNP_LAN_SERVER="${GNP_LAN_SERVER:-true}"
export GNP_REQUIRE_USER_VERIFICATION="${GNP_REQUIRE_USER_VERIFICATION:-true}"
export GNP_FACTORIO_USERNAME="${GNP_FACTORIO_USERNAME:-}"
export GNP_FACTORIO_PASSWORD="${GNP_FACTORIO_PASSWORD:-}"
export GNP_FACTORIO_TOKEN="${GNP_FACTORIO_TOKEN:-}"

export GNP_SAVE_NAME="${GNP_SAVE_NAME:-gnp-save}"
export GNP_AUTOSAVE_INTERVAL="${GNP_AUTOSAVE_INTERVAL:-10}"
export GNP_AUTOSAVE_SLOTS="${GNP_AUTOSAVE_SLOTS:-5}"
export GNP_AUTO_PAUSE="${GNP_AUTO_PAUSE:-true}"
export GNP_ADMIN_USERS="${GNP_ADMIN_USERS:-}"
export GNP_TAGS="${GNP_TAGS:-gnp,docker}"
export GNP_ALLOW_COMMANDS="${GNP_ALLOW_COMMANDS:-admins-only}"
export GNP_CONFIGURE_FILES="${GNP_CONFIGURE_FILES:-true}"
export GNP_EXTRA_ARGS="${GNP_EXTRA_ARGS:-}"

# ─── Timezone ────────────────────────────────────────────────────────────────
ln -snf "/usr/share/zoneinfo/${GNP_TZ}" /etc/localtime
echo "${GNP_TZ}" > /etc/timezone

# ─── PUID / PGID ─────────────────────────────────────────────────────────────
if [ "$(id -u gnp)" != "${GNP_PUID}" ] || [ "$(id -g gnp)" != "${GNP_PGID}" ]; then
    groupmod -g "${GNP_PGID}" gnp
    usermod  -u "${GNP_PUID}" gnp
fi

# ─── Directories ─────────────────────────────────────────────────────────────
mkdir -p /opt/games/server /opt/games/config /opt/games/saves /opt/games/mods /opt/games/backups
chown -R gnp:gnp /opt/games

# ─── Banner ──────────────────────────────────────────────────────────────────
echo "============================================================"
echo "🏭 GameNodePanel (GNP) — Factorio Docker Image"
echo "============================================================"
echo "🏷️  Nom serveur : ${GNP_SERVER_NAME}"
echo "🌐 Game Port   : ${GNP_GAME_PORT}/udp"
echo "💾 Save        : ${GNP_SAVE_NAME}.zip"
echo "📦 Version     : ${GNP_FACTORIO_VERSION}"
echo "============================================================"

# ─── Install / Update ────────────────────────────────────────────────────────
if [ "${GNP_GAME_UPDATE}" = "true" ] || [ ! -x /opt/games/server/bin/x64/factorio ]; then
    gosu gnp /scripts/install-factorio.sh
fi

exec gosu gnp /scripts/start-server.sh
