#!/usr/bin/env bash
# incident.sh: adds a colleague's change to your app, for Task 2 of the White Belt practical.
# Reading on gives the answer away.
#
# Usage: bash assessments/white-belt/incident.sh      (from the uFawkesDojo root)
# Env: APP (default belt-app), UFDEVX_DIR (default ~/dojo-labs/uFawkesDevX)
# Exit: 0 = the change is in your app, 1 = nothing was changed, and it says why.
set -euo pipefail
# shellcheck source=../../white-belt/devx-lib.sh
source "$(dirname "$0")/../../white-belt/devx-lib.sh"

APP="${APP:-belt-app}"
APP_DIR="${UFDEVX_DIR}/${APP}"
SUBJECT="Show 1,000 items on a page in production"

stop() {
  log_error "$1"
  exit 1
}

has_own_history || stop "${APP_DIR} has no Git history of its own yet: finish Task 1 first"
if grep -qxF "$SUBJECT" <<< "$(git -C "$APP_DIR" log --format=%s)"; then
  stop "Sam's change is already in ${APP}: release it"
fi
[ -z "$(git -C "$APP_DIR" status --porcelain)" ] || stop "${APP} has changes you haven't committed: commit them first"
[ "$(running_commit "${APP}-production")" = "$(git -C "$APP_DIR" rev-parse HEAD)" ] \
  || stop "production has to run your newest commit first: finish Task 1"
grep -q '^app = Flask(__name__)$' "$APP_DIR/src/app.py" || stop "no line 'app = Flask(__name__)' in ${APP}/src/app.py: put it back"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cat > "$work/added" << 'PY'

# How many items one page shows
PAGE_SIZE = int(os.environ.get("PAGE_SIZE", "20"))


@app.route("/items")
def items():
    return jsonify(page_size=PAGE_SIZE)
PY
awk -v added="$work/added" '
  {print}
  /^app = Flask\(__name__\)$/ {while ((getline line < added) > 0) print line}
' "$APP_DIR/src/app.py" > "$work/app.py"
cat "$work/app.py" > "$APP_DIR/src/app.py"
echo "PAGE_SIZE=20" >> "$APP_DIR/deploy/staging.env"
echo "PAGE_SIZE=1,000" >> "$APP_DIR/deploy/production.env"

git -C "$APP_DIR" -c user.name="Sam" -c user.email="sam@example.com" -c commit.gpgsign=false \
  commit -q -am "$SUBJECT"
log_success "Sam's change is the newest commit in ${APP}: \"${SUBJECT}\""
echo "Release it, first to staging and then to production."
