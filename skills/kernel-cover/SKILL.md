---
name: kernel-cover
description: Write or revise the cover letter and the per-version changelogs of a
  kernel patch series - what belongs in a cover, what stays out, how long the
  "Changes in vN" list may be, how tags and credits are handled when a patch
  changed. Use when drafting, shortening or proofreading a cover letter, a vN
  changelog, or the tags of a respin.
---

# Kernel cover letters and vN changelogs

Every rule below was a decision of the author on a real cover.

## Who reads a cover, and what for

A maintainer or reviewer decides from the cover whether this version is worth
their time and where to look. They need: what the series does, what changed
since the version they saw, what it is based on, how it was tested, and
anything that concerns them personally (their tag, their comment). Everything
else costs them reading time and lowers the chance that the series is read.

A long cover works against the series. In a sample of 62 recent covers on
one kernel list: testing is one or two sentences or absent; the newest
changelog block has a median of 5 bullets (three quarters have 8 or fewer);
no cover lists test-suite subtests or pass/fail counts.

## Order of a vN cover

1. What the series adds, in two or three lines. A pointer to the earlier cover
   that has the long introduction instead of repeating it.
2. What happened since v(N-1), one short paragraph: what the author did and
   the largest change. Facts, no adjectives.
3. A note for people who are reviewing v(N-1): which patches are identical,
   which differ by a few lines (their comments still apply), which changed and
   should be read in vN.
4. Anything a named person has to know: a Reviewed-by kept on a patch that
   changed (say exactly what changed), Tested-by tags not carried over.
5. Dependencies. For a patch that a maintainer applied from the previous
   version: name the tree and the branch from the "applied" mail. Do not write
   "it is in linux-next".
6. Scope and limits of the series; the base ("Based on <tree>").
7. Testing: the boards, one short paragraph on what was exercised, one
   sentence for a test suite.
8. Links, then "Changes in vN", then the earlier changelog blocks unchanged.

## Keep out of the cover

- Routine build and check results (W=1, COMPILE_TEST, dt_binding_check,
  dtbs_check, checkpatch). Everyone runs them; stating them adds nothing.
  Still run them, and report them to the author.
- A selection of "the important bugs fixed". A selection is a claim that these
  are special; the changelogs already carry each fix.
- Sentences that characterise the change ("changes more than the review asked
  for", "a major rework") instead of describing it.
- Trees or states that were tested earlier. A reviewer only needs the base and
  the tree the posted version was tested on.
- Lists of test names, subtest results, pass/skip/fail counts, explanations of
  each failing test. One sentence; keep the tables ready for a reviewer who asks.
- Benign boot messages and other behaviour that is not a defect. Explaining it
  unasked invites suspicion; keep it as an answer for a reply.
- Remarks about patch order or dependency when there is no constraint. If
  the patches can be merged in any order and through any tree, say nothing
  about order: not in the cover, not in a commit message, not below `---`.
  A sentence such as "patch N does not depend on patch M" or "should go in
  after" makes maintainers look for a problem that is not there. Test the
  independence, and keep the result for a reviewer who asks.
- Thanks that are louder than the contribution. A reviewer who made one
  comment is credited on the changelog line for it, not in a sentence of thanks
  in the introduction.
- Any claim a reader cannot check on the list: a tag that was never given
  there, an ack that is still to come.
- AI review tools: one sentence (reports were read, real bugs fixed, false
  positives left). No counts, no per-entry tags.

## "Changes in vN" in the cover

Keep only:
- series-level changes (patches dropped or added, rebase);
- items that answer a named reviewer of v(N-1);
- changes that affect other people (bindings, DT, uAPI, user-visible formats);
- the one or two largest structural changes.

Then one line "other fixes: see each patch's changelog", after checking that
each fix really is in its patch's changelog. Merge items of the same reviewer
and of the same kind. About 8 bullets is a good size; more than 12 needs a
reason.

Credits:
- A name appears only if that person commented on v(N-1) on the list. Check
  the thread before crediting.
- Credit what the person asked for, not a consequence drawn from their report.
- A change made by analogy to an older remark is self-review: no name.
- Earlier changelog blocks stay as posted.

## Per-patch changelog

- Below the `---` line of the commit message, newest version first.
- `- ` bullets, never `* `; continuation lines aligned under the text. A
  single item with nothing to list: one line ("v3: no change").
- It carries the detail the cover no longer has. When the cover changelog is
  cut, nothing may be lost: move, do not delete.
- A changelog line must not claim a tag or a change that is not in the patch.

## Tags when a patch changed

- The author's Signed-off-by is the last trailer; review tags sit before it.
- Reviewed-by on a patch that changed: either drop it, or keep it and say in
  the cover exactly what changed (schema or only the example, how many lines)
  and ask the reviewer to say if it should go. Be precise: "one binding
  changed" is only true if one schema changed.
- Tested-by given on v(N-1), patch changed substantially: do not carry it
  over; say so in the cover and ask for a retest. Partial carrying (some
  patches yes, some no) is hard to defend; all or none is simpler.
- Acked-by, Reviewed-by: only if given on the list. An ack that is promised
  goes on the vN thread afterwards, not into the patch.

## Wording

- A commit message and a cover say why, not what the diff already shows.
- Plain ASCII. No ` -- ` as a dash, no Unicode dashes; use a comma, a colon,
  parentheses or two sentences.
- Lines up to 75 columns; links may be longer.
- No statement stronger than the evidence. "All pass" needs its qualifier
  ("of the tests that apply to this driver").

## Before handing the cover to the author

Check each claim against the tree and the list, do not trust the previous
draft:
- patch numbers and "patches X to Y" ranges;
- "identical to v(N-1)": compare each patch with its predecessor
  (`git patch-id --stable`), do not go by memory;
- every name in the changelog against the v(N-1) thread;
- every tag in every patch against the list;
- counts (formats, patches, boards) against the code;
- test names and results against the result tables;
- each `[n]` reference is used and resolves.

Then print the whole cover for the author. The cover is the author's:
- propose text and show before and after; change it only on their word;
- one change at a time, and keep the previous tip under a tag;
- when the author says "reflow", ask or re-wrap only; do not reword;
- never send mail.

## Writing the cover into a b4 branch

Use `scripts/b4-set-cover` (next to this file). Do not call
`b4 prep --edit-cover` from a script or an agent session:

- b4 runs the editor named by git's `core.editor` and falls back to `$EDITOR`
  only when that is unset. It never reads `GIT_EDITOR` or `VISUAL`. With an
  interactive editor configured and no terminal, the call waits for ever and
  leaves a `.b4-editor*` directory in the tree.
- If the editor command fails, b4 says "Cover letter unchanged." and exits 0.
- With uncommitted changes to tracked files it refuses, after the editor ran.
- A cover text that contains the tracking marker line is stored, and every
  later b4 command on the branch fails.
- The cover commit is found by committer email within one year; with another
  `user.email` b4 does not see it.

The procedure:

```
b4-set-cover -C <repo> --get > cover.txt     # current text
# edit cover.txt: subject, blank line, body, trailers; no tracking section
b4-set-cover -C <repo> --check cover.txt     # all checks, changes nothing
b4-set-cover -C <repo> cover.txt             # tags the old tip, then writes
```

The script refuses, with the branch untouched, on: a dirty tree, a detached
HEAD or a rebase in progress, a b4 already running in the repository, a
leftover `.b4-editor*` directory, a branch without a cover commit, non-ASCII
text, a missing subject line. After the write it reads the cover back and
compares it, and checks that the tree, the patch subjects and the tracking
data did not change. It prints the backup tag and the remote branches that now
need a force push (a cover edit rewrites every hash on the branch).

"EDITME" left in a cover only makes `b4 send` ask for Enter before sending; a
dry run (`b4 send -o <dir>`) does not stop on it. Search the cover for it
before a send.

## When the author asks "is this too long" or "how do others do it"

Look, do not guess: sample recent covers of the same kind on the same list
(lore, or a local corpus), read the ones that match, and report counts with
the sentences quoted. Then propose the cut with the kept and the dropped items
side by side.
