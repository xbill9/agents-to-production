# shellcheck shell=bash
# Sourced by the Makefile. Sets the model backend for the agents.
#   BACKEND=gemini: the Gemini API, key read from GEMINI_KEY_FILE (no gcloud login needed)
#   BACKEND=vertex: Vertex AI with application default credentials
# The rigs' agents use google-genai, which reads GOOGLE_GENAI_USE_VERTEXAI and
# GOOGLE_API_KEY; run_local.sh only sets GOOGLE_GENAI_USE_VERTEXAI when it is unset.

BACKEND=${BACKEND:-gemini}
GEMINI_KEY_FILE=${GEMINI_KEY_FILE:-$HOME/gemini.key}

export GOOGLE_CLOUD_PROJECT=${GOOGLE_CLOUD_PROJECT:-$(gcloud config get-value project 2>/dev/null)}
export GOOGLE_CLOUD_LOCATION=${GOOGLE_CLOUD_LOCATION:-global}

case "$BACKEND" in
  gemini)
    if [ -z "${GOOGLE_API_KEY:-}" ]; then
      if [ ! -f "$GEMINI_KEY_FILE" ]; then
        echo "BACKEND=gemini needs GOOGLE_API_KEY or a key in $GEMINI_KEY_FILE" >&2
        return 1
      fi
      # The key file holds either the bare key or KEY=value.
      GOOGLE_API_KEY=$(tr -d '[:space:]' < "$GEMINI_KEY_FILE" | sed 's/^.*=//')
      export GOOGLE_API_KEY
    fi
    export GOOGLE_GENAI_USE_VERTEXAI=false
    ;;
  vertex)
    export GOOGLE_GENAI_USE_VERTEXAI=true
    export GOOGLE_CLOUD_QUOTA_PROJECT=${GOOGLE_CLOUD_QUOTA_PROJECT:-$GOOGLE_CLOUD_PROJECT}
    ;;
  *)
    echo "BACKEND must be gemini or vertex, got: $BACKEND" >&2
    return 1
    ;;
esac
echo "backend: $BACKEND (GOOGLE_GENAI_USE_VERTEXAI=$GOOGLE_GENAI_USE_VERTEXAI), project: ${GOOGLE_CLOUD_PROJECT:-none}"
