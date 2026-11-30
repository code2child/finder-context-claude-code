import Cocoa
import FinderSync

class FinderSync: FIFinderSync {
    private let claudeIcon: NSImage? = {
        let bundle = Bundle(for: FinderSync.self)
        if let img = bundle.image(forResource: "claude-icon") {
            img.size = NSSize(width: 16, height: 16)
            img.isTemplate = false
            return img
        }
        return nil
    }()

    private let terminalIcon: NSImage? = {
        if let img = NSImage(systemSymbolName: "terminal", accessibilityDescription: "Terminal") {
            img.size = NSSize(width: 16, height: 16)
            return img
        }
        return nil
    }()

    override init() {
        super.init()
        var urls: Set<URL> = [URL(fileURLWithPath: "/")]
        if let volumes = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: nil, options: [.skipHiddenVolumes]) {
            urls.formUnion(volumes)
        }
        FIFinderSyncController.default().directoryURLs = urls
    }

    private func resolveTargetDirectory() -> URL? {
        let controller = FIFinderSyncController.default()
        if let selected = controller.selectedItemURLs(), let first = selected.first {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: first.path, isDirectory: &isDir) {
                return isDir.boolValue ? first : first.deletingLastPathComponent()
            }
            return first
        }
        return controller.targetedURL()
    }

    private func encodeQueryValue(_ value: String) -> String {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=+?;:/?#[]@!$'()*,")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .contextualMenuForItems || menuKind == .contextualMenuForContainer else {
            return nil
        }
        guard resolveTargetDirectory() != nil else {
            return nil
        }

        let menu = NSMenu(title: "Claude Code")

        let desktopItem = NSMenuItem(
            title: "Add to Claude Code",
            action: #selector(openInClaudeDesktop(_:)),
            keyEquivalent: ""
        )
        desktopItem.target = self
        desktopItem.image = claudeIcon
        menu.addItem(desktopItem)

        let cliItem = NSMenuItem(
            title: "Open Claude CLI in Terminal",
            action: #selector(openClaudeCLIInTerminal(_:)),
            keyEquivalent: ""
        )
        cliItem.target = self
        cliItem.image = terminalIcon ?? claudeIcon
        menu.addItem(cliItem)

        return menu
    }

    @objc private func openInClaudeDesktop(_ sender: AnyObject?) {
        guard let dir = resolveTargetDirectory() else { return }
        let encodedPath = encodeQueryValue(dir.path)
        guard let url = URL(string: "claude://code/new?folder=\(encodedPath)&source=finder") else { return }
        NSWorkspace.shared.open(url)
    }

    @objc private func openClaudeCLIInTerminal(_ sender: AnyObject?) {
        guard let dir = resolveTargetDirectory() else { return }
        let encodedPath = encodeQueryValue(dir.path)
        guard let url = URL(string: "claudefinder://terminal?path=\(encodedPath)") else { return }
        NSWorkspace.shared.open(url)
    }
}
