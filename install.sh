#!/usr/bin/env bash
# ryoku-cool-widgets installer.
#
#   ./install.sh                      install every widget (skips ones already installed)
#   ./install.sh cool-clock cool-...  install only these
#   ./install.sh --update [ids]       reinstall from this folder, keeping position, settings, on/off
#   ./install.sh --apps               also install the apps the widgets open (Flatpak + pacman)
#   ./install.sh --uninstall [ids]    remove widgets (all of ours when no ids are given)
#   ./install.sh --list               show the widgets in this repo and whether they are installed
#
# Widgets installed under their old iris-* ids are moved to cool-* automatically.
# Needs Ryoku Linux (the `ryoku` CLI and its desktop widget host). Nothing here runs as root
# except the optional `--apps` pacman step, which asks for your password through sudo.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

ALL=(cool-clock cool-controls cool-weather cool-calendar cool-date cool-tasks cool-uptime
     cool-screentime cool-countdown cool-pomodoro cool-nowplaying cool-sysmon cool-batteries cool-launch)

# Where a fresh install lands (x y, for a 1920x1080 screen or bigger). Drag them anywhere after.
declare -A AT=(
  [cool-clock]="13 93"        [cool-controls]="205 93"
  [cool-weather]="13 285"     [cool-calendar]="205 285"
  [cool-date]="13 477"        [cool-tasks]="205 477"
  [cool-uptime]="13 669"      [cool-screentime]="205 669"
  [cool-countdown]="589 93"   [cool-pomodoro]="781 93"
  [cool-nowplaying]="589 285" [cool-sysmon]="589 477"
  [cool-batteries]="589 669"  [cool-launch]="589 861"
)

FLATPAKS=(org.gnome.clocks org.gnome.Weather org.gnome.Calendar io.github.mrvladus.List io.missioncenter.MissionCenter)
PACMAN=(evolution-data-server python-dateutil pavucontrol libnotify)

cfg="${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/plugins.json"
bold() { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
die()  { printf '\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

installed() { ryoku plugin list 2>/dev/null | awk '{print $1}' | grep -qx "$1"; }

need_ryoku() {
  command -v ryoku >/dev/null && command -v ryoku-plugins-place >/dev/null \
    || die "This needs Ryoku Linux (the 'ryoku' and 'ryoku-plugins-place' commands were not found)."
  command -v jq >/dev/null || die "jq is required: sudo pacman -S jq"
}

install_apps() {
  bold "Apps the widgets open"
  if command -v flatpak >/dev/null; then
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    for a in "${FLATPAKS[@]}"; do
      if flatpak info "$a" >/dev/null 2>&1; then ok "$a"; else flatpak install --user -y flathub "$a" && ok "$a"; fi
    done
  else
    warn "flatpak is not installed; skipped ${FLATPAKS[*]}"
  fi
  local missing=()
  for p in "${PACMAN[@]}"; do pacman -Q "$p" >/dev/null 2>&1 || missing+=("$p"); done
  if ((${#missing[@]})); then
    bold "Installing with pacman: ${missing[*]}"
    sudo pacman -S --needed "${missing[@]}"
  else
    ok "pacman packages already there (${PACMAN[*]})"
  fi
}

add_one() {   # fresh install with the default spot and the iRiS colours
  local id=$1 xy=${AT[$1]:-"600 400"}
  ryoku plugin add "plugins/$id" --yes 2>&1 | grep -v "^RYOSTORE-PROGRESS" | tail -1
  ryoku-plugins-place "$id" seed
  ryoku-plugins-place "$id" settings '{"colorAuto":false}'
  ryoku-plugins-place "$id" enabled true
  # shellcheck disable=SC2086
  ryoku-plugins-place "$id" desktopWidget $xy 1 false 1
}

update_one() {   # reinstall, then put back position, settings and on/off
  local id=$1 e settings geo enabled
  e=$(jq -c --arg p "$id" '.[$p] // {}' "$cfg" 2>/dev/null || echo '{}')
  settings=$(jq -c '.settings // {}' <<<"$e")
  geo=$(jq -r '.desktopWidget // empty | "\(.x) \(.y) \(.scale) \(.locked) \(.opacity // 1)"' <<<"$e")
  enabled=$(jq -r 'if .enabled == null then true else .enabled end' <<<"$e")
  ryoku plugin remove "$id" >/dev/null 2>&1 || true
  ryoku plugin add "plugins/$id" --yes 2>&1 | grep -v "^RYOSTORE-PROGRESS" | tail -1
  ryoku-plugins-place "$id" seed
  ryoku-plugins-place "$id" settings "$settings"
  ryoku-plugins-place "$id" enabled "$enabled"
  # shellcheck disable=SC2086
  [ -n "$geo" ] && ryoku-plugins-place "$id" desktopWidget $geo
  # The shell switches a freshly added plugin on a moment later; put a widget
  # that was off back to off once that has happened.
  if [ "$enabled" = false ]; then
    for _ in 1 2 3 4 5 6; do
      sleep 0.5
      [ "$(jq -r --arg p "$id" '.[$p].enabled' "$cfg")" = false ] && continue
      ryoku-plugins-place "$id" enabled false
    done
  fi
}

migrate_one() {   # an old iris-<name> install becomes cool-<name>, keeping everything
  local new=$1 old="iris-${1#cool-}" e settings geo enabled st
  installed "$old" || return 0
  e=$(jq -c --arg p "$old" '.[$p] // {}' "$cfg")
  settings=$(jq -c '.settings // {}' <<<"$e")
  geo=$(jq -r '.desktopWidget // empty | "\(.x) \(.y) \(.scale) \(.locked) \(.opacity // 1)"' <<<"$e")
  enabled=$(jq -r 'if .enabled == null then true else .enabled end' <<<"$e")
  st="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku/plugins"
  if [ -d "$st/$old" ] && [ ! -e "$st/$new" ]; then cp -a "$st/$old" "$st/$new"; fi
  ryoku plugin remove "$new" >/dev/null 2>&1 || true
  ryoku plugin add "plugins/$new" --yes 2>&1 | grep -v "^RYOSTORE-PROGRESS" | tail -1
  ryoku-plugins-place "$new" seed
  ryoku-plugins-place "$new" settings "$settings"
  ryoku-plugins-place "$new" enabled "$enabled"
  # shellcheck disable=SC2086
  [ -n "$geo" ] && ryoku-plugins-place "$new" desktopWidget $geo
  ryoku plugin remove "$old" >/dev/null 2>&1 && ok "$old -> $new (position and settings kept)"
  if [ "$enabled" = false ]; then
    for _ in 1 2 3 4 5 6; do
      sleep 0.5
      [ "$(jq -r --arg p "$new" '.[$p].enabled' "$cfg")" = false ] && continue
      ryoku-plugins-place "$new" enabled false
    done
  fi
}

mode=install apps=0 ids=()
for a in "$@"; do
  case "$a" in
    --update) mode=update ;;
    --uninstall) mode=uninstall ;;
    --list) mode=list ;;
    --apps) apps=1 ;;
    -h|--help) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    cool-*) [ -d "plugins/$a" ] || die "No widget called $a (see ./install.sh --list)"; ids+=("$a") ;;
    *) die "Unknown option: $a (see ./install.sh --help)" ;;
  esac
done
((${#ids[@]})) || ids=("${ALL[@]}")

need_ryoku
case $mode in
  list)
    for id in "${ALL[@]}"; do
      name=$(jq -r .name "plugins/$id/manifest.json"); ver=$(jq -r .version "plugins/$id/manifest.json")
      if installed "$id"; then printf '  %-16s %-15s %-7s installed\n' "$id" "$name" "$ver"
      else printf '  %-16s %-15s %-7s -\n' "$id" "$name" "$ver"; fi
    done ;;
  uninstall)
    bold "Removing widgets"
    for id in "${ids[@]}"; do
      if installed "$id"; then ryoku plugin remove "$id" >/dev/null && ok "$id removed"; else warn "$id was not installed"; fi
    done ;;
  install|update)
    ((apps)) && install_apps
    bold "Widgets"
    for id in "${ids[@]}"; do
      verdict=$(ryoku plugin validate "plugins/$id" | tail -1)
      [[ $verdict == "0 blocking"* ]] || die "$id failed validation: $verdict"
      if installed "iris-${id#cool-}"; then migrate_one "$id"
      elif [ "$mode" = update ] && installed "$id"; then update_one "$id"
      elif installed "$id"; then warn "$id already installed (use --update to refresh it)"
      else add_one "$id"; fi
    done
    echo
    bold "Done."
    echo "  Right-click any widget for its settings (or Edit widgets on the desktop) and drag it where you like."
    ((apps)) || echo "  Tip: ./install.sh --apps installs GNOME Clocks, Weather, Calendar, Errands and Mission Center."
    ;;
esac
