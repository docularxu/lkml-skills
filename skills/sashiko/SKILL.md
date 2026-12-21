---
name: sashiko
description: Run a Sashiko AI patch review on a local Linux kernel commit, range, or branch. Invoke when the user mentions sashiko, asks to run or review something with sashiko, or types /sashiko. Updates the local sashiko from upstream first, then holds only the local rules for running it (where it is, quota, one patch at a time, resume); the tool's own help has the rest.
---

# Sashiko: local rules

Sashiko is an upstream tool with its own documentation. For commands and
flags read `sashiko review --help` and `~/sashiko.git/docs/sashiko-cli.md`,
not this file. This file holds what upstream cannot know.

## Where it is

- Binary: `~/sashiko.git/target/release/sashiko` (not on `PATH`).
- Config: `~/.config/sashiko.toml`, provider `claude-cli`. It runs on the
  local Claude Code login: no API key, no environment variable.
- Run it from the kernel worktree that has the commits.

## First: bring sashiko up to date

Upstream releases often. On each activation, before the review:

```bash
cd ~/sashiko.git && git fetch origin && git rev-list --count HEAD..origin/main
```

- `0`: nothing to do.
- More than 0: `git merge --ff-only origin/main && cargo build --release`
  (a few minutes), then check with `sashiko --version` and, in the kernel
  worktree, `sashiko review --no-ai HEAD`. Tell the user the old and the
  new version.
- Skip the update, and say so, when a sashiko process is running
  (`pgrep -x sashiko`) or when the task is to `--resume` a stopped run:
  finish that on the version that started it.
- If the fetch, the merge or the build fails, or the check after it fails
  (a new release may want a new key in the config), do not force anything
  and do not edit the config beyond what the error names: report it. Use
  the old binary only if it is still there and the user agrees.

## Rules

- Every stage spends the user's Claude subscription quota, the same pool the
  interactive session uses. Before anything larger than two or three
  patches, say how many patches it is and wait for a yes.
- One patch at a time. Loop over single SHAs; do not pass a whole range for
  a large series. `concurrency = 1` in the config is never raised.
- A run that stopped (quota, timeout, Ctrl-C) is continued with `--resume`.
  Never restart it from scratch.
- Review the patches as they will be sent. Not fixup commits on an unfolded
  branch.
- A bare branch name reviews only its tip. For a series use a range,
  `$(git merge-base <upstream> HEAD)..HEAD`.
- "Working directory is dirty" is harmless: sashiko reads each commit from
  the object database. Do not check out, stash or clean for it.
- `--no-ai` checks patch extraction only and costs nothing.

## After the run

- Report per patch: severity, file:line, one line each. Quote the text of
  high and critical findings. Say plainly when there are none.
- Offer to triage the findings against the user's own review heuristics;
  do it only on a yes.
- Keep sashiko output out of a separate kernel review pass: two result
  files, neither seeds the other.
