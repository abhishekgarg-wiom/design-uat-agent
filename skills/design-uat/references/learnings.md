# Learnings from past design UATs

From GROW-371, 372, 373 (copy fixes) and GROW-444 (J7N booking flow), Dec 2026.

## Scope

- "Test only the changes" still means the **whole ticket**: read the ticket, child
  tickets and every comment, then test Hindi **and** English, not just the latest comment.
- Design UAT is visual only. A Remote Config, analytics or backend concern does not
  belong in the UAT comment, even if real (a posted one was deleted by the designer).
- When something blocks testing, first check whether you can unblock it yourself with
  the design team's BunnyShell env (login limits, offers, test numbers) before asking
  the developer.
- When you do need the developer, ask about the **concern** (what you can't verify and
  why), not for an action.

## Sources of truth

- The latest design copy comment overrides Design.md for the rows it lists. Rows it
  doesn't list keep the existing text, so "app matches Design.md but not Figma" is a
  copy update for the comment, not a dev bug.
- Developers may build from Design.md, not Figma. Style gaps vs Figma are expected; read
  exact values from Figma before reporting.
- PRD versions move to child tickets; use the latest.

## Test setup

- QA env hits "Login limit reached" (3 numbers per device). Use the design Bunny env and
  reset login limits for test numbers there.
- Force a flow with the deeplink in config (`UAT_FLOW_DEEPLINK`), e.g. a booking arm.
  Family arms may expand by customer type (new vs returning); test both.
- Tap the "Bunny id" label to focus the env field; fixed coordinates drift.
- After env start, the gateway can return 525 / login timeouts for a few minutes. Retry.
- No ffmpeg: capture rapid on-device screencaps to check motion.
- Restore everything you change (offer visibility, animator scale, font scale).

## Comparing

- Check: copy (hi/en), size, weight, colour, icons in the top bar (e.g. support icon),
  row order, chips, dividers, banners, sheets, states (no offer), bigger text, motion,
  reduced motion.
- Compare similar screens across flows (e.g. a new flow's cost screen vs the old flow's)
  to spot missing elements like a top-bar icon.
- Data values (prices, offer days, competitor numbers) are not design gaps.
- Dashed dividers were preferred by the designer over Figma's solid; ask before raising
  a divider style.
- A shadow present in code may look faint on the emulator; check code before raising.

## Reporting

- One comment with all issues and side-by-side screenshots (Figma left, app right).
- Post it as a new top-level comment so older ones can be deleted later.
- Self-contained: no cross-references to other tickets or PRs, no Maestro points.
- Draft first, ask, then post. Ask again if the target changes.
- If the developer says something is intentional, drop it.

## From GROW-350 (partner app, first agent run, 21 Dec 2026)

- A mock APK pass proves the screens, not the flow. On the real backend the app may fall
  back to the old flow if the backend doesn't send the gating fields. Check the contract
  first (SKILL 3b).
- The design env is shared: another team's deploy (a different service) saved the env
  config and put our services back to `qa` within 10 minutes. Record branches before and
  re-check after deploying.
- Feature switches set as component env vars may be overridden by the `qa` profile's
  Parameter Store import. Verify through the API.
- Emulator DNS can die; boot with `-dns-server 8.8.8.8,1.1.1.1`.
- Linear APK links expire in ~5 minutes; refetch the comment right before downloading.
- A Claude design canvas may not open via `read_artifact`; its source files can be
  downloaded and rendered locally. Label those images "Design canvas", not "Figma".
- Tables in the design env live in a database named after the service, under a schema
  of the same name: query `<schema>.<table>`.
- Only treat a booking as ours if its number is in `$UAT_PHONES_DIR`; otherwise make a
  new one.

## From GROW-444 retest (customer app, 21 Dec 2026)

- A fresh emulator sits in Mountain View: booking shows "not available in your area" and the
  offer never loads. Before the flow, set GPS to a served spot on the design env:
  `adb -s $UAT_SERIAL emu geo fix 77.0412 28.4483` (Gurugram, polygon 11 with a LIVE offer).
  Offers are fetched once per flow, so if location was wrong, clear data and log in again.
- On a cold emulator, customer-login.sh can type before the env gate is ready (the number ends
  up in the Bunny id field). Check the field shows the Bunny URLs before going on.
- English and Hindi Figma frames can disagree on a style; follow Hindi unless design says otherwise.
