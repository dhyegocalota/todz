# 0151. Public copy names only the MCP clients that can sign in today

- Status: Accepted (the loop's call)
- Date: 2026-12-03
- Deciders: Claude (the build loop's call, under the owner's order of 2026-12-03 to rework what is stale in the docs, the site and the README)
- Inspired by: [0109](0109-mcp-clients-connect-with-oauth-2-1-pkce-and-dynamic-registration-and-a-grant-is-never-more-than-the-equivalent-key.md)

The loop's call: the README promise, the landing's meta description, hero lead and agents benefit, and the `llms.txt` summary named "Claude Code, Codex and Cursor", while the server refuses Cursor's `cursor://` redirect (ADR 0109) and the Connect an agent page says Cursor cannot connect. They now name "Claude Code, Claude.ai and Codex", the three clients the docs walk through, and the landing's privacy benefit says Touch ID "can guard a switch to the others" instead of "guards every switch", because the lock is off by default and switching within the visible set never asks. Rejected: "any MCP client" (Cursor is one, and it cannot sign in) and keeping Cursor as a promise (a reader who tries it fails at the first step). Reopen it when Cursor signs in with an `https` or loopback address: it joins the list in the same change that adds its setup to Connect an agent.
