---
name: kernel-commit
description: Write, shorten or review the commit message of a Linux kernel patch - what the body says and leaves out, the subject prefix, trailer order and credits, and the per-version changelog under the cut-off line. Use when drafting or rewording a commit message, checking the messages of a series before a send, adding a vN changelog block, or when the author says a message is too long, verbose or reads as generated.
---

# Kernel commit messages

Every rule below was a decision of the author on a real patch. The cover
letter has its own skill (kernel-cover); this one is about a single patch.

## What the body is for

- Say why the change is needed. The diff shows what. ("commit message is
  for why not for what, not for what reviewer can read from the code.")
- No mechanism walk-through, no register, bit, pin or pad names, no worked
  example, when the diff or a code comment already carries them.
- A new driver or binding says why it is needed.
- A fix says the problem it fixes as a user sees it. Show the problem
  before the change and its absence after, with a test, before claiming it.
- A change in the diff that a reader would not expect gets one sentence.
- Do not repeat text the patch itself adds (documentation, comments).
- Do not restate the subject in the first sentence.
- No "see foo.h" pointer to a file that the same patch adds.

## Length and tone

- Short and terse. Aim for a body under 8 lines; two or three short
  paragraphs is the upper end. One sentence per point.
- It is read by a human reviewer. Cut every sentence that only decorates
  or characterises; trim jargon.
- A separate reason gets its own paragraph.
- When rewording an existing message, stay close to its length.
- Plain ASCII. No ` -- ` as a dash. Lines up to 75 columns.

## The reader knows none of the history

Each sentence is addressed to a reviewer who sees only this patch. Not to
the author, not to the person who wrote the previous draft.

- No history the reviewer never saw: an earlier design, a vendor tree, an
  internal iteration ("instead of the old ...").
- Do not describe a thing by what it is not.
- Do not bring in another board or another patch for contrast.
- No reference to a later patch, a follow-up, or a merge order, unless
  there is a real constraint (a build or bisect break).
- Introduce a fact before relying on it ("Both instances ..." needs the
  reader to know there are two).
- Do not list the alternatives that were not taken.
- Nothing internal: no employer lab, no private tooling, no private names.
- Name a function or a file only when the reader needs it.

## Accuracy

- Check every claim against the code, the datasheet or the list before
  writing it. Expect "are you sure?" and have the answer.
- Exact terms. A count in the text ("four calls") must be countable.
- After a code change, re-read the message of that patch and of the
  patches around it; a body that still describes the old code is a bug.
- A statement about someone else's work is soft in tone and carries the
  lore link, so that a reviewer can check it.

## Subject

- Take the prefix from `git log --oneline -- <file>`, do not guess. Look
  for precedent before using an unusual prefix or character.
- Follow the subsystem's case (for example lowercase `riscv:`).
- Markers such as [NEED REVIEW] or [STANDALONE] are for working branches;
  none may be left when the series is sent.

## Trailers

- The author's Signed-off-by is the last line. Reviewed-by, Acked-by and
  Tested-by go before it.
- Tags are taken only from the list (`b4 trailers -u`), and the result is
  compared with the thread afterwards.
- Carrying someone's patch: their authorship and Signed-off-by chain stay,
  then the carrier's Signed-off-by. If part of someone's implementation
  stays in a rewritten patch: Co-developed-by, immediately followed by
  that person's Signed-off-by.
- Suggested-by goes on the patch whose idea came from that person, and it
  survives when patches are merged.
- Fixes: when the patch repairs what a known commit broke. Judge a bot's
  Fixes suggestion on its merits. No Cc: stable unless the author says so.
- URLs become Link: trailers with [n] markers in the text.
- Credit without a formal tag: one sentence in the body ("The ... is from
  Name <address>.").
- No AI or tool trailer (Assisted-by, Co-Authored-By, session links).
- Author and Signed-off-by identity is set per series. Check
  `git config user.email` in that worktree before any commit.

Tags on a patch that changed since the tag was given:

- Reviewed-by: either drop it, or keep it and say in the cover exactly
  what changed (schema or only the example, how many lines) and ask the
  reviewer to say if it should go. Be precise: "one binding changed" is
  only true if one schema changed.
- Tested-by given on v(N-1), patch changed substantially: do not carry it
  over; say so in the cover and ask for a retest. Partial carrying (some
  patches yes, some no) is hard to defend; all or none is simpler.
- Acked-by, Reviewed-by: only if given on the list. An ack that is
  promised goes on the vN thread afterwards, not into the patch.

## Below the `---` line

- Every patch has an entry for every version, newest first, also when
  nothing changed:
  ```
  v3: No change.
  v2:
  - Rebased onto v7.1-rc2.
  - Moved the check into the probe path; the lookup now uses the
    cached value.
  v1: New patch.
  ```
- One item goes on the `vN:` line. Several items are `- ` bullets, never
  `* `, continuation lines aligned under the text.
- A version that only gained a tag says "Collected Reviewed-by from
  <Name>.", not "No change."
- Few and terse entries. Changes that came from an AI review are merged
  into one or two lines; human review feedback keeps its own entries.
- Only real changes of that version, in exact words ("revert", not
  "keep"). An entry must not claim a tag or a change that is not in the
  patch.
- It carries the detail the cover no longer has. When the cover changelog
  is cut, nothing may be lost: move the item here, do not delete it.
- A reworded message is listed briefly: "Commit message: reworded." or
  "Commit message: updated to state that ...".
- A name appears only if that person reviewed the previous version on the
  list.
- This is also the place for what does not belong in git history: how the
  patch was tested, the history behind a patch whose body follows an
  accepted precedent, a note on a changed address.
- After an RFC round that ended in agreement, shorten the body and this
  block: the argument is settled.
- The block is part of the commit message (amend it in), so that it
  survives `b4 send`. `git notes` do not.

## Working with the author

- Before drafting, read how accepted commits of the same kind in that
  subsystem are worded, and say which ones you followed.
- Give a draft and show the whole message. Change a commit only on the
  author's word.
- When the author edited the text: check it and re-flow only. Keep their
  logic and their words; make the smallest change that reads naturally.
- Do not add a sentence the author is not convinced of.
- A separate story is a separate patch with its own message.
- On a review branch: one commit per fixed item, as fixup! or amend!
  commits, never folded without the author's word.

## Before handing a message over

- `git log --oneline -- <file>` agrees with the subject prefix.
- No line over 75 columns except trailers and links; plain ASCII.
- The author's Signed-off-by is last; every tag is on the list.
- Each claim was checked; each `[n]` has its Link: line.
- The `---` block has an entry for the new version.
- `git log --format=%B <range> | grep -i -E 'claude|anthropic|assisted-by'`
  prints nothing.
- No working marker in any subject.
