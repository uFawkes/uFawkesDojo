#!/bin/bash
# Validate White Belt Module 04 Lab 01 (uFawkesDevX v1.5.0, uFawkesObs v1.2.0).
# Usage: bash white-belt/module-04-first-deployment/lab-01/validate.sh   (from the uFawkesDojo root)
# Exit: 0 = all checks passed, 1 = one or more failed.
set -euo pipefail
# shellcheck source=../../devx-lib.sh
source "$(dirname "$0")/../../devx-lib.sh"

APP=my-first-app
APP_DIR="${UFDEVX_DIR}/${APP}"

check_history() {
  local n
  n=$(git -C "$APP_DIR" rev-list --count HEAD 2> /dev/null || echo 0)
  if has_own_history && [ "$n" -ge 3 ]; then
    record_test "Releases" "PASS" "${APP} has ${n} commits"
  else
    record_test "Releases" "FAIL" "${APP_DIR} needs its own Git history with three or more commits: see Steps 2, 4 and 5"
  fi
}

log_info "Starting White Belt Module 04 Lab 01 validation..."
check_prerequisites
check_stack
check_history
check_environment staging 8091 "Step 3"
check_environment production 8092 "Step 6"
check_metrics "Steps 5 and 6"

print_summary "White Belt Module 04 Lab 01"
