#!/bin/bash
# Shared checks for apps that the Module 3 agent runs. Sourced after devx-lib.sh by Module 3's
# validate.sh and by the White Belt practical; not run on its own.
# Set REPO to the shared Git repository that the agent watches.

PROJECT=dojo-gitops # the project name in reconcile.sh

wanted() { git -C "$REPO" show main:compose.yaml 2> /dev/null; }
from_git() { wanted | docker compose -p "$PROJECT" -f - config "$@" 2> /dev/null; }
# "<service> <hash of its settings>" for each service, in Git and as it runs
hashes_in_git() { from_git --hash '*' | sort; }
hashes_running() {
  docker ps --filter "label=com.docker.compose.project=$PROJECT" \
    --format '{{.Label "com.docker.compose.service"}} {{.Label "com.docker.compose.config-hash"}}' | sort
}
matches_git() { [ -n "$(hashes_in_git)" ] && [ "$(hashes_in_git)" = "$(hashes_running)" ]; }

check_agent() { # <where to find the command that starts it>
  docker rm -f "${PROJECT}-web-1" > /dev/null 2>&1 || true
  local waited=0
  while [ "$waited" -lt 30 ]; do
    sleep 2
    waited=$((waited + 2))
    if matches_git && curl -sf --max-time 5 http://localhost:8093/ > /dev/null; then
      record_test "Agent" "PASS" "this check removed the web app, and the agent put it back within ${waited} seconds"
      return
    fi
  done
  record_test "Agent" "FAIL" "this check removed the web app and nothing put it back in 30 seconds: start the agent ($1)"
}
