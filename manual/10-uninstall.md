# 10. 지우기

[목차](README.md) · 이전: [문제 해결](09-troubleshooting.md) · 다음: [개인정보](11-privacy.md)

## Windows

PowerShell에서 실행해요. 아무 옵션 없이 실행하면 프로그램만 지우고 설정은 남겨요.

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.ps1)))
```

| 옵션 | 하는 일 |
|---|---|
| (없음) | 에이전트를 끄고, 시작 메뉴·Windows 시작 시 실행 바로 가기와 `%LOCALAPPDATA%\HanjiDeck`를 지워요 |
| `-Purge` | 설정(`%APPDATA%\HanjiDeck`)과 HanjiDeck의 키(아이폰 웹 앱의 도장 포함)도 지워요 |
| `-Apk` | USB로 연결된 기기에서 HanjiDeck 앱도 지워요 (adb가 있을 때) |

예: 모두 지우기

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.ps1))) -Purge -Apk
```

## Linux · macOS

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.sh | bash
```

| 옵션 | 하는 일 |
|---|---|
| (없음) | 에이전트와 자동 시작 항목을 지워요. 설정은 남겨요 |
| `--purge` | 설정·로그·받은 웹훅 값과 HanjiDeck의 키(아이폰 웹 앱의 도장 포함)도 지워요 |
| `--apk` | 연결된 기기에서 HanjiDeck 앱도 지워요 |

옵션은 `bash -s -- --purge --apk`처럼 붙여요.

## 연결 기기

앱은 연결 기기에서 직접 지워도 돼요. USB 디버깅 허용을 지우려면 개발자 옵션의 **USB 디버깅 권한 승인 취소**를 눌러요.

## 아이폰

1. 홈 화면의 HanjiDeck을 길게 누르고 **앱 삭제**를 눌러요.
2. 설정 › 일반 › **VPN 및 기기 관리**에서 **HanjiDeck CA**를 누르고 **프로필 제거**를 눌러요. 인증서 신뢰 설정의 HanjiDeck CA도 함께 사라져요.
3. PC를 계속 쓴다면 세부 설정 › 기기 › 케이블 없이 연결의 기기 목록에서 그 아이폰을 지워요.

---

[목차](README.md) · 이전: [문제 해결](09-troubleshooting.md) · 다음: [개인정보](11-privacy.md)
