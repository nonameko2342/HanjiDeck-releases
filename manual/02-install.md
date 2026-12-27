# 2. 설치

[목차](README.md) · 이전: [시작하기](01-start.md) · 다음: [처음 연결](03-first-connection.md)

설치 명령은 안드로이드와 아이폰이 같아요. 설치를 시작하면 **어떤 폰을 쓰는지** 물어요.

- **안드로이드** (그냥 Enter): 설치하기 전에 폰에서 **USB 디버깅**을 켜고 USB 케이블로 PC에 꽂아 두면, 앱까지 한 번에 깔아 줘요. 켜는 방법은 [처음 연결](03-first-connection.md)에 있어요.
- **아이폰** (2): 아이폰에 깔 것이 없어서 PC에만 설치해요. adb와 폰 앱은 묻지도, 깔지도 않아요. 설치한 뒤 [연결 방법 › 아이폰](04-connections.md#아이폰-사파리-웹-앱)을 따라 해요.
- **둘 다** (3): 안드로이드처럼 설치하고, 끝에 아이폰 연결 방법도 알려 줘요.

## Windows

PowerShell을 **관리자 권한 없이** 열고 실행해요.

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.ps1 | iex
```

## Linux · macOS

`sudo` 없이 내 계정으로 실행해요. 패키지를 깔아야 할 때만 먼저 물어보고 `sudo`를 써요.

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.sh | bash
```

### Linux에서 다른 점

**화면과 브라우저가 있는 데스크톱 Linux**에서 써요. 실제 Linux PC에서는 아직 확인하지 못했어요. 안 되면 [제보](https://nonameko2342.github.io/HanjiDeck-releases/report/)로 알려 주세요.

| | |
|---|---|
| 지원하는 곳 | x64·ARM64 데스크톱 배포판, glibc 2.27 이상 (우분투 18.04부터) |
| 지원하지 않는 곳 | 시놀로지·QNAP 같은 **NAS**, 화면 없는 **서버** |
| 설치되지 않는 곳 | Alpine처럼 glibc가 아닌 배포판 |

NAS와 서버를 지원하지 않는 까닭은 설정 창이 그 컴퓨터의 브라우저로만 열리기 때문이에요.

- **못 하는 것**: 화면 꾸미기, Wi-Fi 연결, 아이폰 연결. 모두 설정 창에서 해요.
- **될 수도 있는 것**: 안드로이드를 USB로 꽂으면 설정 창 없이 연결되어 기본 화면은 나올 수 있어요. 다만 NAS에서 USB 기기를 쓸 권한이 따로 필요할 수 있고, 실제로 되는지는 확인하지 못했어요. 시놀로지는 DSM 7.2 이상이어야 켜져요.

NAS의 온도나 남은 용량을 보고 싶으면 HanjiDeck은 PC에 두고 NAS가 [웹훅](07-rules-webhooks.md#다른-pc서버에서-보내기)으로 값을 보내게 해 주세요.

Windows와 다른 기능도 있어요.

- **Linux에서 안 되는 것**: 전원 제어(절전·다시 시작·끄기), 전원 관리 옵션, 클립보드 기록, 기기 마이크를 PC 마이크로 쓰기
- **모니터 밝기**: KDE Plasma 6.2 이상에서만 돼요.
- **따로 깔아야 하는 것**: 재생 중인 음악은 `playerctl`, 볼륨은 `wpctl`이나 `pactl`이 있어야 해요. 없으면 설치 스크립트가 깔지 물어요. 단축키로 키를 누르려면 X11은 `xdotool`, Wayland는 `ydotool`(또는 `wtype`)을 직접 깔아요.

### 설정 창 다시 열기 (Linux · macOS)

Linux와 macOS에는 트레이 아이콘이 없어요. HanjiDeck이 켜져 있을 때 터미널에서 한 번 더 실행하면 설정 창이 열려요.

| | |
|---|---|
| macOS | `"$HOME/Library/Application Support/HanjiDeck/app/HanjiDeck"` |
| Linux | `~/.local/share/HanjiDeck/app/HanjiDeck` |

한 번 열면 그 브라우저에서는 `http://127.0.0.1:8775` 로도 열리니 즐겨찾기에 넣어 두세요. 30일 넘게 열지 않으면 다시 잠겨서 위의 명령으로 한 번 열어야 해요.

## 설치 스크립트가 하는 일

HanjiDeck 폴더 밖의 일을 하기 전에는 먼저 물어봐요.

1. 이 PC를 확인하고, 어떤 폰을 쓰는지 물은 뒤 최신 HanjiDeck 판을 찾아요.
2. 에이전트를 내려받고, **운영자 서명과 체크섬**이 맞는지 확인해요. 맞지 않으면 아무것도 설치하지 않아요.
3. 안드로이드를 쓰면 adb(구글의 안드로이드 연결 도구)가 없을 때 깔아요. Windows에서는 winget으로, 안 되면 구글에서 받아요.
4. 에이전트를 설치해요. Windows에서는 `%LOCALAPPDATA%\HanjiDeck\app`에 들어가고, 설정(`%APPDATA%\HanjiDeck`)은 그대로 둬요.
5. 시작 메뉴에 HanjiDeck을 넣고, PC를 켤 때 같이 켤지 물어요. 안드로이드를 쓰면 USB로 연결된 기기에 앱을 깔아요. 그다음 에이전트를 켠 뒤 설정 창을 열어요.

설치 스크립트는 다시 실행해도 돼요. 새 판으로 바꾸거나 설치를 고쳐 줘요. 아이폰만 쓰다가 안드로이드도 쓰게 되면, 다시 실행해서 안드로이드나 둘 다를 골라요.

**사용 조건**: HanjiDeck은 개인 용도로만 무료로 쓸 수 있어요. 설치 스크립트는 무엇을 내려받기 전에 사용 조건을 보여 주고 동의(`y`)를 물어요. 그냥 Enter를 누르거나 `n`이면 아무것도 받지 않고 끝나요. 설치할 때 동의했으면 설정 창은 다시 묻지 않아요. 설치 스크립트 없이 파일을 직접 받았거나 사용 조건이 바뀌었으면 설정 창이 처음 열릴 때 물어요. 사용 조건 전문은 설정 창의 ‘안내’와 릴리스의 `LICENSE` 파일에 있어요.

## 알아 두기

- Windows용 에이전트에는 코드 서명이 없어서, SmartScreen이나 백신이 경고할 수 있어요. Windows 11의 스마트 앱 컨트롤이 켜져 있으면 실행되지 않아요 — Windows 조건과 끄는 방법은 [문제 해결](09-troubleshooting.md#스마트-앱-컨트롤이-hanjideck을-막아요)에 있어요. 설치 스크립트가 확인한 체크섬은 운영자 키로 서명된 목록에서 온 것이라, 공개한 파일 그대로라는 것을 보여 줘요.
- 명령 대신 [릴리스](https://github.com/nonameko2342/HanjiDeck-releases/releases/latest)에서 파일을 직접 받아도 돼요. 어느 파일을 받을지는 아래 [파일을 직접 받을 때](#파일을-직접-받을-때)에 있어요.

### 설치 스크립트 옵션

| Windows | Linux · macOS | 하는 일 |
|---|---|---|
| `-Phone <종류>` | `--phone <종류>` | 어떤 폰을 쓰는지 묻지 않고 정해요: `android`, `iphone`(adb와 폰 앱을 건너뜀), `both` |
| `-NoPhone` | `--no-phone` | 안드로이드 기기에 앱을 깔지 않아요 (Wi-Fi로만 쓸 기기) |
| `-Serial <id>` | `--serial <id>` | 기기가 여러 대일 때 쓸 기기 (`adb devices`에 나오는 이름) |
| `-NoAutostart` | `--no-autostart` | PC를 켤 때 같이 켜지 않아요 |
| `-NoStart` | `--no-start` | 설치만 하고 켜지 않아요 |
| `-Version <x.y.z>` | `--version <x.y.z>` | 최신 대신 이 판을 설치해요. 최신보다 낮으면 자동 업데이트를 꺼요 — [과거 버전 페이지](https://nonameko2342.github.io/HanjiDeck-releases/versions/)에 버전마다 명령이 있어요 |
| `-DryRun` | `--dry-run` | 내려받고 확인만 하고, 아무것도 바꾸지 않아요 |
| `-AcceptTerms` | `--accept-terms` | 사용 조건에 동의한 것으로 하고 묻지 않아요 (무인 설치용 — 먼저 사용 조건을 읽어 주세요) |
| `-Yes` | `--yes` | 모든 질문에 기본 답을 써요 (무인 설치용). 폰 종류는 안드로이드가 기본이에요. 사용 조건은 `-AcceptTerms`가 따로 있어야 해요 |

Windows에서 옵션을 붙이려면 이렇게 실행해요.

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.ps1))) -Phone iphone
```

## 파일을 직접 받을 때

PC에는 **설치 스크립트를 권해요.** 내 PC에 맞는 판을 알아서 고르고, 서명·체크섬 확인과 연결 기기의 앱 설치까지 해 줘요. 직접 받은 에이전트도 풀어서 실행할 수 있지만, 에이전트 자동 업데이트·시작 메뉴·PC를 켤 때 같이 켜기는 설치 스크립트로 깐 것만 돼요.

[릴리스](https://github.com/nonameko2342/HanjiDeck-releases/releases/latest)에서 내 기기에 맞는 파일 하나를 받아요. `<판>` 자리에는 `1.0.0` 같은 판 번호가 들어가요.

| 내 기기 | 받을 파일 |
|---|---|
| Windows PC (대부분) | `HanjiDeck-<판>-win-x64.zip` |
| Windows PC — ARM (Windows 11) | `HanjiDeck-<판>-win-arm64.zip` |
| Mac — Apple 칩 (M1·M2·M3 …) | `HanjiDeck-<판>-osx-arm64.zip` |
| Mac — 인텔 | `HanjiDeck-<판>-osx-x64.zip` |
| Linux PC (대부분) | `HanjiDeck-<판>-linux-x64.zip` |
| Linux PC — ARM 64비트 | `HanjiDeck-<판>-linux-arm64.zip` |
| 연결 기기 (안드로이드 5.0 이상) | `HanjiDeck-<판>.apk` |
| 아이폰 | 받을 파일 없음 — 사파리로 써요 ([연결 방법 › 아이폰](04-connections.md#아이폰-사파리-웹-앱)) |

**내 PC 종류 알아보기**

- Windows: 설정 › 시스템 › 정보의 **시스템 종류**가 'x64 기반 프로세서'면 `win-x64`, 'ARM 기반 프로세서'면 `win-arm64`예요.
- Mac: Apple 메뉴 › **이 Mac에 관하여**에 '칩 Apple M…'이 보이면 `osx-arm64`, '프로세서 … Intel …'이면 `osx-x64`예요.
- Linux: 터미널에서 `uname -m`을 실행해 `x86_64`가 나오면 `linux-x64`, `aarch64`면 `linux-arm64`예요.

**연결 기기의 앱(APK)**: USB로 연결할 기기는 받지 않아도 돼요. 설치 스크립트가 USB로 앱을 깔고, 새 판도 PC가 깔아 줘요 ([업데이트](08-updates.md)). Wi-Fi로만 쓸 기기는 그 기기의 브라우저에서 APK를 받아 설치해요. 처음이면 기기가 ‘출처를 알 수 없는 앱’ 설치를 허용할지 물어요.

**나머지 파일**

- `SHA256SUMS-<판>.txt`·`SHA256SUMS-<판>.txt.sig`: 파일이 공개한 그대로인지 확인하는 체크섬 목록과 운영자 서명이에요. 설치 스크립트와 자동 업데이트가 써요.
- `LICENSE`·`THIRD-PARTY-NOTICES.txt`: 사용 조건과 함께 쓰는 오픈 소스 고지예요.

직접 받은 파일을 확인하려면 체크섬을 구해서 `SHA256SUMS-<판>.txt`의 같은 이름 줄과 비교해요 (대소문자는 상관없어요).

| PC | 명령 |
|---|---|
| Windows (PowerShell) | `Get-FileHash .\HanjiDeck-<판>-win-x64.zip -Algorithm SHA256` |
| macOS | `shasum -a 256 HanjiDeck-<판>-osx-arm64.zip` |
| Linux | `sha256sum HanjiDeck-<판>-linux-x64.zip` |

---

[목차](README.md) · 이전: [시작하기](01-start.md) · 다음: [처음 연결](03-first-connection.md)
