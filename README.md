<p align="center"><img src="logo.svg" width="72" alt="HanjiDeck"></p>

<h1 align="center">HanjiDeck</h1>

<p align="center">남는 폰을 PC 옆 책상 패널로 — 안드로이드·아이폰<br>Turn a spare phone into a desk panel for your PC — Android or iPhone</p>

<h3 align="center"><a href="https://nonameko2342.github.io/HanjiDeck-releases/#install">→ 설치 안내 · How to install</a></h3>

<p align="center">
  <a href="https://github.com/nonameko2342/HanjiDeck-releases/releases/latest">최신 판 · Latest release</a> ·
  <a href="manual/README.md">설명서 · Manual</a> ·
  <a href="https://nonameko2342.github.io/HanjiDeck-releases/versions/">과거 버전 · Older versions</a> ·
  <a href="https://nonameko2342.github.io/HanjiDeck-releases/#uninstall">지우기 · Uninstall</a> ·
  <a href="https://nonameko2342.github.io/HanjiDeck-releases/report/">제보·질문 · Report</a>
</p>

---

## 한국어

**[설치 안내 페이지](https://nonameko2342.github.io/HanjiDeck-releases/#install)에서 그림을 따라 하면 돼요.** 폰을 고르면 한 단계씩 보여 줘요. **안드로이드**는 폰에서 USB 디버깅 켜기 → PC에서 명령 한 줄 → 폰에서 허용 순서예요. 설치 명령이 PC 프로그램과 폰 앱을 함께 깔아 줘서 파일을 따로 받을 필요는 없어요.

**아이폰**은 앱 없이 사파리로 써요. PC에서 같은 명령을 실행하고 폰 종류를 물으면 아이폰(2)을 골라요. 설치한 뒤 설정 창의 세부 설정 › 기기 › 아이폰 웹 앱에서 연결해요 — [설명서 4장](manual/04-connections.md#아이폰-사파리-웹-앱).

**PC**는 Windows 10·11, Mac, 데스크톱 Linux(우분투처럼 화면이 있는 것)예요. 시놀로지 같은 NAS와 화면 없는 서버는 지원하지 않아요 — [Linux에서 다른 점](manual/02-install.md#linux에서-다른-점).

<details>
<summary>명령만 필요하면</summary>

Windows — PowerShell (관리자 권한 없이)

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.ps1 | iex
```

Mac · Linux — 터미널

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.sh | bash
```

받은 파일은 서명과 체크섬이 맞을 때만 설치돼요. 파일을 직접 받으려면 [설명서 2장](manual/02-install.md#파일을-직접-받을-때)을 봐 주세요.

</details>

### 지우기

PC에서 명령 한 줄이에요. 안드로이드든 아이폰이든 PC에서 하는 일은 같고, 지우기 전에 폰의 화면 설정과 Claude Code 연결을 원래대로 돌려요. 안드로이드는 폰을 USB로 연결해 두면 폰의 앱도 지울 수 있고, 아이폰은 홈 화면의 앱과 프로필을 직접 지워요 — [지우기 안내](https://nonameko2342.github.io/HanjiDeck-releases/#uninstall) · [설명서 10장](manual/10-uninstall.md).

Windows — PowerShell (관리자 권한 없이)

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.ps1 | iex
```

Mac · Linux — 터미널

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.sh | bash
```

**사용 조건**: 개인 용도로만 무료로 쓸 수 있어요. 회사 업무·영업에 쓰거나 복제·배포·판매·수정·역설계하려면 먼저 허락을 받아야 해요. 전문은 [`LICENSE`](LICENSE), 함께 쓰는 오픈 소스는 [`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt)에 있어요.

이 저장소에는 설치 파일·설치 스크립트·설명서만 있어요. 소스 코드는 없어요.

## English

**Follow the pictures on the [install page](https://nonameko2342.github.io/HanjiDeck-releases/#install).** Pick your phone there and it shows one step at a time. **Android**: turn on USB debugging on the phone → run one command on the PC → allow it on the phone. The command installs both the PC program and the phone app, so there is nothing else to download.

An **iPhone** uses Safari, with no app: run the same command on the PC and answer iPhone (2) when it asks which phone, then connect it under Settings › Device › iPhone web app in the settings window — [manual chapter 4](manual/04-connections.md#아이폰-사파리-웹-앱) (Korean).

The **PC** can be Windows 10 or 11, a Mac, or desktop Linux (with a screen, such as Ubuntu). A NAS such as Synology, or a server without a screen, is not supported — [what differs on Linux](manual/02-install.md#linux에서-다른-점) (Korean).

<details>
<summary>Just the commands</summary>

Windows — PowerShell (not as administrator)

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.ps1 | iex
```

Mac · Linux — Terminal

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.sh | bash
```

Downloads install only when their signature and checksums match.

</details>

### Uninstall

One command on the PC, the same for Android and iPhone. Before the program goes, it puts back the phone's screen settings and the Claude Code connection. Connect an Android phone over USB and its app can be removed too; on an iPhone, delete the Home Screen icon and the profile yourself — [how to uninstall](https://nonameko2342.github.io/HanjiDeck-releases/#uninstall) · [manual chapter 10](manual/10-uninstall.md) (Korean).

Windows — PowerShell (not as administrator)

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.ps1 | iex
```

Mac · Linux — Terminal

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/scripts/uninstall.sh | bash
```

**Terms of use**: free for personal use only. Using it for work or business, copying, distributing, selling, modifying or reverse engineering it needs permission first. Full text: [`LICENSE`](LICENSE); open-source components: [`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt).

This repository holds installers, install scripts and the manual only. There is no source code here.
