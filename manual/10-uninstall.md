# 10. 지우기

[목차](README.md) · 이전: [문제 해결](09-troubleshooting.md) · 다음: [개인정보](11-privacy.md)

PC에서 명령 한 줄을 실행해요. **안드로이드든 아이폰이든 PC에서 하는 일은 같아요.** 프로그램을 지우기 전에 폰의 화면 설정과 Claude Code 연결을 원래대로 돌려요.

실행하면 세 가지를 물어요. 그냥 Enter를 누르면 괄호 안의 답이에요.

1. 어떤 폰을 쓰셨어요? (안드로이드)
2. 폰의 HanjiDeck 앱도 지울까요? (예) — 안드로이드일 때만
3. 설정과 키도 지울까요? (아니오) — 남겨 두면 다시 설치했을 때 그대로 이어서 써요

## Windows

PowerShell에서 실행해요(관리자 권한 없이).

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.ps1 | iex
```

## Mac · Linux

터미널에서 실행해요. `sudo`는 붙이지 않아요. 안내는 영어로 나와요.

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.sh | bash
```

## 안드로이드 폰

명령을 실행하기 전에 폰을 **USB로 연결하고 화면 잠금을 풀어 두세요**. HanjiDeck이 바꾼 화면 설정(화면 자동 꺼짐 시간, 충전 중 켜 두기, 화면 보호기)을 되돌려요.

- 폰을 연결하지 않았으면 연결하고 다시 해 볼지 물어요. 프로그램을 지운 뒤에는 되돌릴 수 없어요.
- 이미 지웠는데 **폰 화면이 5초 만에 꺼진다면** 폰의 설정 › 디스플레이 › **화면 자동 꺼짐 시간**을 다시 정해 주세요. 1.10.0까지는 지울 때 이 설정을 되돌리지 않았어요.
- 앱은 폰에서 직접 지워도 돼요. USB 디버깅 허용을 지우려면 개발자 옵션의 **USB 디버깅 권한 승인 취소**를 눌러요.

## 아이폰

아이폰의 앱과 프로필은 PC에서 지울 수 없어서 두 가지를 직접 해요.

1. 홈 화면의 HanjiDeck을 길게 누르고 **앱 삭제**를 눌러요.
2. 설정 › 일반 › **VPN 및 기기 관리**에서 **HanjiDeck CA**를 누르고 **프로필 제거**를 눌러요. 인증서 신뢰 설정의 HanjiDeck CA도 함께 사라져요.

PC의 HanjiDeck은 계속 쓰고 그 아이폰만 그만 쓴다면 세부 설정 › 기기 › 케이블 없이 연결의 기기 목록에서도 지워요.

## 묻지 않고 지우기

옵션을 붙이면 묻지 않아요.

| Windows | Mac · Linux | 하는 일 |
|---|---|---|
| `-Yes` | `--yes` | 프로그램만 지워요. 설정과 폰의 앱은 남겨요 |
| `-Purge` | `--purge` | 설정과 HanjiDeck의 키(아이폰 웹 앱의 도장 포함)도 지워요 |
| `-Apk` | `--apk` | USB로 연결된 안드로이드 폰의 앱도 지워요 |
| `-Phone iphone` | `--phone iphone` | 아이폰에서 할 두 가지를 보여 줘요 (`both`는 둘 다) |

예: 모두 지우기

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.ps1))) -Purge -Apk
```

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.sh | bash -s -- --purge --apk
```

## 지운 뒤에도 남는 것

- **Windows 방화벽의 허용 목록**: 케이블 없이 연결이나 아이폰 웹 앱을 켰다면 이름이 남아요. Windows 보안 › 방화벽 및 네트워크 보호 › **방화벽에서 앱 허용** › **설정 변경**에서 HanjiDeck을 골라 **제거**를 눌러요. 관리자 권한이 필요해요.
- **adb**(안드로이드 연결 도구): 다른 프로그램도 쓸 수 있어서 남겨 둬요. 설치할 때 winget으로 깔았다면 `winget uninstall Google.PlatformTools`로 지워요.
- **Claude Code 설정의 백업**: Claude Code와 연결했다면 사용자 폴더의 `.claude` 안에 `settings.json.hanjideck.bak`이 남아요. 연결을 지우기 바로 전의 내 설정이에요. 필요 없으면 지워도 돼요.

---

[목차](README.md) · 이전: [문제 해결](09-troubleshooting.md) · 다음: [개인정보](11-privacy.md)
