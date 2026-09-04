#!/usr/bin/env bash
# Install the alias pack into the user config directory.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
ALIAS_TARGET=$CONFIG_HOME/git/aliases.gitconfig
HOOK_DIR=${GIT_HOOK_DIR:-$HOME/.git-hooks}

usage() {
  printf 'usage: %s [--dry-run]\n' "$(basename "$0")"
}

DRY_RUN=0
while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

HOOK_TARGET=$HOOK_DIR/pre-push

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf 'would: %s\n' "$*"
  else
    "$@"
  fi
}

run mkdir -p "$CONFIG_HOME/git"
run install -m 0644 "$ROOT/aliases.gitconfig" "$ALIAS_TARGET"
run mkdir -p "$HOOK_DIR"
run install -m 0755 "$ROOT/bin/force-push-guard.sh" "$HOOK_TARGET"

printf 'aliases -> %s\n' "$ALIAS_TARGET"
printf 'hook    -> %s\n' "$HOOK_TARGET"
printf 'activate with: git config --global core.hooksPath %s\n' "$HOOK_DIR"
