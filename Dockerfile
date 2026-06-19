FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates curl wget tar xz-utils unzip jq procps gosu \
        python3 python3-minimal libstdc++6 zlib1g locales tzdata && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/games/server /opt/games/config /opt/games/saves /opt/games/mods /opt/games/backups && \
    groupadd -g 1000 gnp && \
    useradd -m -u 1000 -g 1000 -s /bin/bash gnp && \
    chown -R gnp:gnp /opt/games

COPY scripts/ /scripts/
RUN chmod +x /scripts/*.sh

# ----------------------------
# GNP Standard Variables
# ----------------------------

# General
ENV GNP_TZ="Europe/Paris"
ENV GNP_PUID="1000"
ENV GNP_PGID="1000"

# Factorio download
ENV GNP_FACTORIO_VERSION="stable"
ENV GNP_FACTORIO_DOWNLOAD_URL="https://www.factorio.com/get-download/stable/headless/linux64"
ENV GNP_GAME_UPDATE="true"

# Server identity
ENV GNP_SERVER_NAME="GNP Factorio Server"
ENV GNP_SERVER_DESCRIPTION="Serveur Factorio propulsé par GameNodePanel"
ENV GNP_SERVER_PASSWORD=""
ENV GNP_MAX_PLAYERS="0"
ENV GNP_GAME_PORT="34197"

# Visibility / auth
ENV GNP_PUBLIC_SERVER="false"
ENV GNP_LAN_SERVER="true"
ENV GNP_REQUIRE_USER_VERIFICATION="true"
ENV GNP_FACTORIO_USERNAME=""
ENV GNP_FACTORIO_PASSWORD=""
ENV GNP_FACTORIO_TOKEN=""

# Gameplay
ENV GNP_SAVE_NAME="gnp-save"
ENV GNP_AUTOSAVE_INTERVAL="10"
ENV GNP_AUTOSAVE_SLOTS="5"
ENV GNP_AUTO_PAUSE="true"
ENV GNP_ADMIN_USERS=""
ENV GNP_TAGS="gnp,docker"
ENV GNP_ALLOW_COMMANDS="admins-only"
ENV GNP_CONFIGURE_FILES="true"
ENV GNP_EXTRA_ARGS=""

WORKDIR /opt/games/server

EXPOSE 34197/udp

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=3 CMD /scripts/healthcheck.sh

ENTRYPOINT ["/scripts/entrypoint.sh"]
