Commit: 203369eb

# Security Review — feat/lite-review-pin-sonnet

**Scope:** `git diff main...HEAD` (merge base 5913dbe1), 4 files: `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `workflows/review-fix-loop.md`, `docs/working/research-2026-12-15-lite-review-pin-sonnet.md`
**Date:** 2026-12-15
**Based on:** Stage 1 fact-check summary `fc-summary-p1.md` (full report `docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md`); threat model H1/S1 as pasted in the brief and confirmed against `git show main:docs/constraints.md` (lines 3 and 15)

Commit: 203369eb

No HALT block: none of the five escalation patterns matches. The diff has no credentials, no endpoint, no TLS setting and no key material. The model id is a public identifier, not a secret.

## Trust Boundary Map

```
B1: [diff text of the target repo (may hold outside parties' text)] → [git diff argv; PROMPT_*.format; stdin of claude -p] → [hosted model, no tools, no MCP, empty cwd]
B2: [model reply (envelope.result)]                                   → [_parse / unparsed_rows; printed rows]               → [loop agent reading stdout; findings.json]
B3 (changed): [DEFAULT_MODEL constant / --model CLI arg]              → [argparse; argv element of run_claude()]             → [which hosted model processes B1's text]
B4: [checkout's scripts/lite-review.py (branch-writable, claude-workflows only)] → [workflow text: "in claude-workflows itself the script is scripts/lite-review.py"] → [drift-check logic the loop runs on that same branch]
```

Input-source classification:

```
S1: DEFAULT_MODEL = "claude-sonnet-5-5" — code-constant — trusted (all sinks); reaches exec only as one argv element
S2: --model CLI arg                     — request-time (loop agent / operator) — operator-shaped; inert toward exec (argv element, no shell); trusted for model selection
S3: --range CLI arg                     — request-time (loop agent / operator) — operator-shaped; argv element to git, untrusted toward git option parsing (pre-existing, not touched)
S4: diff content of the target repo     — runtime, may carry outside parties' text — UNTRUSTED toward the model-instruction sink; inert toward exec (stdin only)
S5: model reply text                    — runtime — UNTRUSTED toward the agent-instruction sink (printed rows are read by an agent); inert toward exec/deserialize beyond json.loads of the envelope
S6: STUB_ENVELOPE / stub argv (tests)   — test-only — trusted; never on a production path
```

What enters from outside is the diff (S4) and the model's reply (S5). Neither path changes in this diff: `run_claude()`, the prompts, the parser and the exit codes are untouched. The only security-relevant change is B3: which hosted model reads S4's untrusted text, and with it how S5 is produced. The tool, MCP and cwd isolation around that call stays the same. B4 predates this branch. It is listed because the change under review is itself an edit to the B4 copy.

## Findings

#### Pre-existing: in claude-workflows the drift check runs the branch's own copy of the reviewer (H1 tension, not introduced here)

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:129-130`
**Evidence:**
```
over the fix commits before starting the next full pass (`--range` is required; in
claude-workflows itself the script is `scripts/lite-review.py`). The check is deliberately narrow — it reports **only** prose the
```
**Boundary:** B4
**Move:** #1 (trace the trust boundaries)
**Confidence:** High (that the path is the checkout copy); Medium (that H1 is meant to cover an advisory check)
**Legibility-target:** for-orchestrator-synthesis

H1 says code that "reviews ... a change runs from a copy that change cannot edit". Here, as `workflows/pr-prep.md:233` also says, the fix-drift check in this repo runs `scripts/lite-review.py` from the checkout. This branch edits that file's `DEFAULT_MODEL`, so from its first fix batch on, the branch's own drift checks run with the default it introduces. The only honest-slip consequence is a weaker or broken advisory check on that branch: the check always exits 0, a clean result "only means go on to the full review", and the full `/code-review` passes still run from `~/.claude`. A deliberately hostile branch that weakens its own check is out of scope (constraints S1). The H1 interim exception (Q-149 [2]) names only the health check, so the orchestrator should decide whether this advisory reviewer needs a listed exception. This diff did not create the condition and adds no new exposure from it. No fix round is owed on this branch.

#### Undated model alias: what serves the check can change with no commit, and the loop's call keeps no record of it

**Severity:** Informational
**Location:** `scripts/lite-review.py:100`
**Evidence:**
```
DEFAULT_MODEL = "claude-sonnet-5-5"
```
**Boundary:** B3
**Move:** #1 (trace the trust boundaries: model selection is the sink S1/S2 feed)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

The old default was a dated snapshot (`claude-haiku-4-5-20251001`). The new one is an undated id. Per the research doc that id is complete as written, but its line 91 marks "whether Anthropic can change what an undated id serves" as [assumed] not to matter. The loop's call (`workflows/review-fix-loop.md:128`) passes no `--out`, so `raw-envelope.json`, which holds `modelUsage`, is not written. `findings.json`'s `"model": args.model` records the requested id, not the model that answered. This is an auditability and reproducibility residual, not an exploitable mechanism. The check is advisory, and the provider decides the mapping. Nothing in this repo moves B3 except a commit. The research doc already names the residual, which S1 accepts as a valid design. Recorded so synthesis can note it alongside the recall figures, which hold for the model the id served on 2026-12-15.

## Untested bypass candidates

The guardrail the diff modifies is the strict test stub's model pin (`test/lite-review-fix-drift-prompt.bats:24`), which keeps the script's sent argv equal to the expected one. Candidates:

1. **Script sends another id.** Traced: `argv[2]` is compared with `expect[2]` (lines 25-27), and a mismatch exits 64. The research doc reports 7 of 10 cases red at ac72da8b. Not re-executed here.
2. **`--model=<id>` single-token form.** Traced: argc becomes 10, and the line-23 argc check refuses it. The script never emits this form (`run_claude()` lines 239-248).
3. **Installed copy at `~/.claude/scripts/lite-review.py` keeps the old default.** Listed, not tested: the pin covers only the checkout copy. The installed copy follows at the next install. This is a stale-behaviour gap, not a security one.
4. **The pinned id is valid for the stub but not served live, or not served together with `--strict-mcp-config`.** Listed, not tested: no live call is allowed in this review. On failure the envelope check at `scripts/lite-review.py:289-291` exits non-zero with a message rather than printing `FINDINGS: NONE`, which is a fail-loud path read statically, not exercised.

## Endorsement Claims

- **Claim:** The diff leaves the headless call's argv unchanged apart from the `--model` value: no `--bare`, `--tools ""`, `--no-session-persistence`, `--strict-mcp-config`, an empty temp cwd, and the prompt on stdin.
  **Location:** `scripts/lite-review.py:234-252`
  **Evidence:** executed
  **Verified:** `scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats` at 203369eb: 10 of 10 ok. The end-to-end cases pass only through the exact-argv stub (11 args, positions 0-10 checked). `git diff main...HEAD` shows no hunk in `run_claude()`.
  **Not verified:** the live `claude` binary's handling of `--model claude-sonnet-5-5` together with `--strict-mcp-config` (the replay's Sonnet calls predate that flag)
  **route: code-fact-check**

- **Claim:** The new default reaches the subprocess only as one argv element of a list-form `subprocess.run` (no shell), from a code constant or the `--model` argument.
  **Location:** `scripts/lite-review.py:100`, `:267-268`, `:287`, `:237-241`
  **Evidence:** read-static
  **Verified:** read `main()` from start to end and `run_claude()`: `args.model` goes from `ap.parse_args()` to `run_claude(prompt, args.model, ...)` to the list element after `"--model"`
  **Not verified:** callers that pass `--model` explicitly (none found under `workflows/` or `skills/` by the suite's A10 grep, which matches only one-line calls)
  **route: code-fact-check**

- **Claim:** `--help` prints the default from the constant through argparse's `%(default)s`.
  **Location:** `scripts/lite-review.py:267-268`
  **Evidence:** executed
  **Verified:** `python3 -I scripts/lite-review.py --help` printed `--model MODEL         model id for the call (default: claude-sonnet-5-5)`
  **Not verified:** a `--model` value containing `%`, which only matters for `--help`, never for the call

## Primitive sweep

Primitive: process exec (`subprocess.run`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lite-review.py:151` (`sh()`, called at :276 with `["git", "diff", args.rev_range]`) | S3 | argv list, no shell | cleared for this diff: untouched by it. Pre-existing note: a `--range` value starting with `-` would reach git as an option (no `--end-of-options`). Operator-shaped and out of this diff's scope. |
| `scripts/lite-review.py:237-252` (`run_claude()`) | S1/S2 (`--model`), S4 via stdin | argv list, no shell, `--tools ""`, `--strict-mcp-config`, empty cwd, timeout | cleared: the only change is the S1 value; the isolation flags are unchanged (Endorsement 1) |
| `test/lite-review-fix-drift-prompt.bats:20-37` (stub, `cat -- "$STUB_ENVELOPE"`) | S6 | test-only, quoted heredoc | cleared: test fixture; only the expected-id literal changed |

Primitive: deserialization (`json.loads`)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lite-review.py:254` | S5 (envelope) | `json` only, no object hooks | cleared: untouched; JSON cannot execute code |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Pre-existing: claude-workflows' drift check runs the branch's own reviewer copy (H1 tension) | Informational | B4 | `workflows/review-fix-loop.md:129-130` | High / Medium |
| 2 | Undated model alias; the loop's call does not record the answering model | Informational | B3 | `scripts/lite-review.py:100` | Medium |

## Overall Assessment

This change swaps one public model id for another. It adds, moves and removes no trust boundary. The isolation around the model call (no tools, no MCP servers, empty cwd, prompt on stdin, envelope-judged success) is unchanged and still pinned by the exact-argv stub, which passed 10 of 10 tests here. Outside text in the diff still reaches the model (B1), and the model's rows still reach the loop agent as text to read, not instructions to follow (B2). A more capable model does not widen either sink, because the call has no tools to act with. Neither finding is a fix round for this branch. Both are notes for synthesis: a pre-existing H1 question about the in-repo copy, and an accepted residual of the undated alias. The pre-existing `--range` option-parsing note in the sweep is outside this diff. No findings within the code paths read call for a change. Endorsement claims 1 and 2 are pending execution verification by code-fact-check. Claim 1's live hop, the real `claude` with the new id and `--strict-mcp-config`, remains unverified.

## Goal-Alignment Note
- Success criterion (restated verbatim): A complete security review in the security-reviewer skill's report format, returned as your final message, covering every security-relevant effect of the diff.
- Answered: yes
- Out of scope: live behaviour of the new id (no live call allowed); the pre-existing `--range` option-injection shape and the B4 in-repo-copy question, noted but not introduced by this diff; a hostile branch weakening its own advisory check (constraints S1)
- Escalate: whether H1's interim exception list should name the in-repo `scripts/lite-review.py` drift check (Finding 1) — an owner/constraints question, not a fix on this branch
- Decisions I made: treated the model id as a public identifier rather than a secret; filed both findings for-orchestrator-synthesis since neither has an action owed by this branch's author; listed the sweep's `--range` note inline instead of as a finding because the diff does not touch it
