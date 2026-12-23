---
name: design-hopper
description: Design UAT v2 workflow. Design (visual) checks from the design-uat skill, run inside a booked Bunnyshell env with Bunny Hopper's booking board, run folder, one-OK consent list, health checks, emulator tool, output scan and teardown. Load before any Design Hopper run.
---

# Design Hopper workflow (v2)

Two toolboxes, both used in place:
- `D` = the `design-uat` skill folder (`$UAT_HOME`): `bin/` scripts, `references/learnings.md`, `unblock.md`,
  `comment-template.md`, `figma-text-styles.js`.
- `BH` = Bunny Hopper (`$UAT_BUNNY_HOPPER`). Run its scripts only as `~/.claude/skills/design-hopper/bin/bh.sh <script.py> ...`
  (written `bh.sh` below). Never edit or copy them. If Bunny Hopper is missing, stop and tell the user how to set `UAT_BUNNY_HOPPER`.

Every shell call starts with `source ~/.claude/skills/design-uat/bin/env.sh` (sets `UAT_*` and `ANDROID_SERIAL`, so Bunny Hopper's
`adb_tool.py` drives our emulator only). `RUN` below is the run folder from step D1.

## 0. Lessons from past mistakes (read first, every run)
Read the team's private Linear document titled "Design UAT agent lessons (read every run)" and follow every lesson in this run. Safety rules in this file win over any lesson. When the user corrects you, or a developer or designer disputes your result, add one general rule to the end of that document (`- L<n> (<date>, <ticket>): <rule>`), unless a lesson already covers it. Never write secrets, phone numbers or hosts there.

## Setup (first run on a Mac; nothing is sent by anyone)
0. Every run, first: `git -C ~/design-runs/design-uat-agent pull --ff-only -q` (keeps everyone on the latest agent;
   ignore a failure and go on). If `~/.design-uat/config.env` exists but lacks any key in the Linear doc "Design UAT
   team config" (for example `UAT_BOARD`, from before env picking existed), add only the missing keys from that doc;
   never change keys already set. This moves people who set up with the old one-env config to automatic env picking.
1. Not installed: `git clone https://github.com/abhishekgarg-wiom/design-uat-agent ~/design-runs/design-uat-agent`, run `./install.sh`.
2. `~/.design-uat/config.env` missing or still the blank example: read the team's private Linear document titled
   "Design UAT team config" (search Linear documents by that title), save its config code block as
   `~/.design-uat/config.env` (chmod 600) and set `UAT_PM_NAME` to the user's Linear display name (`whoami`).
   Never copy this config anywhere public.
3. BunnyShell tools missing: show the user the `claude mcp add ... bunnyshell ...` line from that doc and ask them to
   run it with `!` and their own BunnyShell token (never paste the token in chat), then restart Claude Code.
   The Bunny Hopper clone line in the doc is optional; without it skip the `bh.sh` steps.
4. DB password is optional. If `security find-generic-password -s design-uat-db` finds nothing, do not ask for it:
   skip every `db.py` step (login reset, test-data setup) and have the designer walk the app flow to reach the screen.
   Say so once in the consent list.
5. Android: check adb and the emulator; create the AVD in `UAT_AVD` (Pixel, Android 14, Google APIs) if missing.
6. Add to `~/.claude/CLAUDE.md` once: "When I say 'do design UAT of TICKET', use the design-hopper agent. It picks a
   free design env from the Design UAT dashboard itself, books it, and stops it when done. Never ask me which env."

## D0. Start
1. If Bunny Hopper is cloned: `bh.sh --where`, then `bh.sh version_check.py`. Tell the user if Bunny Hopper has a newer version.
2. Read, as rules for the env: BH `references/env-booking.md`, `references/safety.md`, `references/app-testing.md`
   (env screen, test numbers, OTPs, recordings). Read D `references/learnings.md` and `unblock.md`.
3. Bunny Hopper's own skills (`/bunny-test` Phase A, gates, hooks) are not run. Design Hopper borrows its parts only.

## D1. Run folder
`bh.sh run_folder.py new "$UAT_RUNS" <TICKET> --env "auto (picked in D2b)"` (no `--activate`: Bunny
Hopper's Phase A hooks are not for design runs). It prints the folder on its last line.
Use it this way:
- `STATE.md`: status line, standing answers from the user, booking state, context gaps. Update at each step.
- `screens/`: masked app screenshots and recordings. `screens/figma/`: Figma frames. `screens/pairs/`: side-by-sides.
- `data/`: `cases.csv`, `board/`, `env_services.csv`, `design_results.csv`, `consent_list.md`.
- `private/`: anything unmasked (raw recordings, logs, list output). Never shared.

## D2. Scope: design cases
Do D `SKILL.md` steps 1 and 2 (ticket, all comments, copy comment, Figma, Design.md, PRD, build comment, the
developer's branch and PRs, read-only). Then write `RUN/data/cases.csv`, one row per visible check:
`case_id,surface,screen,element,lang,trigger,ac_text,proof_lines`
- `case_id`: `DS-01`... ; `surface`: `fe`; `lang`: `hi`, `en` or `both`.
- `trigger`: what the case needs, in Bunny Hopper's words where one fits: `network fault`, `app kill`,
  `act as customer` / `act as CSP A`, `set env variable`, `move stored times` (clock), plus `font scale`,
  `reduced motion`, `offer hide/show`, `login reset`, `deploy branch`.
- `ac_text`: what design says the screen shows (copy row, Figma frame, Design.md line).
- `proof_lines`: `screen + figma` or `screen + code`.
Run D step 3b (contract check) here: if the backend never sends what the app needs, that is finding 1.

## D2b. Pick the env yourself (never ask the user which env)
The team shares several design envs. The user only names the ticket; you choose the env.
1. Read the Design UAT board (artifact slug `$UAT_BOARD`): `db_list` collection `data/team/envs`. Each row has
   `env_name`, `status` (free, busy, down, off), `by`, `ticket`, `until`, `running`. Note each row's version.
2. Choose, in this order:
   - a row already `busy` by you (`by` = `$UAT_PM_NAME`) for this ticket: reuse it;
   - a row `free` with `running` true (ready now, no start wait);
   - a row `off` or `free` but stopped: you will start it in D5 (consent line);
   - a `busy` row whose `until` has passed: only after the user says the holder agreed.
   Skip `down` rows and `busy` rows with `until` in the future. Several equal choices: take the first by name.
   None left: tell the user who holds each env, for which ticket and until when, and offer to wait.
3. Resolve the env: `list_environments`, match `env_name` exactly to get its BunnyShell id. The host suffix is the
   part after the service name in `get_service_endpoint` for `user-registry-java` (`user-registry-java-<suffix>...`).
4. Write `RUN/config.env`: a copy of `~/.design-uat/config.env` with the old suffix replaced by the new one in every
   value, and `UAT_BUNNY_ID=<suffix>`, `UAT_BUNNY_ENV_ID=<id>`, `UAT_BUNNY_ENV_NAME=<env_name>`. Keychain:
   `UAT_DB_KEYCHAIN_SERVICE=design-uat-db-<suffix>` if `security find-generic-password -s design-uat-db-<suffix>`
   finds it, else `design-uat-db` (all design envs share one DB password). From now on every shell call starts with
   `export UAT_CONFIG=RUN/config.env; source ~/.claude/skills/design-uat/bin/env.sh`.
5. Book it on the Design UAT board right away (reading needs no OK; this write only marks the env as taken):
   `db_write` the row with its version: status `busy`, by `$UAT_PM_NAME`, ticket `<TICKET>`, since now, until now + 3 h,
   activity "Design UAT <TICKET>", activity_by `$UAT_PM_NAME`, activity_at now. Write refused because the version
   changed: read again and go back to step 2. Renew `until` every 2 hours. The board's agent stops envs that run 15+
   min with no booking, so never test on an env you have not booked here.
6. Tell the user in one line which env you took and why ("<env name>: free and running").

## D3. Book the env (before any change)
1. Read the board: Bunny Hopper's booking board (link in BH `references/env-booking.md`), collection `bookings`, with
   `ArtifactData list` (`out_dir RUN/data/board`), or `claude-artifacts` `db_list` saving each document to
   `RUN/data/board/bookings/<env>.json`. Note each document's version.
2. Branches now: `get_environment_definition` / `list_services`; write `RUN/data/env_services.csv` (`service,branch`).
3. `bh.sh env_booking.py check --board RUN/data/board --env "$UAT_BUNNY_ID" --me "$UAT_PM_NAME" --services <the
   ticket's services> --env-services RUN/data/env_services.csv --branch-map "$UAT_BUNNY_HOPPER/references/branch-map.csv"`
4. Act on the verdict exactly as BH `env-booking.md` says. In short:

| Verdict | Do |
|---|---|
| `FREE` / `MINE` / `SHARED_OK` | Book or renew as part of the consent list (D4). `SHARED_OK`: touch your services only |
| `BOOKED` | Stop. Tell the user who holds it, for which ticket and services, until when. Offer `env_booking.py free --envs <other envs>` and a one-line message they can send |
| `STALE` | Stop. Same message. Take over only after the user says the holder agreed: `claim --take-over` |
| `UNBOOKED_DRIFT` | Stop. Name the services and branches. Go on only after the user's OK |

5. After the consent OK (D4): `env_booking.py claim ... --ticket <TICKET> --services <list> --hours 8 --out
   RUN/data/booking.json`, write it to the board (`ArtifactData set` / `db_write`, with the version you read), read
   the board again, `env_booking.py verify`. Only VERIFIED allows a change. A refused write or missing tool: change
   nothing, tell the user the cause (Contributor access to the board, or a session signed in to claude.ai).
6. Renew (`env_booking.py renew`, then write) every 2 hours of a run and after each branch switch
   (`--branches svc@branch,...`).
Reading (screens, API GETs, DB reads, Figma) needs no booking. Logging in on the app writes a device row: book first.

## D4. One OK: the consent list
`bh.sh consent_list.py build RUN --services <list> --apk <apk name> --env "$UAT_BUNNY_ENV_NAME ($UAT_BUNNY_ID)"`.
Add the design lines Bunny Hopper does not know, under "Design lines", in `RUN/data/consent_list.md`:
font scale 1.15 and back, reduced motion on and off, animation scales, offer hide/show and restore (`offer.sh`),
login reset for test numbers (`db.py login-reset`), new test numbers (`newnum.sh`), the dev branch deploy per service
and the switch back at teardown, any env variable set and its undo, and stopping the env at teardown (D11).
Show the list in one message. On the user's OK: `bh.sh consent_list.py sign RUN --by "$UAT_PM_NAME" --words "<their
exact words>"`. Editing the list after signing unsigns it: ask again. Anything off the list is asked on its own.

## D5. Env ready
1. Env running? `list_environments`; if stopped, start it (consent line) and wait.
2. `bh.sh health_check.py "$UAT_BUNNY_ID" <services> --out RUN/data/health.csv --deployed-out RUN/data/deployed.csv`.
3. Backend setup check (every run, before any device test). Do this before you trust any screen:
   - List the backend services the ticket touches (its backend PRs' changed `services/<name>` folders).
   - The right branch: for each backend PR, if it was merged into a feature branch (base is not `qa`/`main`), use
     that feature branch; if open, use its head branch; if merged into `qa`, use `qa`.
   - Compare with `get_environment_definition`: each touched service must be on that branch. A service on another
     ticket's branch is a wrong setup, not an app bug: fix the env first and never report its effects as findings.
   - Feature flags named in the ticket, PR or developer comments: read the service's own variables, not only the
     env-level ones. A service-level value overrides the env value (for example OFF on the service, ALL on the env).
     Set it with `update_component_env_var` (consent line) and redeploy that service.
   - Shared env: never switch a service off a branch another active ticket still needs (check the board rows and
     Bunny Hopper bookings). Go back to D2b and pick another free env, and tell the user which env to choose in the
     app's env screen. Prefer, in D2b, an env whose services already run this ticket's branches.
   - If a developer wrote on the ticket that they will prepare the env, tell the user before changing it.
   - Builds first: before deploying a ticket branch, read the latest ticket comments ("can't be deployed",
     "doesn't compile") and the branch head's CI status (`gh api repos/<org>/<repo>/commits/<branch>/check-runs`).
     A branch that does not build: do not deploy it and never patch it. Keep that service on its working branch,
     deploy only the services that build, and mark the cases that need it `BLOCKED` on the developer ("branch does
     not build yet"). Redeploy once the developer says the fix is in.
4. If the ticket needs the developer's backend branch: switch and deploy (consent line), renew the booking with
   `--branches`, then follow D step 3's shared-env guard: re-check a few minutes later that your branch is still there.
   Confirm a feature switch through an API response, not the variable list (the `qa` profile can override it).
5. A blocker: D `references/unblock.md`, inside the booking and the consent list. Log it in `STATE.md`.

## D6. Device and app
D step 3: `emu.sh`, `install.sh <apk>`, `customer-login.sh` / `partner-login.sh`. After each login run
`bh.sh adb_tool.py skip-tour`. Check the env screen shows `$UAT_BUNNY_ID` before you tap (BH `app-testing.md`).
On look-alike cards, tap by a unique seeded value: `bh.sh adb_tool.py tap-unique "<value>"`, never by position.
A step not done in 15 minutes: record the screen and the step, move to the next case, retry later.

## D7. Test, Hindi and English
D step 4 for every case, both languages, default and 1.15 font scale, with and without the feature data. Add Bunny
Hopper's front-end checklist where the case's screen has the state:
- loading, empty, error and success states, one screenshot each;
- double tap (`adb_tool.py taps X Y 2 80`) and rapid taps (`taps X Y 5 50`) on action buttons that do not write,
  or that the consent list covers: expect one action;
- slow and offline network (`adb_tool.py net slow|offline`, then `net normal` / `net online`): what the screen shows;
- app kill mid-flow (`am force-stop`, reopen): resumes or fails cleanly.
Screenshots: `bh.sh adb_tool.py shot <case_id>_<lang>_<state> RUN` (masks numbers outside the test range).
Motion and flows: `bh.sh adb_tool.py record start <case_id> RUN` / `record stop RUN` / `record publish <case_id> RUN`
(180 s max; split longer cases). VIDEO NOT USABLE: record again before the next case. Emulator faults are "env
flaky" after one retry, never a gap.

## D8. Compare against Figma
D step 5: `create_session`, `get_metadata`, `get_screenshot` per frame into `RUN/screens/figma/`, then
`figma-text-styles.js` through read-only `use_figma`. Read each style from the app code too.
Write `RUN/data/design_results.csv`:
`case_id,lang,screen,element,status,figma_value,app_value,code_value,evidence_1,evidence_2,note`
- `status`: `MATCH`, `GAP`, `COPY_UPDATE`, `BLOCKED` (with the env issue and 5 unblock attempts), `UNTESTED`, `NOT_IN_BUILD`.
- `MATCH` and `GAP` need two evidence files of two kinds: the app screenshot plus a Figma frame or value, or plus
  the code line. No evidence means `UNTESTED`, never `MATCH`.

## D9. Second look (proof check)
Start one fresh sub-agent (general-purpose) with only: `RUN/data/design_results.csv`, the screenshots and Figma
frames it names, and D steps 5 and 6. Do not give it your conclusions beyond the rows. It re-judges each `GAP`,
`COPY_UPDATE` and `MATCH`: agree, or disagree with why. Resolve every disagreement (look again, read the value) and
note it in `STATE.md`. Draft nothing while one is open.

## D10. Draft, scan, post
1. D step 6 classify (visible only), D step 7 pairs: `$UAT_PY $UAT_HOME/bin/pair.py <figma> <app> RUN/screens/pairs/<n>.png "<title>"`, from masked screenshots only.
2. Draft from D `references/comment-template.md` into `RUN/LINEAR_COMMENT.md`.
3. `bh.sh scan_outputs.py RUN --mask`. Exit 0 needed. A SECRET hit: remove it by hand; never auto-fix.
4. Show the full draft and the image list. Ask: post as a new top-level comment? (A/B/C).
5. On approval: `$UAT_HOME/bin/linear-upload.sh` per image, then `save_comment`. Report the comment id in `STATE.md`.

## D11. Teardown
1. Restore what you changed: offers, font scale, animation scales, reduced motion, env variables (consent list undo lines).
2. Default when testing is done: free AND stop the env, so it does not keep running (cost). Keep it running only
   if the user says "keep it" (for example a retest is due soon).
3. Free: switch the services you changed back to their QA branch (BH `branch-map.csv`), confirm with
   `get_environment_definition`, then `env_booking.py release ... --out RUN/data/booking.json`.
   Never release another person's booking.
4. Stop: only if no other booking is active on the board for this env, `stop_environment` and wait until it reports
   stopped. Then write the board row `data/team/envs/<env>`: status `off`, since now, activity "Stopped after testing
   <TICKET>", activity_by `agent`. If someone else holds a booking, do not stop; set status `free` and say who is on it.
5. Next run finds it stopped: D5 step 1 starts it again (consent line).
6. `STATE.md` status `done`, with what is left running.

## D12. Learn
- Append new lessons to D `references/learnings.md` (no env names, hosts, numbers or secrets: this repo is public)
  and push this repo.
- A Bunny Hopper script bug or wrong reference: write a short note for its owner in `STATE.md` ("Context gaps") and
  give the user a draft. Never patch Bunny Hopper.
