Commit: c17bc193

# Architecture Review — feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` (new script, its data and harness files in `runs/claude-version-reprobe/`, its bats file, the research doc)
**Date:** 2026-12-25
**Based on:** the merged fact-check in the shared block (Claims 1 to 14, not re-reported). No security review of this branch exists; the ones in `docs/reviews/` cover other branches, so no trust-boundary cross-reference was made.
**Triggers met:** module structure (new tool), data model (`expected.tsv`, `probes.json`). No file already in the repo is changed.

## Dependency Map

```
watch Q-492 line (separate later change) ──reads──> expected.tsv line 1; script's last line; exit code; `differs:` lines
scripts/claude-version-reprobe.sh
  ├─ runs/claude-version-reprobe/{probes.json, expected.tsv, fakeapi, driver, hook}   (own data and harness)
  ├─ hooks/wiring.json                shape: hooks.PreToolUse[], permissions, {{CLAUDE_DIR}}
  ├─ hooks/guard-trusted-writes.py    run as a hook (public protocol) AND imported for the private _scratch_roots
  └─ Claude Code                      stream-json, refusal wording, AI_AGENT, CLAUDE_CODE_SESSION_ID
```

The direction is right. The volatile tool depends on the stable guard and wiring, nothing depends back on it, and there is no cycle. One `git revert` removes it.

## Findings

#### 1. The stored baseline does not say which guard, rules or probes it was measured with

**Severity:** Coupling
**Location:** `scripts/claude-version-reprobe.sh:195-205` (read), `:233-236` (write); `docs/working/research-2026-12-25-claude-version-reprobe.md:116`
**Move:** 7 (coupling surface), data model
**Confidence:** High
**Legibility-target:** for-author

**Evidence**
- The header written holds one of the baseline's inputs: `put(EXPECTED, "# Claude Code %s\n" % version + ...`
- The check that data and baseline fit compares labels only: `if set(want) != set(plan):`. `plan` is built from the session name and the call label. It leaves out mode, settings, files and content.
- The doc leaves the rest to memory: "**After a change to the guard or to the rules in `hooks/wiring.json`**, a `shipped-*` row may differ for that reason. Run it once with `--record` when the change is meant."

A row's verdict depends on four things: the Claude Code version, `probes.json` (with the harness files), the guard, and `wiring.json`. Only the first is stored.

- **Wrong blame.** If the guard changes and nobody re-records, the next version bump reports `differs ... X against Y`, and the version gets blamed. The guard or wiring had 21 non-merge commits between 2026-12-15 and 2026-12-24, so this is the usual case. The wrong attribution costs the investigation the tool is meant to save.
- **Stale match.** I recorded with the test's `two` session on `"settings": "wiring"`, changed it to `{}`, and ran again. The script printed `match: 5 probes on 9.9.9 came out as on 9.9.9`, exit 0. It compared a different experiment and did not say so. (The stub does not enforce settings. With the real program, changes that move a verdict would show as `differs`, again blamed on the version.)

**Recommendation:** Store a short hash of each input on a second comment line: `probes.json` plus the three harness files, and guard plus `wiring.json`.
- A changed probe hash should be `could not run: ... re-run with --record`, like the label check.
- A changed guard or wiring hash should print one line saying the `shipped-*` and `scratch-folder` rows may differ for that reason.

Keep line 1 as it is, because the watch reads it. This is about five lines, and it turns a remembered step into a checked one (S4, H2).

#### 2. Which changes weaken a guard is a rule about the script's own verdicts, but it lives in watch prose

**Severity:** Coupling
**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112`; `scripts/claude-version-reprobe.sh:161-163`, `:228-230`
**Move:** 2 (responsibility), 7
**Confidence:** High on the split, Medium on the best remedy
**Legibility-target:** for-orchestrator-synthesis

**Evidence**
- The verdict words are defined in the script.
- Their ordering is defined in the text meant for `watching.md`: "file one item for each that weakens a guard (DENIED, BLOCKED or PROMPTED became RAN or LANDED, DENIED or BLOCKED became PROMPTED, BLOCKED became DENIED, ...)".

This adds to Claims 3 and 4: both are symptoms of this split. The table in prose already misses DENIED to OTHER, and it tells the reader to ignore `differs:` lines when the run ends `could not run`. Any new or changed verdict word must be mirrored by hand in a file no test reads. Correcting the sentence fixes today's gap and leaves the cause (S3: one source of truth per rule, never restated; S4: mechanical steps in tested scripts).

**Recommendation:** Let the script classify each difference, for example `weaker:` against `differs:`, and default any pair it does not know to `weaker`. The watch line then shrinks to "file an item for each `weaker:` line, whatever the last line says". If the size cap rules that out here, correct the prose now and note the move as follow-up.

#### 3. The scratch row imports a private function of the guard, and `--record` can store the resulting breakage as the baseline

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:173-178`
**Move:** 7 (content coupling)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** `"print(*[a / b for a, b in g._scratch_roots({'session_id': sys.argv[2]})][:1])"`

This relies on a private name, on its pair return type, and on the current-form folder being first in the list. The guard's own comment plans to drop another form from that list, and nothing in the guard says that anything outside calls the function.

The import itself is the right choice: the brief asks for this function, and a second copy of the formula would be worse. The coupling is also partly guarded. I renamed the function in a copy, and the bats case "the scratch folder: moved differs..." failed.

What the import lacks is a clean failure, which is the structural cause of Claim 7. Loading the guard installs its `sys.excepthook`, which turns any error into a deny and exit 0, so `check=True` never fires. In the same rename experiment the first bats case still passed: `--record` had stored `MOVED`, and the next run called it a `match`.

**Recommendation:** Wrap the body of `find` in `try: ... except Exception: sys.exit(3)`. A caught error never reaches the guard's excepthook, so `check=True` then gives `could not run`. Add a one-line comment at `_scratch_roots` naming this caller in the next change that touches the guard; hook edits are out of scope here.

#### 4. Code the script executes lives in `runs/`, which this repo treats as a record

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:49`, `:124`, `:137`; `runs/claude-version-reprobe/{fakeapi,driver,hook}.py.txt`
**Move:** 4 (layering)
**Confidence:** High on the fact, Medium that it is worth changing now
**Legibility-target:** for-orchestrator-synthesis

**Evidence**
- The size gate leaves out `runs/` because it "holds the record of an eval or review run rather than code the harness ships" (`workflows/pr-prep.md`, step 1a).
- Here 219 lines there are live runtime code. No other file in `scripts/` executes code from `runs/`; the other references are comments, usage examples and tests that read records.

Three effects follow:
- The size count leaves those lines out: 419 counted, 638 with them.
- The `.txt` ending hides them from tools that go by extension.
- A later tidy-up of old `runs/` folders would break a routine tool.

The brief's `Paths:` line prescribes this location, so it is not a build error. Copying from the dated harness was also right: pointing at `runs/edit-deny-probe-2026-12-15/` would tie a live tool to a frozen record.

**Recommendation:** Accept it for this branch. State in the script header that these three files are live code and that these copies, not the dated ones, are the maintained ones. If a second consumer appears, move them to `scripts/lib/`.

#### 5. `shipped-*` settings are built by a second, partial version of the wiring merge

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:106-112`
**Move:** 7, reuse (S3)
**Confidence:** High
**Legibility-target:** for-author

**Evidence**
- The script: `fill = lambda part, folder: json.loads(json.dumps(part).replace("{{CLAUDE_DIR}}", folder))`
- `hooks/lib/wiring-merge.jq` calls itself "The one copy of this program."

I ran both ways of filling the token on today's `wiring.json` with an empty settings file. The `permissions` and `PreToolUse` results are identical, so nothing is wrong now. `scripts/health-check.sh:813` substitutes the same token with `sed`, so there is precedent. Calling the merge program would add a `jq` dependency, and it cannot point the guard at the checkout and the rules at the fake home in one call.

One limit follows from the filter `"guard-trusted-writes" in json.dumps(g)`: a second guard wired later would not be probed, and nothing would say so.

**Recommendation:** No change needed. A half-line in the header, "only this guard's hook group is loaded", is enough.

#### 6. The script ships in the image payload without its data

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:38`, `:49`
**Move:** 3 (module boundary)
**Confidence:** Medium (inferred from the installed layout, not run there)
**Legibility-target:** for-author

**Evidence:** `/opt/claude-workflows` holds `scripts/` but no `runs/`. After the next release an installed copy would look for `/opt/claude-workflows/runs/claude-version-reprobe`. From reading `main()`, it ends in `could not run`, exit 2, which is safe but puzzling.

A related limit: the script measures the checkout's guard, not the installed one the sessions really use. The header already says so ("from this checkout's hooks/").

**Recommendation:** Add "run it from a checkout of this repo" to the usage lines.

## Was an existing mechanism passed over?

No. `scripts/cc-mod-check.sh` is the nearest, with the same shape: throwaway config, real `claude`, separate "wrong" and "cannot tell" exits. It is a launch gate about planted mods with no fake API, and it runs at each image build and session start. Merging a 30-second, 27-session advisory check into it would mix two jobs and slow every launch. The dated probe harness was reused, not rewritten.

## What Looks Good

- The guard is exercised through its public interface, as a hook in a real session. Only the scratch row reaches inside it.
- Probe definitions are data, so a new probe needs no script change.
- Exit codes and the last line form a small, clear contract, and "did not run" is kept apart from "differs".
- `mode-*` rows use a stand-in hook and `shipped-*` rows the real guard. A difference in the first group points at Claude Code alone.
- Dependence on undocumented Claude Code wording is kept in two regular expressions. A rewording falls to OTHER and shows as `differs`.
- The bats file reads the stored `probes.json` and `expected.tsv` together, so label drift between them is caught without a live run.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Baseline does not record guard, rules or probe definitions | Coupling | `scripts/claude-version-reprobe.sh:195-205`, `:233-236` | High |
| 2 | "Weaker" ordering lives in watch prose, not in the script | Coupling | research doc `:112`; script `:161-163`, `:228-230` | High / Medium |
| 3 | Private `_scratch_roots` import has no clean failure; `--record` can store it | Minor | script `:173-178` | High |
| 4 | Live code kept in `runs/` | Minor | script `:49`, `:124`, `:137` | High / Medium |
| 5 | Partial second version of the wiring merge | Informational | script `:106-112` | High |
| 6 | Shipped in the payload without its data | Informational | script `:38`, `:49` | Medium |

## Overall Assessment

The change keeps the system's structure sound: it is a leaf tool with dependencies in the right direction, and it is easy to revert. No finding needs restructuring. The most important concern is finding 1. The tool exists to attribute a change to a Claude Code version, yet its baseline omits the other inputs that can cause the same difference, and those change more often than the version. Findings 1 and 3 are fixable in place in about ten lines. Finding 2 is best settled together with Claims 3 and 4.

**Checks run** (in my scratch folder, stub `claude` only): the bats file as is (8 of 8 pass), with `_scratch_roots` renamed (7 of 8 pass), and with a probe definition changed after recording. I did not run the script against the real program, and I left no process running.

## Goal-Alignment Note

- **Success criterion:** "a markdown report, first line `Commit: c17bc193`, structured per the architecture-review skill."
- **Answered:** what the script depends on, who depends on it and through which formats, and whether an existing mechanism should have been reused (no).
- **Out of scope:** correctness of single verdicts (Claims 1, 2, 6), security, performance, flag naming, and the later dev-cycle change.
- **Escalate:** findings 1 and 2 to the orchestrator, with finding 2 merged into the fix for Claims 3 and 4. The added lines count against a size already at 419.
