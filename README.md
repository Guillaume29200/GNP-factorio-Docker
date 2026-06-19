# 🏭 Factorio Headless Server - GNP Standard

Image Docker dédiée au serveur **Factorio Headless**, standardisée pour l'écosystème **GameNodePanel (GNP)**.

Factorio fournit un serveur **Linux headless officiel** — pas de Wine, pas de SteamCMD. Cette image télécharge automatiquement l'archive headless officielle, crée une sauvegarde au premier démarrage, puis lance le serveur avec les variables `GNP_*`.

---

## 📌 Informations

| Élément | Valeur |
|---|---|
| Jeu | Factorio |
| Linux natif | ✅ Oui |
| Runtime Docker | Linux headless (aucun Wine) |
| Téléchargement | Archive headless officielle |
| Port game | `34197/udp` |

---

## ⚠️ Points importants Factorio

- **UDP uniquement** — le port `34197` doit être ouvert en UDP
- **Premier démarrage** — crée automatiquement la sauvegarde initiale (`gnp-save.zip`)
- Pour un **serveur public** dans la liste Factorio, renseigner un compte ou token Factorio
- `GNP_REQUIRE_USER_VERIFICATION=true` recommandé pour éviter l'usurpation de pseudos

---

## 🚀 Fonctionnalités GNP

- Téléchargement automatique du serveur Factorio Headless Linux
- Pas de Wine, pas de SteamCMD
- Mise à jour automatique au démarrage (`GNP_GAME_UPDATE`)
- Création automatique d'une première sauvegarde si absente
- PUID/PGID configurable à l'exécution
- Génération automatique de `server-settings.json` via script Python
- Génération optionnelle de `server-adminlist.json`
- Volumes persistants pour serveur, config, sauvegardes, mods et backups
- Healthcheck Docker intégré (`start-period: 120s`)
- Variables GNP standardisées
- Compatible panel Docker GNP

---

## 📁 Structure

```txt
/opt/games/server      -> Fichiers du serveur Factorio Headless
/opt/games/config      -> server-settings.json, map-gen-settings.json, map-settings.json
/opt/games/saves       -> Sauvegardes .zip Factorio
/opt/games/mods        -> Mods Factorio
/opt/games/backups     -> Sauvegardes
```

---

## ⚙️ Variables complètes GNP

```env
GNP_TZ=Europe/Paris
GNP_PUID=1000
GNP_PGID=1000

# Factorio download
GNP_FACTORIO_VERSION=stable
GNP_FACTORIO_DOWNLOAD_URL=https://www.factorio.com/get-download/stable/headless/linux64
GNP_GAME_UPDATE=true

# Server identity
GNP_SERVER_NAME=GNP Factorio Server
GNP_SERVER_DESCRIPTION=Serveur Factorio propulsé par GameNodePanel
GNP_SERVER_PASSWORD=
GNP_MAX_PLAYERS=0
GNP_GAME_PORT=34197

# Visibility / auth
GNP_PUBLIC_SERVER=false
GNP_LAN_SERVER=true
GNP_REQUIRE_USER_VERIFICATION=true
GNP_FACTORIO_USERNAME=
GNP_FACTORIO_PASSWORD=
GNP_FACTORIO_TOKEN=

# Gameplay
GNP_SAVE_NAME=gnp-save
GNP_AUTOSAVE_INTERVAL=10
GNP_AUTOSAVE_SLOTS=5
GNP_AUTO_PAUSE=true
GNP_ADMIN_USERS=
GNP_TAGS=gnp,docker
GNP_ALLOW_COMMANDS=admins-only
GNP_CONFIGURE_FILES=true
GNP_EXTRA_ARGS=
```

---

## 🌐 Ports

```txt
34197/udp  -> Game Port (connexion multijoueur)
```

---

## 🌍 Serveur public

Pour apparaître dans la liste des serveurs Factorio :

```env
GNP_PUBLIC_SERVER=true
GNP_LAN_SERVER=false
GNP_FACTORIO_USERNAME=ton_compte_factorio
GNP_FACTORIO_TOKEN=ton_token_factorio
```

Le token est préférable au mot de passe (stocké en clair dans le JSON de config).

---

## 👑 Admins

```env
GNP_ADMIN_USERS=Pseudo1,Pseudo2,Pseudo3
```

Plusieurs pseudos séparés par des virgules.

---

## ▶️ Exemple docker-compose

```yaml
services:
  factorio:
    image: slymer29/gnp-factorio:latest
    container_name: gnp-factorio
    restart: unless-stopped
    stop_grace_period: 30s

    ports:
      - "34197:34197/udp"

    environment:
      GNP_SERVER_NAME: "Mon serveur Factorio"
      GNP_SERVER_PASSWORD: ""
      GNP_MAX_PLAYERS: "0"
      GNP_GAME_PORT: "34197"
      GNP_PUBLIC_SERVER: "false"
      GNP_LAN_SERVER: "true"
      GNP_SAVE_NAME: "gnp-save"
      GNP_ADMIN_USERS: ""
      GNP_GAME_UPDATE: "true"

    volumes:
      - ./data/server:/opt/games/server
      - ./data/config:/opt/games/config
      - ./data/saves:/opt/games/saves
      - ./data/mods:/opt/games/mods
      - ./data/backups:/opt/games/backups
```

---

## 🔎 Logs utiles

```bash
docker logs -f gnp-factorio
```

---

## ⚠️ Notes de sécurité

- Ne pas exposer `GNP_FACTORIO_TOKEN` publiquement.
- Préférer le token au mot de passe Factorio (stocké en clair dans le JSON).
- Garder `GNP_REQUIRE_USER_VERIFICATION=true` pour éviter l'usurpation de pseudos.

---

## 🔥 Auteur

Image maintenue par **slymer29** pour l'écosystème **GameNodePanel (GNP)**.
