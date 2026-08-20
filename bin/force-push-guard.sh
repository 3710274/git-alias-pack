#!/usr/bin/env bash
# Pre-push hook that blocks non-fast-forward updates to protected branches.
set -euo pipefail

PROTECTED=${GIT_GUARD_PROTECTED:-main master release}
ALLOW_FORCE=${GIT_GUARD_ALLOW_FORCE:-0}
ZERO=0000000000000000000000000000000000000000

is_protected() {
  local branch=$1 candidate
  for candidate in $PROTECTED; do
    if [ "$candidate" = "$branch" ]; then
      return 0
    fi
  done
  return 1
}

is_zero() {
  [ "$1" = "$ZERO" ]
}

check_ref() {
  local local_sha=$1 remote_ref=$2 remote_sha=$3
  local branch=${remote_ref#refs/heads/}

  if ! is_protected "$branch"; then
    return 0
  fi
  if is_zero "$local_sha"; then
    printf 'guard: refusing to delete protected branch %s\n' "$branch" >&2
    return 1
  fi
  if is_zero "$remote_sha"; then
    return 0
  fi
  if [ "$ALLOW_FORCE" = "1" ]; then
    printf 'guard: override accepted for %s\n' "$branch" >&2
    return 0
  fi
  if git merge-base --is-ancestor "$remote_sha" "$local_sha" 2>/dev/null; then
    return 0
  fi
  printf 'guard: non-fast-forward push to %s blocked\n' "$branch" >&2
  printf 'guard: rebase first or set GIT_GUARD_ALLOW_FORCE=1\n' >&2
  return 1
}

main() {
  local status=0 local_ref local_sha remote_ref remote_sha
  while read -r local_ref local_sha remote_ref remote_sha; do
    if [ -z "${remote_ref:-}" ]; then
      continue
    fi
    if ! check_ref "$local_sha" "$remote_ref" "$remote_sha"; then
      status=1
    fi
  done
  return "$status"
}

main "$@"
