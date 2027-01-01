#!/usr/bin/env bash
# scripts/run-white-belt-practical.sh: does the White Belt practical, as a learner would.
#
# It runs every command in assessments/white-belt/practical.md, in order, with one right answer
# for each task in between. It also checks that the practical's own check says no to unfinished
# work. The nightly runs it (live-acceptance.yml) after scripts/run-devx-labs.sh, and needs the
# same setup. This file holds the answers, so learners shouldn't read it first.
set -euo pipefail

export UFDEVX_DIR="${UFDEVX_DIR:-$HOME/dojo-labs/uFawkesDevX}"
DOJO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
export DOJO_DIR
export BELT="$HOME/dojo-labs/belt" APP_DIR="$UFDEVX_DIR/belt-app"
export AGENT_LOG="/tmp/belt-agent.log"
rm -rf "$APP_DIR" "$BELT"

release() { make -C "$UFDEVX_DIR" deploy APP=belt-app ENV="$1" ${2:+VERSION="$2"}; }
short() { git -C "$APP_DIR" rev-parse --short=12 "$1"; }

# must_fail <what> <text> : the check has to fail, and say so in a line that holds <text>
must_fail() {
  local out
  if out=$(bash "$DOJO_DIR/assessments/white-belt/validate.sh" 2>&1); then
    echo "FAIL the check passed, although $1" >&2
    return 1
  fi
  grep -qF -- "$2" <<< "$(grep -F "[✗]" <<< "$out")" || {
    echo "FAIL the check didn't mention '$2', although $1:" >&2
    echo "$out" >&2
    return 1
  }
  echo "ok   the check says no when $1"
}

start_agent() {
  bash "$DOJO_DIR/white-belt/module-03-gitops-principles/lab-01/reconcile.sh" "$BELT/environment.git" >> "$AGENT_LOG" 2>&1 &
  echo $! > /tmp/belt-agent.pid
}
stop_agent() { kill "$(cat /tmp/belt-agent.pid)" 2> /dev/null || true; }

put_live() { # <commit> <message>: through Git only
  cat > "$BELT/environment/compose.yaml" << YAML
services:
  web:
    image: belt-app:$(short "$1")
    ports: ["127.0.0.1:8093:8080"]
YAML
  git -C "$BELT/environment" add compose.yaml
  git -C "$BELT/environment" commit -q -m "$2"
  git -C "$BELT/environment" push -q -u origin main
}

shows() { # <commit>: port 8093 runs that commit within 30 seconds
  local want i
  want="belt-app:$(short "$1")"
  for i in $(seq 15); do
    sleep 2
    [ "$(docker inspect --format '{{.Config.Image}}' dojo-gitops-web-1 2> /dev/null)" = "$want" ] \
      && curl -sf --max-time 5 http://localhost:8093/health > /dev/null && return 0
  done
  echo "FAIL port 8093 doesn't run $want after $((i * 2)) seconds" >&2
  cat "$AGENT_LOG" >&2
  return 1
}

task_1() {
  must_fail "nothing is done yet" "no commit of belt-app is running"
  (cd "$UFDEVX_DIR" && cookiecutter templates/python-flask-app --no-input \
    project_name="Belt App" project_slug="belt-app")
  git -C "$APP_DIR" init -q -b main
  git -C "$APP_DIR" add .
  git -C "$APP_DIR" commit -q -m "First version"
  release staging
  release production
}

task_2_to_4() {
  release staging
  if release production; then
    echo "FAIL Sam's change should break production" >&2
    return 1
  fi
  must_fail "production is down" "production: no commit of belt-app is running"
  release production "$(short HEAD~1)"
  must_fail "production is back, but on the older version" "production: it runs"
  sed -i 's/^PAGE_SIZE=1,000$/PAGE_SIZE=1000/' "$APP_DIR/deploy/production.env"
  git -C "$APP_DIR" commit -q -am "Write the number without a comma"
  release staging
  release production

  # Three commits went to production, and one of them failed, so 33%. A wrong number first.
  sed -i 's/^Change failure rate: .*/Change failure rate: 50%/
    s/^## .*/&\n\nOne or two sentences go here, in the words of the learner./' "$BELT/notes.md"
  sleep 20
  must_fail "the change failure rate is wrong" "you wrote 50%"
  sed -i 's/^Change failure rate: .*/Change failure rate: 33%/' "$BELT/notes.md"

  git init -q --bare -b main "$BELT/environment.git"
  git init -q -b main "$BELT/environment"
  git -C "$BELT/environment" remote add origin "$BELT/environment.git"
  put_live HEAD "Run the newest version"
  start_agent
  shows HEAD
  put_live HEAD~2 "Run the first version"
  shows HEAD~2
  git -C "$BELT/environment" revert --no-edit HEAD
  git -C "$BELT/environment" push -q
  shows HEAD
  stop_agent
  must_fail "the agent is stopped" "nothing put it back"
  start_agent
  shows HEAD
}

export -f release short must_fail start_agent stop_agent put_live shows task_1 task_2_to_4
# What each task asks for, after the block that comes before it. The numbers are the order of
# the bash blocks in practical.md, so update them if a block is added or removed.
export AFTER_BLOCK_2=task_1
export AFTER_BLOCK_3=task_2_to_4
export AFTER_BLOCK_4=stop_agent

transcript="$(mktemp)"
"$DOJO_DIR/scripts/run-lab-instructions.sh" "$DOJO_DIR/assessments/white-belt/practical.md" 2>&1 | tee "$transcript"

fail=0
expect() { # <text or pattern> <what it shows>
  if grep -qE -- "$1" "$transcript"; then echo "ok   $2"; else
    echo "FAIL $2 (looked for: $1)" >&2
    fail=1
  fi
}
echo "== what the practical tells the learner to expect"
expect "ValueError: invalid literal for int\(\) with base 10: '1,000'" "Sam's change prints its reason"
expect '^Passed +: 11' "the check has 11 parts"
expect '^Failed +: 0' "all of them pass at the end"
exit "$fail"
