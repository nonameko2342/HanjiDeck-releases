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
| `-Purge` | 설정(`%APPDATA%\HanjiDeck`)과 HanjiDeck의 키도 지워요 |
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
| `--purge` | 설정·로그·받은 웹훅 값도 지워요 |
| `--apk` | 연결된 기기에서 HanjiDeck 앱도 지워요 |

옵션은 `bash -s -- --purge --apk`처럼 붙여요.

## 연결 기기

앱은 연결 기기에서 직접 지워도 돼요. USB 디버깅 허용을 지우려면 개발자 옵션의 **USB 디버깅 권한 승인 취소**를 눌러요.

---

[목차](README.md) · 이전: [문제 해결](09-troubleshooting.md) · 다음: [개인정보](11-privacy.md)
