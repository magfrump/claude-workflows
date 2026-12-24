Commit: bea6b97b

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space
**Scope:** whole branch, `git diff main...HEAD` (6 commits). The loop's own earlier reports under `docs/reviews/` were not checked, as the brief asks.
**Checked:** 2026-12-23 (05:03 to 05:25 UTC on 2026-12-24)
**Total claims checked:** 44
**Summary:** 43 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

I found nothing false. The one imprecise sentence (Claim 29) errs on the safe side: for two characters the guard refuses where the header says "no opinion". `docs/reviews/hallucination-patterns.md` was read, and no claim matches a logged pattern.

**Execution log.** All working files are in `S` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc3b`, which is the cwd of every command. Times are UTC on 2026-12-24. Claims cite these by label.

| Label | Command | Start | Exit | Output |
|---|---|---|---|---|
| E1 | `bash spell.sh` (copy of the stored script) | 05:04:42 | 0 | `S/logs/spell.txt` |
| E2 | `python3 -I spell2.py` (real file names, bash and zsh) | 05:04:46 | 0 | `S/logs/spell2.txt` |
| E3 | `python3 -I probe.py` (old and new guard's answer per command, Edit/Write classes, timing) | 05:04:50 | 0 | `S/logs/probe.txt` |
| E4 | `bats tree-old/test/hooks/guard-subagent-deny.bats` (HEAD's tests, main's guard) | 05:04:52 | 1 | `S/logs/bats-old.txt` |
| E5 | `bats tree-new/test/hooks/guard-subagent-deny.bats` | 05:05:23 | 0 | `S/logs/bats-new.txt` |
| E6 | `python3 -I enumerate.py` (copy of the stored script) | 05:06:03 | 0 | `S/logs/enumerate.txt` |
| E7 | `python3 -I corpus.py` (replay, candidates and heredocs, counts only) | about 05:22 | 0 | `S/logs/corpus.txt` |
| E8 | `python3 -I ctx.py`, then `probe.py` three more times for ratios | about 05:07 | 0 | `S/logs/ctx.txt` |
| E9 | `QPP_MODE=acceptEdits bash run-live.sh <worktree> 025837a9 S/logs/live-out.txt` | 05:12:21 | 0 | `S/logs/live.txt`, `S/logs/live-out.txt` |
| E10 | `bats --jobs 4` on `guard-trusted-writes`, `web-taint-mark` and `guard-subagent-deny` from an export of HEAD | 05:12:30 | 0 | `S/logs/suites.txt` |
| E11 | `time bats -f <the three new tests>` | 05:14:31 | 0 | `S/logs/cpu.txt` |
| E12 | `python3 -I last.py` (17 spellings through both guard scripts, heredoc tiers) | 05:19:02 | 0 | `S/logs/last.txt` |

E7, E8 and E12 read recorded transcripts, which keep growing: their counts are true as of those times. Guard blobs per commit are in `S/logs/blobs.txt`.

---

## Claim 1: FP-220 to FP-224, five entries for earlier builds

**Location:** `docs/failure-patterns.md:363-367`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each symptom, cause, fix and ref against the document it names, the grammar and the numbering; does not establish that each category is the best choice.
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
**Legibility-target:** for-orchestrator-synthesis

The hard pattern is `CLAUDE_MD = re.compile(r"claude\.md", re.I)` (`hooks/guard-trusted-writes.py:658`), and it is used with `HOME_INDICATOR.search(cmd)` (`:677`). The grep returned those four entries and two vocabulary lines.

**Evidence:** `hooks/guard-trusted-writes.py:658`, `hooks/guard-trusted-writes.py:677`, `docs/failure-patterns.md:223`, `docs/failure-patterns.md:328`, `docs/failure-patterns.md:357`, `docs/failure-patterns.md:362`

---

## Claim 13: The candidate table's "Newly stopped" counts and marks; "Each holds the name in prose, a search, a read or an argument"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:59-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers candidates 1 to 6 by count, and short extracts of the commands; candidates 7 to 9 are design judgments, and I did not read each command whole.
**Legibility-target:** for-orchestrator-synthesis

For commands first recorded before 04:01 UTC, the counts are 11, 5, 5, 15 and 29 for candidates 1 to 5, exactly the table's. Candidate 6 gives 29, matching "29 or more". The extracts I read are notes, searches and reads such as `git show 36f4deee^:CLAUDE.md | sed -n 10p > /tmp/…` (E8). My cut holds 56,433 commands, not 58,204, because some transcript rows carry no time.

**Evidence:** `S/logs/corpus.txt`, `S/logs/ctx.txt`

---

## Claim 14: "It stops the same 5 recorded commands as 2 and closes five more ways … All 5 are this gap's own notes"; "both would also close `$@`, and 5 the backtick forms"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded commands and the candidates' patterns; does not establish the forecast about later transcripts.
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
**Legibility-target:** for-orchestrator-synthesis

Every form in the first two rows is in the `UNSPACED` list. Every form I ran from the "No, as before" rows gets `None` from both guards. That includes `ln -s`, `git checkout`, `curl -o` and `skills/x/SKILL.md` (E3).

**Evidence:** `test/hooks/guard-subagent-deny.bats:112-133`, `hooks/guard-trusted-writes.py:122-134`, `S/logs/probe.txt`

---

## Claim 19: The live run: old guard, both callers reach the shell with no prompt; new guard, the main thread is prompted and the subagent refused

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Claude Code 2.1.358 with the fake API, in `acceptEdits` mode, for this one command; 2.1.357 was checked only in the stored result at 7145e206.
**Legibility-target:** for-orchestrator-synthesis

My re-run has the same outcome as `results/live.txt`: `QPP-RAN` for both callers on the base guard, then `QPP-PROMPTED` and the refusal text on guard blob 3c8170c5.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-30`, `S/logs/live-out.txt`

---

## Claim 20: Replay: "5 went from no opinion to stopped … The same 5 of 58,943 with the final guard"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the result now and at two time cuts; the exact totals 58,235 and 58,943 cannot be rebuilt, because the transcripts have grown.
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
**Legibility-target:** for-orchestrator-synthesis

All five get `None -> None` (E3). My own `sed 's/a;/b/' -i` input held no `a;`, so it could not show a change. The recorded command, of 2026-12-06, opens `python3 - <<'EOF'` / `p='CLAUDE.md'` (E12).

**Evidence:** `S/logs/probe.txt`, `S/logs/spell2.txt`, `S/logs/last.txt`

---

## Claim 24: "39 recorded Python heredocs … 28 would be stopped, 18 of them by the hard rules in any session; the other 11 hold the name after a backtick, `(` or `:`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts under the security review's own search pattern; a different pattern gives other counts (mine gave 47), and "most of them ordinary edits of another file" was not checked one by one.
**Legibility-target:** for-orchestrator-synthesis

With that pattern there are now 40: 18 hard, 10 soft and 12 uncaught. That is the document's 28 and 11, plus one newer command. In the uncaught ones the name follows a backtick, `(` or `:`; one also has a `|`.

**Evidence:** `S/logs/last.txt`, `S/logs/corpus.txt`

---

## Claim 25: The A8 deferral "is to be reopened at 'the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands'"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:170`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotation; does not decide whether the recorded edit meets the trigger.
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
**Legibility-target:** for-orchestrator-synthesis

`rg 'a|CLAUDE.md' > hits` gets `None`, while `>|CLAUDE.md` and `>&CLAUDE.md` get `soft` (E3). With `|` in the set, as in candidate 1, the `rg` line would match.

**Evidence:** `hooks/guard-trusted-writes.py:661-668`, `S/logs/probe.txt`

---

## Claim 36: The comments in the five `runs/` scripts

**Location:** `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:1-4`, `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:1-5`, `runs/guard-redirect-no-space-2026-12-23/replay.py.txt:1-5`, `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:2-11`, `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:2-10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `enumerate`, `spell` and `run-live` by running them, and `measure` and `replay` by reading them and running my own equivalent.
**Legibility-target:** for-orchestrator-synthesis

- `spell.sh`'s "not empty: the last case creates it first" matches its test `[ -s TARGET.md ]`, and the script still prints "no" for forms that do not write.
- `replay.py`'s "prints counts only" holds: its two `print` calls give a total and tier pairs.
- `run-live.sh`'s "any stop is the guard's" is borne out by the base run, where the write went through.

**Evidence:** `S/logs/enumerate.txt`, `S/logs/spell.txt`, `S/logs/live-out.txt`, `S/logs/corpus.txt`

---

## Claim 37: `results/replay.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shape and the changed count; the exact totals were true when it ran and cannot be rebuilt.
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
**Legibility-target:** for-orchestrator-synthesis

Blob 3c8170c5 matches the trailer and `results/live.txt:2`. The guard diff is comments, the docstring and the refusal text. The size is 35 guard + 63 test + 3 guide lines = 101, again without the `runs/` scripts. "28 of 39" is covered in Claim 24.

**Evidence:** `S/logs/blobs.txt`, `S/logs/live-out.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-3`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 29** (`hooks/guard-trusted-writes.py:126`): "After any other character it gets no opinion" is not true of `.` and `~` before `CLAUDE.md`, which the hard rules refuse. Optional rewording: "After any other character this rule does not count it".

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a fact-check report in the skill's format, every claim with a verdict, a verification mode and a Scope line, numbered without letters, returned as the message.
- **Answered:** all nine items of the brief. The guard's header, tests, research-doc numbers, failure-pattern entries, commit trailers, override rows and guide sentence were checked, by running them where they can be run.
- **Out of scope:** the earlier passes' reports, the settled items in the shared context, and the full test suite. While looking up the source of two counts I read parts of the earlier passes' security, performance and fact-check reports, and one earlier probe script. I did not look for the other replicates' output.
- **Not checked:** absolute timings (the machine was busy), the write itself for `rsync host:…`, and whether each recorded heredoc edits another file.
- **Escalate:** nothing blocks. Claim 29 is a wording choice. Editing the hook for it would need a new `Live-verified:` trailer, so it may not be worth a commit of its own.
- **Cleanup:** no process of mine is still running, and the worktree's `git status` was clean at the end.
