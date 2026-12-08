# 0149. The settings are archived in a private file beside the session, and the archive wins at launch

- Status: Accepted (the loop's call)
- Date: 2026-12-08
- Deciders: Claude (the build loop's call, on the owner's report of 2026-12-08: "você não PODE perder as settings depois de um update", "não pode perder o ativar notch", "ao atualizar, não pede novamente pra share stats se já foi clicado")

The loop's call: the app's settings keep living in `UserDefaults`, where every preference type and every `@AppStorage` already reads them, and a `PreferenceArchive` per defaults domain (the app's own and the App Group's, which holds the language) mirrors the whole persistent domain into a binary property list written through `PrivateFile` under the app's Application Support folder, the folder that holds the session and the cache. The `PreferenceKeeper` is the app delegate's first property, so it restores every archive with `setPersistentDomain` before any other property reads a setting; from launch it saves every archive half a second after the last `UserDefaults.didChangeNotification` and once more on termination. When an archive exists it is the truth: it replaces the domain, so a stale domain cannot bring back a cleared key such as an acknowledged update note. With no archive yet, the domain's own plist in the container (or the App Group's) is read directly, so the first launch recovers what the defaults no longer serve. An empty domain never overwrites an archive, and an unreadable archive is logged and left to the next save.

Why: on the owner's Mac, after 0.4.0 updated to 0.4.2, the container's `dev.todz.Todz.plist` still carried `lastLaunchedVersion` 0.4.0 and no notch key, although 0.4.2 writes `lastLaunchedVersion` at every launch and restarting `cfprefsd` flushed nothing; the session file, the pending sign-in link and the cache in the same container survived every update. So defaults written by the updated app never reached disk, and the next launch read an older or empty domain: the notch switch off, the usage question asked again. Files the app writes itself have never been lost.

Rejected: moving every preference type off `UserDefaults` (twenty types, every `@AppStorage` and the widgets' App Group reads would change for the same result); saving on every change without the half-second pause (a window resize writes its frame on every step, and each archive write syncs to disk); restoring only the keys the domain lacks (a stale domain would win over the newer archive).

Consequences: a setting the owner changed is on disk within half a second and survives an update, a relaunch and a `cfprefsd` that drops writes. The first launch of the build that brings the archive recovers the settings from the last plist that reached disk; a change made after that plist stopped being written is lost once. See [the learning](../learnings/2026-12-08-the-app-s-defaults-stop-reaching-disk-while-its-own-files-survive.md).

## Revisit when

The cause of the lost defaults writes is found and fixed upstream, or the settings move to the server.
