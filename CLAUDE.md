# CLAUDE.md

Demo home for the talk "Agents to production" (AICamp NY 2026-12-09, GDG Queens 2026-12-11). Holds no agent code: it drives three sibling rigs cloned next to it (`~/multi-agent-loop`, `~/multi-agent-loop-a2ui`, `~/multi-agent-loop-evals`). Fix rig bugs in the rig's own repo.

## Commands

`make check` (offline: shellcheck, then each rig's `make check`), `make demo` / `make ask` / `make stop`, `make evals`, `make evals-judge`, `make auth` (read-only GETs against the deployed services), `make trace`, `make rigs`, `make install`, `make deploy` (outward-facing, ask first). `BACKEND=gemini` (default, key from `~/gemini.key`) or `BACKEND=vertex` (ADC).

## Rules

- No virtualenvs; `python3` and `pip`. Plain words in docs; every figure in `NOTES.md` comes from a run.
- `RUNBOOK.md` is the timed 30-minute demo script; keep its numbers in step with `NOTES.md`.
