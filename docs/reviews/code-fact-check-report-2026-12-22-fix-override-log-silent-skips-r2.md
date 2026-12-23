Commit: 78a24e95

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips
**Commit:** 78a24e95
**Scope:** branch diff `main...HEAD` (fix/override-log-silent-skips), its commit messages, and docs that describe the changed code; replicate r2
**Checked:** 2026-12-22 (executions 2026-12-23 UTC)
**Total claims checked:** 32
**Summary:** 29 verified, 2 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

Captured output is in the scratch directory, because this pass may write only this file in the worktree. `S` below is `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r2`, `W` the worktree. The runs, each cited by its label in the claims it supports:

| Run | Exact command | Working directory | Exit | Time (UTC) | Captured output |
|---|---|---|---|---|---|
| E1 merges | `bash S/run.sh`, first block: each script version (cd7435d0, a30c6f42, 78a24e95) with `--range M^1...M^2 --branch B --log S/cmp/log.md`, then `cmp` | W | 0 each | 2026-12-23T00:46:12Z | `S/merges.log` |
| E2 bats, old script | `timeout 300 scripts/run-tests.sh test/scripts/override-log-prefilter.bats` | `S/c-cd7435d0` (clone at 78a24e95, cd7435d0's script) | 1 | 2026-12-23T00:46:33Z | `S/bats-cd7435d0.log` |
| E3 bats, first fix | same | `S/c-a30c6f42` (a30c6f42's script) | 1 | 2026-12-23T00:46:50Z | `S/bats-a30c6f42.log` |
| E4 bats, HEAD | same | `S/c-78a24e95` | 0 | 2026-12-23T00:47:08Z | `S/bats-78a24e95.log` |
| E5 odd logs | `timeout 100 python3 fuzz.py` | `S/fz` | 0 | 2026-12-23T00:47:22Z | `S/fz/fuzz.log` |
| E6 mixed probes | `bash S/run2.sh` (a30c6f42's suite on the old script; hook suite; GATE_CODE regex; sizes; ancestry; four script versions on ten small logs) | S | 0 | 2026-12-23T00:48:27Z | `S/run2.log`, `S/lvg.log` |
| E7 confinement | `timeout 60 scripts/confine-tests.sh --probe` | W | 3 | 2026-12-23, between 00:43Z and 00:46Z | `S/probe.log` |

---

## Claim 1: "both host tools (row 71) and the merge gate's own code ... `host_tool_files()` lists both ... `GATE_CODE` matches both, so the self-merge floor refuses them ... The other three host tools are not gate code"

**Location:** `docs/decisions/log.md:118`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers list membership, the regex result for all five tools and the floor branch that uses it; does not establish that no other route, such as a hand merge, lands a change to them.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-isolated.sh:217-221` echoes `"cc-exit-scan.sh"`, `"cc-gitdir.sh"`, `"cc-push.sh"`, `"cc-verify.sh"`, `"cc-first-open.sh"`. `scripts/lib/dev-cycle-read.sh:1064` ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`, and `floor()` has `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (`:1096`), the branch that returns 0, a refusal. In run E6 the sourced regex matched exit-scan and gitdir, and none of push, verify and first-open.

**Evidence:** `devcontainer-config/cc-isolated.sh:216-222`, `scripts/lib/dev-cycle-read.sh:1064-1108`, `S/run2.log` (E6)

---

## Claim 2: "`hooks/live-verify-gate.sh` asks a commit that changes more than comments in one for a `Host-tool-tested:` trailer, which names the host run or records `no` with what will run it"

**Location:** `docs/decisions/log.md:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers commits the hook sees; does not establish enforcement for commits made from another worktree or in the other forms the hook's own header lists as unchecked, nor that a host test really ran.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh:124` names all five tools, and the need is added by `if [ -n "$host_touched" ] && ! comment_only_diff "$host_touched"; then need+=("Host-tool-tested"); fi`. The refusal text offers `Host-tool-tested: no — <reason>; <what will run it>`. The hook's suite (E6: `timeout 250 scripts/run-tests.sh test/hooks/live-verify-gate.bats` in `S/c-78a24e95`, exit 0) passed 45 cases, among them the trailer, the comment-only escape and the exact host list.

**Evidence:** `hooks/live-verify-gate.sh:124`, `S/lvg.log` (E6)

---

## Claim 3: "section 7c (`scripts/lib/git-exec-state.sh`) sources both files from the image, so a change reaches the cycle only when a release installs it, and reaches the host launcher by the same install"

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the source chain and install.sh's two copies; does not cover a digest run by hand from a checkout, which reads that checkout's copies.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:20` runs `source "$GES_SCAN"`, a path built from the running script's own directory (`:13`). `devcontainer-config/cc-exit-scan.sh:12` then sources `cc-gitdir.sh`, so the second file is reached through the first. `devcontainer-config/install.sh:512` extracts `devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` into the image's stage, and `PAYLOAD=(...)` at `:121` lists both for the host.

**Evidence:** `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/cc-exit-scan.sh:12`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:510-512`

---

## Claim 4: "They joined `GATE_CODE` with that section (merged 6977b1a4) ... Log 71; Q-487 [1]"

**Location:** `docs/decisions/log.md:118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merge, the first-parent comparison, the owner's answer and the row number being unique; does not cover the judgment that row 71 reads as if a host test were the whole cost.
**Legibility-target:** for-orchestrator-synthesis

At `6977b1a4^1` the pattern in `scripts/lib/dev-cycle-read.sh:1063` ends `|^skills/dev-cycle/'`; at 6977b1a4 it adds `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`. One commit, a51fee8b3, brought in both the pattern and git-exec-state.sh (E6). `docs/working/questions-archive.md:16313` reads `Q-487: [1]`. No log row number is duplicated and main has no row 95 (paraphrased — no quote available because the claim covers absence of matching grep results).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `docs/working/questions-archive.md:16311-16313`, `docs/decisions/log.md:94`, `S/run2.log` (E6)

---

## Claim 5: "FP-214 ... guard-hook-stat-of-the-taint-marker-raised-permissionerror ... cause:fail-open fix:fail-closed"

**Location:** `docs/failure-patterns.md:356`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers identity with the draft, the number, the vocabulary and the ref; does not re-verify the guard defect itself, which an earlier unit established.
**Legibility-target:** for-orchestrator-synthesis

The entry is the text drafted at `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51` ("so the entry is drafted here for the cycle to append rather than written"). FP numbers have no duplicates, and main holds neither 214 nor 215 (paraphrased — no quote available because the claim covers absence of matching grep results). The vocabulary tables hold `fail-open` ("an error path, empty input or missing value was treated as success") and `fail-closed`.

**Evidence:** `docs/failure-patterns.md:356`, `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51`

---

## Claim 6: "FP-215 ... python-splitlines-cut-a-log-row-at-an-in-row-U+2028-form-feed-or-lone-carriage-return-and-a-skip-meant-for-the-table-separator-line-matched-anywhere-so-the-rest-went-unread-with-exit-0 cause:delimiter-handling fix:fail-closed"

**Location:** `docs/failure-patterns.md:357`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two mechanisms combined, below the table header; does not say that a cut tail which does not start `|---` made the old script refuse, or that it refused a `|---` line above the header.
**Legibility-target:** for-orchestrator-synthesis

At cd7435d0 `read_rows` had `lines = fh.read().splitlines()` and `elif line.strip() and not line.startswith("|---"):`. In E6 the old script given a row with the tail `\f|--- SECRET |` returned only `| 2026-01-01 | x`. (Text mode turned a lone `\r` into a newline before `splitlines()` ran; `splitlines()` cuts there too.) `docs/failure-patterns.md:76` defines `delimiter-handling` as "a delimiter collided, was discarded downstream, or carried two meanings".

**Evidence:** `docs/failure-patterns.md:76`, `docs/failure-patterns.md:357`, `S/fz/old.py`, `S/run2.log` (E6)

---

## Claim 7: "Commit a30c6f42's message says any other non-blank line that is not a dated row refuses (true only below the table header ...) and that a row with an in-row separator lost its end (true only when the tail started `|---`) (fact-check pass 1 claim 26a; rubric C2)"

**Location:** `docs/reviews/override-log.md:1179`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both corrections and both references; does not re-raise the commit message itself, which this row accepts.
**Legibility-target:** for-orchestrator-synthesis

In E6, a30c6f42's script passed over a pipeless line above the header in silence. The old script given a row with the tail `\f tail SECRET |` printed `q.md:5 is not a dated table row; read the log in full`, and lost the end only for the `|---` tail. The pass 1 report has "## Claim 26a" at `:509`, and the pass 1 rubric's C2 is this finding, "Won't-Fix: override-log row 2026-12-22".

**Evidence:** `docs/reviews/override-log.md:1179`, `docs/reviews/code-fact-check-report-2026-12-22-fix-override-log-silent-skips.md:509-519`, `S/run2.log` (E6)

---

## Claim 8: "Known gap (final pass 2026-12-15, rubric A1): any line after the header that starts `|---` is skipped as a separator, and the log is split with `splitlines()`, so such a line ... is not read while the run exits 0"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the present-tense gap statements at :65 and :97 of the design doc that the script's header cites; the dated history at :118 and :128 ("Until that unit lands") records its day and is not verdicted.
**Legibility-target:** for-author

This branch closed the gap and did not touch the doc. The script now has `lines = fh.read().replace("\r\n", "\n").split("\n")` (`scripts/override-log-prefilter.py:133`) and refuses any later `|---` line (E4, case 11). But `:65` still says such a line "is skipped as a separator", and `:97` still says "(except a line starting `|---` after the header: the known gap above, rubric A1 of 2026-12-15)". The script's header sends readers there: "Design, measurements, recall check: docs/working/research-2026-12-14-override-log-prefilter.md." (`:5-6`).

Precise version: the 2026-12-22 unit closed the gap; any `|---` line other than the one under the header refuses.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`, `docs/working/research-2026-12-14-override-log-prefilter.md:97`, `scripts/override-log-prefilter.py:129-157`, `S/bats-78a24e95.log` (E4)

---

## Claim 9: "The old one read the file in text mode (which turns a lone `\r` into a newline), split it with `str.splitlines()` (which also splits at `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028 and U+2029), and skipped every line starting `|---`, wherever it stood"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines after the table header, the subject of the sentence before it ("takes each later line as a row"); does not hold above the header, where the old script refused a `|---` line.
**Legibility-target:** for-orchestrator-synthesis

At cd7435d0: `with open(log_path, encoding="utf-8") as fh:`, `lines = fh.read().splitlines()`, and, after the header, `elif line.strip() and not line.startswith("|---"):`. In E6 a `|---` line above the header gave `q.md:2 is a row above the table header`.

**Evidence:** `S/fz/old.py`, `S/run2.log` (E6)

---

## Claim 10: "Its only caller is Step 3.5 of `skills/code-review/SKILL.md`, which reads the log in full when the script exits non-zero"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers tracked files outside docs/ and runs/; does not cover hand runs by review loops.
**Legibility-target:** for-orchestrator-synthesis

`git grep` for the script's name outside docs/ and runs/ finds the script, its bats suite and `skills/code-review/SKILL.md:175` only (paraphrased — no quote available because the claim covers absence of other matches). That line says: "Read `docs/reviews/override-log.md` in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero".

**Evidence:** `skills/code-review/SKILL.md:175`

---

## Claim 11: "`diff_facts` in the same script already splits the diff on `\n` only (rubric row R6 of the same rubric)"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the split and the rubric row; does not re-test the diff side.
**Legibility-target:** for-orchestrator-synthesis

`scripts/override-log-prefilter.py:86` is `for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line`, and R6 of the 2026-12-15 rubric begins "The diff was split with `str.splitlines()` in text mode".

**Evidence:** `scripts/override-log-prefilter.py:86`, `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22`

---

## Claim 12: "The real log [observed, 2026-12-22]: 492,567 bytes, 1,099 rows, no `\r` and none of the other separators, one `|---` line after `## Entries`, directly under the table header"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at cd7435d0 (main); the branch's own log has one more row (1,100 rows, 493,075 bytes).
**Legibility-target:** for-orchestrator-synthesis

E1's summary line reads `547 of 1099 rows (log 492567 bytes`. A separate count of the same blob gave 0 `\r`, none of the other separators, `## Entries` on line 69, and `|---` lines on 27 (the format table above the heading) and 79 (paraphrased — no quote available because the count was printed to the terminal, not to a file; E1's exit-0 summary confirms the two totals).

**Evidence:** `docs/reviews/override-log.md:69-79`, `S/merges.log` (E1)

---

## Claim 13: "Every refusal exits 2 with nothing on stdout and a stderr line starting `override-log-prefilter: `"; "The script never writes the log (the golden case)"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:16`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal paths in `main()`; does not cover a crash (exit 1), which the caller treats the same way.
**Legibility-target:** for-orchestrator-synthesis

The two exits are `print("override-log-prefilter: bad arguments; read the log in full", file=sys.stderr)` (`scripts/override-log-prefilter.py:193`) and `print(f"override-log-prefilter: {exc}", file=sys.stderr)` (`:218`), each followed by `return 2` before any stdout write. For bad arguments argparse prints its usage first, so the line is there but is not the first. The suite's refusal and golden cases pass (E4).

**Evidence:** `scripts/override-log-prefilter.py:182-231`, `S/bats-78a24e95.log` (E4)

---

## Claim 14: "a header separator line that also holds `\f| 2026-…` was split into two lines before and its row read ... The same gap stood above the table and on the header line (review pass 1, R1): any `|` between `## Entries` and the header now refuses, and the header line may hold only letters, spaces and `|`"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all twelve line ends tried on those lines; does not establish that pipeless text between the heading and the header is reported (it is passed over at exit 0).
**Legibility-target:** for-orchestrator-synthesis

In E6 the old script returned the row behind `\f` on the line under the header as a row. a30c6f42 exited 0 without counting the row when it stood above the header or on the header line, and HEAD refuses both with `q.md:2 may hold a row above the table header`. The code is `elif "|" in line:` (`scripts/override-log-prefilter.py:148`) and `HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` (`:47`).

**Evidence:** `scripts/override-log-prefilter.py:47-48`, `scripts/override-log-prefilter.py:141-149`, `S/run2.log` (E6), `S/fz/fuzz.log` (E5)

---

## Claim 15: "`"…\r\n"` cannot be told from a row ending in a lone `\r`. Nothing but that `\r` is lost"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows; does not cover `\r\r\n` on the `## Entries` line, where the extra `\r` makes the script refuse.
**Legibility-target:** for-orchestrator-synthesis

`.replace("\r\n", "\n")` (`scripts/override-log-prefilter.py:133`) removes exactly that pair. For every accepted log, E5 asserted that each row equals the file's line of that number apart from trailing `\r`; the assertion never failed. A log whose lines all end `\r\r\n` refuses with "no '## Entries' heading".

**Evidence:** `scripts/override-log-prefilter.py:133`, `S/fz/fuzz.log` (E5)

---

## Claim 16: Options table: "A ... What the old script did, through text mode"; "B ... contradicts criterion 3's lone `\r` row"; "C ... a CR LF log refuses with "no '## Entries' heading""; "D ... a mixed log loses no text under A"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:38-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each option does; does not judge the choice among them.
**Legibility-target:** for-orchestrator-synthesis

In E6 the script with the replace removed (option C) gave `no '## Entries' heading in q.md` on a CR LF log. Under A, uniform CR LF and mixed logs returned every row, the same as the old script. The brief's criterion 3 asks for a case on "one holding a lone carriage return", which this unit prints whole and option B would refuse.

**Evidence:** `docs/working/briefs/2026-12-22-override-log-silent-skips.md`, `S/run2.log` (E6)

---

## Claim 17: "A header with no `|---|` line under it: refuse. The old script printed whatever line stood there as the separator, unlabelled"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line after the header, a missing one at end of file included; does not say that the old script also kept that line as a row, so it was not lost.
**Legibility-target:** for-orchestrator-synthesis

In E6 the old script returned `(('| Date | PR ref |', '| 2026-01-01 | `a` |'), [(3, ...)])`, and HEAD `q.md:3 is not the |---| line under the table header`, from `if not RULE_RE.fullmatch(header[1]):` (`scripts/override-log-prefilter.py:145`).

**Evidence:** `scripts/override-log-prefilter.py:142-147`, `S/run2.log` (E6)

---

## Claim 18: "Cases 7 to 11 failed and the rest passed ... To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone of this branch"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the recorded result and the repeat recipe; the per-case details in the table (cut row tagged `nopath`, `L25` for line 24, `8 of 12 rows` at exit 0) all reproduce.
**Legibility-target:** for-author

True of the suite as it stood at a30c6f42 (12 cases): with the old script, 7 to 11 fail and the rest pass (E6). The recipe says "this branch", and at HEAD (13 cases) it gives failures in 6 to 12 (E2). Pass 1 reworded a message that case 6 pins and added case 12. Both extra failures are wording only, because the old script refused there too: `d.md:2 is a row above the table header`, where the case wants `"d.md:2 may hold a row above the table header"` (`test/scripts/override-log-prefilter.bats:160`). The section also does not mention that case 12's defect is a30c6f42's, on which it fails with `exit 0, want 2` (E3).

Precise version: name a30c6f42 as the commit to clone at, or say that at HEAD cases 6 and 12 also fail, on the message text.

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`, `test/scripts/override-log-prefilter.bats:160`, `S/bats-cd7435d0.log` (E2), `S/bats-a30c6f42.log` (E3), `S/run2.log` (E6)

---

## Claim 19: "identical on all five, every exit 0, stderr empty" (547, 391, 109, 184 and 91 of 1099 rows); "The real log does not make the new script refuse"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five ranges on cd7435d0's log for the scripts at cd7435d0, a30c6f42 and 78a24e95; does not establish identity on logs with odd separators, where the outputs differ by design.
**Legibility-target:** for-orchestrator-synthesis

E1 printed 547, 391, 109, 184 and 91 `of 1099 rows` for the five merges, exit 0 and `err 0` for each version, and `cmp` found no difference. HEAD's script on HEAD's own log also succeeds: `356 of 1100 rows`.

**Evidence:** `S/merges.log` (E1)

---

## Claim 20: "`scripts/confine-tests.sh --probe` exits 3; first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container today; says nothing about another host.
**Legibility-target:** for-orchestrator-synthesis

E7 exited 3, and the first line of its output is exactly `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `S/probe.log` (E7)

---

## Claim 21: "For the dev cycle": the two Roadmap Now items; the A1 row "has met its revisit trigger"; "The installed skill runs the image's copy"; "Today's image predates the pre-filter altogether"; the pending release (Q-495) "carries the old copy"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:89-91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the records and the image today; does not predict which commit the owner's install will be built from.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:53-54` holds both items by those names. The A1 row says "revisit when that unit is dispatched" (`docs/reviews/override-log.md:1161`). The installed scripts directory has no copy of the script (paraphrased — no quote available because the claim covers absence of a file). Q-495 gives the image as `554c19a732bc...` and main as `9354af784fae...`; E6 found the pre-filter's merge 20ad388c outside the first ("image predates prefilter") and inside the second.

**Evidence:** `docs/roadmap.md:53-54`, `docs/reviews/override-log.md:1161`, `docs/working/questions.md:38-60`, `S/run2.log` (E6)

---

## Claim 22: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, no `## Entries` heading or no `| Date |` header below it, a `|` between the two, no |---| line right under the header, any later non-blank line that is not a dated row)"

**Location:** `scripts/override-log-prefilter.py:25-29`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed cause; "blank" includes a line of only whitespace or separator characters, and a header with a digit in a cell is refused under the "`|` between" cause.
**Legibility-target:** for-orchestrator-synthesis

The log causes are `if "## Entries" not in lines:` (`:136`), `if not RULE_RE.fullmatch(header[1]):` (`:145`), `elif "|" in line:` (`:148`), `if not ROW_RE.match(line):` (`:151`) and `if header is None:` (`:155`), each followed by a raise. In E5 a second heading, a second table, trailing prose and an indented row below the table all refused; the suite's refusal cases cover the rest (E4).

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `scripts/override-log-prefilter.py:182-219`, `S/fz/fuzz.log` (E5), `S/bats-78a24e95.log` (E4)

---

## Claim 23: "Unread entries are never "no rows" (FP-070, FP-120)"

**Location:** `scripts/override-log-prefilter.py:29-30`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows from the `## Entries` heading on, whatever separator stands in or beside them; does not cover a dated row above that heading, or text without a `|` between the heading and the table header, both passed over at exit 0.
**Legibility-target:** for-orchestrator-synthesis

E5 built 3,360 logs: seven payloads, before and after each of ten lines, joined by each of twelve line ends (LF, CR LF, CR, CR CR LF, \v, \f, \x1c, \x1d, \x1e, U+0085, U+2028, U+2029), with and without a final newline. No payload holding a `|` went unread at exit 0 from the heading on. Every unread case was above the heading, or was pipeless text above the table header, which falls past `elif "|" in line:` (`scripts/override-log-prefilter.py:148`). Neither is an entry in the log's format, and the header's own list says "a `|` between the two". The old script passed over both kinds as well, in the plain-newline probes run on it.

**Evidence:** `scripts/override-log-prefilter.py:136-157`, `docs/failure-patterns.md:212`, `docs/failure-patterns.md:262`, `S/fz/fuzz.log` (E5)

---

## Claim 24: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts"

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row the script accepts; does not cover line numbers earlier reviews took from the old script.
**Legibility-target:** for-orchestrator-synthesis

`.replace("\r\n", "\n").split("\n")` (`scripts/override-log-prefilter.py:133`) removes no newline, so list index plus one is the file's line number. E5 compared every printed number with the file's newline-delimited line and found no mismatch, and bats case 10 compares with `sed -n` itself (E4).

**Evidence:** `scripts/override-log-prefilter.py:133`, `test/scripts/override-log-prefilter.bats:181-189`, `S/fz/fuzz.log` (E5), `S/bats-78a24e95.log` (E4)

---

## Claim 25: "The table header and the line under it, with nothing else on either"

**Location:** `scripts/override-log-prefilter.py:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers any character outside letters, spaces and `|` on the header and outside `|`, `-`, `:` and space on the line under it; does not establish that the cells are the log's real column names (`| Date | SECRET words |` is accepted, and printed).
**Legibility-target:** for-orchestrator-synthesis

`HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` and `RULE_RE = re.compile(r"\|---[-|: ]*")` (`:47-48`) are both used with `fullmatch` (`:142`, `:145`). A dated row needs digits, so none can stand on either line, and both lines are printed verbatim.

**Evidence:** `scripts/override-log-prefilter.py:47-48`, `scripts/override-log-prefilter.py:142-147`, `S/fz/fuzz.log` (E5)

---

## Claim 26: "newline="" keeps a lone \r; not splitlines(), as in diff_facts()"; "a row, whatever stands before it on the line"; and the messages "may hold a row above the table header" and "is not the |---| line under the table header"

**Location:** `scripts/override-log-prefilter.py:131-149`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two comments and two messages; the first message also fires for a row on the header line itself and for an unusual header, which "may" allows for.
**Legibility-target:** for-orchestrator-synthesis

`with open(log_path, encoding="utf-8", newline="") as fh:` (`:132`) left a lone `\r` in place in the row bats case 9 prints whole, and the refusal cases pin the line number each message names (E4). When the header is the last line, the second message names the line after the end of the file (E5: `/fz.md:3` for a two-line log).

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `S/bats-78a24e95.log` (E4), `S/fz/fuzz.log` (E5)

---

## Claim 27: "(through its pre-filter script, or in full when the script fails or the scope is not a git range)"

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5, where "fails" stands for three cases (non-zero exit, no summary line, no installed copy); does not establish that a reviewing agent follows it.
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 reads in full "when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary", and adds "a missing installed copy fails the same way" (`skills/code-review/SKILL.md:175`).

**Evidence:** `skills/code-review/SKILL.md:73-74`, `skills/code-review/SKILL.md:175`

---

## Claim 28: "A separator other than a newline does not end a row: the row prints whole, its tail included, though the tail starts like the header's |--- line" and the seven new cases' titles

**Location:** `test/scripts/override-log-prefilter.bats:165-224`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all seven new cases, passing at HEAD and failing before their fix, except the CR LF case, which pins kept behaviour; the suite itself tries only \f, a lone \r and U+2028 (E5 tried the rest).
**Legibility-target:** for-orchestrator-synthesis

HEAD passes 13 of 13 (E4). With cd7435d0's script, cases 7 to 11 fail on behaviour (E2). With a30c6f42's, case 12, "refuses: a row behind an in-line separator above the header or on the header line", fails with `exit 0, want 2: # override-log-prefilter: 8 of 12 rows` (E3). Case 13 (CR LF) passes on all three.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-224`, `S/bats-cd7435d0.log` (E2), `S/bats-a30c6f42.log` (E3), `S/bats-78a24e95.log` (E4)

---

## Claim 29: a30c6f42: "Five of the six new bats cases fail on the old script; the CR LF case pins behaviour it already had. Output is unchanged on five merged ranges"; "the old script printed the first row in its place"

**Location:** commit a30c6f42
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these sentences; the message's two overbroad sentences already have an accepted override-log row and are not verdicted again.
**Legibility-target:** for-orchestrator-synthesis

With that commit's own suite the old script fails cases 7 to 11 and passes `ok 12 a CR LF log prints the same rows as an LF one` (E6). a30c6f42's output is byte-identical to the old script's on all five ranges (E1), and the no-rule probe shows the first row in the separator's place (E6).

**Evidence:** `S/run2.log` (E6), `S/merges.log` (E1)

---

## Claim 30: 9669ba52, c5fc0674 and 78a24e95: "name the pre-filter fallback in the overview (rubric A2)"; "FP-214 is the entry the guard-taint unit drafted; FP-215 is this unit's own fix"; "row 95 says a Host-tool-tested: trailer may record "no", which is narrower than the brief's "a host test""; "pass 1 rubric and fact-check; one red, fixed"

**Location:** commits 9669ba52, c5fc0674, 78a24e95
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the messages say each commit holds; does not re-verdict the pass 1 report's own claims.
**Legibility-target:** for-orchestrator-synthesis

The brief's criterion 6 says "a change to either needs a gate merge entry, a release and a host test"; row 95 says the trailer "names the host run or records `no` with what will run it" (`docs/decisions/log.md:118`). The pass 1 rubric has one red row, R1, with status "Fixed: f1d02740".

**Evidence:** `docs/decisions/log.md:118`, `docs/working/briefs/2026-12-22-override-log-silent-skips.md`, `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md`

---

## Claim 31: f1d02740: "splitting on newline only let a row behind a form feed, a lone carriage return or U+2028 on a line above the table header go unread with exit 0; the old splitlines() read it"

**Location:** commit f1d02740
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how the old script treated such a row; the first half (unread at exit 0 on a30c6f42) and the fix the message describes are right.
**Legibility-target:** for-author

The old script saw the row but did not read it as one. It refused with exit 2: `q.md:3 is a row above the table header` (E6; the same in E2, case 12). Only a row on the header line itself was read as a row. The point of the sentence, that the gap was new with a30c6f42, holds.

Precise version: "the old splitlines() saw it and refused", as the pass 1 rubric's R1 puts it: "the old script refused it".

**Evidence:** commit f1d02740, `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md`, `S/run2.log` (E6), `S/bats-cd7435d0.log` (E2)

---

## Claim 32: f1d02740: "Any | between ## Entries and the header now refuses, and the header line may hold nothing but its cells"; "Size: 99 code lines against main"

**Location:** commit f1d02740
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and the count over scripts/, skills/ and test/; docs are not counted.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat` against main gives 22+11 (script), 2+1 (SKILL.md) and 62+1 (bats), which is 99 (E6). The refusals are those of Claims 14 and 22.

**Evidence:** `scripts/override-log-prefilter.py:141-149`, `S/run2.log` (E6), `S/fz/fuzz.log` (E5)

---

## Claims Requiring Attention

### Incorrect
- None

### Stale
- **Claim 8** (`docs/working/research-2026-12-14-override-log-prefilter.md:65`, also `:97`): the design doc the script's header cites still states the log-side gap as open; this branch closed it.

### Mostly Accurate
- **Claim 18** (`docs/working/research-2026-12-22-override-log-silent-skips.md:52-62`): the repeat recipe on "this branch" now fails cases 6 to 12, not 7 to 11; name a30c6f42, or say 6 and 12 also fail on wording.
- **Claim 31** (commit f1d02740): the old script refused a row above the header, it did not read it; the message cannot be edited without moving the branch.

### Unverifiable
- None

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's report format saved to the output path your prompt names."
- **Answered:** yes
- **Out of scope:** row matching and output size; the accepted claims about a30c6f42's message; the loop's own pass 1 records beyond what other claims cite.
- **Escalate:** nothing. No log was found in which a table row from `## Entries` on goes unread with exit 0.
