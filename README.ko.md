<div align="center">

# Claude Code Finder

**macOS Finder 우클릭 최상위 메뉴에서 원하는 폴더를 바로 Claude Code 프로젝트로 열어주는 확장 프로그램**

[![macOS](https://img.shields.io/badge/macOS-13.0%2B-black?logo=apple)](https://www.apple.com/macos/)
[![Architecture](https://img.shields.io/badge/Arch-Universal%20(arm64%20%7C%20x86__64)-blue)](https://github.com/code2child/finder-context-claude-code/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![CI](https://github.com/code2child/finder-context-claude-code/actions/workflows/ci.yml/badge.svg)](https://github.com/code2child/finder-context-claude-code/actions/workflows/ci.yml)

[English](README.md) · [한국어](README.ko.md)

</div>

---

## 개요

macOS Automator 서비스는 `Services ›` 하위 메뉴에 숨겨져 있어 매번 찾아 들어가야 합니다. **Claude Code Finder**는 네이티브 **Finder Sync Extension**(`com.apple.FinderSync`)으로 구현되어, *Add to Gemini*처럼 **Finder 우클릭 최상위 컨텍스트 메뉴**에 아이콘과 함께 바로 표시됩니다.

### 제공 메뉴

Finder에서 폴더(또는 폴더 내 빈 공간)를 우클릭하면 다음 두 메뉴가 나타납니다.

| 메뉴 이름 | 동작 |
| :--- | :--- |
| **Add to Claude Code** | **Claude 데스크톱 앱**에서 해당 폴더를 Claude Code 프로젝트로 바로 엽니다 (`claude://code/new?folder=...`) |
| **Open Claude CLI in Terminal** | 터미널을 열고 해당 폴더로 이동한 뒤 `claude` CLI를 즉시 실행합니다 |

---

## 주요 기능

- **최상위 컨텍스트 메뉴** — `Quick Actions ›`나 `Services ›` 하위가 아닌 우클릭 메뉴에 바로 노출됩니다.
- **데스크톱 앱 + CLI 동시 지원** — 상황에 따라 Claude 앱 또는 터미널 CLI를 선택해 실행할 수 있습니다.
- **터미널 자동 감지 및 설정** — 실행 중이거나 설치된 터미널(**iTerm2**, **Ghostty**, **Warp**, **Terminal.app**)을 자동 감지하며, 앱을 직접 실행해 원하는 터미널을 고정할 수 있습니다.
- **Universal Binary** — Apple Silicon(`arm64`) 및 Intel(`x86_64`) Mac을 모두 지원합니다.

---

## 설치 방법

### 방법 1: 소스 빌드 및 원클릭 설치 (추천)

로컬에서 직접 빌드하면 macOS Gatekeeper 차단 경고 없이 바로 설치 및 확장 등록이 완료됩니다.

```bash
git clone https://github.com/code2child/finder-context-claude-code.git
cd finder-context-claude-code
make install
```

> **요구 사항:** macOS 13.0 이상, Xcode Command Line Tools (`xcode-select --install`)

### 방법 2: 릴리즈 DMG / ZIP 다운로드

1. [Releases](https://github.com/code2child/finder-context-claude-code/releases) 페이지에서 `ClaudeCodeFinder-1.0.0-universal.dmg` (또는 `.zip`)를 다운로드합니다.
2. `ClaudeCodeFinder.app`을 `/Applications` 폴더로 드래그합니다.
3. 공증되지 않은 Ad-hoc 서명 앱이므로 첫 실행 전 아래 명령어로 검역 속성을 해제해 주세요.

```bash
xattr -cr /Applications/ClaudeCodeFinder.app
open /Applications/ClaudeCodeFinder.app
```

### 방법 3: Homebrew Cask

```bash
brew tap code2child/finder-context-claude-code https://github.com/code2child/finder-context-claude-code
brew install --cask --no-quarantine finder-context-claude-code
```

---

## Finder 확장 활성화

설치 직후 우클릭 메뉴가 보이지 않는 경우 **System Settings(시스템 설정)**에서 확장을 켜 주세요.

- **macOS 15 (Sequoia) 이상:**  
  `System Settings` → `General` → `Login Items & Extensions` → **Extensions** (`By Category` → `Finder`) → **Add to Claude Code** 켜기
- **macOS 13 – 14 (Ventura / Sonoma):**  
  `System Settings` → `Privacy & Security` → `Extensions` → `Finder Extensions` → **Add to Claude Code** 켜기

`/Applications/ClaudeCodeFinder.app`을 직접 실행하면 **Finder 확장 설정 열기** 버튼과 **CLI 실행 터미널 선택** 창을 바로 사용할 수 있습니다.

---

## 제거 방법

```bash
make uninstall
```

---

## 라이선스

MIT © [code2child](LICENSE)
