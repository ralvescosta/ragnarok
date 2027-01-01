#!/usr/bin/env bash
# One command: start the server, prepare Wine + the official client, launch the game.
#
# Client source (first match wins):
#   RO_CLIENT_SRC=/path/to/folder      folder with the already installed client (Ragnarok.exe, *.grf)
#   RO_CLIENT_INSTALLER=/path/setup.exe  official installer, run inside Wine
#   otherwise: official torrent (RO_TORRENT_URL), downloaded with aria2c
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GAME="$ROOT/client/game"
DL="$ROOT/client/download"
export WINEPREFIX="$ROOT/local/wineprefix"
export WINEARCH=win32
export WINEDEBUG=-all
TORRENT_URL="${RO_TORRENT_URL:-ftp://download.gravityus.com/e9fd4e17d77241a4a4d6b5239812aee85266faaf.torrent}"
# The torrent is fetched over plaintext FTP, so its info-hash is pinned and checked before any download.
# The default is the hash in the official file name; override it only with a hash from a trusted source.
TORRENT_INFOHASH="${RO_TORRENT_INFOHASH:-e9fd4e17d77241a4a4d6b5239812aee85266faaf}"

log() { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

find_exe() { find "$GAME" -maxdepth 2 -iname 'Ragnarok.exe' 2>/dev/null | head -n1; }

install_deps() {
  local missing=()
  for c in wine winetricks aria2c curl; do command -v "$c" >/dev/null || missing+=("$c"); done
  [ ${#missing[@]} -eq 0 ] && return
  log "Installing missing tools: ${missing[*]} (needs sudo)"
  sudo dpkg --add-architecture i386
  sudo apt-get update
  sudo apt-get install -y wine wine32:i386 winetricks aria2 curl cabextract
}

start_server() {
  log "Starting the server"
  (cd "$ROOT" && docker compose up -d --build)
  log "Waiting for map-server to be ready (first start can take a few minutes)"
  for _ in $(seq 1 120); do
    if (cd "$ROOT" && docker compose logs server 2>&1 | grep -q "map-server is ready"); then return; fi
    sleep 3
  done
  die "map-server did not become ready; check: make logs"
}

get_client() {
  [ -n "$(find_exe)" ] && return
  mkdir -p "$GAME" "$DL"
  if [ -n "${RO_CLIENT_SRC:-}" ]; then
    log "Copying client from $RO_CLIENT_SRC"
    cp -a "$RO_CLIENT_SRC"/. "$GAME"/
  elif [ -n "${RO_CLIENT_INSTALLER:-}" ]; then
    log "Running installer inside Wine (follow the installer window, set install dir to Z:$GAME)"
    wine "$RO_CLIENT_INSTALLER"
  else
    log "Downloading the official client torrent"
    curl -fsS -m 60 -o "$DL/ro.torrent" "$TORRENT_URL" \
      || die "could not fetch the official torrent. Download the client manually from
       https://renewal.playragnarok.com/downloads/clientdownload.aspx
       then run again with RO_CLIENT_SRC=/path/to/client (or RO_CLIENT_INSTALLER=/path/setup.exe)"
    local got; got="$(aria2c -S "$DL/ro.torrent" 2>/dev/null | awk -F': *' '/Info Hash/{print tolower($2)}')"
    if [ "$got" != "${TORRENT_INFOHASH,,}" ]; then
      rm -f "$DL/ro.torrent"
      die "torrent info-hash mismatch (got '${got:-none}', expected '$TORRENT_INFOHASH'); refusing to download"
    fi
    aria2c --seed-time=0 --file-allocation=none -d "$DL" "$DL/ro.torrent"
    local exe; exe="$(find "$DL" -iname 'Ragnarok.exe' | head -n1)"
    [ -n "$exe" ] || die "Ragnarok.exe not found in the download; copy the client to $GAME manually"
    cp -a "$(dirname "$exe")"/. "$GAME"/
  fi
  [ -n "$(find_exe)" ] || die "Ragnarok.exe not found in $GAME"
}

prepare_wine() {
  [ -f "$WINEPREFIX/.ready" ] && return
  log "Creating the Wine prefix (one time)"
  mkdir -p "$WINEPREFIX"
  wineboot -u
  winetricks -q corefonts d3dx9 vcrun2019
  touch "$WINEPREFIX/.ready"
}

configure_client() {
  local exe dir; exe="$(find_exe)"; dir="$(dirname "$exe")"
  mkdir -p "$dir/data"
  cp -f "$ROOT/client/clientinfo.xml.template" "$dir/data/clientinfo.xml"
  log "Client: $exe"
  local stamp; stamp="$(strings -a "$exe" 2>/dev/null | grep -oE '20[0-9]{2}-[0-9]{2}-[0-9]{2}' | sort -u | tail -n1 || true)"
  echo "    Date found in exe: ${stamp:-unknown}. Server PACKETVER: $(grep '^PACKETVER' "$ROOT/.env" | cut -d= -f2)"
  echo "    If they differ, set PACKETVER in .env to the client date (YYYYMMDD) and run: make up"
}

launch() {
  local exe; exe="$(find_exe)"
  log "Launching the game (login: new username ending in _M or _F creates an account)"
  cd "$(dirname "$exe")"
  exec wine "$(basename "$exe")" 1rag1
}

install_deps
start_server
get_client
prepare_wine
configure_client
launch
