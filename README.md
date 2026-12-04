# Agents to production

The demo for the talk *Agents to production: a multi-agent system with ADK 2.0 and A2A, from codelab to evals and traces*, given at AICamp NY (2026-12-09) and GDG Queens (2026-12-11).

One system, three views of it:

| Rig | What it shows |
| --- | --- |
| [multi-agent-loop](https://github.com/xbill9/multi-agent-loop) | The codelab: a researcher, a judge and a content builder as separate A2A services, an orchestrator that loops research and judging up to three times. ADK 2.0, a2a-sdk 1.x, Cloud Run. [Codelab](https://xbill9.github.io/multi-agent-loop/building-a-multi-agent-system-adk2/) |
| [multi-agent-loop-a2ui](https://github.com/xbill9/multi-agent-loop-a2ui) | The same agents with an A2UI front end: the content builder sends the course as A2UI over A2A, and the page shows live progress, judge verdicts and the course. |
| [multi-agent-loop-evals](https://github.com/xbill9/multi-agent-loop-evals) | ADK evalsets for each remote agent. [Measured results](https://github.com/xbill9/multi-agent-loop-evals/blob/main/NOTES.md) |

Slides: [Agents to Production](https://docs.google.com/presentation/d/1JLdsZpfGm63xo0ehldZo634ZJWwWHAW4Md-340GznLI/edit) (GDE 2026 template).

This repo holds no agent code. `make rigs` clones the three rigs next to it, and the make targets drive them. The timed demo script is [RUNBOOK.md](RUNBOOK.md); measurements are in [NOTES.md](NOTES.md).

## Run it in Cloud Shell

[Open Cloud Shell](https://shell.cloud.google.com), then:

```bash
git clone https://github.com/xbill9/agents-to-production && cd agents-to-production
gcloud config set project YOUR_PROJECT_ID
gcloud services enable aiplatform.googleapis.com
make install && make demo BACKEND=vertex
```

Click **Web Preview → Preview on port 8000**. Cloud Shell's credentials come from its metadata server, so `BACKEND=vertex` needs no login. (The Cloud Shell path is untested for this repo; the rigs' own Cloud Shell notes are in their READMEs.)

## Run it locally

Needs Python 3.11 or later, Node 20 or later, and gcloud.

```bash
make install
make demo             # Gemini API, key from ~/gemini.key (or GOOGLE_API_KEY)
make ask              # sends the demo prompt and counts what streams back
make evals            # ADK evalsets
make evals-judge      # the judge only, about 16 s
make auth             # deployed agents: 403 with no credentials, web app 200
make stop
```

`BACKEND=vertex` switches every target to Vertex AI with application default credentials (`gcloud auth application-default login`).

## Make targets

| Target | What it does |
| --- | --- |
| `make rigs` | Clone the three rigs next to this repo, or pull them |
| `make install` | Install each rig's requirements into `python3`, build the A2UI page |
| `make check` | Offline: shellcheck, then each rig's own `make check` |
| `make demo` | Start the five services (ports 8000-8004) in the background |
| `make ask` | Send `PROMPT` to the running demo and check the A2UI stream |
| `make stop` | Stop everything on ports 8000-8004 |
| `make evals` | Run the evalsets for researcher, judge and content builder |
| `make trace` | Print the Cloud Trace link and the filter for the web app's requests |
| `make deploy` | Deploy the A2UI rig's five services to Cloud Run |

## License

Apache 2.0, as the rigs.
