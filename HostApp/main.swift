import Cocoa

enum TerminalChoice: String, CaseIterable {
    case auto = "auto"
    case iterm = "iTerm"
    case ghostty = "Ghostty"
    case terminal = "Terminal"
    case warp = "Warp"

    var displayName: String {
        switch self {
        case .auto: return "자동 감지 (실행 중 / 설치된 터미널)"
        case .iterm: return "iTerm2"
        case .ghostty: return "Ghostty"
        case .terminal: return "Terminal.app"
        case .warp: return "Warp"
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private let prefKey = "PreferredTerminal"
    private var handledURLOnLaunch = false
    private var window: NSWindow?
    private var popup: NSPopUpButton?

    func application(_ application: NSApplication, open urls: [URL]) {
        handledURLOnLaunch = true
        for url in urls {
            handleURL(url)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if self.window == nil {
                NSApp.terminate(nil)
            }
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if !self.handledURLOnLaunch {
                self.showSettingsWindow()
            }
        }
    }

    private func handleURL(_ url: URL) {
        guard url.scheme == "claudefinder",
              url.host == "terminal",
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let path = components.queryItems?.first(where: { $0.name == "path" })?.value,
              !path.isEmpty else {
            return
        }
        openClaudeCLI(at: path)
    }

    private func shellQuote(_ path: String) -> String {
        return "'" + path.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    private func appleScriptEscape(_ text: String) -> String {
        return text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    private func detectTerminal() -> TerminalChoice {
        let saved = UserDefaults.standard.string(forKey: prefKey)
        if let raw = saved, let choice = TerminalChoice(rawValue: raw), choice != .auto {
            return choice
        }

        let runningApps = NSWorkspace.shared.runningApplications.compactMap { $0.bundleIdentifier }
        if runningApps.contains("com.googlecode.iterm2") { return .iterm }
        if runningApps.contains("com.mitchellh.ghostty") { return .ghostty }
        if runningApps.contains("com.apple.Terminal") { return .terminal }
        if runningApps.contains("dev.warp.Warp-Stable") { return .warp }

        let fm = FileManager.default
        if fm.fileExists(atPath: "/Applications/iTerm.app") { return .iterm }
        if fm.fileExists(atPath: "/Applications/Ghostty.app") { return .ghostty }
        if fm.fileExists(atPath: "/Applications/Warp.app") { return .warp }
        return .terminal
    }

    private func runAppleScript(_ source: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", source]
        try? process.run()
        process.waitUntilExit()
    }

    private func openClaudeCLI(at folderPath: String) {
        let quotedPath = shellQuote(folderPath)
        let shellCmd = "cd \(quotedPath) && claude"
        let terminal = detectTerminal()

        switch terminal {
        case .iterm:
            let escaped = appleScriptEscape(shellCmd)
            let script = """
            tell application "iTerm"
                activate
                if (count of windows) = 0 then
                    create window with default profile command "/bin/zsh -lc \\"\(escaped); exec /bin/zsh -l\\""
                else
                    tell current window
                        create tab with default profile command "/bin/zsh -lc \\"\(escaped); exec /bin/zsh -l\\""
                    end tell
                end if
            end tell
            """
            runAppleScript(script)

        case .ghostty:
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            process.arguments = [
                "-na", "/Applications/Ghostty.app",
                "--args", "-e", "/bin/zsh", "-lc", "\(shellCmd); exec /bin/zsh -l"
            ]
            try? process.run()

        case .warp:
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            process.arguments = ["-a", "/Applications/Warp.app", folderPath]
            try? process.run()

        case .terminal, .auto:
            let escaped = appleScriptEscape(shellCmd)
            let script = """
            tell application "Terminal"
                activate
                do script "\(escaped)"
            end tell
            """
            runAppleScript(script)
        }
    }

    private func showSettingsWindow() {
        NSApp.setActivationPolicy(.regular)
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 210),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        win.title = "Claude Code Finder 설정"
        win.center()

        let content = NSView(frame: win.contentView!.bounds)

        let titleLabel = NSTextField(labelWithString: "Finder 우클릭 메뉴: Add to Claude Code")
        titleLabel.font = NSFont.boldSystemFont(ofSize: 14)
        titleLabel.frame = NSRect(x: 24, y: 162, width: 372, height: 22)
        content.addSubview(titleLabel)

        let descLabel = NSTextField(wrappingLabelWithString: "우클릭 메뉴가 보이지 않으면 아래 버튼을 눌러 Finder 확장 프로그램에서 'Add to Claude Code'를 활성화하세요.")
        descLabel.font = NSFont.systemFont(ofSize: 12)
        descLabel.textColor = .secondaryLabelColor
        descLabel.frame = NSRect(x: 24, y: 112, width: 372, height: 42)
        content.addSubview(descLabel)

        let termLabel = NSTextField(labelWithString: "CLI 실행 터미널:")
        termLabel.font = NSFont.systemFont(ofSize: 12)
        termLabel.frame = NSRect(x: 24, y: 74, width: 110, height: 20)
        content.addSubview(termLabel)

        let popupBtn = NSPopUpButton(frame: NSRect(x: 136, y: 70, width: 260, height: 26))
        for choice in TerminalChoice.allCases {
            popupBtn.addItem(withTitle: choice.displayName)
            popupBtn.lastItem?.representedObject = choice.rawValue
        }
        let saved = UserDefaults.standard.string(forKey: prefKey) ?? TerminalChoice.auto.rawValue
        if let idx = TerminalChoice.allCases.firstIndex(where: { $0.rawValue == saved }) {
            popupBtn.selectItem(at: idx)
        }
        popupBtn.target = self
        popupBtn.action = #selector(terminalChanged(_:))
        self.popup = popupBtn
        content.addSubview(popupBtn)

        let extButton = NSButton(title: "Finder 확장 설정 열기", target: self, action: #selector(openExtensionSettings(_:)))
        extButton.bezelStyle = .rounded
        extButton.frame = NSRect(x: 24, y: 20, width: 170, height: 32)
        content.addSubview(extButton)

        let closeButton = NSButton(title: "닫기", target: self, action: #selector(closeApp(_:)))
        closeButton.bezelStyle = .rounded
        closeButton.frame = NSRect(x: 316, y: 20, width: 80, height: 32)
        content.addSubview(closeButton)

        win.contentView = content
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = win
    }

    @objc private func terminalChanged(_ sender: NSPopUpButton) {
        if let raw = sender.selectedItem?.representedObject as? String {
            UserDefaults.standard.set(raw, forKey: prefKey)
        }
    }

    @objc private func openExtensionSettings(_ sender: Any?) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["x-apple.systempreferences:com.apple.ExtensionsPreferences"]
        try? process.run()
    }

    @objc private func closeApp(_ sender: Any?) {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
