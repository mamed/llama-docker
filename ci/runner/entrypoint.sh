#!/usr/bin/env bash
set -euo pipefail

RUNNER_HOME="${RUNNER_HOME:-/runner}"
RUNNER_URL="${RUNNER_URL:-https://github.com/mamed/llama-docker}"
RUNNER_NAME="${RUNNER_NAME:-llama-docker-ci-runner}"
RUNNER_LABELS="${RUNNER_LABELS:-llama-docker,linux,x64}"
WORK_DIR="${RUNNER_WORK:-$RUNNER_HOME/_work}"

log() { printf '[entrypoint] %s\n' "$*" >&2; }

if [[ -f "$RUNNER_HOME/.runner" ]]; then
  log "already registered as '$RUNNER_NAME' — starting the runner"
  exec "$RUNNER_HOME/run.sh"
fi

if [[ -z "${GH_REGISTRATION_TOKEN:-}" ]]; then
  log "ERROR: GH_REGISTRATION_TOKEN is not set and there is no .runner file."
  exit 1
fi

"$RUNNER_HOME/config.sh" --unattended \
  --url "$RUNNER_URL" \
  --token "$GH_REGISTRATION_TOKEN" \
  --name "$RUNNER_NAME" \
  --labels "$RUNNER_LABELS" \
  --work "$WORK_DIR" \
  --runnergroup Default \
  --disableupdate

log "registered"
if [[ "${CI_RUNNER_REGISTER_ONLY:-0}" == "1" ]]; then
  log "CI_RUNNER_REGISTER_ONLY=1 — stopping after registration"
  exit 0
fi
exec "$RUNNER_HOME/run.sh"
