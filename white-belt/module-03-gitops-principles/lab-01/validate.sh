#!/bin/bash
# Validate White Belt Module 03 Lab 01. Needs Docker and Git, and the agent still running.
# It removes the web container once, to see the agent put it back.
# Usage: bash white-belt/module-03-gitops-principles/lab-01/validate.sh   (from the uFawkesDojo root)
# Exit: 0 = all checks passed, 1 = one or more failed.
set -euo pipefail
# shellcheck source=../../devx-lib.sh
source "$(dirname "$0")/../../devx-lib.sh"
# shellcheck source=../../gitops-lib.sh
source "$(dirname "$0")/../../gitops-lib.sh"

REPO="${GITOPS_REPO:-$HOME/dojo-labs/gitops/environment.git}"

check_tools() {
  local missing=() cmd
  for cmd in docker git curl; do command -v "$cmd" > /dev/null 2>&1 || missing+=("$cmd"); done
  docker compose version > /dev/null 2>&1 || missing+=("docker compose")
  if [ ${#missing[@]} -eq 0 ]; then
    record_test "Tools" "PASS" "docker, docker compose, git and curl are installed"
  else
    record_test "Tools" "FAIL" "missing: ${missing[*]}"
  fi
}

check_history() {
  local commits
  commits=$(git -C "$REPO" rev-list --count main 2> /dev/null || echo 0)
  if [ "$commits" -ge 5 ] && grep -q '^Revert ' <<< "$(git -C "$REPO" log main --format=%s)"; then
    record_test "History" "PASS" "$commits commits in the shared repository, with a revert among them"
  else
    record_test "History" "FAIL" "expected 5 or more pushed commits and a revert, found $commits: redo Steps 3 to 6, and push"
  fi
}

check_two_services() {
  local count
  count=$( (from_git --services || true) | wc -l | tr -d ' ')
  if [ "$count" -ge 2 ] && curl -sf --max-time 5 http://localhost:8094/ > /dev/null; then
    record_test "Second app" "PASS" "Git asks for $count apps, and the new one answers on port 8094"
  else
    record_test "Second app" "FAIL" "Git should ask for a second app that answers on port 8094: redo Step 6"
  fi
}

check_matches() {
  if matches_git; then
    record_test "Git matches what runs" "PASS" "every app runs with the settings in Git"
  else
    record_test "Git matches what runs" "FAIL" "what runs differs from Git: is the agent running, and did you push?"
  fi
}

log_info "Starting White Belt Module 03 Lab 01 validation..."
check_tools
check_history
check_two_services
check_matches
check_agent "Step 2"

print_summary "White Belt Module 03 Lab 01"
