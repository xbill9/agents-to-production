#!/usr/bin/env bash
# Shows that the deployed agents accept only authenticated calls: each agent's
# card fetched with no credentials (expect 403), then the public web app's home
# page (expect 200), which reaches the agents with its own service account.
# Read-only: one GET per service. Needs the services from `make deploy`.
set -euo pipefail

PROJECT=${GOOGLE_CLOUD_PROJECT:-$(gcloud config get-value project 2>/dev/null)}
REGION=${REGION:-us-central1}
CARD=/a2a/agent/.well-known/agent-card.json

url_of() {
  gcloud run services describe "$1" --project "$PROJECT" --region "$REGION" \
    --format='value(status.url)' 2>/dev/null || true
}

fail=0
check() {  # service path expected
  local url code
  url=$(url_of "$1")
  if [ -z "$url" ]; then
    printf '%-16s not deployed in %s/%s\n' "$1" "$PROJECT" "$REGION"; fail=1; return
  fi
  code=$(curl -s -o /dev/null -w '%{http_code}' "$url$2")
  printf '%-16s %-4s (expect %s)  %s%s\n' "$1" "$code" "$3" "$url" "$2"
  [ "$code" = "$3" ] || fail=1
}

echo "project $PROJECT, region $REGION, no credentials:"
for s in researcher judge content-builder orchestrator; do check "$s" "$CARD" 403; done
check course-creator / 200
exit "$fail"
