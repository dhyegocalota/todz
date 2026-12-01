# 0130. The menu bar and the widgets never say which agent made a task, and the window still does

- Status: Accepted (the loop's call)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the owner's order of 2026-12-01: "no menubar não preciso ver que veio do cursor ou whatever agent")
- Inspired by: [0112](0112-the-menu-bar-popover-leads-with-an-up-next-card-and-says-less.md), [0071](0071-the-menu-bar-ribbon-unfolds-what-is-next-beside-the-glyph-for-a-few-seconds-as-template-frames-behind-a-setting-off-by-default.md)

The loop's call: the menu bar popover, the ribbon and the widgets are glance surfaces and never name the client that created or changed a task. The popover row model (`MenuBarRowMeta`) no longer carries an agent name, so no view can show it and no spoken value can read it, `MenuBarAgentMark` is deleted, and the widgets drop the "via" line and its accessibility part. The ribbon line already held only the count, the number and the title, and a test pins that an agent task and a human task yield the same ribbon. The main window keeps its attribution in the row's subline and the inspector's history, because that is where the owner goes to ask who did what. The agent-change cadence of the ribbon still fires when an agent adds or completes a task, since the trigger reads the actor and the line does not. Rejected: keeping the mark in the widgets so they match the window, which the owner's wording ("no menubar") did not ask for and the glance surfaces do not need. Reopen it if the owner asks for a per-surface switch.
