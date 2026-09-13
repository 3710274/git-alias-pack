#!/usr/bin/env bash
# Static checks and guard behaviour tests.
set -uo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
ZERO=0000000000000000000000000000000000000000
FAIL=0

ok() { printf 'ok   %s\n' "$1"; }
bad() { printf 'fail %s\n' "$1"; FAIL=1; }

for script in "$ROOT/install.sh" "$ROOT/bin/force-push-guard.sh"; do
  if bash -n "$script" 2>/dev/null; then
    ok "syntax $(basename "$script")"
  else
    bad "syntax $(basename "$script")"
  fi
done

if python3 - "$ROOT/config/aliases.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)
assert data["guard"]["protected"], "protected branch list is empty"
assert data["guard"]["override_env"] == "GIT_GUARD_ALLOW_FORCE"
assert len(data["alias"]) >= 5, "expected at least five aliases"
PY
then
  ok "toml inventory"
else
  bad "toml inventory"
fi

guard_case() {
  local name=$1 expected=$2 line=$3 allow=$4
  printf '%s\n' "$line" | GIT_GUARD_ALLOW_FORCE="$allow" \
    "$ROOT/bin/force-push-guard.sh" >/dev/null 2>&1
  if [ "$?" -eq "$expected" ]; then
    ok "$name"
  else
    bad "$name"
  fi
}

guard_case "new protected branch allowed" 0 \
  "refs/heads/main deadbeef refs/heads/main $ZERO" 0
guard_case "protected delete blocked" 1 \
  "refs/heads/main $ZERO refs/heads/main deadbeef" 0
guard_case "non-ff blocked" 1 \
  "refs/heads/main deadbeef refs/heads/main cafe1234" 0
guard_case "override allows non-ff" 0 \
  "refs/heads/main deadbeef refs/heads/main cafe1234" 1
guard_case "feature branch untouched" 0 \
  "refs/heads/topic deadbeef refs/heads/topic cafe1234" 0

printf '%d failure(s)\n' "$FAIL"
exit "$FAIL"
