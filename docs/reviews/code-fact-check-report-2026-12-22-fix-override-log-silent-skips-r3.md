Commit: 78a24e95

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-override-log-silent-skips (branch `fix/override-log-silent-skips`)
**Commit:** 78a24e95
**Scope:** `git diff main...HEAD` (main at 77a1b7a9, merge base cd7435d0) and the five commit messages; the loop's own rubric and pass-1 report are context only
**Checked:** 2026-12-22
**Total claims checked:** 27
**Summary:** 24 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

`docs/reviews/hallucination-patterns.md` was read first; no claim matches a logged pattern.

**Execution provenance.** All output is under `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-override-log-silent-skips/r3/` (`$S` below; not in the repo, because this pass may write only its report). "old" is the script at cd7435d0, "mid" at a30c6f42, "new" at HEAD.

| ID | Command | Working directory | Exit | Time (-08:00) | Output |
|---|---|---|---|---|---|
| E1 | `python3 fuzz.py`: calls `read_rows` of old, mid and new on 4,056 generated logs each (13 separators, 13 lines, before/after the line, 6 tails, with/without final newline) and on 21 hand-made logs | `$S` | 0 | 2026-12-22 16:47:20 | `fuzz.log` |
| E2 | `scripts/run-tests.sh test/scripts/override-log-prefilter.bats`, script HEAD, tests HEAD | `$S/clone` | 0 | 16:44:52 | `bats-sHEAD-tHEAD.log` |
| E3 | same, script cd7435d0, tests HEAD | `$S/clone` | 1 | 16:45:02 | `bats-scd7435d0-tHEAD.log` |
| E4 | same, script a30c6f42, tests HEAD | `$S/clone` | 1 | 16:45:10 | `bats-sa30c6f42-tHEAD.log` |
| E5 | same, script cd7435d0, tests a30c6f42 | `$S/clone` | 1 | 16:45:26 | `bats-scd7435d0-ta30c6f42.log` |
| E6 | `python3 $S/{old,mid,new}.py --range M^1...M^2 --branch B --log $S/reallog.md` for the five merges, then `cmp`; log figures by `python3` | worktree | 0 for all 15 runs | 16:43:40 | `real.log`, `mid.log`, `*.out` |
| E7 | `bash cli.sh`: the CLI on four odd logs | worktree | 0, 0 (new); 2, 0 (old) | 16:47:26 | `cli.log` |
| E8 | `bash floor.sh`: `floor` from `scripts/lib/dev-cycle-read.sh` on the host tools; `GATE_CODE` match alone in `gatecode.log` | worktree | 0 for the two files; the other three need state only the caller sets, so they rest on the regex | 16:48:02 | `floor.log`, `gatecode.log` |
| E9 | `scripts/run-tests.sh test/hooks/live-verify-gate.bats` | `$S/clone` | 0 | 16:48:14 | `gate.log` |
| E10 | `scripts/confine-tests.sh --probe` | worktree | 3 | about 16:45 | `probe.log` |

---

## Claim 1: "`host_tool_files()` in `devcontainer-config/cc-isolated.sh` lists both, and `hooks/live-verify-gate.sh` asks a commit that changes more than comments in one for a `Host-tool-tested:` trailer, which names the host run or records `no` with what will run it."

**Location:** `docs/decisions/log.md:118`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list, the trailer, its `no` form and the comment-only exemption for commits the hook sees; does not establish that every commit is seen (the hook's header lists checkouts and spellings it misses).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-isolated.sh:216-218`: `host_tool_files() {`, `echo "cc-exit-scan.sh"`, `echo "cc-gitdir.sh"` (excerpt ends :218; enclosing host_tool_files() continues to :222 — read). The hook: `if [ -n "$host_touched" ] && ! comment_only_diff "$host_touched"; then need+=("Host-tool-tested"); fi`, and its refusal text offers `Host-tool-tested: no — <reason>; <what will run it>` (both in `hooks/live-verify-gate.sh`). E9: cases 22 to 27 pass, among them "a host-tool commit needs Host-tool-tested".

**Evidence:** `devcontainer-config/cc-isolated.sh:216-222`, `hooks/live-verify-gate.sh:124`, `$S/gate.log` (E9)

---

## Claim 2: "Gate code: `GATE_CODE` in `scripts/lib/dev-cycle-read.sh` matches both, so the self-merge floor refuses them. ... The other three host tools (`cc-push.sh`, `cc-verify.sh`, `cc-first-open.sh`) are not gate code."

**Location:** `docs/decisions/log.md:118`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex on all five files and `floor`'s refusal of the two; does not establish that `floor` lets the other three through (another of its rules could apply).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1064` ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'`, and `:1096` reads `elif [[ "$lp" =~ $GATE_CODE ]]; then FLOOR_WHY=gate` (excerpt ends :1096; enclosing floor() continues to :1108 — read). E8: `floor` returned 0 (refuse) with `why=gate` for both; the regex matches neither of the other three.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `scripts/lib/dev-cycle-read.sh:1091-1108`, `$S/floor.log`, `$S/gatecode.log` (E8)

---

## Claim 3: "The dev-cycle digest's section 7c (`scripts/lib/git-exec-state.sh`) sources both files from the image, so a change reaches the cycle only when a release installs it, and reaches the host launcher by the same install."

**Location:** `docs/decisions/log.md:118`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed cycle and the installed launcher; does not establish behavior when `scripts/dev-cycle.sh` is run by hand from a checkout, where it sources that checkout's copies.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/git-exec-state.sh:20` `source "$GES_SCAN" && declare -F git_exec_snapshot ...`, with `GES_SCAN` set beside the running `scripts/` (`:13`); the scan sources the helper: `devcontainer-config/cc-exit-scan.sh:12` `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"`. `devcontainer-config/install.sh:512` stages both for the image: `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh`; `:121` lists both in the host `PAYLOAD`.

**Evidence:** `scripts/lib/git-exec-state.sh:13-21`, `devcontainer-config/cc-exit-scan.sh:12`, `devcontainer-config/install.sh:121`, `devcontainer-config/install.sh:512`

---

## Claim 4: "They joined `GATE_CODE` with that section (merged 6977b1a4)." and "Log 71; Q-487 [1]"

**Location:** `docs/decisions/log.md:118`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the merge, its first parent, row 71 and the Q-487 answer; does not judge the row's opinion that row 71 alone reads as if a host test were the whole cost.
**Legibility-target:** for-orchestrator-synthesis

At `6977b1a4^1` the regex ends `|^skills/dev-cycle/'`; at 6977b1a4 it ends `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh`, `git show`). `docs/working/questions-archive.md:16313` reads `Q-487: [1]` and asks for that branch's merge. Row 71 is the host-tools row (`docs/decisions/log.md:94`). Row number 95 is unique in the table (paraphrased — no quote available because a duplicate search printed nothing).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `docs/working/questions-archive.md:16311-16315`, `docs/decisions/log.md:94`

---

## Claim 5: FP-214 "guard-hook-stat-of-the-taint-marker-raised-permissionerror-..." is the drafted entry under a free number

**Location:** `docs/failure-patterns.md:356`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text against the draft, the number and the vocabulary; does not re-verify the guard bug itself.
**Legibility-target:** for-orchestrator-synthesis

The entry is the text drafted at `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51`, which starts `- **FP-214** 2026-12-15 symptom:guard-hook-stat-of-the-taint-marker-raised-permissionerror`. Main's last entry is FP-213 and no FP number repeats (paraphrased — no quote available because the duplicate search printed nothing). `fail-open` and `fail-closed` are in the file's vocabulary tables.

**Evidence:** `docs/failure-patterns.md:356`, `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md:51`

---

## Claim 6: FP-215 "python-splitlines-cut-a-log-row-at-an-in-row-U+2028-form-feed-or-lone-carriage-return-and-a-skip-meant-for-the-table-separator-line-matched-anywhere-so-the-rest-went-unread-with-exit-0"

**Location:** `docs/failure-patterns.md:357`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three separators with a tail starting `|---`; does not say that any tail was lost (a tail of another kind was refused or read as a row).
**Legibility-target:** for-orchestrator-synthesis

Old code: `lines = fh.read().splitlines()` and `elif line.strip() and not line.startswith("|---"):` (removed lines of `scripts/override-log-prefilter.py`). E3 cases 7 to 9 print the row cut, with exit 0. For a lone `\r`, text mode had already made it a newline; `splitlines()` alone would cut there too. `delimiter-handling` and `fail-closed` are in the vocabulary tables.

**Evidence:** `docs/failure-patterns.md:357`, `$S/bats-scd7435d0-tHEAD.log` (E3)

---

## Claim 7: "Commit a30c6f42's message says any other non-blank line that is not a dated row refuses (true only below the table header ...) and that a row with an in-row separator lost its end (true only when the tail started `|---`)"

**Location:** `docs/reviews/override-log.md:1179`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both corrections and the statement that the script's header and the next fix commit give the rule; the underlying message claim is accepted by this row and not raised again.
**Legibility-target:** for-orchestrator-synthesis

Below the header: `elif line.strip() and i != rule:` then `if not ROW_RE.match(line):` raises (`scripts/override-log-prefilter.py:150-153`; excerpt ends :153; enclosing read_rows() continues to :157 — read). Above it only `elif "|" in line:` raises (`:148`). E1: old lost a tail in a row only when it started `|---`.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `$S/fuzz.log` (E1)

---

## Claim 8: "The old one read the file in text mode (which turns a lone `\r` into a newline), split it with `str.splitlines()` (which also splits at `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028 and U+2029), and skipped every line starting `|---`, wherever it stood."

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:8`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old reader's splitting and its skip below the header; a `|---` line above the header was refused, not skipped, which the sentence's "each later line as a row" context implies but "wherever it stood" does not say.
**Legibility-target:** for-orchestrator-synthesis

Old code: `with open(log_path, encoding="utf-8") as fh:` / `lines = fh.read().splitlines()` and `elif line.strip() and not line.startswith("|---"):`. E1 exercised each listed separator on the old reader and found the line-number shifts and lost tails.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `$S/fuzz.log` (E1)

---

## Claim 9: "Its only caller is Step 3.5 of `skills/code-review/SKILL.md`, which reads the log in full when the script exits non-zero" and "`diff_facts` in the same script already splits the diff on `\n` only (rubric row R6 of the same rubric)"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:9`
**Type:** Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers scripts, hooks, skills, workflows and guides; does not cover a person running the script by hand.
**Legibility-target:** for-orchestrator-synthesis

A search of those directories finds one caller, the Step 3.5 text, `skills/code-review/SKILL.md:175` (paraphrased — no quote available because the claim covers absence of other matches). It says to read the log in full "when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary". `scripts/override-log-prefilter.py:86`: `for line in diff_text.split("\n"):`. R6 is a row of the 2026-12-15 rubric.

**Evidence:** `skills/code-review/SKILL.md:175`, `scripts/override-log-prefilter.py:86`, `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22`

---

## Claim 10: "The real log [observed, 2026-12-22]: 492,567 bytes, 1,099 rows, no `\r` and none of the other separators, one `|---` line after `## Entries`, directly under the table header."

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at cd7435d0; the branch's own new row makes it 493,075 bytes and 1,100 rows at HEAD.
**Legibility-target:** for-orchestrator-synthesis

E6 printed `492567 reallog.md`, `rows 1099`, a count of 0 for all nine separators, the header at line 78 and `|---` lines at 27 (above `## Entries`, line 69) and 79.

**Evidence:** `docs/reviews/override-log.md:78-79`, `$S/real.log` (E6)

---

## Claim 11: "Every refusal exits 2 with nothing on stdout and a stderr line starting `override-log-prefilter: `"; "The script never writes the log"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:16`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `PrefilterError` and bad arguments (where argparse's usage text precedes that line on stderr); does not cover a crash, which exits 1.
**Legibility-target:** for-orchestrator-synthesis

`except PrefilterError as exc:` / `print(f"override-log-prefilter: {exc}", file=sys.stderr)` / `return 2` in `main`, before any stdout print; the log is opened only by `open(log_path, encoding="utf-8", newline="")` (`scripts/override-log-prefilter.py:132`), read mode. E2: the three refusal cases and the golden case pass.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `$S/bats-sHEAD-tHEAD.log` (E2)

---

## Claim 12: "a header separator line that also holds `\f| 2026-…` was split into two lines before and its row read, but would now be one line starting `|---` and be skipped. ... any `|` between `## Entries` and the header now refuses, and the header line may hold only letters, spaces and `|`." and "`"…\r\n"` cannot be told from a row ending in a lone `\r`. Nothing but that `\r` is lost."

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the separator line, the header line and the lines between; does not establish that pipe-free text there is reported (see claim 20).
**Legibility-target:** for-orchestrator-synthesis

E1, "rule-line FF row": old exit 0 with the row read, new `is not the |---| line under the table header`. "hdr-line FF row" and "above-hdr FF row": new exit 2. `HEADER_RE = re.compile(r"\| Date \|[A-Za-z |]*")` (`scripts/override-log-prefilter.py:47`). `.replace("\r\n", "\n")` removes only the `\r`.

**Evidence:** `scripts/override-log-prefilter.py:47-48`, `scripts/override-log-prefilter.py:129-157`, `$S/fuzz.log` (E1)

---

## Claim 13: The options table (A keeps the old behaviour and line numbers; B contradicts criterion 3; C "`## Entries\r` no longer matches, so a CR LF log refuses with "no '## Entries' heading""; D: "a mixed log loses no text under A")

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:36-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each option does to a CR LF, mixed or lone-`\r` log; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

E1: a CR LF log reads as an LF one and "mixed CRLF" keeps both rows at their own line numbers. With the `replace` removed (option C) the reader printed `no '## Entries' heading in LOG`. The brief's criterion 3 asks that a lone `\r` row be handled (`docs/working/briefs/2026-12-22-override-log-silent-skips.md`).

**Evidence:** `scripts/override-log-prefilter.py:131-133`, `$S/fuzz.log` (E1)

---

## Claim 14: "A header with no `|---|` line under it: refuse. The old script printed whatever line stood there as the separator, unlabelled."

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a dated row in the separator's place; that row was also printed again with its label.
**Legibility-target:** for-orchestrator-synthesis

E7, old script: the header, then unlabelled `| 2026-01-02 | `b` |`, then `L3 nopath | 2026-01-02 | `b` |`. New script: exit 2.

**Evidence:** `scripts/override-log-prefilter.py:142-147`, `$S/cli.log` (E7)

---

## Claim 15: "The new bats cases were added first and run ... while the script was still cd7435d0's. ... Cases 7 to 11 failed and the rest passed" with "To repeat: `git show cd7435d0:scripts/override-log-prefilter.py`, copied over the script in a scratch clone of this branch."

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:52`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which cases fail on the old script, at both test-file versions; the table's exit codes, `L25` for line 24 and `8 of 12 rows` all reproduce.
**Legibility-target:** for-author

True of the test file at a30c6f42 (E5: 7 to 11 fail, the other seven of 12 pass). The printed recipe names a clone of this branch, whose test file f1d02740 changed. There (E3) cases 6 to 12 fail and 1 to 5 and 13 pass. Case 6 fails only on the reworded message (`d.md:2 is a row above the table header`). Case 12, "a row behind an in-line separator above the header or on the header line", is new since that run and stops on the old message for its first check, because the old script refused that log. Case 12's gap belongs to a30c6f42, where it shows exit 0 (E4).

Precise version: say the run used a30c6f42's test file, or that at the tip cases 6 and 12 fail too, and that case 12 pins a gap in a30c6f42.

**Evidence:** `test/scripts/override-log-prefilter.bats:149-215`, `$S/bats-scd7435d0-ta30c6f42.log` (E5), `$S/bats-scd7435d0-tHEAD.log` (E3), `$S/bats-sa30c6f42-tHEAD.log` (E4)

---

## Claim 16: "Old and new script, run on the real log at cd7435d0 ..., byte-compared with `cmp`: identical on all five, every exit 0, stderr empty." with 547, 391, 109, 184 and 91 of 1099

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers old against the HEAD script (and against a30c6f42's) on the five merges and that log; does not cover other ranges.
**Legibility-target:** for-orchestrator-synthesis

E6: five `identical` lines, 15 exits of 0, stderr 0 bytes, and the summary lines give the five counts in the table. The branch names match the merge subjects.

**Evidence:** `docs/reviews/override-log.md:78`, `$S/real.log`, `$S/mid.log` (E6)

---

## Claim 17: "The two records" section (what row 95 was checked against; the brief's wording is wider; FP-214 "was free here and on main"; the same `splitlines()` mistake "was made twice in one script (R6, then A1)") and the failure-pattern grep note ("No entry named `splitlines`")

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:80-81`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the references and the two absences; claims 1 to 4 carry the code checks.
**Legibility-target:** for-orchestrator-synthesis

The grep on main's file matches one entry, FP-059 (thousands separators), and none names `splitlines` (paraphrased — no quote available because the claim covers absence). FP-070 reads `gate-failed-open-missing-sentinel` (`docs/failure-patterns.md:212`), FP-120 `empty-observation-judged-ok` (`:262`). Rubric rows R6 (`:22`) and A1 (`:30`) both name `splitlines()`.

**Evidence:** `docs/failure-patterns.md:212`, `docs/failure-patterns.md:262`, `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:22-30`

---

## Claim 18: "`scripts/confine-tests.sh --probe` exits 3; first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sandbox; does not cover hosts that have a confinement primitive.
**Legibility-target:** for-orchestrator-synthesis

E10 gave exit 3 and that first line exactly. `scripts/hermeticity-lint --root .` exits 0.

**Evidence:** `docs/working/research-2026-12-22-override-log-silent-skips.md:85`, `$S/probe.log` (E10)

---

## Claim 19: "For the dev cycle" (the two Roadmap items; the A1 row "has met its revisit trigger"; "Today's image predates the pre-filter altogether"; Q-495 would carry the old copy; "today's log triggers none of its gaps")

**Location:** `docs/working/research-2026-12-22-override-log-silent-skips.md:89-91`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the state on 2026-12-22 before any install; does not establish which release ships first.
**Legibility-target:** for-orchestrator-synthesis

The A1 row says "revisit when that unit is dispatched" (`docs/reviews/override-log.md:1161`). Q-495 gives the image as `554c19a732bc...` (`docs/working/questions.md:45`), and git has no `scripts/override-log-prefilter.py` at that commit; the session's installed scripts directory has none either (paraphrased — no quote available because the claim covers absence of a file). Claims 10 and 16 show that today's log triggers no gap.

**Evidence:** `docs/reviews/override-log.md:1161`, `docs/working/questions.md:38-45`, `docs/roadmap.md:53-54`

---

## Claim 20: "Unread entries are never "no rows""

**Location:** `scripts/override-log-prefilter.py:29`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every log whose table sits under its first line reading exactly `## Entries`, where the claim holds for every line holding a `|`; does not hold for rows above that line or for pipe-free text above the table.
**Legibility-target:** for-author

Holds as intended: across E1 no text with a `|` at or below the first `## Entries` line went unread with exit 0, at any of 13 separators. Two shapes still print `# no row reaches this diff by any rule` with exit 0 (E7), and both did on the old script too:

1. Rows above the first exact heading. A log with `## Entries ` (trailing space) and a table, then a second section headed `## Entries`, reads only the second. The first table's row, which named a changed file, was unread. Code: `for i in range(lines.index("## Entries") + 1, len(lines)):` (`scripts/override-log-prefilter.py:139`; excerpt is one line of read_rows(), which continues to :157 — read). An exact duplicate heading does refuse.
2. Text with no `|` between the heading and the table, such as `2026-01-09 scripts/... claim with no pipe`. Only `elif "|" in line:` refuses there (`:148`). The header's list says as much ("a `|` between the two").

Neither is in today's log, and each needs a malformed log. Precise version: "an unread table row below the first `## Entries` line is never 'no rows'".

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `$S/cli.log` (E7), `$S/fuzz.log` (E1)

---

## Claim 21: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, no `## Entries` heading or no `| Date |` header below it, a `|` between the two, no |---| line right under the header, any later non-blank line that is not a dated row)"

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed cause and that no other exit-2 path exists; a `| Date |` line holding a character other than letters, spaces and `|` (such as `PR-ref`) also refuses, reported as "may hold a row above the table header".
**Legibility-target:** for-orchestrator-synthesis

Each `raise PrefilterError` in `git`, `read_rows` and `main` maps to one listed cause (paraphrased — no quote available because the raises are spread over three functions). E2's refusal cases and E1's hand-made logs hit each log-side cause.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `$S/bats-sHEAD-tHEAD.log` (E2), `$S/fuzz.log` (E1)

---

## Claim 22: "Only LF or CR LF ends a line of the log, so L<line> is the number `sed -n` counts." and "newline="" keeps a lone \r; not splitlines(), as in diff_facts()."

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 13 separators, `\r\r\n`, mixed line ends, whitespace-only lines and a missing final newline; a log with lone `\r` line ends refuses.
**Legibility-target:** for-orchestrator-synthesis

`lines = fh.read().replace("\r\n", "\n").split("\n")` (`scripts/override-log-prefilter.py:133`). E1 compared each printed row with the file's line of that number: 0 mismatches for new, 1,682 for old.

**Evidence:** `scripts/override-log-prefilter.py:129-157`, `$S/fuzz.log` (E1)

---

## Claim 23: "The table header and the line under it, with nothing else on either." and the two new messages ("is not the |---| line under the table header", "may hold a row above the table header")

**Location:** `scripts/override-log-prefilter.py:46-48`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rejection of a row, digit, backtick or separator on either line, and the line number each message gives; extra words of letters only on the header line pass, but that line is printed.
**Legibility-target:** for-orchestrator-synthesis

Both patterns are applied with `fullmatch`: `if HEADER_RE.fullmatch(line):` and `if not RULE_RE.fullmatch(header[1]):` (`scripts/override-log-prefilter.py:142-145`; excerpt ends :145; enclosing read_rows() continues to :157 — read). E1 placed every separator and tail on both lines; none went unread. "may hold" is apt for the header line itself, which gets that message too.

**Evidence:** `scripts/override-log-prefilter.py:46-48`, `scripts/override-log-prefilter.py:129-157`, `$S/fuzz.log` (E1)

---

## Claim 24: "(through its pre-filter script, or in full when the script fails or the scope is not a git range)"

**Location:** `skills/code-review/SKILL.md:73-74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 3.5, reading "fails" to include a missing copy and output without the summary line; does not establish that agents follow it.
**Legibility-target:** for-orchestrator-synthesis

Step 3.5 (`skills/code-review/SKILL.md:175`): "Read `docs/reviews/override-log.md` in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary".

**Evidence:** `skills/code-review/SKILL.md:73-74`, `skills/code-review/SKILL.md:175`

---

## Claim 25: The bats comment "A separator other than a newline does not end a row: the row prints whole, its tail included, though the tail starts like the header's |--- line", and the seven new case names

**Location:** `test/scripts/override-log-prefilter.bats:165-215`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each case passes at HEAD and tests what its name says, and that each but the CR LF case fails on the script it was written against; the above-the-header half of case 12 fails on cd7435d0 by message text only.
**Legibility-target:** for-orchestrator-synthesis

E2: 13 of 13 pass. E3: cases 7 to 11 fail on cd7435d0. E4: case 12 fails on a30c6f42 with `exit 0, want 2`. The CR LF case passes on all three.

**Evidence:** `test/scripts/override-log-prefilter.bats:165-215`, `$S/bats-sHEAD-tHEAD.log` (E2), `$S/bats-scd7435d0-tHEAD.log` (E3), `$S/bats-sa30c6f42-tHEAD.log` (E4)

---

## Claim 26a: Commit f1d02740: "splitting on newline only let a row behind a form feed, a lone carriage return or U+2028 on a line above the table header go unread with exit 0; the old splitlines() read it."

**Location:** commit f1d02740 (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a30c6f42 and cd7435d0 do with that row; the first half is exact.
**Legibility-target:** for-author

The gap is real (E4, case 12: exit 0). The old script saw that row as its own line but did not read it as a row: it refused with exit 2, `ff.md:4 is a row above the table header` (E7). Precise version: "the old splitlines() saw it and refused". This loop's rubric row R1 already says "the old script refused it". Only a message amend could change the text, the same position as override-log row 2026-12-22 for a30c6f42.

**Evidence:** `scripts/override-log-prefilter.py:148-149`, `$S/cli.log` (E7), `$S/bats-sa30c6f42-tHEAD.log` (E4)

---

## Claim 26b: The other commit-message claims (a30c6f42: "Five of the six new bats cases fail on the old script", "Output is unchanged on five merged ranges", "the old script printed the first row in its place"; f1d02740: "Size: 99 code lines against main", "Any | between ## Entries and the header now refuses"; c5fc0674, 9669ba52, 78a24e95)

**Location:** commits a30c6f42, 9669ba52, c5fc0674, f1d02740, 78a24e95 (messages)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every checkable statement except the a30c6f42 one already accepted in the override log (claim 7) and claim 26a.
**Legibility-target:** for-orchestrator-synthesis

E5: 5 of the 6 cases new at a30c6f42 fail. E6: old and a30c6f42's script are byte-identical on the five ranges. `git diff --numstat main...f1d02740` gives 22+11, 2+1 and 62+1 for the script, the skill and the bats file, 99 in all. c5fc0674's note on the `no` trailer matches claim 1, and the rubric 78a24e95 adds has one red row, marked Fixed (paraphrased — no quote available because these span several files).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-fix-override-log-silent-skips.md:17`, `$S/bats-scd7435d0-ta30c6f42.log` (E5), `$S/real.log`, `$S/mid.log` (E6)

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate

Severity, evidence and location of each are in its claim section.

- **Claim 15** (`docs/working/research-2026-12-22-override-log-silent-skips.md:52`): Severity Low. "Cases 7 to 11 failed and the rest passed" holds for a30c6f42's test file. The recipe printed below it, run at the tip, fails cases 6 to 12. Name the test file's commit, or say that 6 and 12 fail too.
- **Claim 20** (`scripts/override-log-prefilter.py:29`): Severity Low. "Unread entries are never 'no rows'" has two exit-0 exceptions, both older than this branch and absent from today's log: rows above the first exact `## Entries` line when a second one follows, and pipe-free text above the table. Narrow the sentence, or refuse those logs.
- **Claim 26a** (commit f1d02740): Severity Low. "the old splitlines() read it" should say the old script refused it (exit 2). Fixable only by amending the message.

### Unverifiable
- none

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's report format saved to the output path your prompt names."
- **Answered:** yes
- **Out of scope:** the claim about commit a30c6f42's message that the override log already accepts; whether the match rules pick the right rows; the loop's own rubric and pass-1 report.
- **Escalate:** nothing
