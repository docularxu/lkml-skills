# kernel-tools

Personal Linux-kernel tooling for [Claude Code](https://claude.com/claude-code) —
skills that drive external kernel review/debug tools from inside a Claude Code
session, across Guodong's machine fleet.

By **Guodong Xu** (`docularxu` · docular.xu@gmail.com).

## Skills

| Skill | What it does |
|-------|--------------|
| [`kernel-commit`](skills/kernel-commit/) | Write, shorten or review the commit message of a kernel patch: what the body says and leaves out, the subject prefix, trailer order and credits, and the per-version changelog below the `---` line. |
| [`kernel-cover`](skills/kernel-cover/) | Write or revise the cover letter of a kernel patch series and its "Changes in vN" list: what belongs in a cover and what stays out, how long the list may be, who is credited. Ships `scripts/b4-set-cover` to write the cover into a b4 prep branch safely. |
| [`kernel-reply`](skills/kernel-reply/) | Prepare kernel mailing-list replies: ready-to-send `.eml` files (or neomutt cribs) with per-finding inline answers, submitting-patches-compliant quoting and trimming, plain 8bit, threading and identity checks, and a verification table before handover. |
| [`sashiko`](skills/sashiko/) | Drive the locally-deployed [sashiko](https://github.com/sashiko-dev/sashiko) CLI to AI-review a kernel commit, range, or branch — resolve the target, control scope/cost, summarize findings, and offer triage against my review heuristics. |

## Scope

Skills here **drive kernel tooling**. They are not the tools themselves, and not
Claude Code meta-tooling:

- The tool being driven lives elsewhere — e.g. `sashiko` is an upstream Rust
  project at `~/sashiko.git` (`github.com/sashiko-dev/sashiko`); this repo only
  holds the runbook for invoking it correctly.
- Skills that operate on Claude Code's own data (sessions, transcripts, config)
  belong in `claude-tools.git`.
- Mail/lore skills belong in `mail-assistant.git`.
- Prose review *prompts* (`kreview`, `llreview`, …) belong in
  `review-prompts.git`; this repo is for skills that run something.

## Install (any machine)

Each skill is a folder under `skills/`; Claude Code discovers them via
`~/.claude/skills/<name>`. Get the repo onto the machine, then run the
idempotent installer (it symlinks every skill in):

```sh
# with GitHub auth on the machine:
git clone https://github.com/docularxu/kernel-tools.git ~/kernel-tools.git
sh ~/kernel-tools.git/install.sh

# no GitHub auth? copy from a machine that already has it, then install:
rsync -az <host-with-repo>:kernel-tools.git/ ~/kernel-tools.git/
sh ~/kernel-tools.git/install.sh
```

Re-run `install.sh` anytime (e.g. after `git pull`) — it just refreshes the
symlinks.

The `sashiko` skill additionally needs the sashiko binary built on the host
(`~/sashiko.git/target/release/sashiko`), a `~/.config/sashiko.toml` with
`provider = "claude-cli"`, and a logged-in `claude` on `$PATH`. See the deploy
runbook referenced in the skill.

(Same author-in-git-repo + symlink-into-`~/.claude/skills` pattern as
`claude-tools.git`, `mail-assistant.git` and `openclaw-skills.git`.)
