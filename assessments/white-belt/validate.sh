#!/usr/bin/env bash
# Check the White Belt practical (uFawkesDevX v1.6.0, uFawkesObs v1.2.0), with the agent running.
# It removes the app on port 8093 once, to see the agent put it back.
# Usage: bash assessments/white-belt/validate.sh   (from the uFawkesDojo root)
# Env: APP (default belt-app), BELT_DIR (default ~/dojo-labs/belt)
# Exit: 0 = all checks passed, 1 = one or more failed.
set -euo pipefail
WHITE_BELT="$(dirname "$0")/../../white-belt"
# shellcheck source=../../white-belt/devx-lib.sh
source "${WHITE_BELT}/devx-lib.sh"
# shellcheck source=../../white-belt/gitops-lib.sh
source "${WHITE_BELT}/gitops-lib.sh"

APP="${APP:-belt-app}"
APP_DIR="${UFDEVX_DIR}/${APP}"
BELT_DIR="${BELT_DIR:-$HOME/dojo-labs/belt}"
NOTES="${BELT_DIR}/notes.md"
REPO="${BELT_DIR}/environment.git"

newest() { git -C "$APP_DIR" rev-parse --verify --quiet HEAD 2> /dev/null || true; }

# The environment is healthy, and runs the newest commit
check_newest() { # <environment> <port> <task>
  local sha
  sha=$(running_commit "${APP}-$1")
  if [ -n "$sha" ] && [ "$sha" != "$(newest)" ]; then
    record_test "$1" "FAIL" "it runs ${sha:0:12}, and your newest commit is $(newest | cut -c1-12): release that one"
  else
    check_environment "$1" "$2" "$3"
  fi
}

check_change() {
  local size
  size=$(curl -s --max-time 5 http://localhost:8092/items 2> /dev/null | jq -r .page_size 2> /dev/null || true)
  if [ "$size" = "1000" ]; then
    record_test "Sam's change" "PASS" "production shows 1000 items on a page"
  else
    record_test "Sam's change" "FAIL" "http://localhost:8092/items should show 1000 (got: ${size:-no answer}): finish Task 2"
  fi
}

check_rate() {
  local cfr mine
  cfr=$(dora dora_cfr_pct)
  mine=$(sed -nE 's/^Change failure rate:[^0-9]*([0-9]+([.][0-9]+)?) *%.*/\1/p' "$NOTES" 2> /dev/null | head -1)
  if [ -z "$mine" ]; then
    record_test "Your number" "FAIL" "no 'Change failure rate: ..%' in ${NOTES}: do Task 3"
  elif [ -z "$cfr" ]; then
    record_test "Your number" "FAIL" "uFawkesObs knows no deploys of ${APP} yet, so it can't be compared: see the line about Metrics"
  elif awk -v a="$mine" -v b="$cfr" 'BEGIN {d = a - b * 100; exit !(d < 1 && d > -1)}'; then
    record_test "Your number" "PASS" "you worked out ${mine}%, and so did uFawkesObs"
  else
    record_test "Your number" "FAIL" "you wrote ${mine}%, and uFawkesObs has another number: count every commit you put into production once, the failed one too"
  fi
}

check_notes() {
  local empty
  # A heading counts when five words or more follow it
  empty=$(awk '
    /^## / {if (h != "" && n < 5) print h; h = substr($0, 4); n = 0; next}
    h != "" {n += NF}
    END {if (h == "") print "all four"; else if (n < 5) print h}
  ' "$NOTES" 2> /dev/null | paste -sd ';' - || true)
  if [ -f "$NOTES" ] && [ -z "$empty" ]; then
    record_test "Your notes" "PASS" "all parts are filled in. Compare them with ours in practical.md"
  else
    record_test "Your notes" "FAIL" "write a sentence or more in ${NOTES} under: ${empty:-all four}"
  fi
}

check_environment_history() {
  local commits
  commits=$(git -C "$REPO" rev-list --count main 2> /dev/null || echo 0)
  if [ "$commits" -ge 3 ] && grep -q '^Revert ' <<< "$(git -C "$REPO" log main --format=%s)"; then
    record_test "Environment history" "PASS" "$commits commits in ${REPO}, with a revert among them"
  else
    record_test "Environment history" "FAIL" "expected 3 or more pushed commits and a revert in ${REPO}, found $commits: do Task 4"
  fi
}

check_git_runs_newest() {
  local sha
  sha=$(running_commit "$PROJECT")
  if ! matches_git; then
    record_test "Git runs the app" "FAIL" "what runs differs from Git: is the agent running, and did you push?"
  elif [ -n "$sha" ] && [ "$sha" = "$(newest)" ]; then
    record_test "Git runs the app" "PASS" "port 8093 runs ${sha:0:12}, as Git says"
  else
    record_test "Git runs the app" "FAIL" "it runs ${sha:-no commit of ${APP}}, and not your newest commit: change the image in compose.yaml, and push"
  fi
}

log_info "Checking your White Belt practical..."
check_prerequisites
check_stack
check_newest staging 8091 "Task 1"
check_newest production 8092 "Task 2"
check_change
check_metrics "Task 2"
check_rate
check_notes
check_environment_history
check_git_runs_newest
check_agent "the command is in Module 3's lab, Step 2"

print_summary "White Belt practical"
