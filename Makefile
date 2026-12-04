# Agents to production: the talk's demo. Runs three sibling rigs without copying
# their code: multi-agent-loop (codelab), multi-agent-loop-a2ui (A2UI front end)
# and multi-agent-loop-evals (ADK evalsets).

SHELL    := /bin/bash
RIGS_DIR ?= $(abspath ..)
MAL      := $(RIGS_DIR)/multi-agent-loop
A2UI     := $(RIGS_DIR)/multi-agent-loop-a2ui
EVALS    := $(RIGS_DIR)/multi-agent-loop-evals
RIGS     := multi-agent-loop multi-agent-loop-a2ui multi-agent-loop-evals
GH       := https://github.com/xbill9

# gemini (default): Gemini API key from GEMINI_KEY_FILE, no gcloud login needed.
# vertex: Vertex AI with application default credentials.
BACKEND  ?= gemini
export BACKEND
LOG      ?= $(or $(TMPDIR),/tmp)/agents-to-production-demo.log
PORTS    := 8000/tcp 8001/tcp 8002/tcp 8003/tcp 8004/tcp
PROMPT   ?= Create a short course on how Google's Agent2Agent (A2A) protocol lets AI agents talk to each other

.PHONY: all help rigs install lint test check demo ask stop evals evals-judge auth trace deploy clean

all: help

help:
	@echo "make rigs      clone the three rigs next to this repo, or pull them if present"
	@echo "make install   install each rig's requirements into python3 and build the A2UI page"
	@echo "make lint      shellcheck and bash -n on scripts/"
	@echo "make test      offline: rigs present, then each rig's own make check"
	@echo "make check     lint and test"
	@echo "make demo      start the A2UI rig (5 services, ports 8000-8004) in the background"
	@echo "make ask       send PROMPT to the running demo and count what comes back"
	@echo "make stop      stop everything on ports 8000-8004"
	@echo "make evals     run the ADK evalsets for researcher, judge and content builder"
	@echo "make evals-judge  run the judge's evalset only (10 labeled cases)"
	@echo "make auth      deployed agents: card with no token (expect 403), with ID token (200)"
	@echo "make trace     print the Cloud Trace link and filter for the web app's requests"
	@echo "make deploy    deploy the A2UI rig to Cloud Run (gcloud project)"
	@echo "make clean     remove caches"
	@echo ""
	@echo "BACKEND=gemini (default, key in GEMINI_KEY_FILE) or BACKEND=vertex (gcloud ADC)"
	@echo "rigs in $(RIGS_DIR)"

rigs:
	@for r in $(RIGS); do \
	  if [ -d "$(RIGS_DIR)/$$r/.git" ]; then echo "pull $$r"; git -C "$(RIGS_DIR)/$$r" pull --ff-only -q; \
	  else git clone -q $(GH)/$$r "$(RIGS_DIR)/$$r" && echo "cloned $$r"; fi; done

install: rigs
	python3 -m pip install -r $(MAL)/codelab-complete/requirements.txt
	$(MAKE) -C $(A2UI) install
	$(MAKE) -C $(EVALS) install

lint:
	bash -n scripts/*.sh
	shellcheck scripts/*.sh
	@echo "lint OK"

test:
	@for r in $(RIGS); do test -d "$(RIGS_DIR)/$$r" || { echo "missing $(RIGS_DIR)/$$r: run make rigs"; exit 1; }; done
	$(MAKE) -C $(MAL) check
	$(MAKE) -C $(A2UI) check
	$(MAKE) -C $(EVALS) check
	@echo "test OK"

check: lint test

# run_local.sh keeps GOOGLE_GENAI_USE_VERTEXAI if it is already set, so the
# backend chosen here reaches all four agents.
demo:
	@. scripts/backend_env.sh || exit 1; nohup $(A2UI)/run_local.sh > $(LOG) 2>&1 < /dev/null &
	@for i in $$(seq 1 60); do curl -sf -o /dev/null http://localhost:8000/ && break; sleep 1; done
	@curl -sf -o /dev/null http://localhost:8000/ && echo "demo up: http://localhost:8000  (log: $(LOG))" \
	  || { echo "demo did not start, see $(LOG)"; exit 1; }

ask:
	python3 $(A2UI)/tests/check_stream.py "$(PROMPT)"

stop:
	-@fuser -k $(PORTS) >/dev/null 2>&1
	@echo "stopped"

evals:
	$(MAKE) -C $(EVALS) eval BACKEND=$(BACKEND)

evals-judge:
	$(MAKE) -C $(EVALS) eval-judge BACKEND=$(BACKEND)

# Read-only: GETs each deployed agent's card without and with an ID token.
auth:
	@scripts/auth_check.sh

trace:
	@p=$${GOOGLE_CLOUD_PROJECT:-$$(gcloud config get-value project 2>/dev/null)}; \
	echo "https://console.cloud.google.com/traces/explorer?project=$$p"; \
	echo 'filter: root:"POST /api/chat_stream"'

# Outward-facing: creates five Cloud Run services in the gcloud project.
deploy:
	$(MAKE) -C $(A2UI) deploy

clean:
	find . -name __pycache__ -type d -prune -exec rm -rf {} +
	rm -rf .ruff_cache
