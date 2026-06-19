#!/usr/bin/env python3
import json
import os
from pathlib import Path

CONFIG_DIR = Path('/opt/games/config')
SERVER_DIR = Path('/opt/games/server')
SAVES_DIR  = Path('/opt/games/saves')
MODS_DIR   = Path('/opt/games/mods')

CONFIG_DIR.mkdir(parents=True, exist_ok=True)
SAVES_DIR.mkdir(parents=True, exist_ok=True)
MODS_DIR.mkdir(parents=True, exist_ok=True)


def env(name: str, default: str = '') -> str:
    return os.environ.get(name, default)


def env_bool(name: str, default: bool = False) -> bool:
    value = env(name, str(default)).strip().lower()
    return value in ('1', 'true', 'yes', 'on')


def env_int(name: str, default: int) -> int:
    try:
        return int(env(name, str(default)).strip())
    except Exception:
        return default


def split_csv(value: str):
    return [x.strip() for x in value.replace(';', ',').split(',') if x.strip()]


server_settings_path = CONFIG_DIR / 'server-settings.json'
adminlist_path       = CONFIG_DIR / 'server-adminlist.json'
map_gen_path         = CONFIG_DIR / 'map-gen-settings.json'
map_settings_path    = CONFIG_DIR / 'map-settings.json'

if server_settings_path.exists():
    try:
        settings = json.loads(server_settings_path.read_text(encoding='utf-8-sig'))
    except Exception:
        settings = {}
else:
    settings = {}

tags = split_csv(env('GNP_TAGS', 'gnp,docker'))
settings.update({
    'name':        env('GNP_SERVER_NAME',        'GNP Factorio Server'),
    'description': env('GNP_SERVER_DESCRIPTION', 'Serveur Factorio propulsé par GameNodePanel'),
    'tags':        tags,
    'max_players': env_int('GNP_MAX_PLAYERS', 0),
    'visibility': {
        'public': env_bool('GNP_PUBLIC_SERVER', False),
        'lan':    env_bool('GNP_LAN_SERVER', True),
    },
    'username': env('GNP_FACTORIO_USERNAME', ''),
    'password': env('GNP_FACTORIO_PASSWORD', ''),
    'token':    env('GNP_FACTORIO_TOKEN', ''),
    'game_password':                          env('GNP_SERVER_PASSWORD', ''),
    'require_user_verification':              env_bool('GNP_REQUIRE_USER_VERIFICATION', True),
    'max_upload_in_kilobytes_per_second':     env_int('GNP_MAX_UPLOAD_KBPS', 0),
    'max_upload_slots':                       env_int('GNP_MAX_UPLOAD_SLOTS', 5),
    'minimum_latency_in_ticks':               env_int('GNP_MIN_LATENCY_TICKS', 0),
    'ignore_player_limit_for_returning_players': env_bool('GNP_IGNORE_LIMIT_RETURNING_PLAYERS', False),
    'allow_commands':                         env('GNP_ALLOW_COMMANDS', 'admins-only'),
    'autosave_interval':                      env_int('GNP_AUTOSAVE_INTERVAL', 10),
    'autosave_slots':                         env_int('GNP_AUTOSAVE_SLOTS', 5),
    'afk_autokick_interval':                  env_int('GNP_AFK_AUTOKICK_INTERVAL', 0),
    'auto_pause':                             env_bool('GNP_AUTO_PAUSE', True),
    'only_admins_can_pause_the_game':         env_bool('GNP_ONLY_ADMINS_CAN_PAUSE', True),
})

server_settings_path.write_text(
    json.dumps(settings, indent=2, ensure_ascii=False) + '\n',
    encoding='utf-8',
)
print('✅ server-settings.json généré / mis à jour.')

admins = split_csv(env('GNP_ADMIN_USERS', ''))
if admins:
    adminlist_path.write_text(
        json.dumps(admins, indent=2, ensure_ascii=False) + '\n',
        encoding='utf-8',
    )
    print('✅ server-adminlist.json généré / mis à jour.')
elif not adminlist_path.exists():
    adminlist_path.write_text('[]\n', encoding='utf-8')

# Ces fichiers restent volontairement simples. GNP / LiveFTP pourra les éditer ensuite.
if not map_gen_path.exists():
    map_gen_path.write_text('{}\n', encoding='utf-8')
    print('📝 map-gen-settings.json créé.')

if not map_settings_path.exists():
    map_settings_path.write_text('{}\n', encoding='utf-8')
    print('📝 map-settings.json créé.')

# Lien pratique pour mods persistants côté GNP.
mods_target = SERVER_DIR / 'mods'
try:
    if mods_target.exists() and not mods_target.is_symlink():
        pass
    elif not mods_target.exists():
        mods_target.symlink_to(MODS_DIR, target_is_directory=True)
except Exception as exc:
    print(f'⚠️ Impossible de créer le lien mods: {exc}')
