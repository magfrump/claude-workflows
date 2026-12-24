**Commit:** ce1b38ca
**Replication:** k=3

# Code Fact-Check Report

**Repository:** claude-workflows, branch fix/health-check-silent-gaps
**Scope:** main...HEAD (no docs/reviews/ file is in it)
**Checked:** 2026-12-23
**Total claims checked:** 33
**Summary:** 20 verified, 9 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

Merged from the three replicates beside this file (`-r1-`, `-r2-`, `-r3-`), most severe verdict first. Claims 14 to 33 are summarised together. All three Incorrect verdicts are about documentation or a comment; none is about what the new code does.

## Claim 1: "a symlinked shell file or directory is not seen by check 6 or `run-tests.sh`"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:140`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Wrong only for a symlinked `.bats` file and `run-tests.sh`; the rest of the bullet holds
**Evidence:** `scripts/run-tests.sh:269` has no `-type f`: a symlinked suite ran, a dangling one stopped the run by name (r1 E8, r2 R3, r3 P5)
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1: "the list of places for a dangling link also leaves out `docs/thoughts/` and `docs/working/onboarding-*.md`"

## Claim 2: "Two cases stay silent: a SIGKILL of a run that took no lock, and a signal to the waiting process alone"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:71`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count of silent cases; both named cases are real
**Evidence:** `scripts/health-check.sh:1174-1195`; a SIGKILL to the whole process group left no line (r2 R4, r3 P2 case d)
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Incorrect
**Replicate annotations:** r1+r3: "a run outside a git repository also takes no lock (`:1175`)"

## Claim 3: "Path-like tokens only (contain / or a file extension)"

**Location:** `scripts/health-check.sh:879-883`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers tokens of the form `name/`; longer paths with a trailing slash still match
**Evidence:** `scripts/health-check.sh:883`: the pattern needs a character after the slash, so `workflows/` is dropped and, beside another path, the doc reads "fresh" (r1 E4, r3 P4)
**Replicate verdicts:** r1=Incorrect · r2=— · r3=Mostly accurate (inside its claim on the research doc, line 141)
**Replicate annotations:** r1: "predates this branch, which edited line 883 only to add `|| true`"; r1+r3: "`guides/doc-freshness.md` shows such paths as its example"; r1+r3: "no doc in the repo is misreported by it today"

## Claim 4: Header: "after a SIGKILL it can only say that it was killed"

**Location:** `scripts/health-check.sh:14-16`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Right for errors and catchable signals; after a SIGKILL, only when the waiting process survives
**Evidence:** `scripts/health-check.sh:1174-1195` (r2 R2 and R4, r3 P2 cases d, e, f)
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1: "does not cover SIGKILL without the lock, where nothing is said"

## Claim 5: "The health check, or a command in it, was killed (exit status N): not every check ran"

**Location:** `scripts/health-check.sh:1193-1194`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Right when the run or one of its commands is killed; wrong when only `flock` is killed
**Evidence:** `scripts/health-check.sh:1185-1196`: the run went on and could still end "All checks passed." (r1 E5, r2 R2, r3 P2 case g)
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r3: "residue: if flock alone is SIGKILLed, the line says was killed while the run carries on"; r1: "a plain exit 255 is reported as killed; no command in the script does this"

## Claim 6: "could not read every hook command in hooks/wiring.json, so not all were compared"

**Location:** `scripts/health-check.sh:729-732`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** That it warns is right; the reason is wrong for a valid file with no command
**Evidence:** `scripts/health-check.sh:729`: `{"hooks":{}}` prints the same text (r1 E7, r3 P3)
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r2: "an entry with an empty `command` is dropped silently, and the check still passes"

## Claim 7: Check 11 summary "N checked, N fresh, N stale, N missing fields"

**Location:** `scripts/health-check.sh:923`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** checked = fresh + stale holds; the four counts do not add up to the docs found
**Evidence:** `scripts/health-check.sh:866-923` (r1 E4, r3 P4)
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "docs that could not be read, or whose git log failed, are in no count, only in their own warnings"; r1+r3: "a malformed date counts as missing fields"

## Claim 8: "all fixtures have verdicts and vice versa"

**Location:** `scripts/health-check.sh:400`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers verdict files in other spellings
**Evidence:** `scripts/health-check.sh:378` and `scripts/health-check.sh:386`: a fixture named only in a comment passes; orphan keys spelled `['x']` or `[x]` are not seen (r3 P3)
**Replicate verdicts:** r1=— · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "both predate the branch"; r1: "a commented-out entry still passes" · single-replicate detection

## Claim 9: "Each .bats file must contain a `# @category fast|slow` tag comment"

**Location:** `scripts/run-tests.sh:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** A missing tag stops the run; a mistyped value is not checked
**Evidence:** `scripts/run-tests.sh:398`: a suite tagged `fsat` is run by neither `--fast` nor `--slow`, without a word (r2 R3)
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=—
**Replicate annotations:** r2: "older than this branch; all 143 suites are tagged correctly today" · single-replicate detection

## Claim 10: "Can still end the run, but not silently": the list

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:69`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Not silent holds in every case run; the list is one input short
**Evidence:** `scripts/health-check.sh:758`: valid wiring JSON of the wrong shape also ends the run, named by the trap (r3 P3)
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1: "by reading, one more input ends the run: a top level that is not an object"

## Claim 11: "calls a doc fresh when a path it lists never existed, or has neither a `/` nor a `.`"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:141`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** True as far as it goes; other inputs also read as fresh
**Evidence:** `scripts/health-check.sh:880-892`: a top-level `dir/`, a glob, a list that wraps, an impossible date (r1 E4, r3 P4)
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2: "a path with neither is ignored silently only when another path is listed; alone, it warns"

## Claim 12: The "On the old code" column

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:97-112`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Every first failing assertion was seen; two cells are loose
**Evidence:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:107`: the old check 4 did fail there, for another reason (r3 P1); line 108: an unreadable `skills/` already failed, without naming the cause (r1 E10)
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** none

## Claim 13: The race was "seen from about 12 KB on a busy machine"

**Location:** `docs/working/research-2026-12-23-health-check-silent-gaps.md:69`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only the size; the race itself is confirmed by all three
**Evidence:** `scripts/lib/md-utils.sh:27-35`: 0 of 300 tries at 12 KB (r1), 58 of 200 (r2), 221 of 300 at 30 KB (r3)
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=—
**Replicate annotations:** r2: "12 KB was not tested as a lower bound"

## Claims 14 to 33: Verified

Executed by at least one replicate unless marked (static). Every replicate that reported one agreed.

- All fifteen new cases fail on the old scripts and pass on the new (r1, r2, r3).
- The four "ended the run at a `grep`" rows; the four "skipped or passed" rows; the "judged safe" table (static) (r1, r2, r3).
- The header on unreadable directories; `_readable_dir`'s comment; the messages of checks 1, 4 and 11 (r1, r2, r3).
- Check 6 gives the same result from any starting directory, and a killed or unstartable `shellcheck` fails (r1, r2, r3).
- The `EXIT` trap; the `take_lock` comment on exit statuses (r1, r2, r3).
- `run-tests.sh`: the header, the listing comment, the temp file, `sort`'s status; `--failed`, `--resume` and FILE (r1, r2, r3).
- The guide's loop prints nine workflows in bash and zsh (r1, r2, r3).
- The test comments; the references; `hermeticity-lint` exit 0 and `confine-tests.sh --probe` exit 3; the four commit messages (r1, r2, r3).
- Checks 7, 8 and 9 on an unreadable directory print something, though not the cause (r1). A relative `TMPDIR` still works with check 6 (r3). The rest of the symlink bullet (r1, r2, r3).

## Claims Requiring Attention

### Incorrect
- Claims 1, 2 and 3.

### Mostly Accurate
- Claims 4 to 12.

### Unverifiable
- Claim 13.

## Escalations

- `scripts/health-check.sh:883`: fix or list the trailing-slash path (r1, r3; addressee orchestrator). Actioned: listed in the research doc, "For the dev cycle".
- `scripts/run-tests.sh:398`: fix or list the mistyped category (r2; addressee orchestrator). Actioned: listed there.
- `scripts/health-check.sh:378`: fix or list the fixture named only in a comment (r3; addressee orchestrator). Actioned: listed there.

## Verdict stability

33 clusters. Claims 2 to 7, 10, 12 and 13 had replicates that disagreed (9), so 24 of 33 agreed (73%). Two of the 24 (Claims 8 and 9) were seen by one replicate only.
