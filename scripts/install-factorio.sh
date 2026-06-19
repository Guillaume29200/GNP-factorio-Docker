#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="/opt/games/server"
DOWNLOAD_URL="${GNP_FACTORIO_DOWNLOAD_URL:-https://www.factorio.com/get-download/stable/headless/linux64}"
TMP_DIR="/tmp/gnp-factorio-install"
ARCHIVE="/tmp/factorio-headless.tar.xz"

mkdir -p "${SERVER_DIR}" "${TMP_DIR}"
rm -rf "${TMP_DIR:?}"/*

echo "🔄 Installation / mise à jour Factorio Headless..."
echo "📦 URL : ${DOWNLOAD_URL}"

curl -L --fail --retry 3 --retry-delay 5 -o "${ARCHIVE}" "${DOWNLOAD_URL}"

tar -xJf "${ARCHIVE}" -C "${TMP_DIR}"

if [ ! -d "${TMP_DIR}/factorio" ]; then
    echo "❌ Archive Factorio invalide : dossier factorio introuvable."
    exit 1
fi

cp -a "${TMP_DIR}/factorio/." "${SERVER_DIR}/"
chmod +x "${SERVER_DIR}/bin/x64/factorio" || true
rm -f "${ARCHIVE}"
rm -rf "${TMP_DIR}"

echo "✅ Factorio Headless installé / mis à jour."
"${SERVER_DIR}/bin/x64/factorio" --version || true
