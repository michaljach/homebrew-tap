cask "coffee" do
  version "1.3.0"
  sha256 "053adee73f9423e2a51a99ab12f7b3cb90d731a21e43b0c7d2dd00998fe46e0d"

  url "https://github.com/michaljach/coffee/releases/download/v#{version}/Coffee-#{version}.zip"
  name "Coffee"
  desc "Menu bar toggle to prevent sleep, even with the lid closed"
  homepage "https://github.com/michaljach/coffee"

  depends_on macos: :monterey

  app "Coffee.app"

  # Single sudo prompt at install: add a tiny root LaunchDaemon that applies
  # `pmset -a disablesleep 0|1` when Coffee writes to a user-owned state file, so toggling never
  # prompts and no sudoers rule is needed. The installer also removes the old 1.2 sudoers rule.
  # Then clear quarantine, since the app is ad-hoc signed rather than notarized.
  postflight_steps do
    run "/bin/zsh",
        args: ["{{appdir}}/Coffee.app/Contents/Resources/install-daemon.sh", "{{user}}"],
        sudo: true
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/Coffee.app"],
        sudo:         true,
        must_succeed: false,
        print_stderr: false
  end

  uninstall launchctl: "com.michaljach.coffee.daemon",
            quit:      "com.michaljach.coffee",
            script:    {
              executable:   "/usr/bin/pmset",
              args:         ["-a", "disablesleep", "0"],
              sudo:         true,
              must_succeed: false,
            },
            delete:    [
              "/etc/sudoers.d/coffee",
              "/Library/Application Support/Coffee/wanted",
              "/Library/LaunchDaemons/com.michaljach.coffee.daemon.plist",
            ],
            rmdir:     "/Library/Application Support/Coffee"
end
