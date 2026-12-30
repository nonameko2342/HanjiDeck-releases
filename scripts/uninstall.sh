#!/usr/bin/env bash
set -euo pipefail
purge=0; apk=0; kind=""; asking=1
repo="nonameko2342/HanjiDeck-releases"
package="com.hanjideck.panel"
work=""

step() { printf '\n==> %s\n' "$1"; }
info() { printf '    %s\n' "$1"; }
ok() { printf '    OK  %s\n' "$1"; }
caution() { printf '    !   %s\n' "$1"; }

ask() {
  local hint answer
  if [ "$2" = y ]; then hint="[Y/n]"; else hint="[y/N]"; fi
  while :; do
    printf '    %s %s ' "$1" "$hint" >/dev/tty
    IFS= read -r answer </dev/tty || answer=""
    case "$answer" in
      "") if [ "$2" = y ]; then return 0; else return 1; fi ;;
      [Yy]|[Yy][Ee][Ss]) return 0 ;;
      [Nn]|[Nn][Oo]) return 1 ;;
    esac
  done
}
ask_phone() {
  local answer
  info 'Which phone did you use?'
  info '[1] Android phone or tablet   [2] iPhone   [3] Both'
  while [ -z "$kind" ]; do
    printf '    Type the number (Enter alone is 1) ' >/dev/tty
    IFS= read -r answer </dev/tty || answer=""
    case "$answer" in ""|1|android) kind=android ;; 2|iphone) kind=iphone ;; 3|both) kind=both ;; esac
  done
}

timeout_step() { info 'On the phone: Settings > Display > Screen timeout, and choose it again (HanjiDeck may have left it at 5 seconds).'; }

undo() {
  local exe="$base/app/HanjiDeck"
  local -a options
  rm -f "$work/lines"
  [ -x "$exe" ] || return 1
  options=(--print-install-dir --undo-install "$work/lines")
  if [ "$apk" = 1 ]; then options+=(--remove-app); fi
  "$exe" "${options[@]}" >/dev/null 2>&1 || true
  [ -s "$work/lines" ]
}

remove_phone_app() {
  local serial state
  command -v adb >/dev/null || return 0
  adb devices </dev/null | while IFS=$'\t' read -r serial state; do
    if [ "${state%$'\r'}" = device ] && adb -s "$serial" uninstall "$package" </dev/null 2>/dev/null | grep -q Success; then printf 'app\t%s\tremoved\n' "$serial"; fi
  done
}

show_undo() {
  local what id state again=1 app=0 tell=0
  while IFS=$'\t' read -r what id state; do
    case "$what:$id:$state" in
      claude:ok:*) ok 'No HanjiDeck connection is left in Claude Code' ;;
      claude:failed:*) caution "The Claude Code connection was not removed: $state"; info 'In ~/.claude/settings.json, delete the entries with 127.0.0.1:8775 or 127.0.0.1:8778.' ;;
      phone:*:restored) ok "The phone's screen settings are as they were ($id)" ;;
      phone:*:failed) again=0; tell=1; caution "The phone's screen settings could not be put back ($id)" ;;
      app:*:removed) app=1; ok "The HanjiDeck app was removed from the phone ($id)" ;;
      app:*:failed) app=1; again=0; caution "The HanjiDeck app could not be removed ($id). Remove it on the phone." ;;
      adb:missing:*) caution 'adb was not found, so nothing was done on the phone' ;;
      waiting:*) again=0; tell=1; caution "Phones not connected, with screen settings still to put back: $id" ;;
    esac
  done <"$work/lines"
  if [ "$apk" = 1 ] && [ "$app" = 0 ]; then again=0; caution 'No connected phone has the HanjiDeck app. If it is still there, remove it on the phone.'; fi
  if [ "$tell" = 1 ]; then timeout_step; fi
  return "$again"
}

main() {
  while [ $# -gt 0 ]; do
    asking=0
    case "$1" in
      --purge) purge=1 ;;
      --apk) apk=1 ;;
      --yes) ;;
      --phone)
        kind="${2:-}"
        case "$kind" in android|iphone|both) shift ;; *) echo '--phone takes android, iphone or both (see --help)' >&2; exit 2 ;; esac ;;
      -h|--help)
        printf '%s\n' 'Usage: uninstall.sh [--purge] [--apk] [--phone android|iphone|both] [--yes]' \
          'Remove the agent and its autostart entry, after putting back the phone and Claude Code settings it changed.' \
          'Settings are kept unless --purge is set. Use --apk to also remove the app from the connected phone.'
        exit 0 ;;
      *) echo "unknown option: $1 (see --help)" >&2; exit 2 ;;
    esac
    shift
  done
  if ! (: </dev/tty) 2>/dev/null; then asking=0; fi

  local plist=""
  if [ "$(uname -s)" = Darwin ]; then
    plist="$HOME/Library/LaunchAgents/com.hanjideck.agent.plist"
    base="$HOME/Library/Application Support/HanjiDeck"
    conf="$base"
  else
    base="${XDG_DATA_HOME:-$HOME/.local/share}/HanjiDeck"
    conf="${XDG_CONFIG_HOME:-$HOME/.config}/HanjiDeck"
  fi

  step 'Removing HanjiDeck'
  if [ "$asking" = 1 ]; then
    ask_phone
    if [ "$kind" != iphone ]; then
      info 'Connect the phone over USB and unlock it: the screen settings HanjiDeck changed are put back.'
      if ask 'Remove the HanjiDeck app from the phone too?' y; then apk=1; fi
    fi
    if ask 'Delete the settings and keys too? Kept, they are used again by a new install.' n; then purge=1; fi
  fi

  if [ -n "$plist" ]; then
    launchctl unload "$plist" 2>/dev/null || true
    rm -f "$plist" "$(dirname "$plist")/com.hanjideck.app.plist"
  elif command -v systemctl >/dev/null; then
    systemctl --user disable --now hanjideck.service 2>/dev/null || true
    rm -f "$HOME/.config/systemd/user/hanjideck.service"
    systemctl --user daemon-reload 2>/dev/null || true
  fi
  pkill -x HanjiDeck 2>/dev/null || true

  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  while :; do
    if ! undo; then
      if [ -x "$base/app/HanjiDeck" ]; then
        caution 'The installed version cannot put back the phone settings and the Claude Code connection by itself.'
        info 'If you connected Claude Code: in ~/.claude/settings.json, delete the entries with 127.0.0.1:8775 or 127.0.0.1:8778.'
        if [ "$kind" != iphone ]; then timeout_step; fi
      fi
      if [ "$apk" = 1 ]; then remove_phone_app >"$work/lines"; show_undo || true; fi
      break
    fi
    if ! show_undo || [ "$asking" = 0 ] || [ "$kind" = iphone ]; then break; fi
    ask 'Connect the phone and try again? It cannot be done once the program is gone.' y || break
  done

  rm -rf "$base/app" "$base/updates"
  if [ "$purge" = 1 ]; then
    rm -rf "$base" "$conf"
    rm -f "$HOME/.hanjideck-keys/settings-key" "$HOME/.hanjideck-keys/local-key" "$HOME/.hanjideck-keys/hook-key" "$HOME/.hanjideck-keys/wifi-key" "$HOME/.hanjideck-keys/webhook-key" \
      "$HOME/.hanjideck-keys/webapp-ca.pfx" "$HOME/.hanjideck-keys/webapp-cert.pfx" "$HOME/.hanjideck-keys/webapp-name.pfx"
    rmdir "$HOME/.hanjideck-keys" 2>/dev/null || true
    ok 'HanjiDeck removed, with its settings and keys.'
  else
    ok "HanjiDeck removed. The settings are kept: $conf"
  fi
  case "$kind" in
    iphone|both)
      step 'Two things to do on the iPhone'
      info '1. Hold HanjiDeck on the Home Screen and tap Delete App.'
      info '2. Settings > General > VPN & Device Management > HanjiDeck CA > Remove Profile.' ;;
  esac
  info "More: https://github.com/$repo/blob/main/manual/10-uninstall.md"
}

main "$@"
