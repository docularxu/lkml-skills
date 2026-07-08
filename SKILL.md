---
name: sashiko
description: Run a Sashiko AI patch review on a local Linux kernel commit, range, or branch. Invoke when the user mentions sashiko, asks to run or review something with sashiko, or types /sashiko. Drives the locally-deployed sashiko CLI (GLM glm-5.2 via z.ai) — resolves the target and base, runs the review, summarizes findings, and offers to triage them against the user's kernel review heuristics.
---

# Sashiko — local AI patch review

Sashiko is an agentic Linux kernel patch-review system. This skill drives the
locally-deployed `sashiko` CLI to review a commit, a range, or a branch's
patchset, then summarizes the findings. Deployed backend: GLM `glm-5.2` via
z.ai's Anthropic-compatible endpoint.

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

## 2. Pre-flight (confirm the deployment is present)
- Binary exists: `/home/parallels/sashiko.git/target/release/sashiko`
- Config exists: `~/.config/sashiko.toml` (provider = `claude`, model = `glm-5.2`)
- Key exists: `~/.zai-key`
- The cwd is a kernel git tree (a `~/linux-*` worktree, or `~/linux.git`).
  Prefer a clean worktree on the branch being reviewed.

If any prereq is missing, stop and point the user at the deploy runbook.

## 3. Scope — cost control (always consider this)
Cost and wall-time scale with **patches × up to 11 stages × up to 50 turns**.
A large series is expensive and slow on z.ai.
- For a first pass or any series larger than ~5 patches, propose a cheaper mode
  first and **confirm with the user before launching a full multi-patch review**:
  - `--stages 1` — one stage, fast and cheap
  - `--review-patch-index N` — only patch N (1-based, oldest-first)
  - `--no-ai` — validate parsing/application only, no LLM cost, no key needed
- A single commit or small range can run directly.

## 4. Run
Use the env-var-prefixed binary directly (self-contained — does not depend on a
shell wrapper being installed):

```bash
cd <kernel-worktree>
ANTHROPIC_BASE_URL="https://api.z.ai/api/anthropic" \
ANTHROPIC_AUTH_TOKEN="$(cat ~/.zai-key)" \
/home/parallels/sashiko.git/target/release/sashiko review <target>
```
- Single commit / small range: foreground is fine.
- Large series: run in the background, redirect to a log, monitor for
  errors/completion, and report when done.
- To parse findings programmatically, add `--format json`.
- (If the `sashiko-glm` shell function is installed in `~/.bashrc`, `sashiko-glm
  review …` is an equivalent shorthand.)

## 5. Summarize the findings
- Present findings **per patch** with severity, file:line, and a one-line
  description. Quote the concrete issue text for high/critical findings.
- If the output is `No issues found.`, say so plainly.
- Report token usage / approximate cost when shown.

## 6. Offer triage — do NOT auto-run
After presenting sashiko's findings, **offer** (do not automatically do it):
"Want me to triage these against your kernel/lowlevel review heuristics to flag
likely false positives?" Only if the user says yes, apply the `kernel` /
`lowlevel` / `kreview` / `llreview` heuristics to each finding and label it
**real** vs **likely false-positive**, with a one-line reason each.

## Gotchas (always apply)
- **Model is `glm-5.2`, never `glm-5.2[1m]`.** The `[1m]` is a Claude-Code-only
  1M-context selector; z.ai's API rejects it ("Unknown Model", code 1211). It is
  already set correctly in `~/.config/sashiko.toml` — do not change it.
- **Reads are commit-accurate.** Sashiko virtualizes HEAD to the reviewed commit,
  so file/history context comes from that commit out of the object DB
  (`git show <sha>:<file>`). You do NOT need to `git checkout` the commit first,
  and an uncommitted/dirty worktree does NOT pollute the review — the
  "WARNING: Working directory is dirty" message is harmless.
- **Range, not bare branch**, for patchsets.
- **The commit must exist in the repo.** `~/linux.git` has full history, so any
  kernel commit is reachable from any `~/linux-*` worktree.

## Quick reference (each needs the two ANTHROPIC_* env vars from step 4)
```bash
sashiko review a1a389ebd67cf                              # one commit
sashiko review $(git merge-base master HEAD)..HEAD        # whole current branch
sashiko review HEAD~5..HEAD                               # last 5 commits
sashiko review --stages 1 master..HEAD                    # cheap single-stage pass
sashiko review --review-patch-index 3 master..HEAD        # only patch 3
sashiko review --no-ai master..HEAD                       # parse only, no cost
```
