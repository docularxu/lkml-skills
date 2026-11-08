---
name: kernel-reply
description: Prepare kernel mailing list replies for Guodong - ready-to-send
  .eml files (or interactive neomutt cribs) with per-finding inline answers in
  the validated template, kernel-doc-compliant quoting/trimming, plain 8bit,
  identity-safe. Use when the user wants to reply to lore/list review comments.
---

# Kernel list reply preparation

Written with Claude during a real reply round,
including one actually-sent exemplar and a docs check against
Documentation/process/submitting-patches.rst and email-clients.rst.
Maintained by Guodong Xu; git-managed in kernel-tools.git since 2026-09-15.

## Two delivery modes

- DEFAULT: ready-to-send .eml files, one per mail, in the outbox dir on
  the synced share. User flow is `less file.eml` then `mail-send -t < file`.
  Minimal or zero edit expected; every detail below must already be
  right.
- Interactive: per-finding CRIB files (verdicts keyed to mail-order
  anchors) for composing in neomutt (`g` reply-all, vim, crib in
  :vsplit). Use when the user wants to write the words personally.

## Body template (validated by the sent exemplar)

1. HUMAN reviewers: open with `Hi <name>,` + blank line (use the
   name they sign with; full name if the given name is ambiguous),
   and the FIRST inline answer opens with "Thanks for the review."
   before the verdict. Thank once only, no trailing "Thanks," close
   (body ends with just the sign-off name). Bot reviews get neither.
   Then: `On <original Date header>, <sender name> wrote:`
2. The ORIGINAL BODY quoted with "> " (its own quotes deepen to "> >",
   empty lines become ">"). Copy lines verbatim, never re-typed, with
   ONE deliberate exception: whitespace-only quoted lines are emitted
   as the bare deepened quote with no trailing whitespace (see audit
   class 1; trailing spaces are noise in plain text and are soft-break
   markers in format=flowed, so trimming is the safer wire form).
3. Answers inserted inline DIRECTLY UNDER each finding paragraph
   ("[Severity: ...]" block or reviewer comment), blank line either
   side. Never top-post, never one grouped block for a multi-point
   mail.
4. Verdict shape: decision word first, then the terse reason.
   "Real; will fix in v2: ..." / "Taken: will ... in v2." /
   "Not reachable: ..." / "Intentional, and it took a board round to
   prove it: ..." / "Deliberate: ..." / "Same as the X case above."
   No code archaeology: never explain a defect by its pre-upstream
   history ("left over from an earlier layout..."). Maintainers don't
   care, it reads as excusing an undiligent refactor, and for private
   vendor trees the history is uncitable anyway. State the decision
   and the go-forward plan only.
   Paragraph shape (the author's sent edits): for a partial
   accept, split into short paragraphs - (1) agree with what is
   right, one sentence; (2) the technical caveat on its own; (3) the
   decision. Never one dense paragraph mixing all three. Own
   mistakes plainly ("which means I shouldn't use _optional in the
   first place").
5. TENSE: future ("will fix in v2") until vN+1 is actually POSTED,
   even when the work is done locally. Present tense only for
   rebuttals describing current code.
6. A conditional Reviewed-by ("Otherwise, Reviewed-by: ...") is
   load-bearing, never trim it: quote it and acknowledge picking it
   up with the requested change; record the tag in the vN+1 ledger.
   Before promising a binding change, check it against the series'
   own DTS (dtbs_check validates disabled nodes too) - widen the
   promise to the real scope if it drags in DTS/driver work.
7. Trim per submitting-patches.rst ("trim all unneeded quotations",
   "A: No. Q: Should I include quotations after my reply?"): keep the
   mail's own "[ ... ]" elisions, drop quoted footers, and NOTHING
   quoted may remain after the last answer. Body ends: last answer,
   blank line, short sign-off (the sender's given name only).
8. Response text wrapped ~70 columns; quoted long lines stay as-is.

## .eml construction rules

- Build from the original mail in the local lei/ptrack maildir (fetch
  missing threads with `b4 mbox -o . <msgid>`; works behind Anubis).
  If lore is unreachable from the sandbox (TLS resets), read the
  original from the notmuch store instead: `notmuch new` first, then
  `notmuch show --format=raw id:<msgid>`.
- Headers: From = the sending identity exactly; To = original Reply-To
  if present, else sender; Cc = union of original To+Cc minus own and
  relay addresses; Subject = original with `Re: ` prepended once;
  In-Reply-To = original Message-ID; References = original References
  + that Message-ID.
- OMIT Date and Message-ID (Gmail SMTP adds both, matching normal
  sends).
- ONE-pass generation with
  EmailMessage(policy=policy.SMTP.clone(linesep='\n')) and
  set_content(body, cte='8bit').
- cte='8bit' is MANDATORY: otherwise long quoted lines flip the
  library into quoted-printable and '=' soft breaks litter the body;
  they read as corruption and any hand edit of a QP body genuinely
  corrupts the mail. Kernel convention is plain text, ASCII/UTF-8
  (email-clients.rst).
- Insertion is programmatic with assertions: verdict count must equal
  finding-section count; every anchor must match; abort loudly on
  mismatch.

## Verification before handover (print the table)

Per file: cte=8bit; zero QP soft breaks (code lines legitimately
ending in '=' are fine); body starts with the greeting and attribution
and ends at the last answer + sign-off with no trailing quotes; length
sane; consistent line endings (LF as generated, or all-CRLF after a
vim edit); own address not in Cc; threading headers present.

Quote-fidelity audit (validated on a real reply to a review bot): dequote every
quoted line of the reply and align in order against the original body
(fetch it by Message-ID from the lei store). Exactly three deviation
classes are ACCEPTABLE; anything else is a defect:
1. Trailing-whitespace trim on blank quoted lines. Original mails
   quoting a diff carry blank context lines as "> " + " " (trailing
   spaces); the generator emits the deepened quote without them.
   Harmless in plain non-flowed text; clients trim these anyway.
2. The blank line at each answer insertion point rendered unquoted
   (separator between quote and answer) instead of a bare ">". That
   is the required shape of an interleaved reply, not a loss.
3. The documented tail trim (quoted sig, mailing-list footer,
   trailing elision marker).
Every other kept quoted line must match the original byte-for-byte
after removing one "> " level.

## Traps that already fired once (never repeat)

- Never edit message files with sed/line tools: To/Cc headers fold
  across lines; a first-line replacement left every continuation
  address live and nearly mailed all maintainers.
- Never parse-then-rewrite files as a bulk transformation without
  re-verifying bodies: one such pass silently emptied every body.
- Canary = a DEDICATED self-addressed .eml (no Cc, no threading
  headers), never a modified real reply; best sent to a second own
  mailbox on another provider so SPF/DKIM/DMARC actually evaluate.
- Claude NEVER sends mail (no mail-send / msmtp / git send-email / b4 send).
- Identity: the SMTP auth account must be the account that owns the
  From address, or the provider (Gmail does) rewrites From. With
  several addresses in play (personal, employer, linux.dev), pin the
  sending identity per tree (worktree gitconfig, mail-send route) so
  shared config cannot leak the wrong one. Check a received canary:
  From intact, DKIM pass, no stray patatt/GPG/X-Mailer headers.
- Any doc that travels with the mail (outbox README, analysis notes,
  changelog drafts on the synced share) uses only the sending
  identity; sweep with grep before handover.
- On-list text: plain ASCII, no em dashes, never cite private vendor
  trees; argue from public docs and own board results.
- Send via `~/bin/mail-send -t < file`, not `neomutt -H` (draft
  import can drop In-Reply-To and break threading). mail-send picks
  the msmtp account from the From header (gmail, oss, linuxdev; an
  unknown From is refused) and, for gmail/oss, a Google SMTP address
  that answers, because the home ISP drops some of them by the
  minute. Never call `msmtp -a gmail|oss` directly: that gets no
  address picking and no retry.
- Editing a .eml in vim turns every line ending into CRLF: the stock
  mail ftplugin (/usr/share/vim/vim91/ftplugin/mail.vim) forces
  `fileformat=dos` for the .eml extension. Harmless, msmtp accepts it
  and SMTP is CRLF on the wire. Do not flag consistent CRLF after a
  hand edit; do flag MIXED endings. `:set ff=unix` before `:w` keeps LF.
- After sending: lei up on the tracking box; if the reply doesn't
  appear in the pt: mailbox, delete the saved-search `lastresult` and
  lei up again (known incremental gap).

## Companion docs (in the notes vault)

- Workflow: ~/jarvis-workspace/claude-notes-by-ubuntu-mini/linux.git/patchset-review-fixup-workflow.md
  (fixup rules, ledgers, per-patch `---` changelog block style).
- Worked outboxes: .../linux.git/v1-replies-outbox/ (sent exemplar: a
  reply to a review-bot mail) and
  .../linux-rva23-hwprobe-v3/v7-replies-outbox/ (human-reviewer reply
  with the greeting-on-top shape).
