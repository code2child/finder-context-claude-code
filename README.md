<div align="center">

# Claude Code Finder

**Open any folder as a Claude Code project directly from the macOS Finder root context menu.**

[![macOS](https://img.shields.io/badge/macOS-13.0%2B-black?logo=apple)](https://www.apple.com/macos/)
[![Architecture](https://img.shields.io/badge/Arch-Universal%20(arm64%20%7C%20x86__64)-blue)](https://github.com/code2child/finder-context-claude-code/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![CI](https://github.com/code2child/finder-context-claude-code/actions/workflows/ci.yml/badge.svg)](https://github.com/code2child/finder-context-claude-code/actions/workflows/ci.yml)

[English](README.md) · [한국어](README.ko.md)

</div>

---

## Why Claude Code Finder?

macOS Automator Services live inside a nested `Services ›` submenu. **Claude Code Finder** implements a native **Finder Sync Extension** (`com.apple.FinderSync`) so your actions appear **directly in the root right-click menu** with an icon — just like *Add to Gemini*.

### Context Menu Actions

Right-click any folder (or empty space inside a folder) in Finder:

| Menu Item | Action |
| :--- | :--- |
| **Add to Claude Code** | Opens the folder directly in the **Claude Desktop** app (`claude://code/new?folder=...`) |
| **Open Claude CLI in Terminal** | Launches your terminal at the folder and runs `claude` CLI automatically |

---

## Features

- **Root-level Finder Context Menu** — No nested `Quick Actions ›` or `Services ›` submenus.
- **Dual Workflow** — Launch either **Claude Desktop** or **Claude Code CLI** in one click.
- **Smart Terminal Detection** — Automatically detects running or installed terminals in order: **iTerm2**, **Ghostty**, **Warp**, **Terminal.app** (or pin your favorite in the settings window).
- **Universal Binary** — Native Swift build supporting both **Apple Silicon (`arm64`)** and **Intel (`x86_64`)**.
- **Zero Background Overhead** — `LSUIElement` utility app launches only on demand when invoking CLI mode.

---

## Installation

### Option 1: Build & Install Locally (Recommended)

Building locally avoids macOS Gatekeeper quarantine prompts and automatically registers the Finder extension.

```bash
git clone https://github.com/code2child/finder-context-claude-code.git
cd finder-context-claude-code
make install
```

> **Prerequisites:** macOS 13.0+ and Xcode Command Line Tools (`xcode-select --install`).

### Option 2: Download Pre-built DMG / ZIP

1. Download `ClaudeCodeFinder-1.0.0-universal.dmg` (or `.zip`) from the [Releases](https://github.com/code2child/finder-context-claude-code/releases) page.
2. Drag `ClaudeCodeFinder.app` into `/Applications`.
3. Because the release binary is ad-hoc signed, clear the quarantine attribute before first launch:

```bash
xattr -cr /Applications/ClaudeCodeFinder.app
open /Applications/ClaudeCodeFinder.app
```

### Option 3: Homebrew Cask

```bash
brew tap code2child/finder-context-claude-code https://github.com/code2child/finder-context-claude-code
brew install --cask --no-quarantine finder-context-claude-code
```

---

## Enable the Finder Extension

If the menu does not appear immediately after installation, enable it in **System Settings**:

- **macOS 15 (Sequoia) or later:**  
  `System Settings` → `General` → `Login Items & Extensions` → **Extensions** (`By Category` → `Finder`) → Enable **Add to Claude Code**
- **macOS 13 – 14 (Ventura / Sonoma):**  
  `System Settings` → `Privacy & Security` → `Extensions` → `Finder Extensions` → Enable **Add to Claude Code**

You can also open `/Applications/ClaudeCodeFinder.app` directly to access the **Open Finder Extension Settings** button and choose your preferred terminal.

---

## Architecture

```text
Finder Right-Click
  └── ClaudeCodeFinderExtension.appex (Sandboxed Finder Sync Extension)
        ├── "Add to Claude Code"
        │     └── NSWorkspace.open("claude://code/new?folder=...") ──▶ Claude.app
        └── "Open Claude CLI in Terminal"
              └── NSWorkspace.open("claudefinder://terminal?path=...")
                    └── ClaudeCodeFinder.app (Host Utility)
                          └── iTerm2 / Ghostty / Warp / Terminal.app ──▶ cd <dir> && claude
```

---

## Development & Packaging

```bash
make build      # Build Universal Binary (arm64 + x86_64) into ./build/
make install    # Build, install to /Applications, and register via pluginkit
make package    # Create .dmg, .zip, and SHA256SUMS.txt in ./dist/
make uninstall  # Unregister Finder extension and remove app
```

---

## License

MIT © [code2child](LICENSE)
