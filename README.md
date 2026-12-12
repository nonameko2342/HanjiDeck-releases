# HanjiDeck

남는 안드로이드 폰을 PC 옆 책상 패널로. — Turn a spare Android phone into a desk panel for your PC.

이 저장소에는 **설치 파일과 설치 스크립트만** 있어요. 소스 코드는 없어요.
This repository holds **installers and install scripts only**. There is no source code here.

- 소개 · Overview: https://nonameko2342.github.io/HanjiDeck-releases/
- 받기 · Download: [최신 릴리스 · Latest release](https://github.com/nonameko2342/HanjiDeck-releases/releases/latest)
- 설명서 · Manual: [manual/README.md](manual/README.md) (한국어 · Korean; English later)

## 설치 · Install

폰에서 개발자 옵션 › USB 디버깅을 켜고 USB 케이블로 PC에 꽂은 뒤 실행하세요.
Turn on Developer options › USB debugging on the phone, plug it into the PC, then run:

Windows (PowerShell, 관리자 권한 없이 · not as administrator)

```powershell
irm https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.ps1 | iex
```

Linux · macOS

```sh
curl -fsSL https://raw.githubusercontent.com/nonameko2342/HanjiDeck-releases/main/setup.sh | bash
```

설치 스크립트는 받은 파일이 운영자 서명·체크섬과 맞을 때만 설치해요.
The install script installs a download only when it matches the operator's signature and checksums.

## 사용 조건 · Terms of use

HanjiDeck은 **개인 용도로만** 무료로 쓸 수 있어요. 회사 업무나 영업에 쓰거나, 복제·배포·판매하거나, 수정해서 다른 프로그램으로 만들거나 역설계하려면 먼저 허락을 받아야 해요. 설치할 때 동의를 물어요. 전문은 [`LICENSE`](LICENSE), 함께 쓰는 오픈 소스는 [`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt)에 있어요.

HanjiDeck is free for **personal use only**. Using it for work or business, copying, distributing, selling, changing it into another program or reverse engineering it needs permission first. Setup asks you to accept the terms. Full text: [`LICENSE`](LICENSE); open-source components: [`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt).
