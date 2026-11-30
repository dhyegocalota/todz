# The todz menu bar item stays hidden while its switch in Allow in the Menu Bar is on
- Date: 2026-11-30
- Inspired by: the owner's 0.2.9 walk, where `/Applications/Todz.app` showed no menu bar item after a Reset Control Center and with its switch on; and 135,906 UUID-named plists found in `~/Library/Preferences` while hunting the cause
- Revisited: 2026-11-30 — still true

## Signal
The app runs, but its status item sits at x = -1, off screen. System Settings › Menu Bar › Allow in the Menu Bar shows Todz switched on. Turning that switch off and on leaves no trace in the ControlCenter log, while the same toggle on another app logs "Unblocking host". Reset Control Center… does not help. Separately, `~/Library/Preferences` holds tens of thousands of plists named by a bare UUID, holding keys such as `lastClosedDay` or `showsMorningGlance`.

## Cause
macOS 26 files a status item under the app that launched it. When an agent opens the app from its terminal (`open -a`, `open /Applications/Todz.app`), the responsible process is the terminal host, here Orca. ControlCenter then records `dev.todz.Todz` among Orca's `menuItemLocations` in `trackedApplications`, inside `~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences/group.com.apple.controlcenter.plist`. The owner keeps Orca switched off, so the todz item is blocked as Orca's, whatever the Todz switch says. The plists were a second, separate leak: the TodzKit tests opened a fresh `UserDefaults(suiteName: UUID)` per test and never deleted the file macOS writes for that suite.

## Do
- An agent never launches the owner's `/Applications/Todz.app` from a shell. It asks Finder to: `osascript -e 'tell application "Finder" to open POSIX file "/Applications/Todz.app"'`, so ControlCenter files the item under todz itself.
- When the item is already filed under another app, read `trackedApplications` (it needs Full Disk Access for the terminal host), take `dev.todz.Todz` out of that app's `menuItemLocations`, mark the `dev.todz.Todz` entry `isAllowed`, write it back with `defaults write <that plist without .plist> trackedApplications -data <hex>`, then `killall ControlCenter` and reopen todz through Finder. Never press Reset Control Center…: it does not clear this, and it resets every other app's layout.
- A test that needs its own defaults domain takes its name from `TestDomains.shared.newName()`. The name starts with `dev.todz.tests.`, and the domain and its plist are deleted when the test process exits.

## Anchor
- `apps/macos/TodzKit/Tests/TodzKitTests/EmptyDefaults.swift` (`TestDomains`, `removeTestDomain(named:)`)
- `apps/macos/TodzKit/Tests/TodzKitTests/TestDomainsTests.swift`
- `.claude/HARNESS.md` section 5, the line on launching the owner's app
