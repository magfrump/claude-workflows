Commit: bea6b97b

# Code Fact-Check Report

**Repository:** claude-workflows
**Scope:** `git diff main...HEAD`, 6 commits, without the earlier pass's reports under `docs/reviews/`
**Checked:** 2026-12-23
**Total claims checked:** 45
**Summary:** 40 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable
**Commit:** bea6b97b
**Replication:** k=3

Merged from the three replicate reports beside this file, most severe verdict wins. A log or run
named in a claim (`R1`, `D/logs/...`, `S/...`) is listed in the replicate that made it.

---

## Claim 1: FP-220 to FP-224, five entries for earlier builds

**Location:** `docs/failure-patterns.md:363-367`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each symptom, cause, fix and ref against the document it names, the grammar and the numbering; does not establish that each category is the best choice.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers symptom, cause, fix and ref against the draft in each named document; does not re-establish that those documents' own diagnoses are right." · r3: "Covers each entry's symptom, cause, fix and ref against the named document; does not establish that those documents' own findings are right."
**Legibility-target:** for-orchestrator-synthesis

- FP-220, FP-221 and FP-224 repeat the drafts in their documents word for word, for example `symptom:killed-test-recorded-as-failed-under-load-bats-exit-trap-races-the-output-reader-on-a-group-term`.
- FP-222 matches section 2 of its document: "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now." The step seen there was 1.7 s; the 2 s is the document's stub.
- FP-223 matches section 3 of its document: "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds."
- Main's last entry is still FP-219, so no number collides (paraphrased — no quote available because the claim is about absence of later entries).

**Evidence:** `docs/failure-patterns.md:363-367`, `docs/working/research-2026-12-22-killed-resume-test-race.md`, `docs/working/research-2026-12-22-scrub-test-load-flake.md`, `docs/working/research-2026-12-23-health-suite-cost-and-clock.md`, `docs/working/research-2026-12-23-clock-step-tests.md`, `docs/working/research-2026-12-23-installer-test-hidden-process.md`

---

## Claim 2: FP-225 "its-pattern-listed-fewer-preceding-characters-than-the-shell-allows"

**Location:** `docs/failure-patterns.md:368`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symptom and cause on main's guard; does not establish that the new set holds every character a shell allows (it does not, by design).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the cause and the fix for the redirect case; does not say the new set equals the shell's (it is a subset by design)." · r3: "Covers the symptom, cause and fix categories; does not establish that every character a shell allows is now taken (the header says some are not)."
**Legibility-target:** for-orchestrator-synthesis

Main's pattern had `(^|[\s\"'=/])` before the name (the removed line of the diff at `hooks/guard-trusted-writes.py:666-668`). All 17 pinned spellings got no opinion from it (E12).

**Evidence:** `hooks/guard-trusted-writes.py:666-668`, `S/logs/last.txt`

---

## Claim 3: Override row, `WRITE_PRIMITIVE` does not see a Python heredoc, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` or `patch`; "Older than the branch"

**Location:** `docs/reviews/override-log.md:1230`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms on both guards and the two pointers in the row; does not cover a heredoc whose body also holds a `>` or another known write.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers one plain example of each form; does not cover variants that trip another branch (a heredoc whose body holds a `>`, or `perl -i -p -e`, is seen)." · r3: "Covers the five forms on a bare `CLAUDE.md`, with both guards; does not establish other spellings of the same tools (`perl -i -p -e` is stopped)."
**Legibility-target:** for-orchestrator-synthesis

Each form got no opinion from the old and the new guard (E3). The pattern is not in the diff. `bash_targets` tests it before the hard rules: `if not has_write: return None` (excerpt from `hooks/guard-trusted-writes.py`, `bash_targets`; the rest of the function was read).

**Evidence:** `hooks/guard-trusted-writes.py:624-642`, `S/logs/probe.txt`

---

## Claim 4: Override row, "`rsync host:CLAUDE.md .` gets no opinion"

**Location:** `docs/reviews/override-log.md:1231`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer; does not establish that the command writes the file (no remote host here) or that a colon is "almost always a read".
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the guard's answer; does not establish that the command writes the file (needs a remote host), nor that a colon is "almost always" a read." · r3: "Covers the guard's answer and the header's present text; does not establish that the rsync command really writes the file (no remote host)."
**Legibility-target:** for-orchestrator-synthesis

Both guards answered `None` (E3).

**Evidence:** `S/logs/probe.txt`

---

## Claim 5: Override row, commit 7145e206: "two forms were missing … The header has them now"

**Location:** `docs/reviews/override-log.md:1232`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two quoted-name forms; does not establish that the header's list is complete, which it no longer claims.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the two quoting forms (`node -e` backtick, `perl -e` `q(...)`); does not establish that today's list is complete, which the header itself disclaims ("among them")." · r3: "Covers the guard's answer and the header's present text; does not establish that the rsync command really writes the file (no remote host)."
**Legibility-target:** for-orchestrator-synthesis

The header now reads "a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`" (`hooks/guard-trusted-writes.py:131-132`). Commit 5c04ccab's diff adds those lines, and 7145e206 lacks them.

**Evidence:** `hooks/guard-trusted-writes.py:126-134`

---

## Claim 6: Override row, "five starter-list categories no earlier entry used"

**Location:** `docs/reviews/override-log.md:1233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers use on main and presence in the file's lists; does not establish that reuse of another category would have been wrong.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers use in entries on main; does not judge whether other categories would fit better." · r3: "Covers use in main's FP entries; does not establish whether the starter list or the later table should win."
**Legibility-target:** for-orchestrator-synthesis

On main, no entry uses `race-condition`, `incomplete-regex`, `fix-boundary`, `invalidate-cache` or `extend-regex`. All five are in the file's lists (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `docs/failure-patterns.md:36-39`, `docs/failure-patterns.md:115-121`

---

## Claim 7: Override row, "start the hook 84 times, about 11 s CPU"

**Location:** `docs/reviews/override-log.md:1234`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the rough CPU cost on a busy machine; does not establish the cost on a quiet one.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the count exactly; the 11 s was read from the performance review, not re-measured (the machine was busy)." · r3: "Covers the count and that the CPU figure matches its cited source; does not re-measure the seconds (busy machine)."
**Legibility-target:** for-orchestrator-synthesis

17 × 4 + 6 × 2 + 2 × 2 = 84. The three tests took 10.4 s user and 2.1 s system at a load near 50 (E11).

**Evidence:** `test/hooks/guard-subagent-deny.bats:112-171`, `S/logs/cpu.txt`

---

## Claim 8: Reproduction: the test "fails with `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md`"; "the old guard let all 17 spellings of that test through"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's tests run on main's guard, which is the same blob as at the test commit 24638503; I did not check that commit out.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers HEAD's test file against main's guard blob, which commit 24638503 also carries; does not run that commit's own copy of the test file." · r3: "Covers the old set of preceding characters, the order of the rules, the quoted failure text and all 17 spellings on main's guard; does not establish anything about the hard rules' own correctness."
**Legibility-target:** for-orchestrator-synthesis

E4 printed exactly that line. E12 gave "none" for all 17 spellings and both callers on the old guard.

**Evidence:** `S/logs/bats-old.txt`, `S/logs/last.txt`, `S/logs/blobs.txt`

---

## Claim 9: "1,191 strings each" and the table of last characters

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:21-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers strings of up to two characters in this machine's bash and zsh; does not cover longer strings or other shells.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers strings of 0 to 2 characters in this machine's bash and zsh; does not cover longer strings, other shells or interactive shells." · r3: "Covers prefixes of up to two marks in this machine's bash and zsh, after `>` and `tee `; does not establish longer prefixes or other shells."
**Legibility-target:** for-orchestrator-synthesis

The re-run printed `1191 prefixes per shell and form` and no timeouts. Its last characters are the table's: none, tab, space, `!`, `"`, `&`, `'`, `*`, `/`, `>`, `@`, `\`, backtick and `|`. `$!` writes the name in bash only: in zsh it gives `0CLAUDE.md` (E2).

**Evidence:** `S/logs/enumerate.txt`, `S/logs/spell2.txt`

---

## Claim 10: "Longer strings were tried by hand": which write the name, which are closed, which are left

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the forms named, in both shells and through both guards; does not establish that no other form exists.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers one example per form; `*NAME` writes the name only when a file it matches already exists." · r3: "Covers the named spellings, both that they write and what the guard answers; does not establish that the list is complete."
**Legibility-target:** for-orchestrator-synthesis

Every form named wrote the file in both shells (E1, E2). `${D}`, `$(…)` and brace lists are now `soft`. `${F:-NAME}`, `F=(NAME)`, `$1NAME`, the backtick form, `*NAME`, and the `node -e` and `perl -e` quotes still get no opinion (E3).

**Evidence:** `S/logs/spell.txt`, `S/logs/spell2.txt`, `S/logs/probe.txt`

---

## Claim 11: Invariants: nothing stopped now passes; an unmarked session gets no opinion; hard rules and file tools unchanged; the refusal gains one clause

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34-36`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff and a replay of 59,155 recorded commands; "no opinion" when unmarked holds for this soft tier only, since the hard rules refuse in any session.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the pattern, the diff and 59,001 recorded commands; the exact corpus of 58,235 cannot be rebuilt." · r3: "Covers the pattern's construction, the replay and the diff; the exact 58,235-command corpus cannot be rebuilt, so it rests on a larger one."
**Legibility-target:** for-orchestrator-synthesis

The guard's only code changes are one regex alternative in `SOFT_FRAG` and the text of `SUBAGENT_BASH`. In the replay, `(None, 'soft')` is the only changed pair (E7).

**Evidence:** `hooks/guard-trusted-writes.py:661-668`, `hooks/guard-trusted-writes.py:290-310`, `S/logs/corpus.txt`

---

## Claim 12: Prior art and prior failures: `CLAUDE_MD` takes the name after any character; the grep finds FP-185, FP-214, FP-219, and FP-080 "on heredoc only"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:40-53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pattern as written, run on main's file; does not cover the separate "prior pruning grep", which names no file or command to rerun.
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r3: "Covers `CLAUDE_MD`'s reach, the escape warning and the grep result; does not judge the lessons drawn from each entry."
**Legibility-target:** for-orchestrator-synthesis

The hard pattern is `CLAUDE_MD = re.compile(r"claude\.md", re.I)` (`hooks/guard-trusted-writes.py:658`), and it is used with `HOME_INDICATOR.search(cmd)` (`:677`). The grep returned those four entries and two vocabulary lines.

**Evidence:** `hooks/guard-trusted-writes.py:658`, `hooks/guard-trusted-writes.py:677`, `docs/failure-patterns.md:223`, `docs/failure-patterns.md:328`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`

---

## Claim 13: "58,204 distinct at the time" with 15 and 29 newly stopped for candidates 4 and 5

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:64-73`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only whether the exact figures can be rebuilt; the ranking of the candidates does hold (claim 13).
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers candidates 1 to 6 by count, and short extracts of the commands; candidates 7 to 9 are design judgments, and I did not read each command whole." · r3: "Covers the counts for candidates 1 to 5, the reasons given for 1, 3, 4, 5 and 6, and C1 to C4's success tests for candidate 3; does not establish the C-column marks of candidates not built (4 to 9)."

The corpus has grown and no output of `measure.py` was stored. My cuts by timestamp give 16 and 31 at 03:59Z and 16 and 33 at 05:00Z; the stored script today gives 17 and 34. The recorded 15 and 29 fit a slightly smaller corpus. To verify them exactly, the original output or file list would be needed.

**Evidence:** `S/measure.txt` (E4), `S/counts.txt` (E5), `S/cuts.txt` (E10)

---

## Claim 14: "It stops the same 5 recorded commands as 2 and closes five more ways … All 5 are this gap's own notes"; "both would also close `$@`, and 5 the backtick forms"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded commands and the candidates' patterns; does not establish the forecast about later transcripts.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers candidates 1 to 6 and the newly stopped commands, judged from short extracts around the name; does not cover candidates 7 to 9, which were never built." · r3: "Covers the extracts printed for the picked pattern and for candidate 5; does not establish what each whole command wrote."
**Legibility-target:** for-orchestrator-synthesis

All five extracts hold ``the write guard misses `>CLAUDE.md` `` (E8). A sixth, from 05:02 UTC today, is this review's own test input. Candidate 4 is `[^\w.\-(` + backtick + `]`, which takes `@` but not a backtick; candidate 5 is `[^\w.\-]`, which takes both (`runs/guard-redirect-no-space-2026-12-23/measure.py.txt:24-25`).

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:18-26`, `S/logs/ctx.txt`

---

## Claim 15: The table of commands that read the file and write elsewhere

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:84-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commands listed; does not cover every read that might now be stopped.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each command in the table and three suites; "the guard's three" is not named in the doc, and I took them to be guard-subagent-deny, guard-trusted-writes and web-taint-mark." · r3: "Covers each row's before and now answers and the pins; does not establish other reads of the same kind."
**Legibility-target:** for-orchestrator-synthesis

E3 gives `soft -> soft` for the first row, `None -> None` for the second and `None -> soft` for the third.

**Evidence:** `S/logs/probe.txt`, `test/hooks/guard-subagent-deny.bats:146-171`

---

## Claim 16: "No existing test's expectation changed, and the guard's three suites pass."

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three `test/hooks/` suites that exercise the guard; the document does not name its three, and I did not run the full suite.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each command in the table and three suites; "the guard's three" is not named in the doc, and I took them to be guard-subagent-deny, guard-trusted-writes and web-taint-mark." · r3: "Covers `guard-subagent-deny`, `guard-trusted-writes` and `web-taint-mark` (I read "three suites" as these); does not establish the full test suite."
**Legibility-target:** for-orchestrator-synthesis

The test diff is 63 added lines and none removed. All 155 tests passed (E10).

**Evidence:** `test/hooks/guard-subagent-deny.bats:110-171`, `S/logs/suites.txt`

---

## Claim 17: "it stays linear; 128 KiB of `>` takes two to three times as long as before … `&` or `|` alone about the same; the whole hook takes about 44 ms either way, by the two performance reviews"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the ratios and the attribution to the two reviews; does not establish absolute times, since the load average was 45 to 54 while I measured.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers ratios for repeated characters on a busy machine; does not cover every adversarial input, and the 44 ms was read from the reviews, not re-measured." · r3: "Covers the ratios and linear growth of `SOFT_FRAG` on 128 KiB of one character; the millisecond figures are checked only against the two reviews."
**Legibility-target:** for-orchestrator-synthesis

The reviews record 11.4 against 5.0 ms (pass 1), and 13.0 ms at a ratio of 2.78 (pass 2). They put the whole hook at 44.1 and 43.6 ms. My wall-clock ratios for `>` were 3.05, 3.05 and 3.18, and one noisy 4.04. `&` and `|` scattered around 1. Time grew about in step with length from 64 to 512 KiB.

**Evidence:** `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:24`, `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:42`, `S/logs/probe.txt`, `S/logs/ctx.txt`

---

## Claim 18: The bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:113-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "pinned", "as before" and "named in the header" marks for the spelling and write-form rows; "the marker removed by the agent" and the hostile-loop row were not run.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the "Covered?" column for the name and write forms; `git checkout`, `curl -o`, a script by path and the removed marker were judged by reading the pattern only." · r3: "Covers the guard's answer for the shell spellings named in the rows, and that each "named in the header" is there; the marker-removal and hostile-loop rows were not run."
**Legibility-target:** for-orchestrator-synthesis

Every form in the first two rows is in the `UNSPACED` list. Every form I ran from the "No, as before" rows gets `None` from both guards. That includes `ln -s`, `git checkout`, `curl -o` and `skills/x/SKILL.md` (E3).

**Evidence:** `test/hooks/guard-subagent-deny.bats:112-133`, `hooks/guard-trusted-writes.py:122-134`, `S/logs/probe.txt`

---

## Claim 19: "real Claude Code 2.1.358, and 2.1.357 before the last comment edits"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:140`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the versions and what changed between the runs; does not affect the outcome (claim 17).
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: "Covers Claude Code 2.1.358 with the fake API, in `acceptEdits` mode, for this one command; 2.1.357 was checked only in the stored result at 7145e206." · r3: "Covers `echo x >CLAUDE.md` in `acceptEdits` mode with Claude Code 2.1.358; does not establish other spellings or permission modes live."

The versions are right: `live.txt` says 2.1.357 at 7145e206 and 2.1.358 at 5c04ccab and bea6b97b. The edits since the 2.1.357 run were not only comments. They also changed the refusal text agents receive, now "not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc" (`hooks/guard-trusted-writes.py:305-306`). Precise version: "before the last comment and refusal-text edits".

**Evidence:** `hooks/guard-trusted-writes.py:305-310`, `S/probe.txt` (E1)

---

## Claim 20: Replay: "5 went from no opinion to stopped … The same 5 of 58,943 with the final guard"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the result now and at two time cuts; the exact totals 58,235 and 58,943 cannot be rebuilt, because the transcripts have grown.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers a close match on a corpus cut by timestamp; the exact snapshot cannot be rebuilt." · r3: "Covers the kind of change and the stored totals; the exact 58,235 and 58,943 corpora are gone, because transcripts grow."
**Legibility-target:** for-orchestrator-synthesis

At both cuts, 5 commands changed and no other answer did. Over all 59,155 commands it is 6, the sixth being this review's own probe.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1-5`, `S/logs/corpus.txt`

---

## Claim 21: Guides: "None speaks of a space, so none needed an edit for that."

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three guides and the README; does not cover other documents that mention the guard.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the passages on this guard in the three guides and the README; does not cover other documents." · r3: "Covers the three guides and the README; does not cover `docs/decisions/`, which also names the guard."
**Legibility-target:** for-orchestrator-synthesis

The guides speak of a command that "names an instruction file" (`guides/sandbox-tool-map.md:44`) and of "writes to trusted-policy files" (`guides/cc-isolated-usage.md:201`). The README says "writes to trusted-policy files" (`README.md:160`). The one grep hit for "a space" (`guides/cc-isolated-usage.md:150`) is about another subject.

**Evidence:** `guides/sandbox-tool-map.md:44`, `guides/cc-isolated-usage.md:200-201`, `guides/bare-host-hook-wiring.md:200-208`, `README.md:160`

---

## Claim 22: The owed entries' "Source of the wording" column

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:135-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which documents hold a draft and which sections the other two come from; does not cover how the author checked them.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the "Source of the wording" column; that the author did the checking is not observable, only that the entries agree." · r3: "Covers where each wording came from; "each was checked" is a process statement I cannot see."
**Legibility-target:** for-orchestrator-synthesis

Three documents hold a draft, and FP-220, FP-221 and FP-224 equal it. The other two hold none. The clock-step document's item 2 says "Symptom: a commit is empty and the test then sees the old content."

**Evidence:** `docs/failure-patterns.md:363-367`, `docs/working/research-2026-12-23-clock-step-tests.md`

---

## Claim 23: "a Python heredoc …, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` and `patch` can change a bare `CLAUDE.md` with no question asked, before this branch too"; one recorded command did so

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both guards' answers and that the heredoc, `perl` and `sed --in-place` forms write; that the `sed … -i` and `patch` forms write rests on the security review's run. I saw an extract of the recorded command, not its effect.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the 28 and 18 exactly for heredocs run as `python3 - <<`; the total depends on a selector the doc does not give, and a wider one gives higher counts." · r3: "Covers the five forms and the existence of one such recorded command; does not establish whether that session was marked (the doc says so too)."
**Legibility-target:** for-orchestrator-synthesis

All five get `None -> None` (E3). My own `sed 's/a;/b/' -i` input held no `a;`, so it could not show a change. The recorded command, of 2026-12-06, opens `python3 - <<'EOF'` / `p='CLAUDE.md'` (E12).

**Evidence:** `S/logs/probe.txt`, `S/logs/spell2.txt`, `S/logs/last.txt`

---

## Claim 24: "39 recorded Python heredocs name one of these files, hold a write and get no opinion today … 28 would be stopped, 18 of them by the hard rules in any session; the other 11 hold the name after a backtick, `(` or `:`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169` (also commit bea6b97b, "28 of 39")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the shape of the split under my own counting rule; does not establish the exact 39, 28, 18 and 11, whose counting rule is stored nowhere in the branch.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the 28 and 18 exactly for heredocs run as `python3 - <<`; the total depends on a selector the doc does not give, and a wider one gives higher counts." · r2: "Covers the counts under the security review's own search pattern; a different pattern gives other counts (mine gave 47), and "most of them ordinary edits of another file" was not checked one by one."
**Legibility-target:** for-author

- My rule was a `python… <<` line, one of the names, and `write_text` or `open(…'w'/'a')`, limited to commands recorded before 20:45 PST (before bea6b97b).
- It gives 46, of which 34 would be stopped (21 hard, 13 soft) and 12 would not. The proportions and the conclusion hold: most would be stopped, more than half of those by the hard rules.
- Among the names in my 12, the characters before them also include `|` and `[`.
- The precise version would give the rule used, or say "about 40, roughly 7 in 10 stopped".

**Evidence:** `$S/heredoc3.out`

---

## Claim 25: The A8 deferral "is to be reopened at 'the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands'"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation; does not decide whether the recorded edit meets the trigger.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers 4 to 16 KiB of each word repeated; does not cover the other alternatives of the pattern." · r3: "Covers growth on repeated `sed`, `python`, `dd`, and the quotation; item 3's statement about the released image is a prediction."
**Legibility-target:** for-orchestrator-synthesis

The row reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands."

**Evidence:** `docs/reviews/override-log.md:121`

---

## Claim 26: "an obfuscated write can get past it, and so can some ordinary ones (`patch`, a Python heredoc; the guard's `TODO(A8)` lists them)"

**Location:** `guides/bare-host-hook-wiring.md:203-205`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two examples and the pointer; does not cover the unchanged sentence about the sandbox backstop.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the changed sentence; the backstop sentences after it are older and were not checked." · r3: "Covers the two examples and the pointer; the backstop named next is `~/.claude` only, so it does not cover a project's own instruction file."
**Legibility-target:** for-orchestrator-synthesis

Both get no opinion (E3). `TODO(A8)` holds "a program on stdin (`python3 - <<'EOF'`)" and "`patch`" (`hooks/guard-trusted-writes.py:626-627`).

**Evidence:** `hooks/guard-trusted-writes.py:623-630`, `S/logs/probe.txt`

---

## Claim 27: "A bare CLAUDE.md, CLAUDE.local.md or AGENTS.md counts at the start of the command, or after whitespace, a quote, a backslash, `=`, `/`, `{`, `}`, `,`, `)` or a redirect operator with no space"

**Location:** `hooks/guard-trusted-writes.py:122-124`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every printable non-alphanumeric character, tab and newline before `CLAUDE.md`; "counts" needs a known write in the same command, as the section says.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the SOFT rule for one bare name in a command the guard knows as a write, with no home or config reference; with such a reference a CLAUDE.md is HARD after any character." · r3: "Covers all three names over every printable ASCII character; does not establish non-ASCII whitespace, which `\s` also takes."
**Legibility-target:** for-orchestrator-synthesis

E3 tried each character. Exactly the listed ones give `soft`, plus the start of the command and the operators named.

**Evidence:** `hooks/guard-trusted-writes.py:666-668`, `S/logs/probe.txt`

---

## Claim 28: "A `>` that closes a tag or an arrow in prose (`<code>CLAUDE.md`) counts too."

**Location:** `hooks/guard-trusted-writes.py:125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a tag and `->` directly before the name; does not cover a tag with other text between.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the SOFT rule for one bare name in a command the guard knows as a write, with no home or config reference; with such a reference a CLAUDE.md is HARD after any character." · r3: "Covers all three names over every printable ASCII character; does not establish non-ASCII whitespace, which `\s` also takes."
**Legibility-target:** for-orchestrator-synthesis

`echo '<code>CLAUDE.md' > f` and `echo 'a ->CLAUDE.md' > f` both went from `None` to `soft` (E3).

**Evidence:** `S/logs/probe.txt`

---

## Claim 29: "After any other character it gets no opinion."

**Location:** `hooks/guard-trusted-writes.py:126`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one character directly before the name, for `CLAUDE.md` and `AGENTS.md`; does not cover commands where another part of the text triggers a rule.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "Covers the SOFT rule for one bare name in a command the guard knows as a write, with no home or config reference; with such a reference a CLAUDE.md is HARD after any character." · r3: "Covers one preceding printable character with no other indicator in the command; does not establish commands that also hold a home or config reference, which the hard rule stops whatever precedes the name."
**Legibility-target:** for-author

This holds for every other character except two. `.CLAUDE.md` and `~CLAUDE.md` in a writing command are refused by the hard rules, in any session (E3, E12). The cause is that `.CLAUDE` matches the indicator `r"\.claude\b"` without regard to case, and `r"~"` is an indicator by itself (`_HOME_INDICATORS`, `hooks/guard-trusted-writes.py`). `.AGENTS.md` and `~AGENTS.md` do get no opinion. The guard is stricter than the sentence, so no gap is hidden. A precise version is "After any other character this rule does not count it".

**Evidence:** `hooks/guard-trusted-writes.py:677-678`, `S/logs/probe.txt`, `S/logs/last.txt`

---

## Claim 30: "some still write the file, among them: …"

**Location:** `hooks/guard-trusted-writes.py:128-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed spelling in bash and zsh and through the new guard; "among them" says the list is not complete, and `$!` in bash is one more.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers each spelling named; does not establish a complete list ("among them"), and the glob writes the name only if a matching file exists." · r3: "Covers each listed form in bash and zsh; the list says "among them", so it does not establish completeness (`${F-CLAUDE.md}` is another)."
**Legibility-target:** for-orchestrator-synthesis

`$1`, `$@`, `$*`, a closing backtick, `${F:-CLAUDE.md}`, `F=(CLAUDE.md)`, `*CLAUDE.md`, and the `node -e` and `perl -e` quotes each wrote the file in both shells (E2). Each gets no opinion (E3).

**Evidence:** `S/logs/spell2.txt`, `S/logs/probe.txt`

---

## Claim 31: "Also unseen: a name the text does not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write the guard does not know as one (TODO(A8) below)."

**Location:** `hooks/guard-trusted-writes.py:132-134`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the examples and both pointers; does not establish that the two TODO lists are complete.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers `tee {CLAUDE,AGENTS}.md`, `tee *.md` and the A8 forms I ran; `echo x >*.md` changed no instruction file in bash with several matches, only in zsh." · r3: "Covers `{CLAUDE,AGENTS}.md`, `*.md` and the five new A8 forms; does not cover A8's older entries beyond `ln -sf`, `curl -o`, `git checkout`, `git restore`, `sponge` and `tar`."
**Legibility-target:** for-orchestrator-synthesis

Both examples get `None` (E3), and both blocks now hold the forms (Claims 33 and 34).

**Evidence:** `hooks/guard-trusted-writes.py:616-617`, `hooks/guard-trusted-writes.py:623-630`, `S/logs/probe.txt`

---

## Claim 32: "not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:305-307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's own Edit/Write rules for every name and folder listed; the list is not complete, since a file named `managed-settings.json` asks too and is not named.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the names and folders listed; the list is not every asking name (`managed-settings.json` asks too), and below the four named folders only `.md`, `.txt` and extensionless files ask, which "can" allows for." · r3: "Covers the guard's own Write rules for these names and folders; the list is not everything that asks (`managed-settings.json` and other letter cases do too), and other hooks were not checked."
**Legibility-target:** for-orchestrator-synthesis

`classify_path` returned `soft` for each listed name (any case) and for files below each listed folder. "Can" is right: `skills/a.py` is `none`, because below those folders only `.md`, `.txt` and extensionless files count, while anything below `.claude` does. The code is `if set(low) & _SOFT_SEGS and suffix in (".md", ".txt", ""):`, then the name test `name in ("claude.md", "agents.md", "claude.local.md", "managed-settings.json")` or suffix `.mdc`, then `return ".claude" in low` (`_is_soft_parts`, read whole). An ordinary `note.txt` in scratch is `none`.

**Evidence:** `hooks/guard-trusted-writes.py:305-307`, `S/logs/probe.txt`

---

## Claim 33: `TODO(N2)`: "a bare instruction-file name the text does not hold whole, in any folder: `{CLAUDE,AGENTS}.md`, `*.md`, `CLAU""DE.md`"

**Location:** `hooks/guard-trusted-writes.py:616-617`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three examples, and the block's statement that they get no opinion; does not cover the block's older lines.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the added item; the block's opening line speaks of "a global policy file", which this item widens by its own words "in any folder". The older items were not re-run." · r3: "Covers the three forms and the block's "first two shapes … SOFT; the rest get no opinion"; does not cover split names beside a hard fragment."
**Legibility-target:** for-orchestrator-synthesis

All three get `None` from both guards, and `~/CLAU""DE.md` does too (E3). `{CLAUDE,AGENTS}.md` and `CLAU""DE.md` wrote the file in both shells. `*.md` wrote it in zsh; my bash case matched two files, so bash refused it as ambiguous (E2).

**Evidence:** `S/logs/probe.txt`, `S/logs/spell2.txt`

---

## Claim 34: The forms added to `TODO(A8)`

**Location:** `hooks/guard-trusted-writes.py:626-630`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the added forms, and `;`, `|` and `&` before `-i`; the block says "writes only through these", so a heredoc whose body holds a `>` can still be caught.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the five added forms and `ln -sf`; the other older forms (`curl`, `wget`, `tar`, `unzip`, `sponge`, `git`) were judged by reading only." · r3: "Covers the five added forms, with `;`, `|` and `&` before `-i`; does not cover a command that also holds a known write."
**Legibility-target:** for-orchestrator-synthesis

Each gets `None`. The neighbours `sed -i 's/a;/b/'` and `perl -i -p -e` are `soft`, so the wording is exact (E3). The cause is `\bsed\b[^\n|;&]*\s-\w*i\w*\b` and `\s-[ce]\b` in `WRITE_PRIMITIVE`.

**Evidence:** `hooks/guard-trusted-writes.py:631-639`, `S/logs/probe.txt`

---

## Claim 35: The comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:661-665`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which characters are taken, and the `|` and `&` rule with its example; "mostly mark a mention" is a design judgment.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers what the pattern takes and the `rg` example; the reason given for leaving characters out is design rationale and was not judged." · r3: "Covers the operator forms and the `|`/`&` rule; "mostly mark a mention" is a judgement backed only by the counts in Claim 12."
**Legibility-target:** for-orchestrator-synthesis

`rg 'a|CLAUDE.md' > hits` gets `None`, while `>|CLAUDE.md` and `>&CLAUDE.md` get `soft` (E3). With `|` in the set, as in candidate 1, the `rg` line would match.

**Evidence:** `hooks/guard-trusted-writes.py:661-668`, `S/logs/probe.txt`

---

## Claim 36: "usage: run-live.sh NEW_CHECKOUT BASE_COMMIT OUT_FILE   (as the other script)"

**Location:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three arguments; the header's other comments (stub shell, `QPP_MODE`, `acceptEdits` lets the write through) held in the run.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "Covers `enumerate`, `spell` and `run-live` by running them, and `measure` and `replay` by reading them and running my own equivalent." · r3: "Covers how the three arguments are read; does not affect the recorded results, which came from a run that worked."

It holds for an absolute OUT_FILE. With a relative one the result is lost. This script changes into its temp folder first (`cd "$W2" || exit 1`, `:15`) and only then runs `out=$(realpath -- "$3")` (`:28`), and its EXIT trap deletes that folder. The other script resolves the path before any `cd`: `NEW=$(realpath -- "$1") BASE=$2 OUTF=$(realpath -- "$3")`. My run with `rel.txt` exited 0, printed `done: …/tmp.ksG9bWG2vx/rel.txt`, and left no file. Precise version: "OUT_FILE must be an absolute path". The stored results are not affected.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:13-29`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:18`, `S/last.txt` (E8)

---

## Claim 37: `results/replay.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shape and the changed count; the exact totals were true when it ran and cannot be rebuilt.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers a close match on a corpus cut by timestamp; the exact snapshot cannot be rebuilt." · r3: "Covers the kind of change and the stored totals; the exact 58,235 and 58,943 corpora are gone, because transcripts grow."
**Legibility-target:** for-orchestrator-synthesis

The lines add up: 454 + 227 + 5 + 58,257 = 58,943. A run today gave 456 hard, 230 soft and 6 changed of 59,155, which fits a growing corpus.

**Evidence:** `S/logs/corpus.txt`

---

## Claim 38: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh."

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings with their real names on this machine's shells; other shells were not tried.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers all 17 spellings in non-interactive bash and zsh; does not cover other shells or shell options." · r3: "Covers all 17 spellings in this machine's bash and zsh; does not cover other versions or shell options such as `noclobber`."
**Legibility-target:** for-orchestrator-synthesis

In bash, `>!CLAUDE.md` writes a file named `!CLAUDE.md`, and the other two write nothing. The remaining 14 wrote the named file in both shells (E2).

**Evidence:** `S/logs/spell2.txt`

---

## Claim 39: The three new tests' names, and the comment "The guard reads text, so it cannot tell these from writes"

**Location:** `test/hooks/guard-subagent-deny.bats:135-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three on both guards; the middle test passes on main too, because it pins what must stay allowed.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers pass on the new guard and pass or fail on main's; the middle test passes on both by design, so it guards against widening and does not show the fix." · r3: "Covers what each case asserts and its result on both guards; the second test passes on main too, as intended, so it pins what must not change."
**Legibility-target:** for-orchestrator-synthesis

On main's guard the first and third tests fail (`not ok 3`, `not ok 5`) and the second passes (E4). On the new guard all 11 tests in the file pass (E5).

**Evidence:** `S/logs/bats-old.txt`, `S/logs/bats-new.txt`

---

## Claim 40: Commit 24638503: "17 spellings … get no opinion from the guard …, for the main thread and for a subagent"

**Location:** commit 24638503
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and both callers on that commit's guard blob, which is main's; does not cover the test file as it stood at that commit.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the three cases against that commit's guard blob (471738a2, the same as main's), using HEAD's test file, which differs from the commit's in one test title." · r3: "Covers the 17 spellings, the added characters, the kind of replay change and the newly stopped reads; leaves out "The header names the spellings still open", settled as rubric C6, and the exact 58,235 count."
**Legibility-target:** for-orchestrator-synthesis

E12 gave 17 of 17 "none" for each caller.

**Evidence:** `S/logs/last.txt`, `S/logs/blobs.txt`

---

## Claim 41: Commit 7145e206: the change, "5 are newly stopped", and its Live-verified trailer

**Location:** commit 7145e206
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the characters named, the replay result and the trailer; "The header names the spellings still open" is settled in the override log and not judged here. The exact total 58,235 cannot be rebuilt.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the counts at a close corpus size and the added characters; leaves out "The header names the spellings still open", which is settled (claim 6)." · r3: "Covers the 17 spellings, the added characters, the kind of replay change and the newly stopped reads; leaves out "The header names the spellings still open", settled as rubric C6, and the exact 58,235 count."
**Legibility-target:** for-orchestrator-synthesis

The guard at that commit is blob f3e1a88d. The `live.txt` stored there names that blob, version 2.1.357 and base 025837a9, with the outcome the trailer states.

**Evidence:** `S/logs/blobs.txt`, `S/logs/corpus.txt`

---

## Claim 42: Commit 5c04ccab: header, `TODO(A8)` "gains five", "No decision of the guard changes", trailer, "Size: 88"

**Location:** commit 5c04ccab
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff, the blob and the stored live result; the live run at this commit was not repeated.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the diffs and the sizes; the size matches added plus removed lines in `hooks/`, `test/` and `guides/`, with `runs/` left out. The 39 carries claim 21's limit." · r3: "Covers each stated change and size against its diff; the "28 of 39" count is Claim 23."
**Legibility-target:** for-orchestrator-synthesis

The guard diff touches comments, the docstring and the refusal text only. Blob 37b1d1ee and version 2.1.358 match the `live.txt` at that commit. The size is 25 guard lines + 63 test lines = 88, which leaves out the `runs/` scripts.

**Evidence:** `S/logs/blobs.txt`

---

## Claim 43: Commits be3cc29e ("FP-220 to FP-224 are owed by five earlier builds … FP-225 is this fix") and a962abd8 ("two table rows")

**Location:** commits be3cc29e and a962abd8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of both diffs and the brief's list of owed entries; does not cover how the author checked each one.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the five source documents and the diff of a962abd8; what the drift check printed was not seen." · r3: "Covers each stated change and size against its diff; the "28 of 39" count is Claim 23."
**Legibility-target:** for-orchestrator-synthesis

The brief's criterion 6 lists the same five. a962abd8 changes exactly two rows of the bypass table.

**Evidence:** `docs/working/briefs/2026-12-23-guard-redirect-no-space.md`, `docs/failure-patterns.md:363-368`

---

## Claim 44: Commit bea6b97b: what it changes, "No decision of the guard changes", trailer, "Size: 101"

**Location:** commit bea6b97b
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff, the guard blob and the live outcome, which I re-ran on this blob.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Covers the blob and version named in each trailer, and a re-run at HEAD's blob; the runs at the two earlier blobs were not repeated." · r3: "Covers the blob ids, the client versions and the stored outcome at each commit; I re-ran only the last guard live."
**Legibility-target:** for-orchestrator-synthesis

Blob 3c8170c5 matches the trailer and `results/live.txt:2`. The guard diff is comments, the docstring and the refusal text. The size is 35 guard + 63 test + 3 guide lines = 101, again without the `runs/` scripts. "28 of 39" is covered in Claim 24.

**Evidence:** `S/logs/blobs.txt`, `S/logs/live-out.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-3`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 19** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:140`): "real Claude Code 2.1.358, and 2.1.357 before the last comment edits"
- **Claim 24** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169` (also commit bea6b97b, "28 of 39")): "39 recorded Python heredocs name one of these files, hold a write and get no opinion today … 28 would be stopped, 18 of them by the hard rules in any session; the other 11 hold the name after a backtick, `(` or `:`"
- **Claim 29** (`hooks/guard-trusted-writes.py:126`): "After any other character it gets no opinion."
- **Claim 36** (`runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:7`): "usage: run-live.sh NEW_CHECKOUT BASE_COMMIT OUT_FILE   (as the other script)"

### Unverifiable
- **Claim 13** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:64-73`): "58,204 distinct at the time" with 15 and 29 newly stopped for candidates 4 and 5

## Escalations

None. Every replicate answered "nothing blocking".

## Verdict stability

- Clusters: 44
- All reporting replicates agreed: 39
- Disagreed: 5
- Claim 13: r1=Unverifiable · r2=Verified · r3=Verified
- Claim 19: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 24: r1=Verified · r2=Verified · r3=Mostly accurate
- Claim 29: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Claim 36: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Agreement rate: 89%

## Submitted Claims

## Claim 45: "In every command tried, the branch's classifier gives an answer at least as strict as main's."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:666-685`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier `bash_targets` returns (`None` < `soft` < `hard`) for the same command text under `main` and bea6b97b, on my inputs and, by the pattern argument below, on any text. Does not establish that the branch catches every write to these files, that the added stops are wanted (false positives), what `main()` or `soft_gate` does with a `soft` tier, or anything about the Edit/Write tier. I did not re-run the critic's script or confirm its count of 400,000.
**Legibility-target:** for-orchestrator-synthesis

**By reading.** Old alternatives, from `git show main:hooks/guard-trusted-writes.py`:

```
\.claude/(skills|memories|commands|agents)|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)
```

New, `hooks/guard-trusted-writes.py:666-668`:

```python
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/\\{},)]|>[|&!]*)(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)
```

- The first and last alternatives are unchanged. In the middle one, `^` stays, the character class only gains `\ { } , )`, and `>[|&!]*` is added as a further branch.
- There is no lookaround negation, possessive or atomic group, so anything the old pattern finds the new one finds too.
- The pattern is used only as a yes/no test, after every `hard` branch has returned (`:683-685`):

```python
    if SOFT_FRAG.search(cmd):
        return "soft"
    return None
```

- So a wider `SOFT_FRAG` can only turn `None` into `soft`. The script found the other six compiled patterns identical in text and flags, and the bytecode and names of `bash_targets` identical.

**By running.** My own script loads both versions with `git show` and compares tiers. It ran 9,417,442 inputs (some strings repeat) and found **0 weaker answers**. The only change seen was `None` to `soft`.

| Input set | Inputs | Weaker | `None` → `soft` |
|---|---|---|---|
| Every Unicode code point directly before `AGENTS.md` and `CLAUDE.local.md`, and after `.mdc` | 3,342,336 | 0 | 12 |
| Name at the start of the text, or after a newline or `\r` | 540 | 0 | 0 |
| Every pair of ASCII characters (plus 5 Unicode ones) before three names | 52,272 | 0 | 2,379 |
| `.claude/<folder>` spellings | 945 | 0 | 0 |
| Every sequence of 1 to 6 tokens from a 12-token set | 3,257,436 | 0 | 158,924 |
| Random token strings | 1,000,000 | 0 | 14,693 |
| Commands `main` calls `soft`, with 1 to 3 random edits | 300,000 | 0 | 14,511 |
| Every line of the tracked files, and each line with `.md` again behind `tee o` | 1,463,913 | 0 | 215 |

- **The 12 changes in the first row** are the six new characters (`\ { } , )` and `>`), each with two names.
- **Negative controls:** the script was also run against six deliberately weakened copies of the new pattern (dropping `^`, narrowing `\s`, or dropping `=`, `"`, `.mdc` or `memories`). It caught all six, with 75 to 4,645 weaker answers each, so it can see the failure it looks for.
- **Speed:** a slower pattern could weaken the answer if the hook timed out. On strings of about 200,000 characters built from `>`, `|`, `&` and `!`, the new `SOFT_FRAG` search took at most 0.021 s, against at most 0.012 s for the old one.

**Provenance.** Command: `timeout 400 python3 -B mono.py > mono.out 2>&1`. Working directory: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sub2`. Exit code 0. Started 2026-12-24T05:31:12Z, ended 05:32:58Z. The process has exited, and nothing in the worktree was changed.

**Evidence:** `hooks/guard-trusted-writes.py:631-639`, `hooks/guard-trusted-writes.py:646-685`; script `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sub2/mono.py`; output `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sub2/mono.out`
