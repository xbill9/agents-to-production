# Runbook: the 30-minute demo

For AICamp NY (Wed 2026-12-09) and GDG Queens (Fri 2026-12-11): 30 minutes of talk and demo, then 15 minutes of Q&A.

## Before the talk (at home, the day before)

```bash
cd ~/agents-to-production
make rigs install check       # offline, about 10 s once installed
make demo && make ask && make stop   # one live request, about 85 s
make -C ../multi-agent-loop-a2ui e2e # scripted fallback works on this machine
make auth                     # deployed agents: 403 with no credentials, web app 200 (about 8 s)
make evals-judge              # the judge's 10 cases (about 16 s)
```

For Vertex AI and Cloud Trace on the day, refresh credentials first: `gcloud auth application-default login`, then use `BACKEND=vertex` on every target. With the Gemini API backend (the default) the demo runs, and the web app's Cloud Trace export fails with a reauthentication error in the log; the page is unaffected.

## At the venue (10 minutes before)

```bash
cd ~/agents-to-production
make demo                     # or: make demo BACKEND=vertex
```

Windows to open:

1. Browser tab: http://localhost:8000 (the A2UI page).
2. Browser tab: the Cloud Trace link from `make trace` (only with `BACKEND=vertex` and fresh credentials).
3. Browser tab: https://github.com/xbill9/multi-agent-loop-evals/blob/main/NOTES.md (the measured eval table).
4. Terminal, large font, in `~/agents-to-production`.
5. Editor on `../multi-agent-loop-a2ui/agents/orchestrator/agent.py`.

## The 30 minutes

| Time | What | Show |
| --- | --- | --- |
| 0:00-3:00 | The problem: one prompt to one model does not ship. Pilot to production means splitting the work, checking it, and seeing what happened. | Slides |
| 3:00-8:00 | The system: researcher, judge, content builder as A2A services; the orchestrator is a `SequentialAgent` with a `LoopAgent` (up to 3 rounds) | Slides, then the editor on `orchestrator/agent.py` |
| 8:00-9:00 | Agent cards: each agent describes itself | Terminal: `curl -s localhost:8001/a2a/agent/.well-known/agent-card.json \| python3 -m json.tool \| head -30` |
| 9:00-15:00 | **Live run.** Paste the prompt below into the page. While it runs (30 to 90 s), narrate the progress surface: which agent is working, research round, the judge's verdict and its feedback. In every live run so far the judge passed round 1; to show a round-2 retry, use the scripted fallback | Browser tab 1 |
| 15:00-17:00 | The result arrives as A2UI: the content builder sends components, the page renders them with the Lit renderer. The markdown is still in the same reply for clients without A2UI. | Browser tab 1 |
| 17:00-20:00 | **Evals.** Each agent gets its own evalset: researcher must search, judge must match labels, content builder must produce a well-formed course. Read the table: researcher 4 of 4, judge 9 of 10, content builder 4 of 4 (`make evals` on 2026-12-02 and 2026-12-04). | Browser tab 3 |
| 20:00-23:00 | **Live: the judge's evalset.** `make evals-judge` (about 16 s): 10 findings labeled pass or fail, and the judge's JSON verdict compared with each label in code. One case, `pass_coffee`, has gone 2 pass and 2 fail across four runs, so expect 10 of 10 or 9 of 10. Either result makes the point: an eval shows you the case where the agent is unsure, which a single demo run hides. | Terminal |
| 23:00-26:00 | **Traces.** One request is one trace: `POST /api/chat_stream` and the spans under it | Browser tab 2 (Vertex only); otherwise slides |
| 26:00-27:00 | **Deploy.** Five Cloud Run services, agents authenticated with Google ID tokens, the web app public. `make deploy` | Slides (do not deploy live) |
| 27:00-28:00 | **Live: only authenticated calls get in.** `make auth` (about 8 s): each agent's card fetched with no credentials returns 403; the public web app returns 200, because its service account carries the ID token the agents check. | Terminal |
| 28:00-30:00 | Take it home: the codelab, the three repos, Cloud Shell one-liner | Slides with QR codes |

The demo prompt (name the protocol in full; "the A2A protocol" alone gets a course on Hyperledger Aries):

```
Create a short course on how Google's Agent2Agent (A2A) protocol lets AI agents talk to each other
```

A second prompt, if there is time or a question asks for it:

```
Create a short course on the history of coffee
```

## If the network or the model fails

- **No model calls (Wi-Fi down, quota, key):** `make stop`, then `make -C ../multi-agent-loop-a2ui e2e`. It runs the whole stack on scripted models: the real A2A calls, A2UI parts, orchestrator loop and page, with the judge failing round 1 and passing round 2. Then `STUB=1 ../multi-agent-loop-a2ui/run_local.sh` keeps it running for the browser. Say that the models are scripted.
- **`make auth` fails or the services are gone:** show its recorded output in `NOTES.md` (2026-12-04, `make auth`). It needs the network, not the model.
- **Evals:** show the recorded run in `../multi-agent-loop-evals/results/20261202T225322Z/summary.json` (all agents) or `results/20261204T214403Z/summary.json` (judge only) and the NOTES table instead of running live.
- **Traces:** skip the live trace and show the slide.
- **A port is busy:** `make stop`, then `make demo` again.

## After

```bash
make stop
```
