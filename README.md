# design-uat-agent

A Claude Code agent and skill for **design (visual) UAT** of Android builds against a
Linear ticket, its Design.md, PRD, copy comments and Figma, in Hindi and English.

What it does:
1. Reads the ticket, child tickets and all comments, and lists every visible change.
2. Fetches the developer's branch and PRs (read-only): app diff for what to test and
   exact styles; backend PRs to check backend changes against the ticket.
3. Installs the build's APK on one emulator, logs in on a test env, forces the flow.
4. Tests Hindi and English, normal and bigger text, with and without feature data,
   taps, sheets, motion and reduced motion.
5. Compares against Figma with exact size, weight and colour (not by eye).
6. Drafts **one** comment with all visible issues and side-by-side screenshots
   (Figma left, app right), asks before posting, posts it as a new top-level comment.

## Install

```bash
./install.sh                      # links the agent and skill into ~/.claude, makes a venv
$EDITOR ~/.design-uat/config.env  # fill in your env (never committed)
security add-generic-password -s <UAT_DB_KEYCHAIN_SERVICE> -a <UAT_DB_USER> -w   # DB password
```

Needs: Claude Code with the Linear, Figma and BunnyShell MCP servers; Android SDK
(adb, emulator); `gh`; Python 3.

## Use

In Claude Code: "run design UAT for TICKET-123" (the `design-uat` agent picks it up).

## Safety

- No secrets in this repo. Passwords and tokens live in the macOS Keychain; env details
  in `~/.design-uat/config.env`.
- App and backend repos are read-only. DB writes are limited to test-data resets.
- Nothing is posted to Linear without the user approving the draft.

Layout: `agents/design-uat.md` (agent), `skills/design-uat/` (workflow `SKILL.md`,
`bin/` helpers, `references/` learnings, comment template, Figma style reader).
