Commit: 9b05f309

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-probe-rerun-2-1-354 (read from a `git archive` export of 9b05f309)
**Scope:** four critic-submitted claims only (Stage 2.5); no harvested claims
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 4
**Summary:** 4 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

RUN = `runs/probe-rerun-2-1-354-2026-12-22`. D = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/review-sub2.D6K090` (scratch, not in the repo). No claim matches an entry in `docs/reviews/hallucination-patterns.md`. The real `claude` was never run, and no process I started is left.

---

## Submitted Claims

## Claim 1: "The re-test's 1500 s outer cap still fits with P10 added: the slower logged pass, including the corpus, took 194 s, about 13% of the cap."

**Submitted by:** performance-reviewer (S1)
**Location:** `RUN/results/retest/second-pass.txt:3-6`, `RUN/tools/rerun-retest.sh.txt:20`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two logged P0-P10 passes against the cap value; does not establish that a future or slower-machine run fits, or that the cap covers hung probes, and the timings are the author's log, which I could not re-measure without running `claude`.

The logged times (`RUN/results/retest/second-pass.txt:2-6`):

```
Permission re-test, P0-P10 and corpus, machine loaded (load average 20-40):
start retest 17:03:34
end retest 17:06:48 rc=0
start retest-pass2 17:06:48
end retest-pass2 17:09:27 rc=0
```

That is 194 s and 159 s, and 194/1500 = 12.9%.

The cap wraps only the probe harness: `timeout 1500 ./run-all.sh > "$RES/run-all.txt" 2>&1` (`RUN/tools/rerun-retest.sh.txt:20`). The corpus runs after it, under its own limits: `timeout 600 bats corpus.bats` (`:26`) and `timeout 250 ../harness/run-probe.sh` per group (`:32`). So 194 s overstates the time spent under the 1500 s cap, and the real margin is larger.

- **`rc=0` alone does not prove the cap was not hit.** The script goes on after a timeout; its next line is `echo "run-all exit: $?"` (`:21`), and that value is not in the stored log.
- **Completion shows in the stored output instead.** `RUN/results/retest/run-all.txt` has all four P10 blocks (`:465`, `:501`, `:537`, `:573`) and ends with the closing `2.1.354 (Claude Code)` line (`:609`). The second pass matched all 564 verdicts (`second-pass.txt:7`).
- **Hung probes could exceed the cap.** Each probe has its own limit, `timeout 250 ./run-probe.sh` (`RUN/harness/run-all.sh.txt:8`), and there are 43 probes, so several hung ones could pass 1500 s. The claim does not say otherwise.

**Evidence:** `RUN/results/retest/second-pass.txt:2-7`, `RUN/tools/rerun-retest.sh.txt:20-34`, `RUN/harness/run-all.sh.txt:7-10`, `RUN/results/retest/run-all.txt:465-609`

---

## Claim 2: "The stored re-test output yields exactly the 564 stored expected verdicts."

**Submitted by:** security-reviewer (S2)
**Location:** `RUN/expected/retest-verdicts.tsv:1-564`, `RUN/tools/diff-verdicts.sh.txt:13-15`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equality of probe, verdict, hook decisions and masked command text for the stored `run-all.txt`; does not establish that the verdicts are independently correct, that a fresh run gives them, or that the result text matches (the extractor drops it).

- **Command:** `bash t/diff-verdicts.sh RUN/expected/retest-verdicts.tsv RUN/results/retest/run-all.txt`, where `t/` holds copies of the two tools without `.txt`
- **Working directory:** D
- **Started:** 2026-12-22T01:23:32Z
- **Result:** exit 0, `564 verdicts, all as expected`

Further checks in the same log:
- `verdicts.py` output is byte-identical to the expected file (`cmp` exit 0).
- The raw file holds 564 verdict lines under 43 probe headers, so none were dropped. P9 has 280 and P10 has 140.
- Negative control: with one expected verdict flipped from DENIED to RAN, the tool exits 1 and prints that line.

The tool prints the success line only when `diff -- "$1" <(printf '%s\n' "$new")` succeeds (`RUN/tools/diff-verdicts.sh.txt:14-15`). The extractor exits on any line it cannot parse: `sys.exit("unparsed line: %r" % line[:200])` (`RUN/tools/verdicts.py.txt:22`).

**Evidence:** `RUN/tools/diff-verdicts.sh.txt:9-18`, `RUN/tools/verdicts.py.txt:14-27`; captured output D`/exec-s1-s2.txt`

---

## Claim 3: "Each script new or changed for this run that starts a session sets HOME and CLAUDE_CONFIG_DIR under a `mktemp -d` directory it has entered, aborting on failure."

**Submitted by:** security-reviewer (S3)
**Location:** `RUN/tools/cli-checks.sh.txt:13-19`, `RUN/tools/modgap-managed-flag.sh.txt:25-33`, `RUN/tools/modgap-deny-fake.sh.txt:18-23,70`
**Type:** Invariant / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cited scripts in full, plus the other session-starting scripts whose text changed; does not establish it for the Edit-deny harness's inner `run-all.sh` (excluded by the critic), or for one non-session `claude --version` read in `modgap-load.sh`, and the `rerun-*` scripts were executed only on their abort paths.

The three cited scripts share one pattern:

```bash
# RUN/tools/cli-checks.sh.txt:13-14
W=$(mktemp -d "$BASE/cli.XXXXXX") || exit 1
cd "$W" || exit 1
# RUN/tools/cli-checks.sh.txt:19
    HOME="$W/home" CLAUDE_CONFIG_DIR="$W/home/.claude" TMPDIR="$W" \
```
(excerpts; the script continues to `:45` — read)

- `modgap-managed-flag.sh.txt:25-26` has the same two lines. `:33` sets `HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude"`, where `$t` is `$W` or a phase directory under it.
- `modgap-deny-fake.sh.txt:18-19` has the same two lines with `T`. `:70` sets `HOME="$T/home" CLAUDE_CONFIG_DIR="$CFG"`, with `CFG=$T/home/.claude` (`:23`).

**Execution.** I ran scratch copies with only `BASE=` and the hard-coded `PATH` rewritten, so that a logging stub stood in for `claude`.
- **Command:** `bash s3/<script>.<base|ro>.sh <args>`
- **Working directory:** D
- **Started:** 2026-12-22T01:24:27Z

| Script | Normal run: stub calls with HOME, config dir and cwd inside one temp dir | `mktemp` fails | `cd` fails |
|---|---|---|---|
| `cli-checks` | 7 of 7 (exit 0) | exit 1, 0 calls | exit 1, 0 calls |
| `modgap-managed-flag` | 23 of 23 (exit 0) | exit 1, 0 calls | exit 1, 0 calls |
| `modgap-deny-fake` | 3 of 3 (exit 0) | exit 1, 0 calls | exit 1, 0 calls |
| `cr-fake` | 5 of 5 (exit 0) | exit 1, 0 calls | exit 1, 0 calls |
| `cr-registry` | 4 of 4 (exit 0) | exit 1, 0 calls | exit 1, 0 calls |
| `modgap-load` | 13 of 14 (exit 0) | exit 1, 0 calls | exit 1, 0 calls |
| `rerun-retest`, `rerun-editdeny` | not run | exit 1, 0 calls | exit 1, 0 calls |

- **The one call outside** is a version read, not a session: `HOME="$W" timeout 30 claude --version` (`RUN/tools/modgap-load.sh.txt:39`). It inherits the caller's CLAUDE_CONFIG_DIR. The research doc already discloses it under "What exists, and the method".
- **`modgap-deny-managed.sh`** starts sessions only through `modgap-deny-fake.sh` (`RUN/tools/modgap-deny-managed.sh.txt:11`).
- **The changed `RUN/harness/run-all.sh.txt`** starts sessions only through `run-probe.sh` (`:8`). In Appendix A at cc4e280f, that script does the same: `T=$(mktemp -d) || exit 1`, `cd "$T" || exit 1`, `HOME="$T/home" CLAUDE_CONFIG_DIR="$T/home/.claude"` (extracted copy, lines 19, 30, 60).

**Evidence:** `RUN/tools/cli-checks.sh.txt:13-22`, `RUN/tools/modgap-managed-flag.sh.txt:25-36,43-82`, `RUN/tools/modgap-deny-fake.sh.txt:18-23,68-74`, `RUN/tools/modgap-load.sh.txt:39`; captured output D`/exec-s3.txt`

---

## Claim 4: "The model endpoint in the P9, P10 and 2c sessions is http://127.0.0.1:$PORT with a fake key; the managed-flag sessions ended 'Not logged in'."

**Submitted by:** security-reviewer (S4)
**Location:** `RUN/tools/modgap-deny-fake.sh.txt:72`, `docs/working/research-2026-12-15-permission-premises-retest.md` (Appendix A, `run-probe.sh`), `RUN/results/mod-gap/2e-managed-flag.txt:4`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the endpoint and key configured for the 11 P9/P10 and six 2c sessions and the stored end state of all 19 managed-flag sessions; does not establish that those sessions made no other network request, since no traffic was captured.

**2c.** `ANTHROPIC_BASE_URL="http://127.0.0.1:$PORT" ANTHROPIC_API_KEY=sk-ant-qpp-fake` (`RUN/tools/modgap-deny-fake.sh.txt:72`), set under `env -i` (`:69`).

**P9 and P10.** They run through `run-probe.sh`, which is not stored in RUN. The research doc says it was rebuilt from the re-test doc at cc4e280f, and that doc is unchanged at 9b05f309. The extracted script has the same line, also under `env -i` (extracted copy, lines 59 and 63).

**The server.** It binds loopback only: `ThreadingHTTPServer(("127.0.0.1", 0), H)` (extracted `fakeapi.py:132`).

**The stored outputs agree:**
- All 11 P9/P10 envelopes in `RUN/results/retest/envelopes.txt` and all six `2c-*` files carry `toolu_qpp_…` tool-use ids. Only the fake server issues those: `"id": "toolu_qpp_%03d" % issued` (extracted `fakeapi.py:119`).
- No P9 or P10 settings file sets an endpoint, `env` block or key helper (paraphrased — no quote available because the claim covers absence: grep for `ANTHROPIC`, `"env"`, `127.0` and `apiKeyHelper` had no match).

**Managed-flag runs.** `2e-managed-flag.txt` has 20 phases. In 19 the envelope is `"is_error":true "result":"Not logged in · Please run /login"` (first at `:4`). The 20th, `misspelt-flag` (`:395-396`), has an empty envelope and stops at `error: unknown option '--managed-settingz'`. It never became a session, so the claim holds as worded. "All 20 phases ended Not logged in" would be wrong.

**Evidence:** `RUN/tools/modgap-deny-fake.sh.txt:62-74`, `RUN/results/mod-gap/2e-managed-flag.txt:3-405`, `RUN/results/retest/envelopes.txt:1-65`, `RUN/results/mod-gap/2c-deny-fakeapi.txt:1-26` (and the five labelled variants); extracted copies D`/h/run-probe.sh`, D`/h/fakeapi.py`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- None.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "one verdict per submitted claim, in the code-fact-check report format, returned as the final message."
- **Answered:** S1 Verified, S2 Verified, S3 Verified, S4 Verified. S2 and S3 rest on execution, S1 and S4 on reading.
- **Out of scope:** the Edit-deny harness's inner `run-all.sh` (excluded by the critic), a fresh re-test run (you ruled out running `claude`), and any other claim in the branch. I changed nothing in the repo, wrote no report file, and had nothing to add to the hallucination log.
- **Escalate:** nothing blocking. If the rubric reuses these claims, keep two limits:
  - S1's 194 s includes work outside the 1500 s cap.
  - S4's "Not logged in" covers 19 of 20 phases, because the misspelt-flag phase was refused before a session began.
