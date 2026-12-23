# NORAM onboarding hub

One curriculum template, resolved per monthly cohort into a personalised new-hire page and per-track calendar files.

## Run a new cohort
1. Copy `cohorts/2027-01.json` to `cohorts/<yyyy-mm>.json`. Set `id`, `label`, `startDate` (a Monday), `skipDates` (holidays), the Slack channel and the enablement contact.
2. `node build.mjs cohorts/<yyyy-mm>.json` (Node 18+, no dependencies).
3. Output in `dist/<id>/`:
   - `hub.html`: the page to send to new hires (self-contained).
   - `ics/<Role>-<Segment>.ics`: one calendar per role and segment, to import into Google Calendar.
   - `schedule.json`: the resolved schedule.

## Edit the curriculum
Edit `curriculum.json` only. Sessions are placed by working-day number from the start date, with times in `baseTimezone` (Eastern). `roles` and `segments` decide who sees a session; `"all"` means everyone.

The curriculum, owners and contacts in this repo are placeholders to replace.

## Next
Create Google Calendar events and invite hires directly from the build, instead of importing `.ics` files.
