Commit: bea6b97b

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space
**Scope:** `git diff main...HEAD` (6 commits) and the 6 commit messages; earlier review reports under `docs/reviews/` left out, as briefed
**Checked:** 2026-12-23
**Total claims checked:** 41
**Summary:** 38 verified, 2 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Every claim is Legibility-target `for-author`, except 33 and 41, which are `for-automated-gate`. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and nothing here qualifies for a new entry.

**Execution log.** `S` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc3a`. The cwd is S. Times are 2026-12-23, -08:00. Outputs are kept in S, not in the repo. "Old guard" is main's blob 471738a2; "new guard" is 3c8170c5.

| Run | Command | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `bash all.sh probe` (runs `bats` on a copy of `guard-subagent-deny.bats` against each guard; prints blobs and numstats) | 0 (bats: new 0, old 1) | 21:05:20 | `S/probe.txt`, `S/bats-new.txt`, `S/bats-old.txt` |
| E2 | `bash all.sh forms` (`python3 -I forms.py`: 49 commands run in bash and zsh and put to both guards; 28 put to the guards only; 13 paths to `classify_path`) | 0 | 21:05:22 | `S/forms.txt` |
| E3 | `bash all.sh replay` (the stored `replay.py.txt`) | 0 | 21:05:22 | `S/replay.txt` |
| E4 | `bash all.sh measure` (the stored `measure.py.txt`, old guard) | 0 | 21:05:22 | `S/measure.txt` |
| E5 | `bash all.sh counts` (counts by date cut; timing) | 0 | 21:05:22 | `S/counts.txt` |
| E6 | `bash all.sh enum` (the stored `enumerate.py.txt`) | 0 | 21:05:20 | `S/enumerate.txt` |
| E7 | `bash all.sh spell` (the stored `spell.sh.txt`) | 0 | 21:05:20 | `S/spell.txt` |
| E8 | `QPP_MODE=acceptEdits bash run-live.sh <worktree> 025837a9 S/live-abs.txt`, then the same with a relative OUT_FILE from `S/relcase` | 0, 0 | 21:11:11 | `S/live-abs.txt`, `S/last.txt` |
| E9 | `python3 -I more.py` (heredoc counts, extracts, sed forms) | 0 | 21:08:50 | `S/more.txt` |
| E10 | `python3 -I cuts.py` (corpus-size cuts, own-file heredoc, quadratic check) | 0 | ended 21:16:46 | `S/cuts.txt` |
| E11 | `bats` on `guard-trusted-writes.bats` (127) and `web-taint-mark.bats` (17), from the worktree | 0, 0 | 21:11 to 21:17 | `S/suite-guard-trusted-writes.txt`, `S/suite-taint.txt` |

Transcript counts are true as of the time given; the transcripts keep growing.

---

## Claim 1: "FP-220 ... FP-221 ... FP-224" (the three entries taken from drafts)

**Location:** `docs/failure-patterns.md:363-367`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers symptom, cause, fix and ref against the draft in each named document; does not re-establish that those documents' own diagnoses are right.

Each line matches its draft field for field. For example, the FP-220 draft reads `symptom:killed-test-recorded-as-failed-under-load-bats-exit-trap-races-the-output-reader-on-a-group-term cause:race-condition fix:remove-the-path` (`docs/working/research-2026-12-22-killed-resume-test-race.md:56`). The FP-221 and FP-224 drafts were compared the same way (paraphrased — no quote available because the lines are long and identical to the entries).

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:174`, `docs/working/research-2026-12-23-installer-test-hidden-process.md:169`

---

## Claim 2: "FP-222 ... steps-back-2-s ... refused-as-in-the-future" and "FP-223 ... git-add-A-misses-an-edit ..."

**Location:** `docs/failure-patterns.md:365-366`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entries against sections 2 and 3 of their documents; does not re-run the git or clock demonstrations.

- **FP-222:** "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now" (`docs/working/research-2026-12-23-health-suite-cost-and-clock.md:40`). The proof row gives `--ended's ENDTIME is in the future`. The fix moved the time to "30 seconds ago", which fits `fix-boundary`. The probe measured steps of 1.7 s; the proof used 2 s.
- **FP-223:** "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds" (`docs/working/research-2026-12-23-clock-step-tests.md:40`), and "a commit is empty and the test then sees the old content" (`:150`).

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:40-54`, `docs/working/research-2026-12-23-clock-step-tests.md:40-46`, `docs/working/research-2026-12-23-clock-step-tests.md:150`

---

## Claim 3: "FP-225 ... its-pattern-listed-fewer-preceding-characters-than-the-shell-allows cause:incomplete-regex fix:extend-regex"

**Location:** `docs/failure-patterns.md:368`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cause and the fix for the redirect case; does not say the new set equals the shell's (it is a subset by design).

Main's pattern had `(^|[\s\"'=/])` before the name; the branch has `(^|[\s\"'=/\\{},)]|>[|&!]*)` (`hooks/guard-trusted-writes.py:668`). The old guard gives `None` for `echo x >CLAUDE.md`, the new one `soft`.

**Evidence:** `hooks/guard-trusted-writes.py:666-668`, `S/forms.txt` (E2)

---

## Claim 4: "`WRITE_PRIMITIVE` ... does not see a Python heredoc, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` or `patch` as a write ... `TODO(A8)` lists the forms"

**Location:** `docs/reviews/override-log.md:1230`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one plain example of each form; does not cover variants that trip another branch (a heredoc whose body holds a `>`, or `perl -i -p -e`, is seen).

All five changed the file in both shells, and both guards returned `None`. The list is at `hooks/guard-trusted-writes.py:626-627`: ``a program on stdin (`python3 - <<'EOF'`), `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` ... `patch` ``. "The pattern also feeds the hard rules" holds: `bash_targets` returns early on `if not has_write` before any hard rule (`:671-675`).

**Evidence:** `hooks/guard-trusted-writes.py:623-639`, `hooks/guard-trusted-writes.py:670-685`, `S/forms.txt` (E2)

---

## Claim 5: "`rsync host:CLAUDE.md .` gets no opinion"

**Location:** `docs/reviews/override-log.md:1231`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer; does not establish that the command writes the file (needs a remote host), nor that a colon is "almost always" a read.

Both guards return `None`: `:` is not in the prefix set of `hooks/guard-trusted-writes.py:668` (quoted in claim 3).

**Evidence:** `hooks/guard-trusted-writes.py:668`, `S/forms.txt` (E2)

---

## Claim 6: "Commit 7145e206 says the guard's header names the spellings still open; two forms were missing ... The header has them now."

**Location:** `docs/reviews/override-log.md:1232`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two quoting forms (`node -e` backtick, `perl -e` `q(...)`); does not establish that today's list is complete, which the header itself disclaims ("among them").

At 7145e206 the list ended "an array (`F=(CLAUDE.md)`) and a glob (`*CLAUDE.md`)". It now adds "a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`" (header, Bash SOFT paragraph).

**Evidence:** `hooks/guard-trusted-writes.py:122-134`, `git show 7145e206 -- hooks`

---

## Claim 7: "FP-220 to FP-225 ... use five starter-list categories no earlier entry used"

**Location:** `docs/reviews/override-log.md:1233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers use in entries on main; does not judge whether other categories would fit better.

On main, `cause:race-condition`, `cause:incomplete-regex`, `fix:fix-boundary`, `fix:invalidate-cache` and `fix:extend-regex` each occur in 0 entries. The others used occur earlier: `environment-divergence` 19, `resource-cap-wrong` 4, `cache-staleness` 1, `remove-the-path` 9, `adjust-the-cap` 3 (paraphrased — no quote available because these are grep counts). All five are in the starter lists, e.g. "`fix-boundary` — adjust loop/index/range condition" (`docs/failure-patterns.md:121`).

**Evidence:** `docs/failure-patterns.md:34-47`, `docs/failure-patterns.md:113-125`

---

## Claim 8: "The three new tests ... start the hook 84 times, about 11 s CPU"

**Location:** `docs/reviews/override-log.md:1234`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the count exactly; the 11 s was read from the performance review, not re-measured (the machine was busy).

There are 17 spellings with 4 `expect` calls each, 6 with 2 and 2 with 2: 68 + 12 + 4 = 84. Each `expect` calls `decide`, which starts the guard once. The review says "The whole file took 21.0 s CPU, so the new tests are about 52% of it", about 11 s.

**Evidence:** `test/hooks/guard-subagent-deny.bats:110-171`, `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:70`

---

## Claim 9: "fails with `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md`. Asked one by one, the old guard let all 17 spellings of that test through."

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers HEAD's test file against main's guard blob, which commit 24638503 also carries; does not run that commit's own copy of the test file.

The run against the old guard printed that exact line, and the old guard returned `None` for each of the 17 (`S/bats-old.txt`, `S/forms.txt`).

**Evidence:** `test/hooks/guard-subagent-deny.bats:112-144`, `S/bats-old.txt` (E1), `S/forms.txt` (E2)

---

## Claim 10: the enumeration table ("1,191 strings each"; which last characters write the name)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:25-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers strings of 0 to 2 characters in this machine's bash and zsh; does not cover longer strings, other shells or interactive shells.

The re-run printed `1191 prefixes per shell and form` and no timeouts. In all four runs the last characters are the empty string, tab, space, `!`, `"`, `&`, `'`, `*`, `/`, `>`, `@`, `\`, a backtick and `|`: exactly the table's set. `$!` appears for bash only; zsh's `!` hits are `!`, `&!` and `>!`.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:7-9`, `S/enumerate.txt` (E6)

---

## Claim 11: "Longer strings were tried by hand ... write the name too, and are closed. `${F:-NAME}`, `F=(NAME)`, `$1NAME`, a backtick substitution and `*NAME` do so as well, and are left. So does a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one example per form; `*NAME` writes the name only when a file it matches already exists.

`spell.sh` prints `yes` in both shells for each form it lists, and my run did the same for the `node` and `perl` forms. The new guard returns `soft` for the closed ones and `None` for the ones left.

**Evidence:** `S/spell.txt` (E7), `S/forms.txt` (E2)

---

## Claim 12: "What was stopped stays stopped: the change only adds alternatives to one pattern. [58,235 recorded commands, none went from stopped to passed]", with "The hard rules and the file tools do not change" and "The subagent's refusal gains one clause"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:38-40`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern, the diff and 59,001 recorded commands; the exact corpus of 58,235 cannot be rebuilt.

Every old alternative is still in the new pattern (claim 3). The only other code change in the hook is the refusal string. The replay gave `hard -> hard: 454`, `soft -> soft: 227`, `no opinion -> soft: 6  CHANGED`, and no other change. The sixth, recorded at 05:02Z after the branch's counts, is a review probe holding `<code>CLAUDE.md`.

**Evidence:** `hooks/guard-trusted-writes.py:666-685`, `S/replay.txt` (E3), `S/more.txt` (E9)

---

## Claim 13: the candidate table's behaviour and success tests, and "It stops the same 5 recorded commands as 2 and closes five more ways to write the name. All 5 are this gap's own notes"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:62-81`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers candidates 1 to 6 and the newly stopped commands, judged from short extracts around the name; does not cover candidates 7 to 9, which were never built.

- At the 05:00Z cut, candidates 1, 2 and 3 newly stop 11, 5 and 5, and 2 and 3 stop the same commands. All 5 hold the text `>CLAUDE.md` in notes about this gap.
- The five extra ways are the five characters `\`, `{`, `}`, `,` and `)`.
- Candidate 1's set `[>|&]` stops `rg 'a|CLAUDE.md' > hits` and has neither `!` nor `\`. Candidate 4's set `[^\w.\-(`]` takes `:` and `@`. Candidate 5's also takes the backtick (`measure.py.txt:21-25`).
- The extracts are prose, searches, reads or arguments; I saw no write to one of the files.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:18-26`, `S/counts.txt` (E5), `S/more.txt` (E9)

---

## Claim 14: "58,204 distinct at the time" with 15 and 29 newly stopped for candidates 4 and 5

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:64-73`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only whether the exact figures can be rebuilt; the ranking of the candidates does hold (claim 13).

The corpus has grown and no output of `measure.py` was stored. My cuts by timestamp give 16 and 31 at 03:59Z and 16 and 33 at 05:00Z; the stored script today gives 17 and 34. The recorded 15 and 29 fit a slightly smaller corpus. To verify them exactly, the original output or file list would be needed.

**Evidence:** `S/measure.txt` (E4), `S/counts.txt` (E5), `S/cuts.txt` (E10)

---

## Claim 15: the criterion-3 table (which reads pass and which are now stopped) and "No existing test's expectation changed, and the guard's three suites pass"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:87-97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each command in the table and three suites; "the guard's three" is not named in the doc, and I took them to be guard-subagent-deny, guard-trusted-writes and web-taint-mark.

Each row gave the stated old and new answer. The suites passed: 11 of 11, 127 of 127 and 17 of 17, with no skip. The test diff is 63 lines added and none removed.

**Evidence:** `S/forms.txt` (E2), `S/bats-new.txt` (E1), `S/suite-guard-trusted-writes.txt` (E11), `S/suite-taint.txt` (E11)

---

## Claim 16: "it stays linear; 128 KiB of `>` takes two to three times as long as before, about 12 ms against 5, and `&` or `|` alone about the same; the whole hook takes about 44 ms either way, by the two performance reviews"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:103`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers ratios for repeated characters on a busy machine; does not cover every adversarial input, and the 44 ms was read from the reviews, not re-measured.

The ratio for `>` was 2.74 (12.8 against 4.7 ms), for `&` 1.08 and for `|` 1.07. Doubling the input from 32 to 256 KiB cost about 2 times each step. The second review has "44.1 ms | 43.6 ms"; the first had 40.8 and 42.3 ms.

**Evidence:** `S/counts.txt` (E5), `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:24-43`

---

## Claim 17: "with the old guard, `echo x >CLAUDE.md` reached the shell from both callers with no prompt. With the new one, the main thread is prompted and the subagent gets the refusal."

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Claude Code 2.1.358 in `acceptEdits` mode with a fake API and a stub shell; does not cover other modes, a real model or the released image.

My re-run at HEAD equals `results/live.txt` line for line once session ids and temp names are masked. On the base guard both calls return `QPP-RAN` and no prompt is listed. On the new one the main thread gives `QPP-PROMPTED` and the subagent the refusal text.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/results/live.txt:4-30`, `S/live-abs.txt` (E8), `S/last.txt` (E8)

---

## Claim 18: "real Claude Code 2.1.358, and 2.1.357 before the last comment edits"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:140`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the versions and what changed between the runs; does not affect the outcome (claim 17).

The versions are right: `live.txt` says 2.1.357 at 7145e206 and 2.1.358 at 5c04ccab and bea6b97b. The edits since the 2.1.357 run were not only comments. They also changed the refusal text agents receive, now "not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc" (`hooks/guard-trusted-writes.py:305-306`). Precise version: "before the last comment and refusal-text edits".

**Evidence:** `hooks/guard-trusted-writes.py:305-310`, `S/probe.txt` (E1)

---

## Claim 19: "None speaks of a space, so none needed an edit for that. The bare-host guide said only an obfuscated write gets past the guard; it now names two ordinary ones."

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the passages on this guard in the three guides and the README; does not cover other documents.

The passages say "names an instruction file" (`guides/sandbox-tool-map.md:44`), "writes to trusted-policy files afterwards" (`guides/cc-isolated-usage.md:201`), "`Write` to a soft policy file still asks" (`guides/bare-host-hook-wiring.md:202`) and "Bash write primitives targeting protected config paths" (`README.md:160`). None mentions a space.

**Evidence:** `guides/sandbox-tool-map.md:44`, `guides/cc-isolated-usage.md:199-207`, `guides/bare-host-hook-wiring.md:200-208`, `README.md:160`

---

## Claim 20: the bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:122-134`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "Covered?" column for the name and write forms; `git checkout`, `curl -o`, a script by path and the removed marker were judged by reading the pattern only.

The first two rows are `soft` under the new guard and pinned. The next four are `None` under both guards, and each is named in the header, `TODO(N2)` or `TODO(A8)`. "`TODO(A8)`, which gained the first four and `sed 's/a;/b/' -i`" matches the diff of 5c04ccab.

**Evidence:** `hooks/guard-trusted-writes.py:122-134`, `hooks/guard-trusted-writes.py:606-639`, `S/forms.txt` (E2)

---

## Claim 21: "39 recorded Python heredocs name one of these files, hold a write and get no opinion today ... 28 would be stopped, 18 of them by the hard rules in any session; the other 11 hold the name after a backtick, `(` or `:`", and one recorded edit of the repo's own `CLAUDE.md`

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:194-196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 28 and 18 exactly for heredocs run as `python3 - <<`; the total depends on a selector the doc does not give, and a wider one gives higher counts.

With `python - <<` and a `write_text` or `open(…, 'w')`, I count 38: 18 hard, 10 soft, 10 neither. That reproduces the 28 and the 18; the total is one lower than 39. Taking any `python … <<` gives 47: 21 hard, 13 soft, 13 neither. Of those 13, 12 hold the name after a backtick, `(` or `:`, and one after `[`. The one own-file edit exists (2026-12-06, `p='CLAUDE.md'` inside `python3 - <<'EOF'`).

**Evidence:** `S/more.txt` (E9), `S/cuts.txt` (E10)

---

## Claim 22: "the pattern's quadratic time on repeated `sed`, `python` or `dd` on one line" and the quoted A8 reopening condition

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:195-197`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 4 to 16 KiB of each word repeated; does not cover the other alternatives of the pattern.

Each doubling cost 3.1 to 4.2 times as much for the three words, against 2.0 times for plain text. The quotation matches the log row: "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands".

**Evidence:** `S/cuts.txt` (E10), `docs/reviews/override-log.md:121`

---

## Claim 23: the owed-entries table ("Each was checked against its document"; draft or written here)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:144-155`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "Source of the wording" column; that the author did the checking is not observable, only that the entries agree.

FP-220, FP-221 and FP-224 have drafts that match (claim 1). The documents for FP-222 and FP-223 have no draft line, only the sections named (claim 2). Paraphrased — no quote available because part of the claim is the absence of a draft (no `FP-NNN` line in either file).

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:158`, `docs/working/research-2026-12-23-clock-step-tests.md:150`

---

## Claim 24: "an obfuscated write can get past it, and so can some ordinary ones (`patch`, a Python heredoc; the guard's `TODO(A8)` lists them)"

**Location:** `guides/bare-host-hook-wiring.md:203-205`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed sentence; the backstop sentences after it are older and were not checked.

Both forms changed the file and got `None` from the guard. `TODO(A8)` lists both (`hooks/guard-trusted-writes.py:626-627`, quoted in claim 4).

**Evidence:** `hooks/guard-trusted-writes.py:623-630`, `S/forms.txt` (E2)

---

## Claim 25: "A bare CLAUDE.md, CLAUDE.local.md or AGENTS.md counts at the start of the command, or after whitespace, a quote, a backslash, `=`, `/`, `{`, `}`, `,`, `)` or a redirect operator with no space ... A `>` that closes a tag or an arrow in prose counts too. After any other character it gets no opinion."

**Location:** `hooks/guard-trusted-writes.py:122-126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the SOFT rule for one bare name in a command the guard knows as a write, with no home or config reference; with such a reference a CLAUDE.md is HARD after any character.

Every listed character gave `soft`, as did `<code>CLAUDE.md` and `->CLAUDE.md`. `:`, a backtick, `(`, `|`, `[`, `;`, `&`, `<`, `@`, `#`, `-` and `_` gave `None`. This agrees with the pattern quoted in claim 3.

**Evidence:** `hooks/guard-trusted-writes.py:666-685`, `S/forms.txt` (E2)

---

## Claim 26: "some still write the file, among them: ... (`$1`, `$@`, `$*`, a closing backtick), ... (`${F:-CLAUDE.md}`), an array (`F=(CLAUDE.md)`), a glob (`*CLAUDE.md`), and a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`"

**Location:** `hooks/guard-trusted-writes.py:128-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each spelling named; does not establish a complete list ("among them"), and the glob writes the name only if a matching file exists.

Each spelling wrote the file in both bash and zsh and got `None` from the new guard.

**Evidence:** `hooks/guard-trusted-writes.py:122-134`, `S/forms.txt` (E2)

---

## Claim 27: "Also unseen: a name the text does not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write the guard does not know as one (TODO(A8) below)."

**Location:** `hooks/guard-trusted-writes.py:132-134`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `tee {CLAUDE,AGENTS}.md`, `tee *.md` and the A8 forms I ran; `echo x >*.md` changed no instruction file in bash with several matches, only in zsh.

All returned `None` and changed the file. Both blocks now hold what the header sends the reader to: "`{CLAUDE,AGENTS}.md`, `*.md`, `CLAU""DE.md`" (`:617`) and the A8 list (`:623-629`).

**Evidence:** `hooks/guard-trusted-writes.py:606-630`, `S/forms.txt` (E2)

---

## Claim 28: "Keep that file in your scratch directory, not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too."

**Location:** `hooks/guard-trusted-writes.py:305-307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the names and folders listed; the list is not every asking name (`managed-settings.json` asks too), and below the four named folders only `.md`, `.txt` and extensionless files ask, which "can" allows for.

`classify_path` returned `soft` for each named file in a scratch folder and for files below each named folder, and `none` for `msg.txt` and `a.py`. `/tmp/skills/a.py` is `none`, as the rule says: `if set(low) & _SOFT_SEGS and suffix in (".md", ".txt", ""):` (excerpt from `_is_soft_parts()`; the rest of the function — read).

**Evidence:** `hooks/guard-trusted-writes.py:544-603`, `S/forms.txt` (E2)

---

## Claim 29: `TODO(N2)`: "the rest get no opinion: ... a bare instruction-file name the text does not hold whole, in any folder: `{CLAUDE,AGENTS}.md`, `*.md`, `CLAU""DE.md`"

**Location:** `hooks/guard-trusted-writes.py:606-617`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the added item; the block's opening line speaks of "a global policy file", which this item widens by its own words "in any folder". The older items were not re-run.

The three spellings returned `None` and wrote the file (`*.md` through `tee`, with the file present).

**Evidence:** `hooks/guard-trusted-writes.py:606-622`, `S/forms.txt` (E2)

---

## Claim 30: `TODO(A8)`: the added forms, "(a `;`, `|` or `&` before the `-i`)", "A command that writes only through these gets no opinion from this hook."

**Location:** `hooks/guard-trusted-writes.py:626-630`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five added forms and `ln -sf`; the other older forms (`curl`, `wget`, `tar`, `unzip`, `sponge`, `git`) were judged by reading only.

`sed` with `;`, `|` or `&` before the `-i` returned `None`; without one it returned `soft`. The cause is the class in `\bsed\b[^\n|;&]*\s-\w*i\w*\b` (`:635`).

**Evidence:** `hooks/guard-trusted-writes.py:631-639`, `S/forms.txt` (E2), `S/more.txt` (E9)

---

## Claim 31: "characters a shell lets directly precede it in a write, less those that mostly mark a mention, and a redirect operator ... `|` and `&` count only after a `>`, or `rg 'a|CLAUDE.md' > hits` would be stopped. The header says what is left out."

**Location:** `hooks/guard-trusted-writes.py:661-665`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the pattern takes and the `rg` example; the reason given for leaving characters out is design rationale and was not judged.

The `rg` command gets `None` now. A set with `|` in it stops it, which is candidate 1 of claim 13.

**Evidence:** `hooks/guard-trusted-writes.py:661-668`, `S/forms.txt` (E2)

---

## Claim 32: the comments in `enumerate.py.txt`, `measure.py.txt`, `replay.py.txt` and `spell.sh.txt`

**Location:** `runs/guard-redirect-no-space-2026-12-23/replay.py.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four headers and the inline comments; "every recorded Bash command" means distinct commands in the transcripts present when it runs.

All four ran as their usage lines say. `replay.py` prints only `len(cmds)` and tier counts. `spell.sh`'s "not empty: the last case creates it first" matches its last line, `touch TARGET.md; echo x >*NAME`, and the test `[ -s TARGET.md ]`.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/replay.py.txt:20-38`, `runs/guard-redirect-no-space-2026-12-23/spell.sh.txt:10`, `S/replay.txt` (E3), `S/spell.txt` (E7)

---

## Claim 33: `results/replay.txt` (58,943 commands; 454 hard, 227 soft, 5 changed)

**Location:** `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a close match on a corpus cut by timestamp; the exact snapshot cannot be rebuilt.

The four counts add up to 58,943. Commands recorded before 05:00Z number 58,958, with the same 454, 227 and 5.

**Evidence:** `S/counts.txt` (E5)

---

## Claim 34: "usage: run-live.sh NEW_CHECKOUT BASE_COMMIT OUT_FILE   (as the other script)"

**Location:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three arguments; the header's other comments (stub shell, `QPP_MODE`, `acceptEdits` lets the write through) held in the run.

It holds for an absolute OUT_FILE. With a relative one the result is lost. This script changes into its temp folder first (`cd "$W2" || exit 1`, `:15`) and only then runs `out=$(realpath -- "$3")` (`:28`), and its EXIT trap deletes that folder. The other script resolves the path before any `cd`: `NEW=$(realpath -- "$1") BASE=$2 OUTF=$(realpath -- "$3")`. My run with `rel.txt` exited 0, printed `done: …/tmp.ksG9bWG2vx/rel.txt`, and left no file. Precise version: "OUT_FILE must be an absolute path". The stored results are not affected.

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:13-29`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:18`, `S/last.txt` (E8)

---

## Claim 35: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh."

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings in non-interactive bash and zsh; does not cover other shells or shell options.

14 wrote the named file in both shells. The three named wrote it in zsh and not in bash.

**Evidence:** `test/hooks/guard-subagent-deny.bats:112-133`, `S/forms.txt` (E2)

---

## Claim 36: the three added test names, and "The guard reads text, so it cannot tell these from writes, as with a space."

**Location:** `test/hooks/guard-subagent-deny.bats:135-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pass on the new guard and pass or fail on main's; the middle test passes on both by design, so it guards against widening and does not show the fix.

On main's guard tests 3 and 5 fail and test 4 passes. On the new guard all 11 pass. `MY-CLAUDE.md` and `notes_AGENTS.md` wrote no instruction file in either shell.

**Evidence:** `S/bats-old.txt` (E1), `S/bats-new.txt` (E1), `S/forms.txt` (E2)

---

## Claim 37: "Failing first: 17 spellings ... get no opinion ... A second case pins reads and mentions that must keep passing, and a third the mentions that will now be stopped."

**Location:** commit 24638503
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases against that commit's guard blob (471738a2, the same as main's), using HEAD's test file, which differs from the commit's in one test title.

All 17 returned `None` from that guard, and the first and third cases fail on it (claims 9 and 36).

**Evidence:** `S/probe.txt` (E1), `S/bats-old.txt` (E1), `S/forms.txt` (E2)

---

## Claim 38: "Over 58,235 recorded commands, 5 are newly stopped, all of them notes about this gap, and nothing that was stopped passes. A few reads ... are now stopped too."

**Location:** commit 7145e206
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at a close corpus size and the added characters; leaves out "The header names the spellings still open", which is settled (claim 6).

At the 03:59Z cut (58,364 commands) 5 are newly stopped, all notes with `>CLAUDE.md`, and nothing got a weaker answer. The two reads pinned in the third test show the last sentence.

**Evidence:** `S/counts.txt` (E5), `S/more.txt` (E9), `S/forms.txt` (E2)

---

## Claim 39: "FP-220 to FP-224 are owed by five earlier builds that could not edit the library; each was checked against its research doc" and "two table rows the drift check found stale"

**Location:** commits be3cc29e and a962abd8
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five source documents and the diff of a962abd8; what the drift check printed was not seen.

The brief lists the same five and says "the builds that earned them could not write there". a962abd8 changes exactly two rows, both in the bypass-families table, to match the header (`$!` moved to a bracket) and `TODO(A8)` (the `sed` form added).

**Evidence:** `docs/working/briefs/2026-12-23-guard-redirect-no-space.md:14-16`, `git show a962abd8`

---

## Claim 40: the statements in 5c04ccab and bea6b97b: "TODO(A8) gains five ordinary edits", "No decision of the guard changes", "28 of 39 recorded ones would be stopped, not all", "Size: 88" and "Size: 101 code lines against main"

**Location:** commits 5c04ccab and bea6b97b
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diffs and the sizes; the size matches added plus removed lines in `hooks/`, `test/` and `guides/`, with `runs/` left out. The 39 carries claim 21's limit.

Neither commit touches a pattern or a branch of the guard: the hook diffs are header and comment text and the refusal string. The five added A8 forms are the stdin program, `perl -i -pe`, `sed --in-place`, `sed` with a `;`, and `patch`. Sizes: 22 + 3 + 63 = 88, and 29 + 6 + 2 + 1 + 63 = 101.

**Evidence:** `S/probe.txt` (E1), `git show 5c04ccab`, `git diff 5c04ccab..bea6b97b -- hooks`

---

## Claim 41: the three `Live-verified:` trailers (Claude Code version, base 025837a9, guard blobs f3e1a88d, 37b1d1ee and 3c8170c5)

**Location:** commits 7145e206, 5c04ccab and bea6b97b
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob and version named in each trailer, and a re-run at HEAD's blob; the runs at the two earlier blobs were not repeated.

`git rev-parse` gives f3e1a88d, 37b1d1ee and 3c8170c5 for the three commits, and 471738a2 for the base. Each commit's `live.txt` names that same blob, with version 2.1.357 for the first and 2.1.358 for the other two. The HEAD run reproduced (claim 17).

**Evidence:** `S/probe.txt` (E1), `S/live-abs.txt` (E8), `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-3`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 18** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:140`): the edits after the 2.1.357 run also changed the refusal text, not only comments.
- **Claim 34** (`runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:7`): "as the other script" fails for a relative OUT_FILE. The result is written into a temp folder and deleted, with exit 0. Say the path must be absolute, or resolve it before the `cd`.

### Unverifiable
- **Claim 14** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:64-73`): the exact 15 and 29 at 58,204 commands need the original `measure.py` output, which was not stored. Nearby cuts give 16 and 31.

## Goal-Alignment Note

- **Success criterion restated:** a fact-check report in the skill's format, with every claim verdicted and carrying its verification mode and Scope line, numbered without letters.
- **Answered:** all nine items of the brief. Every pinned spelling, every spelling the header names as open, the stored scripts and the live run were executed. Nothing I ran got a weaker answer from the new guard than from main's.
- **Out of scope:** the earlier reviews' reports, the settled rows, the design rationale, and the older `TODO(A8)` and `TODO(N2)` items that need a network or a remote host.
- **Escalate:** nothing blocking. The two "mostly accurate" rows are one-line wording or script fixes that do not touch the guard; fixing them in the research doc and the `runs/` script needs no new live run.
- **Clean-up:** a process check at 21:17 listed none of mine still running, and `git status` in the worktree was clean. I edited nothing there.
