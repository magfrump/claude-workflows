Commit: f7e5292e
Loop-pass short-circuit: used at f7e5292e

# Code Review Rubric

**Scope:** test/guides-paste-check, main...f7e5292e (merge base 7280404f: `test/guides-paste-check.py`, `test/guides-paste-check.bats`, four guides, one research doc, 8 commit messages) | **Reviewed:** 2026-11-25 | **Status: 🟡 CONDITIONAL PASS** — 0 amber item(s) awaiting resolution; pass 1 short-circuited at a red that is now fixed, so no critic has reviewed the branch yet and pass 2 follows

This file is named after the brief's stem, not the branch slug, because a build-loop branch may add only reviews named for its brief. Reviewers return their reports as messages (their files would be reviews that are not this unit's own), so this rubric is the record. Delivery mode: one frozen shared-context file per pass with the diff inlined (inline-diff-only, about 21k tokens); enclosing files read by each agent.

Iteration 1 of 3 (loop pass, whole branch at f7e5292e): one code-fact-check agent (opus, k=1), 53 claims: 35 Verified, 9 Mostly accurate, 7 Incorrect, 2 Unverifiable. One Incorrect is behavioural (R1), so the pass short-circuited: the security, performance and api-consistency critics did not run and run in pass 2 over the whole branch. Fixed in 2733a638 (helper and suite), 958a7694 (README) and 757a8310 (research doc). Fix-drift check (`scripts/lite-review.py --mode fix-drift`, f7e5292e..757a8310): one Medium "unverified claim" on `guides/README.md` (that the helper knows the tags `json`, `markdown`, `python` and `yaml`); it checks out against `OTHER_TAGS` in `test/guides-paste-check.py`, no edit. Size after the fixes: 483 code lines against main.

Not run: `tech-debt-triage`, whose size trigger (over 500 changed lines) the branch meets only through its 531-line research doc; the code and guides are under 500 lines and the critic is advisory.

Tokens: pass 1 fc 217k.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

"Doc" is `docs/working/research-2026-11-25-guides-paste-check-test.md`.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | The helper's header said "Exit: 0 every block passes, 1 a block fails or is not classed, 2 nothing was pasted", and the Doc's failure-mode table said a moved directory exits 2. A missing directory raised `FileNotFoundError` from `os.listdir(args.guides)` and exited 1 with a traceback (a file path likewise); a directory whose only fences are unclassed exits 2, not 1; `--timeout 0` and `-1` were accepted and failed every block. | Fact-check | Incorrect (high), behavioural | fact-check (pass 1 claims 39, 13) | `test/guides-paste-check.py:19,188` at f7e5292e | for-author | — | Fixed (2733a638: an unreadable directory is exit 2 with a message; `--timeout` below 1 is a usage error; the header says 2 wins "whatever else failed"; a bats case covers the missing directory and `--timeout 0`) |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. Each must carry a resolution or a **qualifying author note**. A qualifying note
does not just explain the finding — it records where the deferred work will be found
again, so a yellow finding cannot get lost in the codebase: either (a) a **discoverable
TODO** — a `TODO` comment in code at the finding's site, or a tracked follow-up entry
(issue, `docs/working/questions.md` entry, or similar) the note links to — or (b) a
**concrete revisit trigger** — a named, observable condition under which the finding must
be reopened (e.g. "if this handler starts accepting user uploads", "if p99 > 200ms"). A
note with neither ("known, acceptable for now") is not qualifying; the row stays open for
[next-action derivation](chat-synthesis.md#next-action-derivation).

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The helper's header said "No command from a guide runs", "a relative path in the block is a stub file that logs" and "a literal absolute path is a function that logs", and named one gap (a path built from a variable). By execution: a relative path with `..` got no stub (`if '..' not in w.split('/'):`) and ran the real file while the block passed; the literal absolute forms `/usr//bin/id`, `` `/usr/bin/id` ``, `{/usr/bin/id -u}`, `/usr/bin/[i]d`, `/usr/bin/ech?` and `/usr/bin/{echo,x}` ran real binaries; a redirect to a variable-built absolute path wrote for real. The suite header ("zsh runs the helper's logging stubs in place of a guide's commands"), the comment above the stub loop and the Doc's guard cell said the same. No current guide block uses these forms. The fact-check escalated this to the security critic, which had not run (short-circuit); it runs in pass 2. | Fact-check | Incorrect (high), comment and doc | fact-check (pass 1 claims 38b, 38c, 32b, 14; 42 Mostly accurate) | for-author | — | Fixed (2733a638: the forms are now stubbed or the block is refused, with bats cases and two mutation checks; the header lists what is contained, refused and neither. 757a8310: Doc) | — |
| A2 | `guides/README.md:5` told authors to tag a fence "`text` or the file's language"; only `json`, `markdown`, `python`, `text` and `yaml` are known, and `toml`, `js`, `diff` or `ini` fail as not classed. Escalated to the api-consistency critic, which runs in pass 2. | Fact-check | Incorrect (high), doc only | fact-check (pass 1 claim 26) | for-author | — | Fixed (958a7694) | — |
| A3 | `guides/README.md:5`: "pastes every shell block into zsh and fails on one that runs differently there"; one `bash` block is on the left-out list, and the check also fails a block it cannot model or whose fence is not classed. | Fact-check | Mostly accurate | fact-check (pass 1 claim 27) | for-author | — | Fixed (958a7694) | — |
| A4 | The helper's pass rule said "get the same zsh errors"; only stderr lines holding `zsh: ` are compared, so an error a function or builtin prints under its own name is not (`typeset +r PATH` passes). The Doc's "A block that sets `PATH` fails as not modelled" holds at top level only. | Fact-check | Mostly accurate | fact-check (pass 1 claims 37, 8) | for-author | — | Fixed (2733a638: the header says which lines count; 757a8310: Doc) | — |
| A5 | `NOT_PASTED` labelled `subtraction-checklist.md`'s "After merge:" block "a diagram"; it is a numbered checklist. | Fact-check | Mostly accurate | fact-check (pass 1 claim 41) | for-author | — | Fixed (2733a638) | — |
| A6 | Doc, "What exists": the `rg` for author guidance "finds only" two lines; it finds three, one a false hit (`cc-isolated-usage.md:14`). | Fact-check | Mostly accurate | fact-check (pass 1 claim 6) | for-author | — | Fixed (757a8310) | — |
| A7 | Doc, test specification: "exit 2 each, with "nothing was checked""; bad usage exits 2 with argparse's usage line, not that message. | Fact-check | Mostly accurate | fact-check (pass 1 claim 12) | for-author | — | Fixed (757a8310) | — |
| A8 | Doc, "For the dev cycle" item 3: "a second suite case could point it elsewhere"; pointed at another directory the helper fails on 22 stale list entries and prints a `guides/` prefix. | Fact-check | Mostly accurate | fact-check (pass 1 claim 24) | for-author | — | Fixed (757a8310) | — |
| A9 | Doc, "For the dev cycle" item 5: called the security-checkup sweep one of the blocks the earlier unit's item 6 lists; it is a block of the same kind, not one of those three. | Fact-check | Mostly accurate | fact-check (pass 1 claim 25) | for-author | — | Fixed (757a8310) | — |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Doc, Tests: "240 runs of the helper … 240 exit 0" was not re-run by the reviewer (it would load a shared machine). | fact-check (pass 1 claim 19) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: taken on record; the suite ran clean in every reviewer run |
| C2 | Doc, Tests: the 13-suite runner total (671 ok) and the health check (2966 ok, 783 s) were not re-run by the reviewer (the review rules forbid the full gate on a shared machine). | fact-check (pass 1 claim 20) | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: taken on record; the health check is re-run before the handoff |
| C3 | Suite: case 3's "a pattern" assertion matches any `zsh error only with comments off: zsh: ` line (the text is `unknown file attribute: i`); case 5's "target file absent" assertion holds by construction, since the block is refused before zsh starts. | fact-check (pass 1 claim 36, noted under a Verified verdict) | Informational | for-author | — | Acknowledged: the generic match is deliberate (zsh's wording for a bad glob qualifier varies with the word); the absent-file assertion stays as the proof that "refused" means not run |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

No rows: ✅ rows are terminal-pass output, and this pass short-circuited.

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1; the diff touches no enforcement file, so mechanic 7 does not force it. The fact-check's escalation of A1 to it is carried to pass 2 |
| performance-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1 |
| api-consistency-reviewer | loop-pass short-circuit (behavioral red confirmed) | R1. The fact-check's escalation of R1 and A2 to it is carried to pass 2 |

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
