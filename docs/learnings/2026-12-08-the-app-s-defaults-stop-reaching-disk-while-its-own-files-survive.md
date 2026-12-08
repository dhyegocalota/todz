# The app's defaults stop reaching disk while its own files survive

- Date: 2026-12-08
- Inspired by: the owner's report after 0.4.0 updated to 0.4.2: settings gone, the notch switch off, the usage question asked again
- Revisited: 2026-12-08 — still true

## Signal
After an update or a relaunch, settings are back to their defaults and the usage question returns, while the session, the pending sign-in link and the cache in the same container are intact. The container's `Library/Preferences/<bundle id>.plist` keeps an old `lastLaunchedVersion` although every launch of a Release build writes it, restarting the user's `cfprefsd` flushes nothing, and a freshly launched Debug build reads its persistent domain as one AppKit key while the plist beside it holds every setting. Another sandboxed app on the same Mac kept writing its container plist. `defaults read` from Terminal says the domain does not exist for every sandboxed app, so it proves nothing.

## Cause
Not found: `cfprefsd` stopped reading and writing todz's container domains around 11:20 on 2026-12-08 on macOS 26.6.2, with the same code signature, entitlements and xattrs as a healthy app. Files the app writes itself were never affected.

## Do
Never trust `UserDefaults` alone for a setting the owner chose: `PreferenceArchive` mirrors each domain into a private file under Application Support and restores it at launch (ADR 0149), recovering from the container plist the first time. To check what the app really reads, look at the archive file, not `defaults read`.

## Anchor
`apps/macos/TodzKit/Sources/TodzKit/PreferenceArchive.swift`, `apps/macos/Todz/Shared/PreferenceKeeper.swift`, [ADR 0149](../adr/0149-the-settings-are-archived-in-a-private-file-beside-the-session-and-the-archive-wins-at-launch.md).
