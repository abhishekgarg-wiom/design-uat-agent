# Unblock yourself first

Goal: never wait on a developer, QA or devops for something the design env lets us do.
Before asking anyone, work down this list. Only ask the developer when the fix needs a
change in their code or build, and then ask about the concern (what you can't verify and
why), not for an action.

| Blocker | Fix it on the design env |
|---|---|
| Env stopped, 5xx, gateway 525, login timeout | BunnyShell MCP: `list_environments`, `start_environment`, `list_services`, `start_service`; wait a few minutes and retry. Check `get_service_logs` for the failing service. |
| Backend change not on the env | Deploy the developer's branch to the design env: `update_service_branch` + `deploy_service`, then `get_deploy_status`. Tell the user which service and branch. |
| "Login limit reached" | `$UAT_PY bin/db.py login-reset` (only our test numbers), or `bin/newnum.sh` for a fresh number. |
| Need a new or returning customer | New number = new customer. Returning = log in again with a number that already booked. |
| Need an offer on / off / a different offer | `bin/offer.sh list|hide|show`; create or edit test offers through the offer admin API on the design env. Restore afterwards. |
| Need a booking, partner, connection or other data | CSP API test runner (pointed at the design env), or the service's own API on the design env. |
| Need to force a flow / arm | Flow deeplink from config; check the code for other debug flags or deeplinks. |
| Remote Config value differs from expected | Not visual UAT. Test with what the app shows, note it to the user in chat. |
| No APK for the latest commit | Check the build comment and GitHub Actions for the branch (`gh run list`); download the artifact. Don't build or push in the app repo. |
| Can't tell expected behaviour | Read the code on the developer's branch, Design.md, PRD, Figma and comments. Ask the user (designer) only if sources truly conflict. |
| Payment step | Sandbox only. If the flow needs a real payment, stop before paying and test up to that point. |

Never: use the shared QA env or its DB, change production, spend real money, or change
anything outside the design env without asking the user.

Log every workaround you used in the run notes, and add new ones to this file.
