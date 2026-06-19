#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="/opt/games/server"
CONFIG_DIR="/opt/games/config"
SAVES_DIR="/opt/games/saves"
FACTORIO_BIN="${SERVER_DIR}/bin/x64/factorio"
SAVE_NAME="${GNP_SAVE_NAME:-gnp-save}"
SAVE_FILE="${SAVES_DIR}/${SAVE_NAME}.zip"
GAME_PORT="${GNP_GAME_PORT:-34197}"

if [ ! -x "${FACTORIO_BIN}" ]; then
    echo "❌ Binaire Factorio introuvable : ${FACTORIO_BIN}"
    echo "➡️  Active GNP_GAME_UPDATE=true ou vérifie le téléchargement headless."
    exit 1
fi

if [ "${GNP_CONFIGURE_FILES:-true}" = "true" ]; then
    python3 /scripts/configure-factorio.py
fi

mkdir -p "${SAVES_DIR}" "${CONFIG_DIR}" /opt/games/mods

if [ ! -f "${SAVE_FILE}" ]; then
    echo "🆕 Aucune sauvegarde trouvée, création de : ${SAVE_FILE}"
    "${FACTORIO_BIN}" \
        --create "${SAVE_FILE}" \
        --map-gen-settings "${CONFIG_DIR}/map-gen-settings.json" \
        --map-settings     "${CONFIG_DIR}/map-settings.json"
fi

echo "🚀 Lancement Factorio Headless..."
echo "🌐 Port : ${GAME_PORT}/udp"
echo "💾 Save : ${SAVE_FILE}"
echo "⚙️  Config : ${CONFIG_DIR}/server-settings.json"

# Build extra args array (safe word-splitting)
EXTRA_ARGS=()
if [ -n "${GNP_EXTRA_ARGS:-}" ]; then
    read -ra EXTRA_ARGS <<< "${GNP_EXTRA_ARGS}"
fi

exec "${FACTORIO_BIN}" \
    --start-server "${SAVE_FILE}" \
    --server-settings  "${CONFIG_DIR}/server-settings.json" \
    --server-adminlist "${CONFIG_DIR}/server-adminlist.json" \
    --port "${GAME_PORT}" \
    "${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"}"
