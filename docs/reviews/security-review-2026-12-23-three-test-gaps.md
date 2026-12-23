# Security Review — branch test/three-test-gaps

Commit: 862d8779

**Scope:** `git diff main...HEAD`: three bats files and one research doc. `docs/reviews/` is excluded, as the brief says.
**Date:** 2026-12-23
**Based on:** the Stage 1 code fact-check summary (k=3) in `shared4.md`

## Trust Boundary Map

The branch changes no production boundary. It changes the tests that guard three of them.

```
B1: [egress/*.txt profile text]     → [compose_domains, --print-domains] → [sandbox network allowlist]
B2: [checkout's own .claude config] → [fo_scan / fo_jq with fo_due]      → [host decision: load project settings or not]
B3: [repo text in the digest]       → [scrub()]                          → [owner's terminal / agent context]
B4: [test fixtures and profiles]    → [bats cases]                       → [processes run as the test user]
```

```
S1: egress/*.txt          — deploy-time (baked into the image) — trusted for shell and file sinks here (read by cp and grep as
                                                                 data); NOT trusted to be free of slips toward the allowlist
                                                                 sink, which is what the new case checks
S2: `want` lists in test  — code-constant                      — trusted (all sinks)
S3: perl/printf fixtures  — code-constant                      — trusted (written to per-test temp repos)
S4: $TEST_TMPDIR          — runtime, from mktemp -d in setup() — trusted for path sinks
```

No outside input enters through this diff. The security question is whether each test fails when its guard is broken. The threat is an honest slip (constraint S1), such as a lost `#`, a deleted deadline check or a scrub that stops early.

## Findings

No findings.

### Bypass candidates tried

I ran these on a copy in my scratch directory. The unmodified copy passes all the cases below.

| Guard | Candidate | Outcome |
|---|---|---|
| Egress case (B1) | Name appended to `rust.txt` | Fails, as wanted |
| | Indented name with a trailing `# x` | Fails, as wanted |
| | `pypi.org` widened to `pypi.org:443,22` | Fails, as wanted |
| | NUL byte before a name | Fails, as wanted |
| | CR after a name | Fails, as wanted |
| | A name that belongs to another profile (`crates.io` in `python.txt`) | Fails, as wanted |
| | A name `base` already grants (`registry.npmjs.org` in `python.txt`) | Fails, as wanted |
| | `#scholar.google.com` uncommented | Fails, as wanted |
| | New `egress/zz.txt` | Fails: `has no list in this test` |
| | New `egress/sub/x.txt` in a subdirectory | **Passes.** Cleared by reading: the comment at `cc-isolated.sh:460-463` says registration matches the exact base name of an `egress/NAME.txt` file and refuses a path. I did not run `--register`. |
| Deadline tests (B2) | `fo_due` check removed at `cc-first-open.sh:160` (records) | Fails: `one file's records: 2 slow reads, expected 1` |
| | Removed at `:277` (matched files) | Fails: `the matched files: 2 slow reads, expected 1` |
| | Removed at `:312` (named scripts) | Fails: `the named scripts: 2 slow reads, expected 1` |
| Scrub test (B3) | Deletion loop capped at 2000 | Fails: `U+009B left in the output` |
| | Rewind after a deletion removed | Fails |

A scrub capped between about 2040 deletions and the 2048 that fit in 4096 bytes would still pass. I did not run that. It is not a finding: the test comment says "about as many as fit", and an accidental cap in that range is not a realistic slip.

## Endorsement Claims

- **Claim:** Adding a name to a top-level egress profile, or changing a listed name's port, fails the new case, for every edit in the table above.
  **Location:** `test/cc-isolated-functions.bats:718-758`
  **Evidence:** executed
  **Verified:** eight edits to existing profiles and one new top-level profile, each run on a copy.
  **Not verified:** real `base` plus profile grants for profiles other than `android`; addresses `init-firewall.sh` admits outside the profiles (GitHub's CIDRs and DNS zones), which `--print-domains` does not print.
  **route: code-fact-check**
- **Claim:** Removing any one of the three in-loop `fo_due` checks makes a deadline test fail.
  **Location:** `test/cc-first-open.bats:55-59, 231, 243, 249`
  **Evidence:** executed
  **Verified:** each check removed on its own in a copy; the failure names the matching loop.
  **Not verified:** a single read that blocks inside one iteration, which the per-item checks do not interrupt.
  **route: code-fact-check**
- **Claim:** A scrub loop that stops after 2000 deletions in a line, or does not rewind after a deletion, makes the scrub test fail.
  **Location:** `test/scripts/dev-cycle.bats:167-190`
  **Evidence:** executed
  **Verified:** both faults planted in `scripts/lib/dev-cycle-read.sh` in a copy.
  **Not verified:** long nests of the 3- and 4-byte sequences (bidi and tag characters); the long-line runs use U+009B alone.
  **route: code-fact-check**
- **Claim:** The new egress case hands profile text to `cp` and to the composer's `grep` as file content, and the unquoted `$want` expansion takes literals from the test file.
  **Location:** `test/cc-isolated-functions.bats:729-758`
  **Evidence:** read-static
  **Verified:** read the whole case, `compose_domains` and the `--print-domains` early exit, which comes before any firewall rule is touched.
  **Not verified:** the top-level code of `cc-isolated.sh`, which `setup()` sources; the diff does not change it.

### Primitive sweep

Primitive: process execution in the changed lines

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `cc-isolated-functions.bats`, `bash "$CONFIG_SRC/init-firewall.sh" --print-domains` in `got=` | S1 through a file, S4 paths | quoted argv, `CC_EGRESS_PROFILE_FILE=/dev/null` | cleared: exits before any rule is changed |
| `cc-isolated-functions.bats`, final `diff <(firewall …)` | S1, S4 | quoted argv, constant profile `android` | cleared: same early exit |
| `dev-cycle.bats`, the changed `perl -e` fixture (2040 nests) | S3 | single-quoted constant | cleared: no interpolation |

Primitive: file writes and path building in the changed lines

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `mkdir "$TEST_TMPDIR/alone"`, `cp "$f" …/base.txt`, `> …/$p.names` | S1 file name, S4 | `$p` is a `basename` that matched a literal `case` arm | cleared: stays under the temp directory |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| – | none | – | – | – | – |

### Overall Assessment

The change adds no attack surface and strengthens the tests behind three security controls: the egress allowlist, the first-open deadline and the digest scrub. Every planted fault that can reach production made its test fail. The one that passed, a profile in a subdirectory, is a name registration refuses, by reading. There are no findings within the code paths read and run, and the three claims marked `route: code-fact-check` await that check's verdict. Nothing needs fixing for security before merge. The remaining limit is the one the research doc names: the egress case cannot tell a wrong name from a right one when the profile and its pinned list are edited together, so that edit still needs a careful reader.

All probes ran in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/sec2/`, and I changed nothing in the worktree. At the end, `git status` there showed one modified and three untracked fact-check reports under `docs/reviews/`; they are not mine.

## Goal-Alignment Note

- **Success criterion:** "A markdown security review, structured per the security-reviewer skill."
- **Answered:** yes, no findings, with the guards tested by planted faults
- **Out of scope:** `docs/reviews/` contents; hostile same-uid authors (constraint S1); the research doc and commit-message inaccuracies already in the fact-check
- **Escalate:** nothing
