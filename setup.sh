#!/usr/bin/env bash
set -euo pipefail

repo="nonameko2342/HanjiDeck-releases"
reports_page="https://nonameko2342.github.io/HanjiDeck-releases/report/"
package="com.hanjideck.panel"
settings_url="http://127.0.0.1:8775"

terms_date="2026-12-12"
yes=0; terms=0; kind=""; phone=1; serial=""; autostart=1; start=1; extras=1; version=""; dry=0
tmp=""

if [ -t 1 ]; then c_step=$'\033[36m'; c_ok=$'\033[32m'; c_warn=$'\033[33m'; c_err=$'\033[31m'; c_off=$'\033[0m'
else c_step=""; c_ok=""; c_warn=""; c_err=""; c_off=""; fi
step() { printf '\n%s==> %s%s\n' "$c_step" "$1" "$c_off"; }
info() { printf '    %s\n' "$1"; }
ok() { printf '    %sOK  %s%s\n' "$c_ok" "$1" "$c_off"; }
caution() { printf '    %s!   %s%s\n' "$c_warn" "$1" "$c_off"; }
die() {
  printf '\n%sSetup stopped: %s%s\n' "$c_err" "$1" "$c_off" >&2
  printf '%sHelp: https://github.com/%s/blob/main/manual/09-troubleshooting.md  -  issues: %s%s\n' "$c_err" "$repo" "$reports_page" "$c_off" >&2
  exit 1
}
have() { command -v "$1" >/dev/null 2>&1; }

tty_ok=0
if (: </dev/tty) 2>/dev/null; then tty_ok=1; fi

ask() {
  local question="$1" default="$2" hint answer
  if [ "$default" = y ]; then hint="[Y/n]"; else hint="[y/N]"; fi
  if [ "$yes" = 1 ] || [ "$tty_ok" = 0 ]; then
    if [ "$default" = y ]; then info "$question $hint -> yes (default)"; return 0; fi
    info "$question $hint -> no (default)"; return 1
  fi
  while :; do
    printf '    %s %s ' "$question" "$hint" >/dev/tty
    IFS= read -r answer </dev/tty || answer=""
    case "$answer" in
      "") if [ "$default" = y ]; then return 0; else return 1; fi ;;
      [Yy]|[Yy][Ee][Ss]) return 0 ;;
      [Nn]|[Nn][Oo]) return 1 ;;
    esac
  done
}

read_line() {
  local answer=""
  if [ "$yes" = 0 ] && [ "$tty_ok" = 1 ]; then
    printf '    %s ' "$1" >/dev/tty
    IFS= read -r answer </dev/tty || answer=""
  fi
  printf '%s' "$answer"
}

download() {
  if have curl; then curl -fsSL --retry 3 --proto '=https' --proto-redir '=https' -A hanjideck-setup -o "$2" "$1"
  else wget -q --https-only -U hanjideck-setup -O "$2" "$1"; fi
}

download_text() {
  if have curl; then curl -fsSL --retry 2 --proto '=https' -A hanjideck-setup "$1"
  else wget -q --https-only -U hanjideck-setup -O - "$1"; fi
}

local_up() {
  if have curl; then curl -fsS --max-time 2 "$settings_url/api/alive" >/dev/null 2>&1
  else wget -q -T 2 -O /dev/null "$settings_url/api/alive" 2>/dev/null; fi
}

sha256_of() {
  if have sha256sum; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

check_sum() {
  local name expected actual
  name="$(basename "$1")"
  expected="$(awk -v n="$name" '{ f = $2; sub(/^\*/, "", f); if (f == n) { print tolower($1); exit } }' "$2")"
  if [ -z "$expected" ]; then
    printf '%s\n' "$name is not listed in the release checksums." >&2
    return 1
  fi
  actual="$(sha256_of "$1" | tr 'A-F' 'a-f')"
  if [ "$actual" != "$expected" ]; then
    printf '%s\n' "$name does not match the release checksum (expected $expected, got $actual)." >&2
    return 1
  fi
  ok "$name matches the release checksum"
}

version_ge() {
  local IFS=. i x y
  local -a a b
  read -r -a a <<<"$1"
  read -r -a b <<<"$2"
  for i in 0 1 2; do
    x="${a[i]:-0}"; y="${b[i]:-0}"
    if [ "$x" -gt "$y" ]; then return 0; fi
    if [ "$x" -lt "$y" ]; then return 1; fi
  done
  return 0
}

release_pub='-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAETj3O/ZyrAq2YfeQXuIY1e2HTaaxfnHKD4e26McBgNXzr5mKdij8FtiEbett3mIzKKqAlN3vyT/MXXXEGV3K5UQ==
-----END PUBLIC KEY-----'
der_int() {
  local h="$1"
  while [ ${#h} -gt 2 ] && [ "${h:0:2}" = "00" ]; do h="${h:2}"; done
  case "${h:0:1}" in [89a-fA-F]) h="00$h" ;; esac
  printf '02%02x%s' $(( ${#h} / 2 )) "$h"
}
hex_to_bin() {
  local h="$1" i=0
  while [ $i -lt ${#h} ]; do printf "\\$(printf '%03o' "0x${h:$i:2}")"; i=$((i + 2)); done
}
check_signature() {
  have openssl || die "openssl is needed to check the release signature; install it and run setup again. Nothing was installed."
  local hex body
  hex="$(od -An -v -tx1 "$2" | tr -d ' \n')"
  [ ${#hex} -eq 128 ] || die "$(basename "$1") has no valid HanjiDeck release signature; nothing was installed."
  body="$(der_int "${hex:0:64}")$(der_int "${hex:64:64}")"
  hex_to_bin "$(printf '30%02x%s' $(( ${#body} / 2 )) "$body")" > "$2.der"
  printf '%s\n' "$release_pub" > "$2.pem"
  if openssl dgst -sha256 -verify "$2.pem" -signature "$2.der" "$1" >/dev/null 2>&1; then
    ok "$(basename "$1") is signed by the HanjiDeck release key"
  else
    die "$(basename "$1") is not signed by the HanjiDeck release key; nothing was installed."
  fi
}

latest_version() {
  local v=""
  v="$(download_text "https://api.github.com/repos/$repo/releases/latest" 2>/dev/null \
    | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)" || v=""
  if [ -z "$v" ] && have curl; then
    v="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest" 2>/dev/null | sed -n 's#.*/tag/##p')" || v=""
  fi
  printf '%s' "$v"
}

designated() {
  codesign -d -r- "$1" 2>&1 | sed -n 's/^designated => //p'
}
unzip_to() {
  mkdir -p "$2"
  if have unzip; then unzip -q -o "$1" -d "$2"
  elif have bsdtar; then bsdtar -xf "$1" -C "$2"
  elif have python3; then python3 -I -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$1" "$2"
  else die "cannot unpack the download: install unzip (for example: sudo apt install unzip) and run setup again."; fi
}

pm=""
apt_updated=0
detect_pm() {
  if [ "$os" = osx ]; then
    if have brew; then pm=brew; fi
    return
  fi
  for p in apt-get dnf pacman zypper; do
    if have "$p"; then pm="$p"; return; fi
  done
}

pkg_install() {
  local p failed=0
  for p in "$@"; do
    case "$pm" in
      brew) brew install "$p" >/dev/null || failed=1 ;;
      apt-get)
        if [ "$apt_updated" = 0 ]; then sudo apt-get update -qq || true; apt_updated=1; fi
        sudo apt-get install -y -qq "$p" >/dev/null || failed=1 ;;
      dnf) sudo dnf install -y -q "$p" >/dev/null || failed=1 ;;
      pacman) sudo pacman -S --needed --noconfirm "$p" >/dev/null || failed=1 ;;
      zypper) sudo zypper --non-interactive --quiet install "$p" >/dev/null || failed=1 ;;
      *) failed=1 ;;
    esac
  done
  return "$failed"
}

sudo_note() {
  if [ "$pm" != brew ] && [ "$(id -u)" != 0 ]; then
    have sudo || { caution "sudo is not available, so packages cannot be installed."; return 1; }
    info "This uses sudo ($pm); you may be asked for your password."
  fi
  return 0
}

find_adb() {
  local c
  if have adb; then command -v adb; return; fi
  for c in "$HOME/Android/Sdk/platform-tools/adb" "$HOME/Library/Android/sdk/platform-tools/adb" \
    /opt/homebrew/bin/adb /usr/local/bin/adb /usr/bin/adb /usr/lib/android-sdk/platform-tools/adb; do
    if [ -x "$c" ]; then printf '%s' "$c"; return; fi
  done
}

install_adb() {
  info 'adb (Android SDK Platform-Tools) is Google software under the Android SDK terms:'
  info 'https://developer.android.com/studio/releases/platform-tools'
  case "$pm" in
    brew) brew install --cask android-platform-tools >/dev/null || true ;;
    apt-get) if sudo_note; then pkg_install adb android-sdk-platform-tools-common || true; fi ;;
    dnf|zypper) if sudo_note; then pkg_install android-tools || true; fi ;;
    pacman) if sudo_note; then pkg_install android-tools android-udev || true; fi ;;
  esac
  if [ -n "$(find_adb)" ]; then return; fi
  local url dest
  if [ "$os" = osx ]; then url="https://dl.google.com/android/repository/platform-tools-latest-darwin.zip"; dest="$HOME/Library/Android/sdk"
  elif [ "$arch" = x64 ]; then url="https://dl.google.com/android/repository/platform-tools-latest-linux.zip"; dest="$HOME/Android/Sdk"
  else caution "Google offers adb for x64 Linux only; install your distribution's adb / android-tools package."; return; fi
  info "Downloading Google's platform tools to $dest/platform-tools ..."
  if download "$url" "$tmp/platform-tools.zip"; then unzip_to "$tmp/platform-tools.zip" "$dest"; fi
  chmod +x "$dest/platform-tools/adb" 2>/dev/null || true
}

offer_extras() {
  local missing="" reasons=""
  if [ "$os" = osx ]; then
    if ! have nowplaying-cli; then missing="nowplaying-cli"; reasons="nowplaying-cli (Now Playing for any app, with cover art)"; fi
    if [ -n "$missing" ] && [ "$pm" != brew ]; then
      info "Optional: $reasons. Install Homebrew (https://brew.sh), then: brew install nowplaying-cli"
      return
    fi
  else
    if ! have playerctl; then missing="playerctl"; reasons="playerctl (Now Playing and its controls)"; fi
    if ! have wpctl && ! have pactl; then
      case "$pm" in pacman) missing="$missing libpulse" ;; *) missing="$missing pulseaudio-utils" ;; esac
      reasons="$reasons, pactl (volume)"
    fi
    if ! have xprintidle && [ -n "${DISPLAY:-}" ]; then missing="$missing xprintidle"; reasons="$reasons, xprintidle (idle time on X11)"; fi
    if ! have rsvg-convert; then
      case "$pm" in pacman) missing="$missing librsvg" ;; dnf) missing="$missing librsvg2-tools" ;; zypper) missing="$missing rsvg-convert" ;; *) missing="$missing librsvg2-bin" ;; esac
      reasons="$reasons, rsvg-convert (app icons that are only SVG, as on KDE and GNOME)"
    fi
    if [ -n "$missing" ] && [ -z "$pm" ]; then info "Optional, from your package manager: ${reasons#, }"; return; fi
  fi
  [ -n "$missing" ] || { ok "All optional helpers are installed"; return; }
  info "Optional helpers for more widgets: ${reasons#, }"
  if [ "$dry" = 1 ]; then info "Would offer to install: $missing"; return; fi
  if ask "Install them now?" y; then
    if sudo_note && pkg_install $missing; then ok "Installed: $missing"
    else caution "Some could not be installed (not every distribution packages all of them); HanjiDeck works without them."; fi
  fi
}

unit="$HOME/.config/systemd/user/hanjideck.service"
plist="$HOME/Library/LaunchAgents/com.hanjideck.agent.plist"
app_login_plist="$HOME/Library/LaunchAgents/com.hanjideck.app.plist"

systemd_user() { have systemctl && systemctl --user show-environment >/dev/null 2>&1; }

remove_autostart() {
  if [ "$os" = linux ] && [ -f "$unit" ]; then
    systemctl --user disable hanjideck.service >/dev/null 2>&1 || true
    rm -f "$unit"
    info 'Removed the login service; HanjiDeck no longer starts at login.'
  fi
  if [ "$os" = osx ] && [ -f "$plist" ]; then
    rm -f "$plist"
    info 'Removed the login item; HanjiDeck no longer starts at login.'
  fi
  if [ "$os" = osx ] && [ -f "$app_login_plist" ]; then
    rm -f "$app_login_plist"
    info 'Removed the app'"'"'s "Start at Login"; HanjiDeck no longer starts at login.'
  fi
}

systemd_quote() {
  printf '"%s"' "$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/%/%%/g')"
}

xml_escape() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

stop_agent() {
  if [ "$os" = linux ] && systemd_user; then systemctl --user stop hanjideck.service 2>/dev/null || true; fi
  if [ "$os" = osx ] && [ -f "$plist" ]; then launchctl unload "$plist" 2>/dev/null || true; fi
  pkill -x HanjiDeck 2>/dev/null || true
  local i=0
  while pgrep -x HanjiDeck >/dev/null 2>&1 && [ "$i" -lt 40 ]; do sleep 0.25; i=$((i + 1)); done
}

write_autostart() {
  if [ "$os" = linux ]; then
    if ! systemd_user; then
      caution "No systemd user session here, so HanjiDeck cannot start at login automatically."
      caution "Add $app/HanjiDeck to your desktop's startup applications instead."
      return 1
    fi
    local unsafe=0
    case "$app$HOME${XDG_DATA_HOME:-}${XDG_CONFIG_HOME:-}" in *'$'*|*'
'*) unsafe=1 ;; esac
    case "$app" in *'"'*|*"'"*|*[\\]*) unsafe=1 ;; esac
    if [ "$unsafe" = 1 ]; then
      caution "The install or settings path contains \$, a quote, a backslash or a line break, which a systemd service cannot be given safely;"
      caution "add $app/HanjiDeck to your desktop's startup applications instead."
      remove_autostart
      return 1
    fi
    local env_lines="" v
    for v in XDG_DATA_HOME XDG_CONFIG_HOME; do
      if [ -n "${!v:-}" ]; then env_lines="${env_lines}Environment=$(systemd_quote "$v=${!v}")
"; fi
    done
    mkdir -p "$(dirname "$unit")"
    cat > "$unit" <<EOF
[Unit]
Description=HanjiDeck agent (desk panel on a spare phone)
After=graphical-session.target

[Service]
ExecStart=$(systemd_quote "$app/HanjiDeck")
Restart=on-failure
RestartSec=5
${env_lines}
[Install]
WantedBy=default.target
EOF
    systemctl --user daemon-reload
    systemctl --user enable hanjideck.service >/dev/null 2>&1
    ok "systemd user service: $unit"
  else
    mkdir -p "$(dirname "$plist")"
    rm -f "$app_login_plist"
    cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.hanjideck.agent</string>
  <key>ProgramArguments</key><array><string>$(xml_escape "$app/HanjiDeck")</string></array>
  <key>EnvironmentVariables</key><dict>
    <key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
</dict></plist>
EOF
    ok "launchd agent: $plist"
  fi
}

start_agent() {
  if [ "$os" = linux ] && [ -f "$unit" ] && systemd_user; then systemctl --user restart hanjideck.service && return; fi
  if [ "$os" = osx ] && [ -f "$plist" ]; then launchctl load "$plist" 2>/dev/null && return; fi
  nohup "$app/HanjiDeck" >/dev/null 2>&1 &
  disown 2>/dev/null || true
}

phone_help() {
  info 'On the phone (Android 5.0 or later):'
  info '  1. Settings > About phone: tap "Build number" seven times to turn on Developer options.'
  info '  2. Settings > System > Developer options: turn on "USB debugging".'
  info '     Xiaomi / Redmi / POCO: also turn on "Install via USB" and "USB debugging (Security settings)".'
  info '  3. Connect it with a data cable (some cables only charge) and unlock the screen.'
  info '  4. Answer "Allow USB debugging?" with Allow; tick "Always allow from this computer".'
}

linux_usb_help() {
  caution 'Linux does not let adb open the phone yet ("no permissions"). Usually one of these fixes it:'
  caution '  - the udev rules: Debian/Ubuntu android-sdk-platform-tools-common, Arch android-udev, Fedora android-tools;'
  caution "  - the plugdev group: sudo usermod -aG plugdev $USER, then log out and in again;"
  caution '  - unplug the phone and plug it in again, then: adb kill-server'
  caution '  Guide: https://developer.android.com/studio/run/device#setting-up'
}

read_usb_install_policy() {
  local config
  "$app/HanjiDeck" --print-install-dir --write-ignored-usb "$1" >/dev/null 2>&1 || return 1
  [ -f "$1" ] && return 0
  if [ "$os" = osx ]; then config="$HOME/Library/Application Support/HanjiDeck/config.json"
  else config="${XDG_CONFIG_HOME:-$HOME/.config}/HanjiDeck/config.json"; fi
  if [ -e "$config" ] || [ -L "$config" ]; then return 1; fi
  : > "$1"
}

select_phone() {
  local ignore_list="$1" wanted="$serial" devices available ready count answer
  "$adb" start-server >/dev/null 2>&1 || true
  while :; do
    if [ -n "$wanted" ] && grep -Fxq -- "$wanted" "$ignore_list"; then
      caution "$wanted is in HanjiDeck's ignored USB device list. Skipping the phone app." >&2
      return 0
    fi
    devices="$("$adb" devices 2>/dev/null | awk -F'\t' 'NF >= 2 { print $1 "\t" $2 }')"
    available="$(printf '%s\n' "$devices" | awk -F'\t' 'FILENAME == ARGV[1] { ignored[$0] = 1; next }
      NF >= 2 && !($1 in ignored)' "$ignore_list" -)"
    if [ -n "$devices" ] && [ -z "$available" ]; then
      caution 'All attached devices are ignored. Skipping the phone app.' >&2
      return 0
    fi
    devices="$available"
    if [ -n "$wanted" ]; then devices="$(printf '%s\n' "$devices" | awk -F'\t' -v s="$wanted" '$1 == s')"; fi
    ready="$(printf '%s\n' "$devices" | awk -F'\t' -v w="$wanted" '$2 == "device" && (w != "" || $1 !~ /^emulator-|:|\._tcp/) { print $1 }')"
    count="$(printf '%s' "$ready" | grep -c . || true)"
    if [ "$count" = 1 ]; then printf '%s' "$ready"; return; fi
    if [ "$count" -gt 1 ]; then
      caution "Several phones are connected: $(printf '%s' "$ready" | tr '\n' ' ')" >&2
      if [ "$yes" = 1 ] || [ "$tty_ok" = 0 ]; then caution 'Run setup again with --serial <id> to pick one; skipping the phone app.' >&2; return; fi
      wanted="$(read_line 'Type the serial of the phone to use (empty to skip):')"
      [ -n "$wanted" ] || return 0
      continue
    fi
    if [ -z "$devices" ]; then
      if [ -n "$wanted" ]; then caution "No phone with the serial $wanted is connected." >&2; else caution 'No phone is connected over USB yet.' >&2; fi
      phone_help >&2
    else
      printf '%s\n' "$devices" | while IFS="$(printf '\t')" read -r s state; do
        case "$state" in
          unauthorized) caution "$s: waiting for you to allow USB debugging on the phone (unlock it and tap Allow)." >&2 ;;
          offline) caution "$s: offline. Unplug it and plug it in again." >&2 ;;
          device) caution "$s: an emulator or a wireless connection, not used unless you pass --serial $s." >&2 ;;
          no\ permissions*) linux_usb_help >&2 ;;
          *) caution "$s: $state" >&2 ;;
        esac
      done
    fi
    if [ "$yes" = 1 ] || [ "$tty_ok" = 0 ]; then caution 'Skipping the phone app (no phone ready).' >&2; return; fi
    answer="$(read_line 'Press Enter to check again, or type S to skip the phone:')"
    case "$answer" in [Ss]|[Ss][Kk][Ii][Pp]) return ;; esac
    "$adb" reconnect offline >/dev/null 2>&1 || true
  done
}

auto_update_off() {
  [ -f "$1" ] || return 1
  (umask 077; awk '
    { line[NR] = $0; if ($0 ~ /"updates"[ \t]*:/) any = 1; if (!at && $0 ~ /^  "updates"[ \t]*:[ \t]*[{]/) at = NR }
    END {
      if (at) {
        for (i = at; i <= NR && !done; i++) {
          if (sub(/"auto"[ \t]*:[ \t]*(true|false)/, "\"auto\": false", line[i])) done = 1
          else if (line[i] ~ /[}]/) break
        }
        if (!done) done = sub(/[{]/, "{ \"auto\": false,", line[at])
      } else if (!any) {
        for (i = 1; i < NR && line[i] ~ /^[ \t\r]*$/;) i++
        if (line[i] ~ /^[ \t]*[{]/) done = sub(/[{]/, "{ \"updates\": { \"auto\": false },", line[i])
      }
      if (!done) exit 1
      for (i = 1; i <= NR; i++) print line[i]
    }' "$1" >"$tmp/config.json") || return 1
  cat "$tmp/config.json" >"$1"
}

install_phone_app() {
  local apk="$1" device="$2" older="$3" level out
  level="$("$adb" -s "$device" shell getprop ro.build.version.sdk 2>/dev/null | tr -d '\r[:space:]')"
  case "$level" in ''|*[!0-9]*) level=0 ;; esac
  if [ "$level" -gt 0 ] && [ "$level" -lt 21 ]; then
    caution "This phone runs Android API $level; HanjiDeck needs Android 5.0 (API 21) or later. The app was not installed."
    return 1
  fi
  info "Installing $(basename "$apk") on $device (the phone may ask you to confirm) ..."
  out="$("$adb" -s "$device" install -r "$apk" 2>&1)" || true
  case "$out" in *INSTALL_FAILED_VERSION_DOWNGRADE*)
    if [ "$older" = 1 ]; then
      info 'The phone has a newer HanjiDeck app, and Android does not let a lower version install over it.'
      info 'After removing it, permissions given on the phone and Wi-Fi pairing have to be set up again.'
    fi
    if [ "$older" = 0 ] || ! ask 'Remove it and install this version?' n; then
      ok 'The phone already has a newer HanjiDeck app; it was kept.'
      return 0
    fi
    out="$("$adb" -s "$device" uninstall "$package" 2>&1)" || true
    case "$out" in *Success*) ;; *)
      caution "The app on the phone could not be removed, so it was left as it is: $(printf '%s' "$out" | tr '\n' ' ')"
      return 1 ;;
    esac
    out="$("$adb" -s "$device" install -r "$apk" 2>&1)" || true
    case "$out" in *Success*) ;; *) caution 'The app was removed from the phone, but this version is not installed yet. See below, then run setup again.' ;; esac ;;
  esac
  case "$out" in
    *INSTALL_FAILED_UPDATE_INCOMPATIBLE*)
      caution 'The phone has a HanjiDeck app signed with a different key (for example one you built yourself).'
      caution 'It was left as it is, with its data. To switch to the release app, uninstall HanjiDeck on the phone'
      caution '(this deletes its settings) and run setup again.'
      return 1 ;;
    *INSTALL_FAILED_USER_RESTRICTED*|*INSTALL_FAILED_ABORTED*)
      caution 'The phone refused the installation. Confirm it on the phone; Xiaomi / Redmi / POCO phones also need'
      caution '"Install via USB" in Developer options. Then run setup again.'
      return 1 ;;
    *Success*) ;;
    *) caution "The app could not be installed: $(printf '%s' "$out" | tr '\n' ' ')"; return 1 ;;
  esac
  ok 'HanjiDeck app installed on the phone'
  "$adb" -s "$device" shell am start -n "$package/.MainActivity" >/dev/null 2>&1 || true
  return 0
}

confirm_terms() {
  local answer
  step 'Terms of use / 사용 조건'
  info 'HanjiDeck은 개인 용도로만 무료로 쓸 수 있어요. 업무·영업에 쓰거나, 복제·배포·판매하거나,'
  info '수정해서 다른 프로그램으로 만들거나 역설계하려면 먼저 허락을 받아야 해요.'
  info 'HanjiDeck is free for personal use only. Using it for work or business, copying, distributing,'
  info 'selling, modifying or reverse engineering it needs permission first.'
  info "전문 / Full terms: https://github.com/$repo/blob/main/LICENSE"
  if [ "$terms" = 1 ]; then ok 'Terms accepted (--accept-terms) / 사용 조건에 동의함'; return 0; fi
  if [ "$yes" = 1 ] || [ "$tty_ok" = 0 ]; then
    die 'setup needs you to accept the terms of use; for an unattended run add --accept-terms. / 사용 조건에 동의해야 설치할 수 있어요. 무인 설치는 --accept-terms를 붙여 주세요.'
  fi
  while :; do
    printf '    %s ' 'Do you accept the terms? / 사용 조건에 동의하나요? [y/N]' >/dev/tty
    IFS= read -r answer </dev/tty || answer=""
    case "$answer" in
      [Yy]|[Yy][Ee][Ss]) ok 'Terms accepted / 사용 조건에 동의함'; return 0 ;;
      ""|[Nn]|[Nn][Oo]) die 'you did not accept the terms of use, so nothing was downloaded or installed. / 사용 조건에 동의하지 않아 아무것도 받거나 설치하지 않았어요.' ;;
    esac
  done
}

choose_phone() {
  local answer
  if [ -n "$kind" ]; then return 0; fi
  if [ "$phone" = 0 ] || [ -n "$serial" ]; then kind=android; return 0; fi
  step 'Which phone will you use? / 어떤 폰을 쓰세요?'
  if [ "$yes" = 1 ] || [ "$tty_ok" = 0 ]; then
    info 'Setting up for Android (default). For an iPhone add --phone iphone. / 안드로이드로 설치해요 (기본값). 아이폰이면 --phone iphone을 붙여 주세요.'
    kind=android; return 0
  fi
  info '[1] Android phone or tablet / 안드로이드 폰·태블릿 (갤럭시 등)'
  info '[2] iPhone (in Safari, no app) / 아이폰 (앱 없이 사파리로 써요)'
  info '[3] Both / 둘 다'
  while [ -z "$kind" ]; do
    printf '    %s ' 'Type the number (Enter alone is 1) / 번호를 입력해 주세요 (그냥 Enter는 1):' >/dev/tty
    IFS= read -r answer </dev/tty || answer=""
    case "$answer" in
      ""|1) kind=android ;;
      2) kind=iphone ;;
      3) kind=both ;;
    esac
  done
}

main() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --yes|-y) yes=1 ;;
      --accept-terms) terms=1 ;;
      --phone)
        case "${2:-}" in android|iphone|both) kind="$2" ;; *) die "--phone takes android, iphone or both" ;; esac
        shift ;;
      --no-phone) phone=0 ;;
      --serial) [[ $# -ge 2 && -n $2 && $2 != -* ]] || die "--serial needs a value"; serial="$2"; shift ;;
      --no-autostart) autostart=0 ;;
      --no-start) start=0 ;;
      --no-extras) extras=0 ;;
      --version) [[ $# -ge 2 && -n $2 && $2 != -* ]] || die "--version needs a value"; version="$2"; shift ;;
      --dry-run) dry=1 ;;
      -h|--help) sed -n '2,21p' "$0" 2>/dev/null || echo "See https://github.com/$repo/blob/main/manual/02-install.md"; exit 0 ;;
      *) die "unknown option: $1 (see --help)" ;;
    esac
    shift
  done

  printf '\n%sHanjiDeck setup%s\n' "$c_step" "$c_off"
  if [ "$dry" = 1 ]; then printf '%sDry run: downloads and checks everything, changes nothing.%s\n' "$c_warn" "$c_off"; fi

  confirm_terms

  step 'Checking this computer'
  [ "$(id -u)" != 0 ] || die "do not run setup as root or with sudo. HanjiDeck runs as you (its settings, autostart and phone pairing belong to your account); setup asks for sudo itself when it installs packages."
  case "$(uname -s)" in
    Linux) os=linux ;;
    Darwin) os=osx ;;
    *) die "this script is for Linux and macOS; on Windows run setup.ps1 (see https://github.com/$repo/blob/main/manual/02-install.md)." ;;
  esac
  if [ "$os" = osx ]; then
    if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then arch=arm64; else arch=x64; fi
  else
    case "$(uname -m)" in
      x86_64|amd64) arch=x64 ;;
      aarch64|arm64) arch=arm64 ;;
      *) die "there is no HanjiDeck build for this CPU ($(uname -m)); x64 and arm64 are supported." ;;
    esac
    if [ -f /etc/alpine-release ] || case "$(ldd --version 2>&1 || true)" in *musl*) true ;; *) false ;; esac; then
      die "HanjiDeck's Linux builds need glibc; musl systems such as Alpine are not supported yet."
    fi
  fi
  have curl || have wget || die "curl or wget is needed to download HanjiDeck."
  have sha256sum || have shasum || die "sha256sum (coreutils) or shasum is needed to check the download."
  rid="$os-$arch"
  detect_pm
  ok "$( [ "$os" = osx ] && echo "macOS $(sw_vers -productVersion 2>/dev/null)" || echo "Linux $(uname -r)"), $arch${pm:+, package manager: $pm}"

  choose_phone
  if [ "$kind" = iphone ]; then phone=0; fi

  step 'Finding the release'
  local tag ver base
  tag="${version:-$(latest_version)}"
  [ -n "$tag" ] || die "could not find the latest release on GitHub. Check the internet connection, or pass --version 0.9.8."
  ver="${tag#v}"
  printf '%s' "$ver" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || die "unexpected version '$tag'."
  base="https://github.com/$repo/releases/download/v$ver"
  local latest="$ver" older=0
  if [ -n "$version" ]; then latest="$(latest_version)" || latest=""; latest="${latest#v}"; fi
  printf '%s' "$latest" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || latest=""
  if [ -n "$latest" ] && ! version_ge "$ver" "$latest"; then older=1; fi
  ok "HanjiDeck $ver ($rid)"
  if [ "$older" = 1 ]; then
    caution "This is an older version (the latest is $latest). It is a stopgap until the new version is fixed, so"
    caution 'unexpected problems may remain. Automatic updates are turned off, because they would bring the latest'
    caution 'version right back.'
  elif [ -z "$latest" ]; then
    caution "Could not find out the latest version. If $ver is an older one, turn off \"Install new releases"
    caution 'automatically" under Settings > Updates and info, or it changes to the latest.'
  fi

  tmp="$(mktemp -d "${TMPDIR:-/tmp}/hanjideck-setup.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT

  step "Downloading HanjiDeck $ver"
  local zip_name="HanjiDeck-$ver-$rid.zip" sums
  sums="$tmp/SHA256SUMS-$ver.txt"
  download "$base/SHA256SUMS-$ver.txt" "$sums" || die "release $ver was not found ($base)."
  download "$base/SHA256SUMS-$ver.txt.sig" "$sums.sig" || die "release $ver has no signature for its checksums; nothing was installed."
  check_signature "$sums" "$sums.sig"
  info "$zip_name (about 45 MB) ..."
  download "$base/$zip_name" "$tmp/$zip_name" || die "the download failed: $base/$zip_name"
  check_sum "$tmp/$zip_name" "$sums" || die "the agent download could not be verified. Nothing was installed."
  unzip_to "$tmp/$zip_name" "$tmp/agent"
  chmod +x "$tmp/agent/HanjiDeck"
  if [ "$os" = osx ]; then
    xattr -dr com.apple.quarantine "$tmp/agent" 2>/dev/null || true
    codesign --verify "$tmp/agent/HanjiDeck" >/dev/null 2>&1 || codesign --force --sign - "$tmp/agent/HanjiDeck" >/dev/null 2>&1 || true
  fi
  local out
  if ! out="$("$tmp/agent/HanjiDeck" --print-install-dir 2>&1)"; then
    die "this system cannot run the HanjiDeck $rid build: $out"
  fi
  app="$(printf '%s\n' "$out" | tail -n1)"
  case "$app" in /*/HanjiDeck/app) ;; *) die "unexpected install folder from the agent: $app" ;; esac
  local installed=""
  if [ -x "$app/HanjiDeck" ]; then installed="present"; fi
  if [ -f "$app/HanjiDeck.dll" ]; then
    info "Found a source install (scripts/install.sh): it is replaced by the self-contained release; settings stay."
  elif [ -n "$installed" ]; then
    info "Found an existing install in $app: it is replaced; settings stay."
  fi
  if [ "$os" = osx ]; then
    info 'The agent is signed with its own certificate, not an Apple Developer ID, so macOS may ask about it the first'
    info 'time: allow it to control Music or Spotify (Now Playing) and, once Wi-Fi is on, to accept incoming connections.'
    if [ -n "$installed" ] && [ "$(designated "$app/HanjiDeck")" != "$(designated "$tmp/agent/HanjiDeck")" ]; then
      info 'If you allowed it under Accessibility (shortcuts that press keys), allow it once more: macOS does not apply'
      info 'that to this build. In System Settings › Privacy & Security › Accessibility, remove HanjiDeck with −'
      info 'and add it again. Later updates keep the permission.'
    fi
  fi

  adb=""
  if [ "$kind" != iphone ]; then
    step 'Checking adb (needed for the USB connection to the phone)'
    adb="$(find_adb)"
    if [ -n "$adb" ]; then ok "$adb"
    else
      caution 'adb is not installed. Without it HanjiDeck still works over Wi-Fi, but cannot reach the phone over USB'
      caution '(wake it on plug-in, install and update the phone app, fall back to USB when Wi-Fi drops).'
      if [ "$dry" = 1 ]; then info 'Would offer to install it.'
      elif ask 'Install adb now?' y; then
        install_adb
        adb="$(find_adb)"
        if [ -n "$adb" ]; then ok "adb installed: $adb"; else caution 'adb could not be installed; HanjiDeck will work over Wi-Fi only until it is.'; fi
      fi
    fi
  fi

  if [ "$extras" = 1 ]; then
    step 'Optional helpers'
    offer_extras
  fi

  if [ "$dry" = 1 ]; then
    step 'Dry run finished'
    info "Would stop the running agent and install HanjiDeck $ver to $app (settings stay)."
    [ "$older" = 0 ] || info 'Would turn automatic updates off and keep a copy of the settings.'
    [ "$autostart" = 0 ] || info 'Would ask to start HanjiDeck at login.'
    [ "$phone" = 0 ] || info 'Would offer to install the app on a phone connected over USB.'
    info 'Nothing was changed.'
    return
  fi

  step "Installing to $app"
  stop_agent
  mkdir -p "$(dirname "$app")"
  rm -rf "$app.new" "$app.old"
  cp -R "$tmp/agent" "$app.new"
  if [ -d "$app" ]; then mv "$app" "$app.old"; fi
  if ! mv "$app.new" "$app"; then
    if [ -d "$app.old" ]; then mv "$app.old" "$app"; fi
    die "installing failed; the previous version was restored."
  fi
  rm -rf "$app.old"
  ok "HanjiDeck $ver installed"

  local config auto_off=0 copy
  if [ "$os" = osx ]; then config="$HOME/Library/Application Support/HanjiDeck/config.json"
  else config="${XDG_CONFIG_HOME:-$HOME/.config}/HanjiDeck/config.json"; fi
  { mkdir -p "$(dirname "$config")" && printf '%s\n' "$terms_date" >"$(dirname "$config")/terms-accepted"; } 2>/dev/null || true
  if [ "$older" = 1 ] && [ -f "$config" ]; then
    copy="$(dirname "$config")/config-before-$ver-$(date +%Y%m%d-%H%M%S).json"
    if cp -p "$config" "$copy"; then ok "A copy of your settings: $copy"; else caution 'Your settings could not be copied.'; fi
    if auto_update_off "$config"; then auto_off=1; fi
  fi

  if [ "$autostart" = 1 ]; then
    step 'Start at login'
    if ask 'Start HanjiDeck when you log in?' y; then write_autostart || true
    else remove_autostart; fi
  else
    remove_autostart
  fi

  local phone_done=0 device apk
  if [ "$phone" = 1 ]; then
    step 'Phone app'
    if [ -z "$adb" ]; then caution 'Skipped: adb is not installed.'
    elif ask 'Install the HanjiDeck app on a phone connected over USB now?' y; then
      info 'USB debugging lets an allowed computer control the phone. Allow only your own computers; you can'
      info 'revoke them under Developer options > "Revoke USB debugging authorisations".'
      local ignore_list="$tmp/ignored-usb-devices"
      if read_usb_install_policy "$ignore_list"; then device="$(select_phone "$ignore_list")"
      else caution 'Phone app skipped: this agent could not read the USB ignore settings.'; device=""; fi
      if [ -n "$device" ]; then
        apk="$tmp/HanjiDeck-$ver.apk"
        if ! download "$base/HanjiDeck-$ver.apk" "$apk"; then
          caution "Phone app skipped: the download failed ($base/HanjiDeck-$ver.apk)."
        elif ! check_sum "$apk" "$sums"; then
          caution 'Phone app skipped: the APK could not be verified.'
        elif install_phone_app "$apk" "$device" "$older"; then
          phone_done=1
        fi
      fi
    fi
  fi

  if [ "$start" = 0 ]; then
    step 'Done (not started)'
    info "Start it with \"$app/HanjiDeck\""
  else
    step 'Starting HanjiDeck'
    start_agent
    local i=0 up=0
    while [ "$i" -lt 30 ]; do
      sleep 0.7
      if local_up; then up=1; break; fi
      i=$((i + 1))
    done
    if [ "$up" = 1 ] && [ "$older" = 1 ] && [ "$auto_off" = 0 ] && auto_update_off "$config"; then auto_off=1; fi
    if [ "$up" = 1 ]; then
      if [ "$os" = osx ] || [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
        ok 'HanjiDeck is running, and its settings open in your browser'
        ("$app/HanjiDeck" >/dev/null 2>&1 &) || true
      else ok 'HanjiDeck is running'; fi
      info 'To open the settings again later, run this in a terminal / 나중에 설정 창을 다시 열려면 터미널에서:'
      info "  \"$app/HanjiDeck\""
    else
      caution "The agent did not answer. Its log: $(dirname "$app")/agent.log"
    fi
  fi

  if [ "$older" = 1 ] && [ "$auto_off" = 1 ]; then
    ok 'Automatic updates are off. To return to the new version, press Update at the top of the settings window,'
    info '    then turn "Install new releases automatically" back on under Settings > Updates and info.'
  elif [ "$older" = 1 ]; then
    caution 'Automatic updates could not be turned off: HanjiDeck may change to the latest version soon after it starts.'
    caution 'To stay on this version, turn off "Install new releases automatically" under Settings > Updates and info.'
  fi

  step 'Good to know'
  if [ "$phone_done" = 1 ]; then info 'Keep the phone plugged in: HanjiDeck wakes it and opens the panel.'
  elif [ "$phone" = 1 ]; then info 'Phone app later: plug the phone in and use Settings > Phone connection > Install the phone app, or run setup again.'; fi
  if [ "$kind" != iphone ]; then
    info 'Wi-Fi only: install the app from the release page on the phone, then on the computer open'
    info 'Settings > Phone connection > Connect without a cable > Pair a phone over Wi-Fi and scan the QR code.'
    if [ "$os" = linux ]; then info 'With a firewall (ufw, firewalld), Wi-Fi also needs TCP port 8776 open on your local network.'; fi
  fi
  if [ "$kind" != android ]; then
    info 'iPhone: in the settings window open Settings > Device > iPhone web app and click "Connect an iPhone".'
    info 'HanjiDeck restarts for a moment, then shows a QR code: scan it with the iPhone camera. The computer and the iPhone must be on the same router.'
    if [ "$os" = linux ]; then info 'With a firewall (ufw, firewalld), the iPhone also needs TCP port 8777 open on your local network.'; fi
    info "Connecting an iPhone, step by step (Korean): https://github.com/$repo/blob/main/manual/04-connections.md"
  fi
  info "Until Wi-Fi is on, HanjiDeck only listens on this computer. Every connection it makes: https://github.com/$repo/blob/main/manual/11-privacy.md"
  if [ "$older" = 1 ]; then info 'To repair it, run setup again with the same version. Without a version it installs the latest.'
  else info 'Updates: HanjiDeck updates itself from Settings. Run setup again any time to repair it.'; fi
  info "Uninstall: curl -fsSL https://raw.githubusercontent.com/$repo/main/scripts/uninstall.sh | bash"
}

main "$@"
