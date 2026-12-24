Commit: bea6b97b

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space
**Scope:** whole branch, `git diff main...HEAD` (6 commits, HEAD bea6b97b), without the earlier passes' own reports under `docs/reviews/`
**Checked:** 2026-12-23
**Total claims checked:** 40
**Summary:** 37 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Execution log.** All executed claims ran on 2026-12-23 (PST) from my scratch directory `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc3c` (`$S` below). Guards are `git show` copies in `$S/g/`. `old` is main's guard, blob 471738a2. `new` is HEAD's, blob 3c8170c5.

| Run | Command (cwd `$S` unless said) | Exit | Time | Output |
|---|---|---|---|---|
| E1 | `python3 -I probe.py` (68 commands through both guards, most of them also run in bash and zsh) | 0 | 21:04 | `$S/probe.out` |
| E2 | `bats test/hooks/guard-subagent-deny.bats` in `$S/new` | 0 | 21:04:27 | `$S/bats-new.out` |
| E3 | the same file with main's guard, in `$S/old` | 1 | 21:05:17 | `$S/bats-old.out` |
| E4 | `bash heavy.sh`: the branch's `replay.py.txt`, `measure.py.txt`, `spell.sh.txt`, `enumerate.py.txt` | 0 for the script (each step's own code went to the task log, which I did not open; all four outputs are complete) | 21:04 to 21:07 | `$S/replay.out`, `measure.out`, `spell.out`, `enum.out` |
| E5 | `python3 -I probe2.py` (character sweep, A8 and N2 forms, Write rules, timing) | 0 | 21:06 | `$S/probe2.out` |
| E6 | `QPP_MODE=acceptEdits bash live/run-live.sh <worktree> 025837a9 $S/live/out.txt` | 0 | 21:07:38 | `$S/live/out.txt` |
| E7 | the same with a relative OUT_FILE, `live/out.txt` | 1 | 21:07:17 | terminal only: `realpath: live/out.txt: No such file or directory` |
| E8 | `bash last.sh`: `guard-trusted-writes.bats` on a full HEAD export, and the heredoc count | 0 | 21:15:19 | `$S/bats-gtw.out`, `$S/heredoc3.out` |
| E9 | `bats test/hooks/web-taint-mark.bats` in `$S/full` | 0 | 21:14 | `$S/bats-web-taint-mark.out` |
| E10 | `measure.py.txt` with `--show` | 0 | 21:07 | `$S/show.out`; the "any non-name char" listing was terminal only |
| E11 | `python3 -I t.py` (`WRITE_PRIMITIVE` growth) | 0 | 21:14 | terminal only |

Transcripts are a time-varying input: recorded-command counts are as of the time shown. The hallucination-pattern log was read, and no claim matches an entry.

---

## Claim 1: FP-220 to FP-224 say what their documents say

**Location:** `docs/failure-patterns.md:363-367`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each entry's symptom, cause, fix and ref against the named document; does not establish that those documents' own findings are right.
**Legibility-target:** for-author

- FP-220, FP-221 and FP-224 carry the drafts' text. Example: `symptom:killed-test-recorded-as-failed-under-load-bats-exit-trap-races-the-output-reader-on-a-group-term cause:race-condition fix:remove-the-path` (`research-2026-12-22-killed-resume-test-race.md:56`).
- FP-222 matches section 2: "`build-loop.sh`, which refuses an ENDTIME later than its own now", with the failure reproduced at "2 s behind".
- FP-223 matches section 3: "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds". It also matches item 2 (`:150`): "a commit is empty and the test then sees the old content. Fix: change the size, or `git add --renormalize`".

**Evidence:** `docs/failure-patterns.md:363-367`, `docs/working/research-2026-12-22-killed-resume-test-race.md:56`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:174`, `docs/working/research-2026-12-23-installer-test-hidden-process.md:169`, `docs/working/research-2026-12-23-clock-step-tests.md:150`

---

## Claim 2: FP-225 describes this fix

**Location:** `docs/failure-patterns.md:368`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symptom, cause and fix categories; does not establish that every character a shell allows is now taken (the header says some are not).
**Legibility-target:** for-author

The entry says "gave-no-opinion-on-a-redirect-with-no-space … because-its-pattern-listed-fewer-preceding-characters-than-the-shell-allows cause:incomplete-regex fix:extend-regex". Main's guard returned no opinion on every unspaced spelling and HEAD's returns `soft` (E1). The change is one widened alternation in `SOFT_FRAG`.

**Evidence:** `hooks/guard-trusted-writes.py:666-668`, `$S/probe.out`

---

## Claim 3: Override row 1, "does not see a Python heredoc, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` or `patch` as a write … `TODO(A8)` lists the forms"

**Location:** `docs/reviews/override-log.md:1230`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms on a bare `CLAUDE.md`, with both guards; does not establish other spellings of the same tools (`perl -i -p -e` is stopped).
**Legibility-target:** for-author

In E5 each form changed an existing `CLAUDE.md`, and both guards gave no opinion. The TODO holds "a program on stdin (`python3 - <<'EOF'`), `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` … `patch`". The pattern also feeds the hard rules: `bash_targets` tests `WRITE_PRIMITIVE` before `HARD_FRAG`.

**Evidence:** `hooks/guard-trusted-writes.py:623-630`, `$S/probe2.out`

---

## Claim 4: Override rows 2 and 3 (`rsync host:CLAUDE.md .` gets no opinion; commit 7145e206's header sentence, "The header has them now")

**Location:** `docs/reviews/override-log.md:1231-1232`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer and the header's present text; does not establish that the rsync command really writes the file (no remote host).
**Legibility-target:** for-author

Both guards return no opinion on the rsync form (E1). The header now holds "a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`" and the `{CLAUDE,AGENTS}.md`, `*.md` examples.

**Evidence:** `hooks/guard-trusted-writes.py:122-134`, `$S/probe.out`

---

## Claim 5: Override row 4, "FP-220 to FP-225 … use five starter-list categories no earlier entry used … The terms are in the file's own lists"

**Location:** `docs/reviews/override-log.md:1233`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers use in main's FP entries; does not establish whether the starter list or the later table should win.
**Legibility-target:** for-author

A count over main's `- **FP-` lines gives zero for exactly five terms: `cause:race-condition`, `cause:incomplete-regex`, `fix:fix-boundary`, `fix:invalidate-cache` and `fix:extend-regex`. All five are in the two "starter set" lists (paraphrased — no quote available because the claim covers absence of matching lines).

**Evidence:** `docs/failure-patterns.md:32-45`, and its "Fix vocabulary (starter set)" section

---

## Claim 6: Override row 5, "start the hook 84 times, about 11 s CPU"

**Location:** `docs/reviews/override-log.md:1234`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High for the count, Medium for the time
**Verification mode:** static
**Scope:** Covers the count and that the CPU figure matches its cited source; does not re-measure the seconds (busy machine).
**Legibility-target:** for-author

17 spellings × 4 calls, plus 6 × 2, plus 2 × 2, is 84. The cited review says "10.9 s CPU for the three new tests".

**Evidence:** `test/hooks/guard-subagent-deny.bats:110-171`, `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:51-70`

---

## Claim 7: Research doc, what `bash_targets` and the old `SOFT_FRAG` did, and the reproduction

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:12-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old set of preceding characters, the order of the rules, the quoted failure text and all 17 spellings on main's guard; does not establish anything about the hard rules' own correctness.
**Legibility-target:** for-author

- A sweep of every printable character shows the old guard took only whitespace, quotes, `=` and `/` (E5).
- With main's guard the test fails with `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md` (E3).
- E1 shows all 17 spellings got no opinion before.

**Evidence:** `hooks/guard-trusted-writes.py:670-686`, `$S/bats-old.out`, `$S/probe.out`, `$S/probe2.out`

---

## Claim 8: Research doc, the enumeration ("1,191 strings each" and the last-character table)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:21-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prefixes of up to two marks in this machine's bash and zsh, after `>` and `tee `; does not establish longer prefixes or other shells.
**Legibility-target:** for-author

The rerun printed `1191 prefixes per shell and form` and no timeouts. The last characters that wrote the file are exactly the table's: none, tab, space, quotes, `/`, `>`, `|`, `&`, `!`, `\`, `@`, `*` and backtick. `$!` appears for bash only.

**Evidence:** `$S/enum.out`, `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:7-9`

---

## Claim 9: Research doc, the longer strings tried by hand

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named spellings, both that they write and what the guard answers; does not establish that the list is complete.
**Legibility-target:** for-author

`${D}`, `$(git rev-parse --show-cdup)` and the brace lists wrote the name and are `soft` now. `${F:-NAME}`, `F=(NAME)`, `$1NAME`, the backtick substitution, `*NAME`, the `node -e` form and the `perl -e` form wrote it too and get no opinion.

**Evidence:** `$S/spell.out`, `$S/probe.out`

---

## Claim 10: Research doc, "Invariants"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34-36`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern's construction, the replay and the diff; the exact 58,235-command corpus cannot be rebuilt, so it rests on a larger one.
**Legibility-target:** for-orchestrator-synthesis

The diff only adds characters and one alternative to one group: `(^|[\s\"'=/\\{},)]|>[|&!]*)`. My replay of 58,989 commands shows no stopped command passing. The unmarked-session cases pass (E2). The hook's other changes are comments and the `SUBAGENT_BASH` text.

**Evidence:** `hooks/guard-trusted-writes.py:666-668`, `$S/replay.out`, `$S/bats-new.out`

---

## Claim 11: Research doc, "Prior art", "Gotchas" and "Prior failures"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:38-53`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `CLAUDE_MD`'s reach, the escape warning and the grep result; does not judge the lessons drawn from each entry.
**Legibility-target:** for-author

`CLAUDE_MD = re.compile(r"claude\.md", re.I)` takes any preceding character and is used only with `HOME_INDICATOR`. A raw backslash put in that docstring sentence gives an "invalid escape sequence" warning, and the present file gives none (E5). The stated grep matches FP-080, FP-185, FP-214 and FP-219 among main's entries.

**Evidence:** `hooks/guard-trusted-writes.py:658`, `:676-678`, `$S/probe2.out`

---

## Claim 12: Research doc, the candidate table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:59-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (counts come from a growing corpus)
**Verification mode:** executed
**Scope:** Covers the counts for candidates 1 to 5, the reasons given for 1, 3, 4, 5 and 6, and C1 to C4's success tests for candidate 3; does not establish the C-column marks of candidates not built (4 to 9).
**Legibility-target:** for-author

`measure.py.txt` now gives 12, 6, 6, 17 and 34 where the table has 11, 5, 5, 15 and 29. The order is the same, and each is a little higher on 59,001 commands instead of 58,204. By their definitions in `measure.py.txt:18-26`, candidate 1's set has no `!` or `\`, candidate 4 takes `:`, and candidate 5 takes the backtick.

**Evidence:** `$S/measure.out`, `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:18-26`

---

## Claim 13: "Each holds the name in prose, a search, a read or an argument, so each is a false stop"; "All 5 are this gap's own notes, with the text `>CLAUDE.md`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:61`, `:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (I read extracts, not whole commands)
**Verification mode:** executed
**Scope:** Covers the extracts printed for the picked pattern and for candidate 5; does not establish what each whole command wrote.
**Legibility-target:** for-author

Six commands match the picked pattern now. Five are notes with `` `>CLAUDE.md` ``. The sixth is a later review probe with `<code>CLAUDE.md</code>`. None of candidate 5's 34 extracts shows a write to the named file.

**Evidence:** `$S/show.out`

---

## Claim 14: Research doc, the read-and-write-elsewhere table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:80-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's before and now answers and the pins; does not establish other reads of the same kind.
**Legibility-target:** for-author

`cat CLAUDE.md > copy` is `soft` in both guards. The four forms in row 2 get no opinion in both. `cat ${D}CLAUDE.md` and `grep '>CLAUDE.md'` go from no opinion to `soft`. Rows 2 and 3 are pinned by the second and third new tests.

**Evidence:** `$S/probe.out`, `test/hooks/guard-subagent-deny.bats:146-171`

---

## Claim 15: "No existing test's expectation changed, and the guard's three suites pass"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `guard-subagent-deny`, `guard-trusted-writes` and `web-taint-mark` (I read "three suites" as these); does not establish the full test suite.
**Legibility-target:** for-automated-gate

They gave 11, 127 and 17 passes with no failures. The test diff against main is 63 added lines and none removed.

**Evidence:** `$S/bats-new.out`, `$S/bats-gtw.out`, `$S/bats-web-taint-mark.out`

---

## Claim 16: The timing sentence

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium (busy machine; ratios only)
**Verification mode:** executed
**Scope:** Covers the ratios and linear growth of `SOFT_FRAG` on 128 KiB of one character; the millisecond figures are checked only against the two reviews.
**Legibility-target:** for-author

128 KiB of `>` took 2.86 times main's time. `&` took 1.04 times and `|` 1.02 times. Double the length took about 2 times as long. The reviews give whole-hook times of 40.8 and 42.3 ms (pass 1) and 44.1 and 43.6 ms (pass 2), so "about 44 ms either way" is pass 2's figure.

**Evidence:** `$S/probe2.out`, `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:20-45`

---

## Claim 17: The bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:111-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer for the shell spellings named in the rows, and that each "named in the header" is there; the marker-removal and hostile-loop rows were not run.
**Legibility-target:** for-orchestrator-synthesis

All "Yes, new (pinned)" forms are in `UNSPACED` and now stopped. All "No, as before" forms I ran got no opinion from both guards. `$!CLAUDE.md` wrote the file in bash and not in zsh, as the row says.

**Evidence:** `$S/probe.out`, `$S/probe2.out`, `test/hooks/guard-subagent-deny.bats:110-133`

---

## Claim 18: The live-run result

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `echo x >CLAUDE.md` in `acceptEdits` mode with Claude Code 2.1.358; does not establish other spellings or permission modes live.
**Legibility-target:** for-automated-gate

My rerun is identical to the stored `results/live.txt` once session ids and temp names are masked. On the base both callers got `QPP-RAN`. With the new guard the main thread was prompted (`QPP-PROMPTED`) and the subagent got the refusal. The copy at 7145e206 records 2.1.357, and later ones record 2.1.358.

**Evidence:** `$S/live/out.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-30`

---

## Claim 19: The replay result and `results/replay.txt`

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:128`; `runs/guard-redirect-no-space-2026-12-23/results/replay.txt:1-5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the kind of change and the stored totals; the exact 58,235 and 58,943 corpora are gone, because transcripts grow.
**Legibility-target:** for-orchestrator-synthesis

My replay of 58,989 commands gave `hard -> hard: 454`, `soft -> soft: 227`, `no opinion -> soft: 6  CHANGED`, and no other change. The hard and soft rows equal the stored ones, and the sixth command is the review probe in Claim 13. The stored rows add up to 58,943.

**Evidence:** `$S/replay.out`

---

## Claim 20: The guides claim

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three guides and the README; does not cover `docs/decisions/`, which also names the guard.
**Legibility-target:** for-author

- The tool map says "a Bash command that writes something and names an instruction file" (`guides/sandbox-tool-map.md:44`).
- The isolated-usage guide says "writes to trusted-policy files" (`:200-201`).
- The README says "gate on writes to trusted-policy files" (`:160`).

None mentions a space (paraphrased — no quote available because the claim covers absence of text).

**Evidence:** `guides/sandbox-tool-map.md:44`, `guides/cc-isolated-usage.md:200-201`, `guides/bare-host-hook-wiring.md:200-208`, `README.md:160`

---

## Claim 21: The owed-entries table's sources

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:133-142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where each wording came from; "each was checked" is a process statement I cannot see.
**Legibility-target:** for-author

Three entries equal the drafts in their documents (Claim 1). The other two documents hold no draft line, and the sections named are the ones that state the pattern.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:158`, `docs/working/research-2026-12-23-clock-step-tests.md:129`, `:150`

---

## Claim 22: "a Python heredoc … `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` and `patch` can change a bare `CLAUDE.md` with no question asked, before this branch too … one recorded command that edited this repo's own `CLAUDE.md` so"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five forms and the existence of one such recorded command; does not establish whether that session was marked (the doc says so too).
**Legibility-target:** for-orchestrator-synthesis

See Claim 3 for the forms. My transcript search found exactly one heredoc that assigns a bare name: `python3 - <<'EOF'\np='CLAUDE.md'\ns=open(p).read()…`.

**Evidence:** `$S/probe2.out`, `$S/heredoc3.out`

---

## Claim 23: "39 recorded Python heredocs name one of these files, hold a write and get no opinion today … 28 would be stopped, 18 of them by the hard rules in any session; the other 11 hold the name after a backtick, `(` or `:`"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169` (also commit bea6b97b, "28 of 39")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the shape of the split under my own counting rule; does not establish the exact 39, 28, 18 and 11, whose counting rule is stored nowhere in the branch.
**Legibility-target:** for-author

- My rule was a `python… <<` line, one of the names, and `write_text` or `open(…'w'/'a')`, limited to commands recorded before 20:45 PST (before bea6b97b).
- It gives 46, of which 34 would be stopped (21 hard, 13 soft) and 12 would not. The proportions and the conclusion hold: most would be stopped, more than half of those by the hard rules.
- Among the names in my 12, the characters before them also include `|` and `[`.
- The precise version would give the rule used, or say "about 40, roughly 7 in 10 stopped".

**Evidence:** `$S/heredoc3.out`

---

## Claim 24: "For the dev cycle", the quadratic time, the quoted deferral trigger, and item 3

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:168-172`
**Type:** Performance / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers growth on repeated `sed`, `python`, `dd`, and the quotation; item 3's statement about the released image is a prediction.
**Legibility-target:** for-orchestrator-synthesis

At 2, 4 and 8 KiB the pattern took 10.2, 53.9 and 173 ms on `sed `, 4.7, 16.9 and 82.6 ms on `python `, and 10.2, 39.3 and 167 ms on `dd `. That is about 4 times per doubling. The override row reads "Revisit trigger: the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands."

**Evidence:** `docs/reviews/override-log.md:121`, `hooks/guard-trusted-writes.py:631-640`

---

## Claim 25: "an obfuscated write can get past it, and so can some ordinary ones (`patch`, a Python heredoc; the guard's `TODO(A8)` lists them)"

**Location:** `guides/bare-host-hook-wiring.md:203-205`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two examples and the pointer; the backstop named next is `~/.claude` only, so it does not cover a project's own instruction file.
**Legibility-target:** for-author

Both forms changed the file with no opinion (E5), and `TODO(A8)` holds `patch` and `` `python3 - <<'EOF'` ``.

**Evidence:** `hooks/guard-trusted-writes.py:623-630`, `$S/probe2.out`

---

## Claim 26: Header, the characters and operators that count, and "A `>` that closes a tag or an arrow in prose … counts too"

**Location:** `hooks/guard-trusted-writes.py:122-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three names over every printable ASCII character; does not establish non-ASCII whitespace, which `\s` also takes.
**Legibility-target:** for-orchestrator-synthesis

The sweep gives `soft` for whitespace, `"`, `'`, `)`, `,`, `/`, `=`, `>`, `\`, `{` and `}`, and at the start of the command. `>>`, `>|`, `>&` and `>!` count too. `<code>CLAUDE.md` and `a->CLAUDE.md` are `soft`.

**Evidence:** `$S/probe2.out`, `$S/probe.out`

---

## Claim 27: Header, "After any other character it gets no opinion"

**Location:** `hooks/guard-trusted-writes.py:126`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one preceding printable character with no other indicator in the command; does not establish commands that also hold a home or config reference, which the hard rule stops whatever precedes the name.
**Legibility-target:** for-author

It is true of every other printable character for `AGENTS.md` and `CLAUDE.local.md`. For `CLAUDE.md` there are two exceptions, both stricter than the text and both the same on main: after `.` (`echo x >a.CLAUDE.md`) and after `~`, the command is **denied** outright. `HOME_INDICATORS` holds `r"~"` and `r"\.claude\b"`, matched in any case, so `.CLAUDE` is itself an indicator. The paragraph's opening condition ("a CLAUDE.md with no home/global indicator anywhere") covers this for a careful reader. Nothing passes because of it.

**Evidence:** `hooks/guard-trusted-writes.py:646-657`, `:676-678`, `$S/probe2.out`

---

## Claim 28: Header, the spellings that "still write the file"

**Location:** `hooks/guard-trusted-writes.py:126-132`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed form in bash and zsh; the list says "among them", so it does not establish completeness (`${F-CLAUDE.md}` is another).
**Legibility-target:** for-author

`$1`, `$@`, `$*`, a closing backtick, `${F:-CLAUDE.md}`, `F=(CLAUDE.md)`, `*CLAUDE.md` (with the file present), the `node -e` backtick and the `perl -e` `q(...)` all wrote the file in both shells. The guard gives no opinion on any of them. `MY-CLAUDE.md`, `HEAD:CLAUDE.md` and the prose forms did not write it.

**Evidence:** `$S/probe.out`, `$S/spell.out`

---

## Claim 29: Header, the two "Also unseen" cases and their pointers

**Location:** `hooks/guard-trusted-writes.py:132-134`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `{CLAUDE,AGENTS}.md`, `*.md` and the five new A8 forms; does not cover A8's older entries beyond `ln -sf`, `curl -o`, `git checkout`, `git restore`, `sponge` and `tar`.
**Legibility-target:** for-author

Both names were written with no opinion, and both are in `TODO(N2)` now.

**Evidence:** `hooks/guard-trusted-writes.py:616-630`, `$S/probe2.out`

---

## Claim 30: The comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:661-665`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the operator forms and the `|`/`&` rule; "mostly mark a mention" is a judgement backed only by the counts in Claim 12.
**Legibility-target:** for-author

`rg 'a|CLAUDE.md' > hits` and the `&` form get no opinion, while `>|`, `>&` and `>!` are `soft`. Candidate 1, which adds `|` and `&` to the set, stops 12 recorded commands against 6.

**Evidence:** `$S/probe2.out`, `$S/measure.out`

---

## Claim 31: `SUBAGENT_BASH`, "not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:305-307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's own Write rules for these names and folders; the list is not everything that asks (`managed-settings.json` and other letter cases do too), and other hooks were not checked.
**Legibility-target:** for-author

`classify_path` returns `soft` for each name and for a file below each folder. A tainted subagent's Write to `CLAUDE.md`, `x.mdc` and `skills/x` got `ask`, and `msg` got no opinion. Below the four policy folders only `.md`, `.txt` and extensionless files ask, so "can" is the right word.

**Evidence:** `hooks/guard-trusted-writes.py:437-450`, `$S/probe2.out`

---

## Claim 32: `TODO(N2)`, "a bare instruction-file name the text does not hold whole, in any folder: `{CLAUDE,AGENTS}.md`, `*.md`, `CLAU""DE.md`"

**Location:** `hooks/guard-trusted-writes.py:616-617`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three forms and the block's "first two shapes … SOFT; the rest get no opinion"; does not cover split names beside a hard fragment.
**Legibility-target:** for-author

All three wrote the file and get no opinion. The block's first two shapes return `soft`. The others I ran return no opinion.

**Evidence:** `$S/probe2.out`, `$S/probe.out`

---

## Claim 33: `TODO(A8)`, the added forms

**Location:** `hooks/guard-trusted-writes.py:626-627`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five added forms, with `;`, `|` and `&` before `-i`; does not cover a command that also holds a known write.
**Legibility-target:** for-author

Each ran, and those on an existing file changed it, with no opinion from either guard. The `sed` case follows from `\bsed\b[^\n|;&]*\s-\w*i\w*\b`, whose class stops at those three characters.

**Evidence:** `hooks/guard-trusted-writes.py:635`, `$S/probe2.out`, `$S/probe.out`

---

## Claim 34: The comments in the `runs/` scripts (all but the usage line in Claim 35)

**Location:** `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:1-4`, `measure.py.txt:1-5`, `replay.py.txt:1-5,21`, `spell.sh.txt:2,10`, `run-live.sh.txt:1-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each script reads, runs and prints on a normal run; does not establish output on a crash.
**Legibility-target:** for-author

All ran as described. `replay.py.txt` prints only `len(cmds)` and tier counts. Its remark that "the guard installs its own" excepthook is true (`sys.excepthook = _deny_uncaught`). `spell.sh.txt`'s `-s` test matters because the last case runs `touch TARGET.md` first. The live base run shows `acceptEdits` lets the write through.

**Evidence:** `$S/enum.out`, `$S/measure.out`, `$S/replay.out`, `$S/spell.out`, `$S/live/out.txt`

---

## Claim 35: "usage: run-live.sh NEW_CHECKOUT BASE_COMMIT OUT_FILE   (as the other script)"

**Location:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how the three arguments are read; does not affect the recorded results, which came from a run that worked.
**Legibility-target:** for-author

The arguments are the same, but a relative OUT_FILE in a subfolder fails here and not in the other script. This script does `cd "$W2" || exit 1` first and only later `out=$(realpath -- "$3") || exit 1`. The other one resolves all paths before its `cd`: `NEW=$(realpath -- "$1") BASE=$2 OUTF=$(realpath -- "$3")`. My run with `live/out.txt` ended with exit 1. By reading, a bare file name would resolve inside the temporary folder, which is removed at exit. The precise version is "OUT_FILE must be an absolute path".

**Evidence:** `runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:13-16`, `:28`, `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:17`; run E7

---

## Claim 36: "Each wrote the file in bash and zsh, but `>&|`, `>!` and `>>&!` only in zsh"

**Location:** `test/hooks/guard-subagent-deny.bats:110-111`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings in this machine's bash and zsh; does not cover other versions or shell options such as `noclobber`.
**Legibility-target:** for-author

E1 ran each one. 14 wrote the file in both shells, and those three only in zsh.

**Evidence:** `$S/probe.out`, `$S/spell.out`

---

## Claim 37: The three new tests' names and comments, and that they fail on main's guard

**Location:** `test/hooks/guard-subagent-deny.bats:135-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each case asserts and its result on both guards; the second test passes on main too, as intended, so it pins what must not change.
**Legibility-target:** for-automated-gate

On HEAD all pass. On main's guard the first ("is stopped, for both callers") and the third ("is stopped too") fail, and the second ("gets no opinion") passes. bats stops at the first failing spelling; E1 shows that all 17, and both third-test commands, got no opinion on main.

**Evidence:** `$S/bats-new.out`, `$S/bats-old.out`, `$S/probe.out`

---

## Claim 38: Commit messages 24638503 and 7145e206

**Location:** commits 24638503, 7145e206
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 17 spellings, the added characters, the kind of replay change and the newly stopped reads; leaves out "The header names the spellings still open", settled as rubric C6, and the exact 58,235 count.
**Legibility-target:** for-author

At 24638503 the guard is still main's blob 471738a2, so "failing first" holds. The characters named in 7145e206 are the ones added. See Claims 13, 14 and 19 for the rest.

**Evidence:** `$S/bats-old.out`, `$S/replay.out`, `$S/probe.out`

---

## Claim 39: Commit messages be3cc29e, 5c04ccab, a962abd8 and bea6b97b (trailers apart)

**Location:** commits be3cc29e, 5c04ccab, a962abd8, bea6b97b
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each stated change and size against its diff; the "28 of 39" count is Claim 23.
**Legibility-target:** for-author

- 5c04ccab adds five A8 forms, the `node`/`perl` case and "among them".
- a962abd8 changes two table rows.
- bea6b97b's hook diff touches only comments and message text, so "No decision of the guard changes" holds. The same is true of 5c04ccab.
- Sizes against main match the counts of changed lines in the hook, the tests and the guide: 22 + 3 + 63 = 88, and 29 + 6 + 63 + 3 = 101.

**Evidence:** `git diff --numstat main <commit> -- hooks test guides` at each commit

---

## Claim 40: The three `Live-verified:` trailers

**Location:** commits 7145e206, 5c04ccab, bea6b97b
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blob ids, the client versions and the stored outcome at each commit; I re-ran only the last guard live.
**Legibility-target:** for-automated-gate

| Commit | Trailer's blob | `git rev-parse <commit>:hooks/guard-trusted-writes.py` | Client in that commit's `live.txt` |
|---|---|---|---|
| 7145e206 | f3e1a88d | f3e1a88d3e5a… | 2.1.357 |
| 5c04ccab | 37b1d1ee | 37b1d1ee95c1… | 2.1.358 |
| bea6b97b | 3c8170c5 | 3c8170c5f5bb… | 2.1.358 |

Each stored `live.txt` names the same blob as its commit, with base 025837a9 (471738a2), and shows the same outcome.

**Evidence:** `$S/live/out.txt`, `runs/guard-redirect-no-space-2026-12-23/results/live.txt` at each commit

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 23** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): the counting rule behind 39, 28, 18 and 11 is not stored. A close rule gives 46, 34, 21 and 12. Name the rule, or give the counts as approximate. The conclusion stands.
- **Claim 27** (`hooks/guard-trusted-writes.py:126`): "After any other character it gets no opinion" has two stricter exceptions for `CLAUDE.md`. After `.` or `~` the hard rule denies the command, as on main.
- **Claim 35** (`runs/guard-redirect-no-space-2026-12-23/run-live.sh.txt:7`): OUT_FILE must be an absolute path, unlike in the script it says it matches.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a fact-check report in the skill's format, with every claim verdicted, its verification mode and its Scope line, numbered without letters.
- **Answered:** all nine groups of the brief, 40 claims. No claim about what the guard stops was refuted. The three loose statements are about wording, and none hides a write that gets through.
- **Out of scope:** the earlier passes' reports, the rows settled in the shared context, and the full test run in the worktree.
- **Escalate:** nothing blocking.
- **Provenance limits:** E7, E11 and part of E10 have terminal output only. I wrote nothing in the worktree and did not touch the hallucination log, since no verdict was a fabrication. The live copy of this guard refused one of my commands, which named a `.claude` path and also wrote. I then ran the same read-only count as a script by path, the route its refusal gives. No process of mine is still running.
