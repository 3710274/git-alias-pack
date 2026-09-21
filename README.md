# git-alias-pack

A small pack of git aliases with an optional pre-push guard. It is meant to be
included from an existing global config rather than replacing it, so the pack
can be adopted one alias at a time.

## Why

Long-form git invocations are easy to mistype and hard to review. Keeping the
aliases in one included file makes them diffable, and the guard gives the
`pushf` alias a safety net on shared branches.

## What it provides

- `aliases.gitconfig` holds the inspect, stage, commit, and sync aliases.
- `.gitconfig` is the minimal host file: it includes the pack and sets a few
  defaults such as `pull.rebase` and `push.default`.
- `bin/force-push-guard.sh` refuses non-fast-forward updates to `main`,
  `master`, and `release`.
- `config/aliases.toml` records the alias inventory and guard policy so the
  test suite can check that config and docs do not drift.

## Behaviour and edge cases

- A new remote branch is allowed; there is nothing to overwrite yet.
- Deleting a protected branch is always refused, override or not.
- `GIT_GUARD_ALLOW_FORCE=1` permits a non-fast-forward push and prints a note.
- `GIT_GUARD_PROTECTED` replaces the protected list for one invocation.
- Hooks installed outside `.git/hooks` need `core.hooksPath`; the installer
  prints the exact command.

## Usage

```sh
git clone https://github.com/3710274/git-alias-pack
cd git-alias-pack
./install.sh --dry-run
./install.sh
```

## Tests

```sh
./tests/run-tests.sh
```

The suite runs `bash -n` on both scripts, parses the TOML inventory with the
Python standard library, and feeds synthetic ref lines to the guard.

## Caveats

Alias names are short on purpose; if you already define `st` or `co`, rename
the entry before including the pack. The guard only inspects the refs git
hands to the hook, so a client that skips hooks bypasses it entirely.
