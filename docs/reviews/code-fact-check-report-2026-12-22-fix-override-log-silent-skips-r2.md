Commit: d1551d1f
# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips
**Commit:** d1551d1f
**Scope:** `git diff main...HEAD` of branch fix/override-log-silent-skips, its commit messages, and two submitted claims (pass 3, replicate r2)
**Checked:** 2026-12-22
**Total claims checked:** 21
**Summary:** 19 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution provenance. Every executed claim cites one of these runs. `$S` is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/p3r2`; `$S/clone` is a scratch clone of the worktree. The outputs are in the session scratchpad (this pass may write only this report), so the lines that carry a verdict are quoted below.

| Run | Command | cwd | Exit | Time (UTC) | Output |
|---|---|---|---|---|---|
| E1 | `scripts/run-tests.sh test/scripts/override-log-prefilter.bats` at d1551d1f | `$S/clone` | 0 | 2026-12-23T01:00:50Z | `$S/out/head.txt` |
| E2 | `bash $S/mut.sh $S`: older scripts under the suites of a30c6f42 and d1551d1f | `$S/clone` | 1 per failing suite, 0 for a30c6f42 on its own suite | 2026-12-23T01:02:25Z | `$S/out/<script>-at-<suite>.txt` |
| E3 | `python3 {old,new}.py --range M^1...M^2 --branch B --log log.md`, then `cmp` | the worktree | 0 for all ten, `cmp` 0 | 2026-12-23T01:00:58Z | `$S/real/` |
| E4 | `python3 $S/probe/probe.py <script> <repo> docs/reviews/override-log.md` (separator grid, odd rows, regex timing) | the worktree | 0 | 2026-12-23T01:01:38Z | `$S/probe/head.txt`, `$S/probe/{cd7435d0,a30c6f42,f1d02740}.txt` |
| E5 | `bash $S/more.sh $S <worktree>` (sizes, GATE_CODE, hook, single-log probes) | the worktree, `$S/clone`, `$S/probe/r` | per case, in the output | 2026-12-23T01:04:06Z | `$S/more.txt` |
| E6 | `bash $S/hook.sh $S` (`hooks/live-verify-gate.sh` on staged edits) | `$S/clone` | 2 or 0, quoted in Claim 7 | 2026-12-23T01:04:23Z | `$S/hook.txt` |

---

## Claim 1: commit a30c6f42: "Five of the six new bats cases fail on the old script; the CR LF case pins behaviour it already had. Output is unchanged on five merged ranges."

**Location:** commit a30c6f42
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two sentences and the note on a missing |---| line; does not re-judge the message's two sentences already settled by override-log row C2.
**Legibility-target:** for-orchestrator-synthesis

E2, cd7435d0's script under a30c6f42's suite: `not ok` 7, 8, 9, 10, 11 and `ok 12 a CR LF log prints the same rows as an LF one`. E3 is byte-identical on all five ranges. The note holds: the old code stored `header = (line, lines[i + 1] if i + 1 < len(lines) else "")` (cd7435d0 `scripts/override-log-prefilter.py`, read_rows; excerpt is one statement, whole function read) with no test of the second element.

**Evidence:** `test/scripts/override-log-prefilter.bats:177-235`, `$S/out/cd7435d0-at-a30c6f42.txt`, `$S/real/`

---

## Claim 2: commits f1d02740 and 10a7c481: what each now refuses, and "Size: 99" / "Size: 113 code lines against main"

**Location:** commits f1d02740, 10a7c481
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sizes, "any | between ## Entries and the header now refuses" and "a second date cell on a line now refuses"; does not establish 10a7c481's broader subject line, "refuse a log line that holds two rows", for a second row without a well-formed date cell (Claim 14), nor f1d02740's sentence settled by row C3.
**Legibility-target:** for-orchestrator-synthesis

E5, with the size command of `workflows/pr-prep.md` step 1a: `size f1d02740: 99`, `size 10a7c481: 113`. The refusals are `elif "|" in line:` (`scripts/override-log-prefilter.py:149`) and `if len(DATED_RE.findall(line)) > 1:` (`:155`).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/more.txt`

---

## Claim 3: commits c5fc0674, 9669ba52, 78a24e95, 2e3d53d9 and d1551d1f describe their contents

**Location:** commits c5fc0674, 9669ba52, 78a24e95, 2e3d53d9, d1551d1f
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each message says was added or changed; does not re-judge the pass 1 and 2 reports those commits carry.
**Legibility-target:** for-orchestrator-synthesis

2e3d53d9 says "four override rows": E5 prints `2e3d53d9 rows added: 4`. d1551d1f says the design doc's list still allowed a later `|---` line: the line it removed reads "a line after it that is neither blank, a dated row nor a `|---` line, exits 2". Its "a30c6f42's suite is the 12-case one" matches the plan line `1..12` in E2.

**Evidence:** `$S/more.txt`, `$S/out/cd7435d0-at-a30c6f42.txt`

---

## Claim 4: row 95: both files are listed by `host_tool_files()` and matched by `GATE_CODE`, "so the self-merge floor refuses them"; the other three host tools are not gate code

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list membership, the regex and the floor's branch on it; does not establish what `--approved` does with the same paths.
**Legibility-target:** for-orchestrator-synthesis

`host_tool_files()` echoes `"cc-exit-scan.sh"` and `"cc-gitdir.sh"` (`devcontainer-config/cc-isolated.sh:217-218`). `GATE_CODE` ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$` (`scripts/lib/dev-cycle-read.sh:1064`), and `floor` has `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`:1096`; excerpt ends inside floor(), which continues to :1108 — read). E5 ran the regex: `cc-exit-scan GATE`, `cc-gitdir GATE`, and `not gate` for cc-push, cc-verify and cc-first-open.

**Evidence:** `devcontainer-config/cc-isolated.sh:216-222`, `scripts/lib/dev-cycle-read.sh:1055-1108`, `$S/more.txt`

---

## Claim 5: row 95: section 7c sources both files from the image, so a change reaches the cycle only by a release and the host launcher by the same install

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source paths and what install.sh stages; does not establish a real install, or a session that runs a checkout's own `scripts/dev-cycle.sh`, which would source that checkout's copy.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:13` resolves `../../devcontainer-config/cc-exit-scan.sh` from its own physical path and sources it at `:20`; the scan sources `cc-gitdir.sh` (`devcontainer-config/cc-exit-scan.sh:12`). `devcontainer-config/install.sh:512` stages the pair for the image: `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`. The host copies are in the same script's `PAYLOAD` (`:121`), and the launcher runs `source "$CC_ISOLATED_DIR/cc-exit-scan.sh"` (`devcontainer-config/cc-isolated.sh:755`).

**Evidence:** `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:512`, `devcontainer-config/cc-isolated.sh:745-760`

---

## Claim 6: row 95: "They joined `GATE_CODE` with that section (merged 6977b1a4)"; source Q-487 [1]

**Location:** `docs/decisions/log.md:118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge and its first parent; does not establish which commit inside the branch added the pattern.
**Legibility-target:** for-orchestrator-synthesis

At `6977b1a4^1` the line ends `|^skills/dev-cycle/'`; at 6977b1a4 it has the `cc-(exit-scan|gitdir)` arm. `scripts/lib/git-exec-state.sh` does not exist at the first parent (paraphrased — no quote available because the claim covers absence of a file). `docs/working/questions-archive.md:16313` reads `Q-487: [1]`, on the merge of `feat/git-exec-state-answer-filter`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `docs/working/questions-archive.md:16311-16313`

---

## Claim 7: row 95: the hook "asks a commit that changes more than comments in one for a `Host-tool-tested:` trailer, which names the host run or records `no` with what will run it"

**Location:** `docs/decisions/log.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `git commit` in the hook's own worktree; does not establish commits made from another checkout, which the hook's header says it does not check (build loops commit that way).
**Legibility-target:** for-orchestrator-synthesis

E6: `cc-exit-scan [true] rc=2`, `cc-exit-scan [# c] rc=0`, and the same two results for cc-gitdir. E5: a message with `Host-tool-tested: no — y; z` passes, rc=0. The hook's own text asks for `Host-tool-tested: no — <reason>; <what will run it>`; it does not judge the value.

**Evidence:** `hooks/live-verify-gate.sh:22-28`, `hooks/live-verify-gate.sh:124`, `$S/hook.txt`, `$S/more.txt`

---

## Claim 8: FP-214 (as drafted) and FP-215

**Location:** `docs/failure-patterns.md:356-357`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text match, unique numbers, vocabulary and FP-215's symptom; does not re-run the guard's failure behind FP-214.
**Legibility-target:** for-orchestrator-synthesis

A `diff` of FP-214 against the draft at `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51` is empty, no FP number occurs twice, and main's last entry is FP-213 (paraphrased — no quote available because these are empty command results). `delimiter-handling` and `fail-closed` are in the category tables (`docs/failure-patterns.md:76`, `:88`). FP-215's symptom is what E2 shows on the old script: the last row printed is `L23 nopath | 2026-02-01 | ... | a claim`, cut at the separator, with exit 0.

**Evidence:** `docs/failure-patterns.md:76`, `docs/failure-patterns.md:88`, `docs/failure-patterns.md:356-357`, `$S/out/cd7435d0-at-a30c6f42.txt`

---

## Claim 9: the five override-log rows dated 2026-12-22

**Location:** `docs/reviews/override-log.md:1179-1183`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts each row states about the code; does not judge the overrides.
**Legibility-target:** for-orchestrator-synthesis

- C2: the old script on a row with `\f` and a tail not starting `|---` gives `l.md:6 is not a dated table row`, rc=2 (E5), so a row lost its end only before `|---`.
- C3: the old script on a row above the header gives `override-log.md:8 is a row above the table header` (E2).
- C4: `PR/ref` gives `l.md:3 may hold a row above the table header`; `| --- | --- |` gives `l.md:4 is not the |---| line under the table header`, both rc=2 (E5).
- C5: a dated row above the heading, and a pipe-free line above the table, each give rc=0 with `0 of 0 rows` (E4).
- C6: every malformed line raises in `read_rows`, so each run refuses until it is repaired, and `skills/code-review/SKILL.md:175` puts the stderr line in the `Scan:` line.

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/more.txt`, `$S/probe/head.txt`

---

## Claim 10: 2026-12-14 design doc: the refusal bullet and the FP-070 bullet as edited

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `docs/working/research-2026-12-14-override-log-prefilter.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a whole line that is not a dated row, the skipped lines above the header and the closed gap's description; does not establish "rather than dropping rows silently" for an undated or misdated row joined onto a dated line (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

Every odd row tried alone on its line (undated, empty date, `2026-1-1`, bold, slashes, no leading `|`) gives rc=2, `is not a dated table row` (E4). The old code's skip was `elif line.strip() and not line.startswith("|---"):` and its split `fh.read().splitlines()` (cd7435d0 read_rows).

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/probe/head.txt`

---

## Claim 11: 2026-12-22 research doc: "What exists", "Invariants", "Gotchas" and the design-choice table

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8-48`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log figures, the old reader's behaviour, the only-caller statement, the gotchas and each option's stated effect; does not establish that the Gotchas' list of gaps is complete (Claim 14 is one it does not name).
**Legibility-target:** for-orchestrator-synthesis

The log at cd7435d0 is 492,567 bytes and 1,099 rows, holds none of `\r \v \f \x1c \x1d \x1e` U+0085 U+2028 U+2029, and has one `|---` line after `## Entries`, line 79 (E3's preamble). Under the HEAD script a CR LF log reads, `\r\r\n` throughout refuses, and a lone-`\r` log refuses with `no '## Entries' heading` (E4). Outside `docs/` and `runs/`, only `skills/code-review/SKILL.md` tells anyone to run the script; the bats suite tests it (paraphrased — no quote available because the claim covers absence of other grep results). The header line's rule, "may hold only letters, spaces and `|`", is `HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` (`scripts/override-log-prefilter.py:48`).

**Evidence:** `scripts/override-log-prefilter.py:41-49`, `scripts/override-log-prefilter.py:130-160`, `$S/probe/head.txt`, `$S/real/log.md`

---

## Claim 12: research doc: how the old code failed, and the five-range table

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tables, the "To repeat" recipe and "At the branch tip more cases fail"; does not establish output identity on ranges not listed.
**Legibility-target:** for-orchestrator-synthesis

E2 at a30c6f42: cases 7 to 11 fail and the rest pass. The outputs match the table: `L23 nopath` with the row cut, `L25 is not that row`, and `exit 0, want 2: # override-log-prefilter: 8 of 12 rows`. At d1551d1f's suite the same script fails eight cases, 6 to 13. E3 prints 547, 391, 109, 184 and 91 of 1099, `identical` each time, with empty stderr, using the script at HEAD.

**Evidence:** `$S/out/cd7435d0-at-a30c6f42.txt`, `$S/out/cd7435d0-at-d1551d1f.txt`, `$S/real/`

---

## Claim 13: research doc: "The two records", "Verification" and "For the dev cycle"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:80-91`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the image, release, probe and trigger statements as of 2026-12-22; does not establish when Q-495's release is built.
**Legibility-target:** for-orchestrator-synthesis

`scripts/confine-tests.sh --probe`, run from the worktree at 2026-12-23T01:00:58Z, exits 3 with first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; `scripts/hermeticity-lint --root .` reports `143 test file(s) checked, no unstubbed network spawns`. Neither output was kept in a file; both are quoted here. Q-495 names the image commit 554c19a7, and 20ad388c, the pre-filter's merge, is not its ancestor; the installed scripts directory has no copy (paraphrased — no quote available because both are negative results). Today's log at HEAD still reads: `360 of 1104 rows`.

**Evidence:** `docs/working/questions.md:37-51`, `scripts/confine-tests.sh`

---

## Claim 14: script header: exit 2 on "any later non-blank line that is not one dated row"; "An unread table row below `## Entries` is never \"no rows\""

**Location:** `scripts/override-log-prefilter.py:28-30`
**Type:** Invariant / Error-handling
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a line holding a dated row plus a second row whose date cell is not `YYYY-MM-DD`; does not refute the claim for a second row with a well-formed date, or for any row alone on its line, both of which refuse in every case tried.
**Legibility-target:** for-author

The two-row test counts well-formed date cells only:

```python
# scripts/override-log-prefilter.py:152-157
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
            if len(DATED_RE.findall(line)) > 1:  # judged as one row, it would hide the second
                raise PrefilterError(f"{log_path}:{i + 1} may hold two rows; read the log in full")
            rows.append((i + 1, line))
```
(excerpt ends :157; enclosing read_rows() continues to :160 — read)

`DATED_RE` needs `\d{4}-\d\d-\d\d` between pipes (`:46`). A second row dated `2026-1-1`, `2026/02/02`, `**2026-02-02**` or `2026-02-02 (b)`, or with an empty or undated first cell, is not counted, so the line is judged as one row by the first row's PR ref. E5: first row's PR ref `other`, second row dated `2026-2-1` with PR ref `feat/x`, run with `--branch feat/x`, joined by `\f`:

```
# override-log-prefilter: 0 of 1 rows (log 199 bytes, rows below 74 bytes); range main...HEAD, ...
# no row reaches this diff by any rule
  rc=0
```

The same row with a well-formed date on its own line prints as `L6 branch`. A missing newline or a space as the joiner gives the same silent result (E4). For an in-line separator joiner this is a change from the old script, which refused: `l.md:6 is not a dated table row; read the log in full`, rc=2. For a missing newline the old script lost it too.

Reach: it takes two slips in one place (a join and a malformed first cell), and only a second row reached solely by `branch` or `nopath` is lost, since the other rules match text anywhere on the line. Today's log does not trigger it in any run made here, and 0 of its lines hold two date cells. Confidence is Medium for how much that narrow reach should weigh; the behaviour itself is reproduced.

No other shape tried lost a row below the heading unseen. The grid of 12 joiners (every `str.splitlines()` separator but `\n` and `\r\n`, plus `\r\r\n`, nothing and a space) at 6 lines, before and after, 144 logs, had one exit-0 loss, a row above the `## Entries` heading (settled row C5). A second heading, a second table, a row with leading blanks and prose after the rows all refuse; no final newline and whitespace-only lines read correctly.

**Evidence:** `scripts/override-log-prefilter.py:41`, `scripts/override-log-prefilter.py:46`, `scripts/override-log-prefilter.py:130-160`, `$S/more.txt`, `$S/probe/head.txt`, `$S/probe/cd7435d0.txt`

---

## Claim 15: script header: the rest of the exit-2 list, and "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:25-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bad arguments or range, a failed git, an empty diff, an unreadable log, no heading, no header, a `|` between them, no |---| line, and line numbers; does not cover the last list item (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

`lines = fh.read().replace("\r\n", "\n").split("\n")` with `newline=""` (`:133-134`). E4 compared a later row's `L<n>` with `sed -n` for nine in-row separators and all agreed (`sed FF 8 True` and so on). Each listed refusal gave rc=2 with nothing on stdout, by E1's `refuses` cases and E4.

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `scripts/override-log-prefilter.py:185-222`, `$S/probe/head.txt`, `$S/out/head.txt`

---

## Claim 16: "The table header and the line under it, with nothing else on either."

**Location:** `scripts/override-log-prefilter.py:47`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what `HEADER_RE` and `RULE_RE` admit; does not affect a dated row, or any text with a digit, a backtick or an in-line separator, on the header line, all of which refuse.
**Legibility-target:** for-author

`HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` (`:48`) admits any further cells made of letters and spaces, so a header line ending `| Reason || undated | other | hidden | x | y | r |` is accepted with rc=0 (E5). The text is printed as part of the header, so it is not hidden, only not counted. The research doc has the precise form: "the header line may hold only letters, spaces and `|`". `RULE_RE` admits only `|`, `-`, `:` and spaces after its `|---`.

**Evidence:** `scripts/override-log-prefilter.py:47-49`, `$S/more.txt`

---

## Claim 17: the inline comments in `read_rows`, on `DATED_RE`, and the error messages

**Location:** `scripts/override-log-prefilter.py:46`, `scripts/override-log-prefilter.py:132`, `scripts/override-log-prefilter.py:148-156`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each comment and message on the inputs that reach it; does not establish that every line holding two rows gets the "may hold two rows" message (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

"a date cell anywhere on a line": `DATED_RE` is unanchored and found a second date cell after every joiner, with blanks or a no-break space around it (E4). `newline=""` keeps a lone `\r`: that case prints its row whole (E1, case 9). Two messages say "may hold", which stays true for the false refusals of row C4, and the printed line numbers match the file's.

**Evidence:** `scripts/override-log-prefilter.py:130-160`, `$S/probe/head.txt`, `$S/out/head.txt`

---

## Claim 18: SKILL.md overview: "(through its pre-filter script, or in full when the script fails or the scope is not a git range)"

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5; does not establish that an agent follows it.
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 says to read the log "in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary" (`skills/code-review/SKILL.md:175`). "Fails" is a fair short form of the last two.

**Evidence:** `skills/code-review/SKILL.md:73-77`, `skills/code-review/SKILL.md:173-185`

---

## Claim 19: the new bats cases' names and comments; each fails on the code before its fix and passes at HEAD

**Location:** `test/scripts/override-log-prefilter.bats:165-235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the eight new cases and the one reworded message; does not establish coverage of a second row without a well-formed date (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

E1: 14 of 14 pass at HEAD. E2: cases 7 to 11 fail on cd7435d0; case 12 fails on a30c6f42; case 13 fails on 78a24e95 and f1d02740, and on cd7435d0. E4 shows cd7435d0 also loses the missing-newline form at exit 0, `('none', 6, 'after', 0, ...)`. Case 14, CR LF, passes on every version, as the research doc says. "Only the branch rule reaches the second row" holds: that row names only `elsewhere/v.sh` and PR ref `feat/x`, and in E5 a like row alone is tagged `branch` only.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-235`, `$S/out/`, `$S/probe/cd7435d0.txt`

---

## Submitted Claims

## Claim 20: "in-line separators on or above the table header make the script exit 2"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:130-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a table row joined by an in-line separator to the header line or to a line between `## Entries` and it, for all nine non-newline separators; does not establish a refusal for a separator in pipe-free text there, or for text above the heading, both of which are skipped (row C5).
**Legibility-target:** for-orchestrator-synthesis

E4's grid has no exit-0 loss at those lines at HEAD, where a30c6f42's script has nine for the header line. The branch is `elif "|" in line:  # a row, whatever stands before it on the line` (`scripts/override-log-prefilter.py:149`).

**Evidence:** `scripts/override-log-prefilter.py:142-150`, `$S/probe/head.txt`, `$S/probe/a30c6f42.txt`

---

## Claim 21: "HEADER_RE and RULE_RE fail in linear time on a near-miss line"

**Submitted by:** performance-reviewer
**Location:** `scripts/override-log-prefilter.py:48-49`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers near-miss lines up to 1,000,000 characters, and `DATED_RE` on pipe runs, date runs and blank runs; does not cover the older patterns (`PATH_RE`, `NAME_RES`).
**Legibility-target:** for-orchestrator-synthesis

Each is a literal prefix and one character class with `*`, so `fullmatch` backs off once. E4, near-miss lines of 100k, 200k, 400k and 1M characters: HEADER 0.90, 2.27, 4.26, 16.00 ms; RULE 1.00, 2.14, 3.67, 12.24 ms. `DATED_RE` is linear on the shapes tried too (36.77 ms on 1M pipes; 0.04 to 0.25 ms on 2k to 16k blanks) and takes 1.26 ms on today's whole log.

**Evidence:** `scripts/override-log-prefilter.py:46-49`, `$S/probe/head.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`scripts/override-log-prefilter.py:28-30`): a dated row joined on one line to a row whose date cell is malformed or missing is judged as one row, and the second can go unprinted with exit 0 and "no row reaches this diff". Either the check refuses such a line too, or the header limits its claim to a second row with a `YYYY-MM-DD` cell.

### Stale
- None.

### Mostly Accurate
- **Claim 16** (`scripts/override-log-prefilter.py:47`): "with nothing else on either" should say the header line may hold only letters, spaces and `|`.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's report format saved to the output path your prompt names."
- **Answered:** yes
- **Out of scope:** the messages of a30c6f42 and f1d02740 settled by rows C2 and C3, and rows C4 to C6, whose facts were checked but not re-raised.
- **Escalate:** whether Claim 14's narrow case (two slips on one line) needs a fix before the owner sees the branch, or a settled override row.
