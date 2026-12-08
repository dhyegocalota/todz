# 0153. An update window floats above every other window until the update session ends

- Status: Accepted (the loop's call)
- Date: 2026-12-08
- Deciders: Claude (the build loop's call, on the owner's report of 2026-12-08: "ao clicar atualizar, a tela de update tem que ficar no foreground em evidência sem ir pra trás")
- Inspired by: [0072](0072-the-mac-app-downloads-from-todz-app-as-a-development-signed-dmg-with-an-ssh-signature-and-updates-through-sparkle.md), [0074](0074-closing-the-window-keeps-todz-in-the-menu-bar-as-an-accessory-app-behind-a-setting-on-by-default.md)

The loop's call: an update session starts when the owner asks to check for updates, when Sparkle is about to show an update it handles itself, or when it is about to show a modal alert, and ends when Sparkle finishes the session. From start to end, the app activates and every visible Sparkle update window (the update alert, the download and install status, the permission prompt, matched by their window controller classes) is raised to the floating level and ordered front, checked after each pass of the event loop. A window Sparkle opens mid-session, such as the status window that replaces the alert after "Install Update", is raised as soon as it shows.

Why: the menu bar app turns accessory when no main window is open (ADR 0074), so the alert closing to make way for the status window left no window, made the app inactive and dropped the status window behind the owner's other apps.

Rejected: only activating the app before the check (the window that replaces the alert still fell behind); switching the dock icon on for the session (a dock icon the owner did not ask for, and the window could still be covered).

## Revisit when

Sparkle renames its window controllers, or ships a user driver option that keeps its windows in front.
