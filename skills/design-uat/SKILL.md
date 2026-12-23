---
name: design-uat
description: Workflow, scripts and learnings for design (visual) UAT of Wiom customer and partner Android builds against a Linear ticket, Design.md, PRD, copy comments and Figma. Load before any design UAT run.
---

# Design UAT workflow

Scripts live in `bin/` next to this file (`$UAT_HOME/bin`). Config comes from
`~/.design-uat/config.env` (never committed). Run `source "$UAT_HOME/bin/env.sh"` first in
every shell call; it exports `UAT_*` variables and `ANDROID_SERIAL`.

Read `references/learnings.md` before step 3. When anything blocks you, follow
`references/unblock.md` before asking anyone. Use `references/comment-template.md` in step 8.

## 0. Lessons from past mistakes (read first, every run)
Read the team's private Linear document titled "Design UAT agent lessons (read every run)" and follow every lesson in this run. Safety rules in this file win over any lesson. When the user corrects you, or a developer or designer disputes your result, add one general rule to the end of that document (`- L<n> (<date>, <ticket>): <rule>`), unless a lesson already covers it. Never write secrets, phone numbers or hosts there.

## 1. Read the ticket (scope)

- Linear: the ticket, its child tickets, **all comments** (`list_comments`), attachments.
- Find, in order of authority: latest copy comment from design (it overrides Design.md
  for the rows it lists) > Figma frames linked by design > Design.md > PRD (latest
  version, often on a child ticket) > older ticket body.
- Find the **latest build comment** (APK link, branch, commit). Test that build only.
- List every customer-visible change as a checklist: screen, element, Hindi text,
  English text, style, states (offer / no offer, first time / returning, error, loading),
  motion. Note which arm or flow gates it.
- Note decisions already made in comments ("intentional", "as discussed") and drop them.
- If anything is unclear, ask the user (numbered A/B/C questions) before testing.

## 2. Read the developer's branch and PRs (read-only)

- Find the branch and PRs from the build comment and the ticket's linked PRs
  (`gh pr list --search <TICKET>` in each repo).
- `bin/repo.sh <repo> <branch>` fetches the developer's branch into `$UAT_REPOS/<repo>`
  and prints the commit. Never commit or push there.
- **App (visual):** from the diff, find strings files (Hindi and English), SDUI JSON,
  Compose screens, text styles (`WiomTextStyle.*`), colours, deeplinks/flags that force
  the flow. This tells you what to test on the APK and gives exact style values.
- **Backend:** when the ticket changes a backend service, read its PR and branch diff
  (`gh pr diff`) and check each backend requirement against the code: endpoints, rules,
  values, data. Where you can, confirm on the test env with read-only queries
  (`$UAT_PY bin/db.py query ...`) or the service's API. Effects a customer or partner
  would see go into the UAT comment. Pure backend findings go to the user in chat, not
  into the comment, and the user decides what to do with them.
- The APK is for visual testing; the PR and branch are for checking what changed.
- **Fixed-template text is checked in code only, never on the device.** Chat messages, push
  notifications, WhatsApp, SMS and server-written update lines use a UI that does not change.
  Check their Hindi and English text word for word in the PR or branch (app or backend) and
  report gaps from there. Do not trigger, screenshot or wait for them on the emulator. Test them
  on the device only when the ticket itself changes that UI (chat UI redesign, new notification
  layout, new in-app card). Skip the env and emulator entirely when a ticket has only such text.

## 3. Prepare the env and device

IDs: `$UAT_BUNNY_ENV_ID` is the BunnyShell environment id (for MCP calls);
`$UAT_BUNNY_ID` is the host suffix typed into the app (`<service>-<suffix>.bunnyenv.com`).

**The design env is shared.** Others deploy to it too, and saving the env config can put
services back to their default branch. Before and after any deploy:
`get_deploy_status` + `get_environment_definition` to record each service's branch; after
deploying, re-check a few minutes later that your branch is still there. If someone else's
pipeline changed it, don't redeploy over them; tell the user who/what (pipeline id,
service, branch) and wait.

Bunny envs run the `qa` Spring profile, which imports shared QA's Parameter Store config.
A component env var may be overridden by that. After setting a feature switch, confirm
it took effect through the API response, not just the variable list.

Never paste `list_variables` output: it can contain env-level passwords in plain text.

Everything runs on the BunnyShell design env (`$UAT_BUNNY_ID`): app env gate, logins,
DB, offer admin API and any test runner. `env.sh` refuses to run if the DB or offer URL
points anywhere else. Never use the app's default QA URLs or the shared QA DB.


- BunnyShell MCP: check the design env is running (`list_environments`); start it if
  stopped and wait until healthy. `run_command` may be denied for your role; use
  `bin/db.py` for data instead.
- Emulator: `bin/emu.sh` boots `$UAT_AVD` on `$UAT_SERIAL` if not running. Font scale 1.0.
- `bin/install.sh <apk-url>` downloads and installs the build (untrusted download dir).
- Customer app: `bin/customer-login.sh <flow|none> <phone-file> [hi|en]` clears data,
  selects the Bunny env, applies the flow deeplink, logs in (OTP from config).
- Partner app: `bin/partner-login.sh <phone-file> [hi|en]` same idea for the CSP app.
- "Login limit reached": `$UAT_PY bin/db.py login-reset` (only clears rows for test numbers on
  this emulator's device id). Use a fresh test number if needed (`bin/newnum.sh`).
- Offer states: `bin/offer.sh list|hide <id>|show <id>` (admin API). Always restore
  what you changed before finishing.
- Other test data (a booking, a partner, a connection) only when the ticket needs it.
  Prefer the app itself or the service's API on the design env. The CSP API test runner
  (`$UAT_QA_RUNNER_URL`) signs in with `POST /api/session {"token": <Keychain
  $UAT_QA_RUNNER_KEYCHAIN_SERVICE>}` and then the `X-Session` header. As configured it
  can't target Bunny envs (`configured:false`), so don't use it unless it shows the
  design env as its target; never let it hit shared QA. Tell the user what you created.

## 3b. Check the contract before testing (backend + app)

Before running ACs, read how the app decides to show the new UI (flags, `allowed_actions`,
state fields) and confirm the backend actually sends them (code on the branch, then one
API call on the env). If the backend never sends what the app needs, the new screens
can't appear: report that as the first finding (customer/partner-visible effect: "the new
flow never shows on a real ticket") instead of marking every AC failed.

## 4. Test, Hindi and English

For each checklist item, in **both languages**:
- Default text size and one size bigger (`bin/fontscale.sh 1.15`, then reset to 1.0).
- With and without the offer / feature data that changes the screen.
- Taps: every sheet, link, back, double tap (opens once), loader.
- Motion: capture rapid frames (`bin/frames.sh <n>`); check reduced motion
  (`bin/reduced-motion.sh on|off`). Old shared motion code isn't a new issue.
- Gating: the flow appears only for the right users; others see today's screens.
- `bin/ui.sh` prints every on-screen text with tap coordinates; `bin/tap.sh 'text'`
  taps it; `bin/shot.sh <ticket> <name>` saves a screenshot to `$UAT_RUNS/<ticket>/`.
  If `ui.sh` says UI DUMP FAILED, take a screenshot and read it instead.

## 5. Compare against Figma (exact values)

- `create_session` for the Figma file, then `get_metadata` on the section node to list
  frames, `get_screenshot` per frame.
- Run `references/figma-text-styles.js` through `use_figma` (read-only) on each frame:
  it returns every visible text with size, weight and colour.
- Compare with the code's text styles and with the app screenshot. A gap needs both
  values. Device width differs (app 411 dp vs Figma 360 dp), so judge relative size by
  the style, not pixels.
- Data-driven values (prices, chip days, competitor numbers) are not design gaps.
- If Figma and Design.md disagree, follow the latest design comment; if none, ask.

## 6. Classify

Keep only customer/partner-visible issues:
- Missing or wrong element, wrong order, wrong state.
- Style: size, weight, colour, icon, divider (ask the user if a deviation might be better,
  e.g. dashed vs solid).
- Copy: wrong Hindi/English text. If the app matches Design.md but Figma differs and the
  copy table missed it, call it a "copy update", not a bug.
Drop: Remote Config, analytics, backend, test code, things already ruled intentional.

## 7. Screenshots

`$UAT_PY bin/pair.py <figma.png> <app.png> <out.png> "<title>"` makes a labelled side-by-side
(Figma left, App right). One image per issue group. Never include phone numbers, OTPs
or tokens in images (crop the status bar if a number shows).

## 8. Report: one comment, approved first

- Draft one comment from `references/comment-template.md`: tag the developer, build
  commit, numbered tables grouped as A missing/wrong, B style, C copy; images after each
  group; one closing line listing what passed.
- Show the full draft in chat and ask: post as a new top-level comment? (A/B/C).
- On approval: `bin/linear-upload.sh` per image (prepare_file_upload then PUT), then
  `save_comment` with `issueId`. Report the comment id.
- If replacing an older UAT comment, ask before deleting it.

## 9. Close out

- Restore anything changed: offers, font scale, animation scales, reduced motion.
- Keep the env running if a retest is expected; tell the user.
- Append any new lesson to `references/learnings.md` and push this repo (no secrets).
