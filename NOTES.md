# Notes

Measured results, newest first.

## 2026-12-04: first runs on this workstation

Setup: google-adk 2.15.0, Python 3.14.7, Node 24.21.0; rigs at multi-agent-loop `8a5e570`, multi-agent-loop-a2ui `60f695f` (plus the fix below), multi-agent-loop-evals `dd97267`. Model `gemini-3-flash-preview` on the Gemini API (`BACKEND=gemini`), because this machine's application default credentials need an interactive login.

### `make check`

Passes in 9.5 s: shellcheck clean, then each rig's own `make check` (multi-agent-loop lint, codelab blocks and docs export; A2UI lint, offline A2UI checks, page build; evals lint, 3 evalsets valid, 15 unit tests).

### `make demo` and `make ask`

`make demo` returns in 8 s with all five ports listening. `make ask` sends the demo prompt ("Create a short course on how Google's Agent2Agent (A2A) protocol lets AI agents talk to each other") and checks the stream with the A2UI rig's `tests/check_stream.py`.

| Run | Seconds | Judge | Course surface | Markdown `##` |
| --- | --- | --- | --- | --- |
| 1 | 84.4 | pass, round 1 | 27 components, 5 module cards | 5 |
| 2 | 29.6 | pass, round 1 | createSurface only, 0 components | 7 |
| 3 (after the fix) | 87.4 | pass, round 1 | 27 components, 5 module cards | 5 |

Content builder output across the live requests where it was measured: 5,832, 5,767, 5,673, 5,758, 5,008 and 5,373 characters of markdown.

Five more requests sent straight to the orchestrator (`POST localhost:8004/run_sse`) each ended with one final content builder event carrying the markdown, `createSurface` and `updateComponents` (24.8 s to 88.5 s). So 1 of 7 requests reached the web app without the course components; where they were lost was not found.

Fix in multi-agent-loop-a2ui `app/main.py`: an event's course surface is kept only when it carries `updateComponents`, otherwise the page falls back to the markdown instead of an empty course.

The judge passed the research in round 1 in all of these runs, so the loop's second round did not show live. The scripted fallback shows it: `make -C ../multi-agent-loop-a2ui e2e` (judge fails round 1, passes round 2) passed in 69 s with 0 console errors in headless Chrome.

### Cloud Trace

With the Gemini API backend and expired application default credentials, the web app's Cloud Trace export fails (`RefreshError: Reauthentication is needed`, 38 times in the log after the first request); the page is unaffected. Traces need `gcloud auth application-default login` first. The four agents do not trace at all under `run_local.sh`: it does not pass `--trace_to_cloud`.

### `make evals`

`results/20261204T191902Z` in multi-agent-loop-evals, 60 s: researcher 4 of 4, judge 9 of 10, content builder 4 of 4. The judge's miss is `pass_coffee` again (labeled pass, judged fail), so across the three runs of that case it has judged fail twice and pass once. `make evals` exits non-zero on any failed case.

### `make evals-judge`

`results/20261204T214403Z` in multi-agent-loop-evals, 16.3 s wall clock (`time`), Gemini API: judge 10 of 10, `pass_coffee` judged pass. Across the four runs of that case it has now judged fail twice and pass twice, so a live judge run can end 10 of 10 or 9 of 10.

### `make auth`

`scripts/auth_check.sh` against the services already deployed in `aisprint-491218` (the `GOOGLE_CLOUD_PROJECT` in this shell), us-central1: each agent card with no credentials returned 403 for researcher, judge, content-builder and orchestrator, and the public `course-creator` home page returned 200. The same four agents are also deployed in `comglitn` (gcloud's default project). With a user ID token from `gcloud auth print-identity-token`, the agents returned 401 (`The access token could not be verified`), so the check shows the authenticated path through the web app, whose service account calls the agents, rather than with a personal token.

### Not run

`make deploy` from this repo (creates Cloud Run services; needs a go-ahead); `make auth` used the services already deployed. The Cloud Shell path in the README.
