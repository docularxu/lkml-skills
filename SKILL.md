---
name: sashiko
description: Run a Sashiko AI patch review on a local Linux kernel commit, range, or branch. Invoke when the user mentions sashiko, asks to run or review something with sashiko, or types /sashiko. Drives the locally-deployed sashiko CLI, which shells out to the local Claude Code install (provider claude-cli) — resolves the target and base, runs the review, summarizes findings, and offers to triage them against the user's kernel review heuristics.
---

# Sashiko — local AI patch review

Sashiko is an agentic Linux kernel patch-review system. This skill drives the
locally-deployed `sashiko` CLI to review a commit, a range, or a branch's
patchset, then summarizes the findings.

**Backend: `provider = "claude-cli"`** — sashiko shells out to the locally
installed `claude` binary (`src/ai/claude_cli.rs`), running

```
claude --print --output-format json --no-session-persistence --model <model> [--effort <e>]
```

That is pure text-completion mode: no tools, no file access, no session
persistence. Auth comes from the local Claude Code login (**subscription**), so
there is **no API key and no environment variable to set** — just run the binary.

> The old GLM-via-z.ai backend is gone. That key is dead and has been deleted.
> Do not reintroduce `ANTHROPIC_BASE_URL` / `ANTHROPIC_AUTH_TOKEN` / `~/.zai-key`.

**References (read for full detail when needed):**
- Deploy runbook: `~/jarvis-workspace/claude-notes-by-ubuntu-mini/sashiko.git/deploy-local-review.md`
- How-to (ranges, single commits, all flags, examples): `~/jarvis-workspace/engineering-notes/sashiko-review-local-patchset.md`

## 1. Resolve the target
Infer from the user's request:
- **A single commit** (`<sha>`, tag, `HEAD~N`, `HEAD`) → review that one commit.
- **A branch / patchset** → derive the base with `git merge-base <upstream> HEAD`
  (upstream is usually `master`; confirm with the user if unsure), then review
  `base..HEAD` — the whole series, oldest→newest.
- **A range** → use as given (e.g. `HEAD~5..HEAD`).

**Golden rule:** a bare branch name reviews only its *tip*. For a whole patchset
you MUST use a range `base..branch`.

## 2. Pre-flight
- Binary exists: `/home/parallels/sashiko.git/target/release/sashiko`
- Config exists: `~/.config/sashiko.toml` with `provider = "claude-cli"`
- `claude` is on `$PATH` and logged in (`claude --version`)
- The cwd is a kernel git tree (a `~/linux-*` worktree, or `~/linux.git`).

If any prereq is missing, stop and point the user at the deploy runbook.

## 3. Scope — cost control (always consider this)

**Every stage is a `claude --print` call against the user's own Claude
subscription quota** — the same pool the interactive session is spending. Cost
scales with **patches × up to 11 stages × up to 50 turns**, so a 14-patch series
is on the order of 150 stages. That is a large, real spend.

Always state the stage count and confirm the scope before launching anything
bigger than a couple of patches. Cheaper modes:
- `--no-ai` — validate patch extraction/application only, zero model cost
- review one `<sha>` at a time instead of a range, so the run can be stopped
- drop `model` to `"haiku"`, or lower `max_interactions`, in `~/.config/sashiko.toml`

## 4. Run
No environment variables needed:

```bash
cd <kernel-worktree>
/home/parallels/sashiko.git/target/release/sashiko review <target>
```
- Single commit / small range: foreground is fine.
- Large series: run in the background, redirect to a log, monitor for
  errors/completion, and report when done.
- To parse findings programmatically, add `--format json`.

**Serialize large series.** `sashiko review <range>` fans every patch out
concurrently. Prefer a loop over single SHAs when reviewing more than a few
patches, so the run is interruptible and the quota burn is visible per patch.

## 5. Summarize the findings
- Present findings **per patch** with severity, file:line, and a one-line
  description. Quote the concrete issue text for high/critical findings.
- If the output is `No issues found.`, say so plainly.
- Report token usage when shown.

## 6. Offer triage — do NOT auto-run
After presenting sashiko's findings, **offer** (do not automatically do it):
"Want me to triage these against your kernel/lowlevel review heuristics to flag
likely false positives?" Only if the user says yes, apply the `kernel` /
`lowlevel` / `kreview` / `llreview` heuristics to each finding and label it
**real** vs **likely false-positive**, with a one-line reason each.

Note: `review-prompts.git/kernel/review-core.md` forbids treating Sashiko output
as review evidence inside a *kernel* review. Keep a sashiko pass and a `/kseries`
pass in separate result files; never let one seed the other.

## Gotchas (always apply)
- **Reads are commit-accurate.** Sashiko virtualizes HEAD to the reviewed commit,
  so file/history context comes from that commit out of the object DB
  (`git show <sha>:<file>`). You do NOT need to `git checkout` the commit first,
  and an uncommitted/dirty worktree does NOT pollute the review — the
  "WARNING: Working directory is dirty" message is harmless.
- **Range, not bare branch**, for patchsets.
- **The commit must exist in the repo.** `~/linux.git` has full history, so any
  kernel commit is reachable from any `~/linux-*` worktree.

## Quick reference
```bash
sashiko review a1a389ebd67cf                              # one commit
sashiko review $(git merge-base master HEAD)..HEAD        # whole current branch
sashiko review HEAD~5..HEAD                               # last 5 commits
sashiko review --format json <sha>                        # machine-readable
sashiko review --no-ai master..HEAD                       # parse only, no cost
```
