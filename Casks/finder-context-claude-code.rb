cask "finder-context-claude-code" do
  version "1.0.0"
  sha256 :no_check

  url "https://github.com/code2child/finder-context-claude-code/releases/download/v#{version}/ClaudeCodeFinder-#{version}-universal.zip"
  name "Claude Code Finder"
  desc "Finder context menu to open folders directly in Claude Code Desktop or CLI"
  homepage "https://github.com/code2child/finder-context-claude-code"

  depends_on macos: ">= :ventura"

  app "ClaudeCodeFinder.app"

  postflight do
    system_command "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister",
                   args: ["-f", "#{appdir}/ClaudeCodeFinder.app"]
    system_command "/usr/bin/pluginkit",
                   args: ["-a", "#{appdir}/ClaudeCodeFinder.app/Contents/PlugIns/ClaudeCodeFinderExtension.appex"]
    system_command "/usr/bin/pluginkit",
                   args: ["-e", "use", "-i", "io.github.code2child.ClaudeCodeFinder.FinderSync"]
    system_command "/usr/bin/killall",
                   args: ["Finder"],
                   must_succeed: false
  end

  uninstall quit: "io.github.code2child.ClaudeCodeFinder",
            script: {
              executable: "/usr/bin/pluginkit",
              args: ["-e", "ignore", "-i", "io.github.code2child.ClaudeCodeFinder.FinderSync"],
              must_succeed: false,
            }

  zap trash: [
    "~/Library/Preferences/io.github.code2child.ClaudeCodeFinder.plist",
  ]
end
