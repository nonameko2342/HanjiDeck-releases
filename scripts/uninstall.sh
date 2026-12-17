#!/usr/bin/env bash
set -euo pipefail
purge=0; apk=0
for a in "$@"; do
  case "$a" in
    --purge) purge=1 ;;
    --apk) apk=1 ;;
    -h|--help)
      printf '%s\n' 'Usage: uninstall.sh [--purge] [--apk]' \
        'Remove the agent and its autostart entry. Settings are kept unless --purge is set.' \
        'Use --apk to also remove the app from the connected phone.'
      exit 0 ;;
    *) echo "unknown option: $a (see --help)" >&2; exit 2 ;;
  esac
done

if [ "$(uname -s)" = Darwin ]; then
  plist="$HOME/Library/LaunchAgents/com.hanjideck.agent.plist"
  launchctl unload "$plist" 2>/dev/null || true
  rm -f "$plist" "$(dirname "$plist")/com.hanjideck.app.plist"
  base="$HOME/Library/Application Support/HanjiDeck"
  conf="$base"
else
  if command -v systemctl >/dev/null; then
    systemctl --user disable --now hanjideck.service 2>/dev/null || true
    rm -f "$HOME/.config/systemd/user/hanjideck.service"
    systemctl --user daemon-reload 2>/dev/null || true
  fi
  base="${XDG_DATA_HOME:-$HOME/.local/share}/HanjiDeck"
  conf="${XDG_CONFIG_HOME:-$HOME/.config}/HanjiDeck"
fi
pkill -x HanjiDeck 2>/dev/null || true
rm -rf "$base/app" "$base/updates"
if [ "$purge" = 1 ]; then
  rm -rf "$base" "$conf"
  rm -f "$HOME/.hanjideck-keys/local-key" "$HOME/.hanjideck-keys/hook-key" "$HOME/.hanjideck-keys/wifi-key" "$HOME/.hanjideck-keys/webhook-key" \
    "$HOME/.hanjideck-keys/webapp-ca.pfx" "$HOME/.hanjideck-keys/webapp-cert.pfx"
  rmdir "$HOME/.hanjideck-keys" 2>/dev/null || true
fi
if [ "$apk" = 1 ] && command -v adb >/dev/null; then adb uninstall com.hanjideck.panel || true; fi
echo "HanjiDeck removed."
