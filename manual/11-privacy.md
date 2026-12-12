# 11. 개인정보

[목차](README.md) · 이전: [지우기](10-uninstall.md)

HanjiDeck은 계정이 없고, 사용 기록을 모아 보내지 않아요.

## 연결 기기와 PC

- USB 케이블로 연결하면 케이블 안에서만 주고받아요.
- 케이블 없이 연결하면 이 PC와 연결 기기 사이를 **비밀 키로 암호화한 HTTPS**로 주고받아요. 이 기능을 켜기 전에는 HanjiDeck이 이 PC 안에서만 연결을 받아요.
- 연결 기기는 무엇을 눌렀는지만 보내고, 명령은 이 PC 안에서만 돌아요.

## 바깥과 주고받는 것

아래는 그 기능을 쓸 때만 연결해요.

| 언제 | 어디와 | 무엇을 |
|---|---|---|
| 업데이트 확인 (6시간마다) | GitHub | 새 버전이 있는지, 받을 파일 |
| 날씨·대기질 위젯이 페이지에 있을 때 | Open-Meteo | 정해 둔 지역의 날씨 |
| 환율 위젯을 쓸 때 | Frankfurter | 환율 |
| 가사 위젯에서 가사 찾기를 켰을 때 | LRCLIB | 지금 나오는 곡의 가사 |
| 게임 목록 위젯이 Steam 밖의 게임 표지를 찾을 때 | Steam 상점 | 게임 이름으로 찾은 표지 그림 |
| AI 사용 한도 위젯이나 사용 한도 규칙이 있을 때 | Anthropic | 이 PC의 Claude Code 로그인으로 읽는 사용 한도 |
| GitHub 위젯·규칙을 쓸 때 | GitHub | 리뷰 요청·알림·별 수 |
| Discord에 연결했을 때 | Discord | 로그인 확인, 프로필 그림 |
| Spotify에 연결했을 때 | Spotify | 재생 목록·대기열, 곡 표지 |
| 캘린더를 넣었을 때 | 넣은 ICS 주소 | 일정 |
| Ping 주소를 넣었을 때 | 넣은 주소 | 응답 시간 재기 |
| 마이크 **준비하기**를 눌렀을 때 | GitHub | scrcpy-server 파일 |

- 날씨·환율은 연결 기기가 직접 받거나, 기기가 인터넷에 못 나가면 PC를 거쳐 받아요.
- Discord는 이 PC의 Discord 앱과 PC 안에서 이야기하고, 로그인할 때만 discord.com과 연결해요.

## 설치할 때

설치 스크립트는 GitHub에서 HanjiDeck 파일을 받고, adb가 없으면 winget이나 구글에서 받아요.

## 이 PC에 남는 것

- 설정: Windows는 `%APPDATA%\HanjiDeck`
- 프로그램·로그: Windows는 `%LOCALAPPDATA%\HanjiDeck`
- 연결에 쓰는 키: `%USERPROFILE%\.hanjideck-keys`

연결에 쓰는 키는 설정 파일이 아니라 키 폴더에 따로 있어요. 설정 파일에도 단축키 명령, 캘린더 주소, Discord 앱의 비밀 값처럼 남이 보면 안 되는 것이 들어 있어요. 키 폴더와 설정 파일 모두 다른 사람에게 보이지 않게 보관해 주세요.

---

[목차](README.md) · 이전: [지우기](10-uninstall.md)
