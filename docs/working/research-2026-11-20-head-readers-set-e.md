# Research: `| head` readers under `set -e` and `pipefail`

Brief: `docs/working/briefs/2026-11-20-head-readers-set-e.md`. Branch: `fix/head-readers-set-e`. Follows `docs/working/research-2026-11-20-pipefail-grep-q.md` (the `grep -q` loop), whose site table and method this reuses.

Failure-pattern grep: `rg -n -i -e pipefail -e sigpipe -e 'head -1' -e 'set -e' docs/failure-patterns.md` -> FP-009, FP-129, FP-175, FP-182. FP-175 (SIGPIPE 141 under pipefail misread as a result, fixed by removing the pipe) is this mechanism and fix; FP-182 (an optional read under pipefail and set -e ends the script) is this symptom.
Failure-pattern skip: FP-175 already names the mechanism, cause (exit-code-overloaded) and fix shape (remove the pipe), and FP-182 the abort symptom; these three sites are more instances of the pair, so a new entry would duplicate them.

## Mechanism, measured

`x=$(producer | head -1)` under `set -euo pipefail`: `head` exits after its first line; if the producer writes again afterwards it dies of SIGPIPE, the pipeline's status is 141, the assignment fails and `set -e` ends the script. Bash does not pass `-e` into a command substitution, but the assignment's own status is the substitution's, so the parent stops. A site inside an `if` or `||` condition does not stop, and `|| true` masks the status (the captured output stays correct: head printed its line).

How much output it takes depends on how the producer writes. Probes in the sandbox (scratch scripts, bash 5, 30 to 100 runs each):

| Producer | Output after the first line | Aborts |
|---|---|---|
| `sed -n 's/…//p' file \| head -1` (stdio-buffered, 4 KiB writes) | 3 KB of matching lines | 0 of 100 |
| same | 13 KB | 76 of 100 |
| same | 53 KB / 100 KB / 268 KB | 94 / 96 / 100 of 100 |
| `printf '%s\n' "$x" \| awk '… exit'` (one write of the whole string) | 29 KB | 0 of 50 |
| same | 68 KB | 1 of 50 |
| same | 145 KB | 50 of 50 |
| fixed forms (`sed -n '/re/{s///p;q;}' file`, `awk … <<< "$x"`) | 268 KB / 145 KB | 0 |

So a buffered producer is at risk from a few KiB of output past the first line; a single-write producer only past one pipe buffer (64 KiB). The fixed `sed` still exits 2 on an unreadable file (probed), so a producer failure stays visible (H2).

## Sites

Files under `scripts/` and `scripts/lib/` with `set -e` and `pipefail`: `archive-working-docs.sh`, `board.sh`, `build-loop.sh`, `confine-tests.sh`, `dev-cycle.sh`, `flag-removal-candidates.sh`, `health-check.sh`, `paper-queue.sh`, `questions.sh`, `run-tests.sh`, `self-improvement.sh`, `skill-usage-report.sh`, plus the libraries they source. Line numbers are at the base commit 21990ee9 (at the branch tip the fixed sites are `self-improvement.sh:1700` and `:1703` and `dev-cycle.sh:571`) (`lib/si-functions.sh`, `lib/si-morning-summary.sh`, `lib/md-utils.sh`; `lib/dev-cycle-read.sh` sets pipefail locally and has no `| head`). Search: `rg -n '\|\s*head\b|\|\s*sed -n' scripts`, `rg -n '^\s*(head|sed -n)\b' scripts` (continuation lines), `rg -n "\|\s*awk\b[^|]*exit|\|\s*grep -[a-zA-Z]*m" scripts` and `rg -n '\|\s*(IFS=\S*\s+)?read\b' scripts`. Every hit is below.

| Site | Producer can write > one buffer? | Verdict |
|---|---|---|
| `self-improvement.sh:1695` `CR_REPLICATION=$(sed -n 's/^\*\*Replication:\*\* *//p' "$CR_FC_REPORT" \| head -1)` | yes: the report is agent-written and unbounded; a few KiB of `**Replication:**` lines suffice (buffered sed) | fix: `sed -n '/re/{s///p;q;}'`. Bats case |
| `self-improvement.sh:1699` `CR_FC_COMMIT=$(sed -n -e …Commit… "$CR_FC_REPORT" \| head -1 \| tr …)` | yes, same report, `Commit:` lines | fix: each `-e` gets `{s///p;q;}`, so the first line matching either form wins, as before. Bats case |
| `dev-cycle.sh:568` `r="$(printf '%s\n' "$open_q" \| awk '… exit')"` in `s5_list`, called plain under `set -e` | yes: `questions.sh open` output, one line per open entry; past ~650 long entries | fix: `awk … <<< "$open_q"` (the pipefail loop's here-string). Bats case |
| `self-improvement.sh:883`, `:933`, `:1918` `claude -p … \| … \| head -1) \|\| true` | yes (model output) | safe: `\|\| true` masks the 141 and head's line is kept; masking a `claude` failure there is the existing design |
| `self-improvement.sh:824` `head -1 file \| grep -qi` | head is the writer, one line | safe (the grep -q loop's table) |
| `health-check.sh:555` `head -1 "$wf" \| grep -q` | head is the writer, one line | safe (the grep -q loop's table) |
| `run-tests.sh:225` `… \| sort -r \| sed -n 1p` | sed reads all input | safe: no early exit (its comment says so) |
| `run-tests.sh:335` `head -15 "$f" \| grep -m1 … \|\| true` | 15 lines, one write | safe: one write, and masked |
| `board.sh:87` `grep -a -m1 … <<< "$1" \|\| head -n1 <<< "$1"` | here-strings | safe: no pipe (fixed by the grep -q loop) |
| `health-check.sh:160`, `:199` `echo "$yaml" \| sed -n '…'` | sed reads all input | safe: no early exit |
| `health-check.sh:856` `grep -oE … <<< "$raw_verified" \| head -1` | `raw_verified` is one field line (`_freshness_field`'s awk prints one line and exits) | safe: a few dates at most, one write |
| `lib/md-utils.sh:29-30` `extract_yaml_frontmatter \| sed -n "s/^field://p" \| head -1 \| …` (via `health-check.sh:556`, `:930`) | sed writes only lines that start with the field name, a few bytes in a frontmatter block | safe: no realistic large output. A `q` in that sed would instead SIGPIPE the awk upstream, so the fix shape does not fit here |
| `lib/si-morning-summary.sh:281` `… \| sort … \| head -3)` | one line per distinct gate name, each with its comma-joined task list: a few KB for a round | safe: sort writes once, far under a buffer |
| `lib/si-morning-summary.sh:740` `grep … \| sed … \| head -1) \|\| true` | small, and masked | safe |
| `lib/si-morning-summary.sh:761` `jq … \| head -1) \|\| failing_gate="unknown"` | failing gate names of one task, a handful | safe: small output; a 141 would overwrite the value with "unknown", never abort |
| `lib/si-morning-summary.sh:871` `printf "$raw" \| grep -oE '{…}' \| head -1 \|\| judgment=""` | grep reads all of `raw`; its output is the matching JSON objects, one in practice | safe: small output; a loss would read as no judgment, the existing fallback |
| `lib/si-morning-summary.sh:1336` `jq -c … "$log" \| head -1)` in `_check_metric_logged`'s fallback | yes (usage.jsonl) | safe: the fallback runs only without pre-aggregation (tests), the function is only called as an `if` condition (errexit off), and `matches` keeps head's line |
| `archive-working-docs.sh:111` `git grep -l … \| head -3 \| paste … \|\| true` | yes | safe: masked, output kept (three citers) |
| `flag-removal-candidates.sh:147` `… \| sort -u \| head -5 \|\| true` | small, masked | safe |
| `dev-cycle.sh:279`, `:654` `printf … \| sed -n '1,30p'` / `'1,20s/^/…/p'` | sed reads all input | safe: no early exit |
| `dev-cycle.sh:342`, `:343` `grep -oE … <<< "$row" \| head -1 \|\| true` | one table row | safe: small and masked |

Out of scope (neither `set -e` nor `pipefail`): `hooks/` (the grep -q loop's table lists them) and `scripts/d6.sh` (pipefail, no `set -e`, no `| head`).

## Design

- Fix shape for the two `sed | head -1` sites: let sed stop at its first match (`/re/{s///p;q;}`). Alternatives: `head -1 <<< "$(sed …)"` (two processes, same result), `awk '…{print; exit}' file`, or masking with `|| true` (the brief forbids it: it would also hide an unreadable report). sed with `q` dominates: one process, the regex unchanged, and a read failure still exits 2. Path A (one option dominates), no divergent-design pass.
- `dev-cycle.sh:568`: the here-string (S3: the shape the pipefail loop chose). Path A.
- Each fixed site carries a comment naming FP-175. No refactor beyond the fixed lines (brief, out of scope).

## Tests

- `test/code-review-gate.bats`: two cases on the Gate 1h slice (the existing `run_gate_1h` harness, which sources `self-improvement.sh` and so runs under `set -euo pipefail`). The stub writes a fact-check report whose header is followed by about 200 KB of `**Replication:**` lines (site 1695) or `Commit:` lines (site 1699); each asserts exit 0 and the note that proves the first line was read. On the old `self-improvement.sh` both exit 141 (verified by restoring it).
- `test/scripts/dev-cycle.bats`: Q-010 then 1500 long open entries (about 150 KB of `questions.sh open` output) and a Now item naming Q-010; asserts exit 0 and the item listed as held by Q-010. On the old `dev-cycle.sh` it exits 141.
- Touched suites (`code-review-gate`, `scripts/dev-cycle`, `scripts/self-improvement-smoke`): 138 ok, none not ok. `scripts/hermeticity-lint --root .`: exit 0.
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suites ran plain, backed by the lint.
- `scripts/health-check.sh` on the branch: the first run failed one case, `test/skills/code-review-factcheck-replication.bats` "the merged-report header mandates the fields Gate 1h parses", which pins Gate 1h's sed text; it now pins the new expressions (commit eef227d6). The rerun: exit 0, "All checks passed." (2766 bats cases ok, none not ok). Comment-only edits from review followed; the touched suites were rerun after them.
- No changed file is in `hooks/live-verify-gate.sh`'s enforcement or host-tool sets (the commit was not refused), so no trailer is needed.

## Review

One fresh reviewer subagent, given the diff and the brief, not this doc's conclusions. No blocking findings. It re-ran the three new cases against the old scripts (all 141), checked the sed rewrites against the old output on edge fixtures (identical), and re-scanned `scripts/` following continued lines (no missing site). Should-fixes: this doc's unfilled health-check and review lines, and the doc and brief status not yet committed (both done here). Nits applied: line numbers marked as base-commit, the test's "about 200 KB" (really over 250 KB), the source comment's "unreadable report" (the `[ -r ]` guard comes first, so it now says a sed read error), the `:281` and `:761` row notes, and the missing `health-check.sh:555` row. Noted, no change: the >64 KiB here-string goes through a temp file in bash 5.1+, the same trade the pipefail loop accepted.
