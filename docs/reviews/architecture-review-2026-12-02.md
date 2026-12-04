Commit: aa43fe31

# Architecture Review: feat/runtime-log-trigger-route (pass 1)

**Scope:** `git diff de858aa0...HEAD` (HEAD aa43fe31): new `scripts/lib/runtime-log.sh`, its call site in `scripts/dev-cycle.sh` section 2, `skills/dev-cycle/SKILL.md`, `test/scripts/dev-cycle-runtime-log.bats`, and the research doc. Writers read for context: `devcontainer-config/cc-sni-proxy.py`, `devcontainer-config/init-firewall.sh`.
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (k=1), plus the escalations in the shared review context. Escalation 2 (the duplicated path literal) is assessed here as F1.
**Severity mapping:** Structural = Must Fix, Coupling = Must Address, Minor/Informational = Consider. **Legibility-target** names the reader who must be able to see the rule or the dependency after the fix.

Trigger categories: module structure (a new lib) and a cross-cutting concern (a new read outside the repo, wired into the digest's composition root). Both are in scope, so this is a full review.

Trust-boundary cross-reference: no `docs/reviews/security-review-*.md` exists for this branch yet. The newest files on disk are about other branches (for example `security-review-2026-12-02-live-verify-wording-final.md`), and none of their boundary labels fall on these files. No finding below moves a trust-boundary crossing, so the cross-reference does not apply.

## Dependency Map

- `scripts/dev-cycle.sh`, the digest's composition root, sources `lib/runtime-log.sh` lazily inside section 2's per-record loop. It does so only when a record's `## Revisit triggers` text contains the proxy-log path, and it calls `rt_section`. Dependencies point from the orchestrator toward the lib. The lib depends on nothing in the repo: it uses no helper from `dev-cycle-read.sh`, only bash, `stat`, `cat` and awk. Its output passes through the digest's existing scrub re-exec.
- Data dependencies leave the repo, and they are the real coupling here. The lib reads two files written by the image payload:
  - the proxy log, written by `cc-sni-proxy.py` `log()` (lines 167-169) with the FAIL wording at line 205;
  - the pins file, written by `init-firewall.sh` `compose_dnsmasq_conf` (lines 276-282, with names checked against `HOST_RE` at line 135).

  The lib re-parses both formats on its own. Nothing in the repo shares those grammars between writer and reader.
- Exported surface of the lib: the constants `RT_LOG` and `RT_PINS`, the functions `rt_read` and `rt_section`, the result globals `RT_TEXT` and `RT_WHY`, and the env inputs `DEV_CYCLE_RUNTIME_ROOT` and `DEV_CYCLE_RUNTIME_UID`. Everything carries the `RT_`/`rt_` prefix, and nothing cycles back into `dev-cycle.sh`.

## Findings

#### F1. The proxy-log path is written out a second time at the dispatch site, and if the two copies drift the evidence disappears without a word

**Severity:** Coupling
**Location:** `scripts/dev-cycle.sh:334`, `scripts/lib/runtime-log.sh:17`, also `scripts/dev-cycle.sh:94-97`
**Move:** 7 (coupling surface); S3 (one source of truth per rule)
**Confidence:** High
**Legibility-target:** whoever next edits `RT_LOG`, or the decision-039 record's path, without knowing that `dev-cycle.sh` holds a copy

Evidence:
```bash
# scripts/lib/runtime-log.sh:17
RT_LOG=/run/cc-sni-proxy/proxy.log
# scripts/dev-cycle.sh:334
  if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then
```
The lib states that "the two paths are fixed here" (runtime-log.sh:7), but the predicate that decides whether the lib runs at all has its own literal copy. The header at dev-cycle.sh:94-97 restates both paths and the four class names a third time. The copy at :334 is needed today only because the lib is sourced after the match, so `RT_LOG` is not defined yet when the grep runs.

If `RT_LOG` changes and :334 does not, a record that names the new path matches nothing. The digest then prints neither the evidence nor the "**Runtime evidence was NOT read**" banner, because that banner sits inside the matched branch. The failure is silent, which is the opposite of the fail-closed stance in H2 that the rest of the lib takes. The bats case at `test/scripts/dev-cycle-runtime-log.bats:104-105` checks the lib's literal line but never ties it to the dispatcher, so the test approves the duplicate instead of catching drift.

The sibling sections give a clear template for the fix. 6b (`dev-cycle.sh:651-660`) and 7b (`:754-762`) source their libs once, at section level, and print their "NOT checked" banner unconditionally when the lib is missing.

**Recommendation:** Source `lib/runtime-log.sh` once at the top of section 2, using the same missing/symlink/parse guard and printing its banner there when the guard fails. Then match with `grep -qF -- "$RT_LOG"` in the loop, or behind a `rt_wanted` predicate in the lib. Cut the header at :94-97 down to a pointer to the lib, as 6b's header line does. That leaves one literal, and the banner no longer depends on a second copy matching.

#### F2. The lib keeps its own copies of two formats that the image's writers own, and the proxy's contract comment does not list it as a reader

**Severity:** Coupling
**Location:** `scripts/lib/runtime-log.sh:61-80`; writers at `devcontainer-config/cc-sni-proxy.py:166-169,205` and `devcontainer-config/init-firewall.sh:135,278-282`
**Move:** 7 (coupling surface: content coupling to another subsystem's output format); 3 (module boundary)
**Confidence:** High for the missing contract, Medium for how likely a wording change is

Evidence:
```python
# cc-sni-proxy.py:166-169
    """One line per decision. CONTRACT: init-firewall.sh's verification probe greps
    this log for `REJECT sni=<name> orig_dst=<ip>:<port>` — keep that field order and
    spelling stable, or change the probe in the same commit."""
```
```awk
# runtime-log.sh:72, :75-76, :65
    !/FAIL sni=/ { next }
      ok = $1 ~ /^[0-9][0-9][0-9][0-9]-.../ && $2 == "FAIL" \
        && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/
        for (j = 1; j <= m; j++) if (F[j] ~ /[a-z]/ && F[j] !~ /:/) {
```
**Legibility-target:** whoever edits the proxy's `log()`/FAIL wording or `compose_dnsmasq_conf`. They read the writer's CONTRACT comment and find only `init-firewall.sh` listed.

The lib parses the proxy's FAIL line and the resolver's `host-record=` line with grammars written separately from the writers'. It recognises names in the pins file by a `[a-z]` heuristic, where the writer's format is positional. Escalation 1 shows the drift has already happened: the lib's `sni=[a-z0-9]…` and case-sensitive name matching disagree with `HOST_RE` and with the proxy lower-casing names, and a would-be trigger reads as `no-pin`.

The consequences are not all loud. A shape change in the fields after `FAIL sni=` surfaces as the "unclassified" count. A change to the literal `FAIL sni=` filters out every line at :72 and prints `FAIL lines: 0 of N lines`, which is the silent zero the design set out to rule out. The only writer-side contract names a different consumer and a different verb (REJECT), so nothing in the writer warns an editor.

**Recommendation:** Add `scripts/lib/runtime-log.sh` to the proxy's CONTRACT docstring for the `FAIL sni=<name> orig_dst=<ip>:<port>:` shape, and do the same in a comment above `compose_dnsmasq_conf`'s `echo "host-record=$name,$ip"`. Add one test that feeds `rt_section` lines in the writers' real shape, either from `compose_dnsmasq_conf` output or a fixture shared with `test/test_cc_sni_proxy.py`, so a change on either side fails a test. Parse `host-record=` positionally (name, then address) to match the writer, and leave escalation 1's case rule to the correctness reviewers.

#### F3. A third copy of the "source a lib beside me" guard, run once per matching record, with a coarser message than the two earlier copies

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:335-341` (compare with `:651-656` and `:754-762`)
**Move:** 2 and 7; S3 (one code path per job)
**Confidence:** Medium
**Legibility-target:** the next author who adds a lib-backed digest section

Evidence:
```bash
# dev-cycle.sh:335-337
    rl="$SCRIPT_DIR/lib/runtime-log.sh"
    if [[ ! -f "$rl" || -L "$rl" ]] || ! bash -n -- "$rl" 2>/dev/null; then
      echo; echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script or does not parse: decide \"cannot tell\"."
```
This is the third hand-written copy of the `-f`/`-L`/`bash -n`/`source` idiom. 6b and 7b each print separate "is missing" and "does not parse" reasons; this copy merges them into one sentence, so the three sites have already started to diverge. Because the guard sits inside the per-record loop, two records that name the log would re-run `bash -n` and re-source the lib. That costs little, but it is the only lib in the digest loaded per item rather than per section.

**Recommendation:** Folding into F1's fix (one load at section level) removes the per-record load. Extracting a small `load_lib NAME BANNER` helper for all three sites is optional and fits better in a later cleanup than in this unit.

#### F4. `dev-cycle.sh` grows again even though the logic was moved into a lib

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:94-97,333-343` (784 to 797 lines)
**Move:** 2; S8 (small units)
**Confidence:** Medium
**Legibility-target:** the S8 size check on the next unit that touches `dev-cycle.sh`

Evidence: `git show de858aa0:scripts/dev-cycle.sh | wc -l` gives 784, and the branch gives 797. The research doc (line 39) names the placement as "a new lib … rather than growing `dev-cycle.sh` (784 lines)".

The research doc's placement choice is the right one, and the lib is 95 lines. Even so, 13 of the 15 added lines land in a file already about twice the ~400-line guideline: the restated header (F1) and the guard (F3). S8's explicit no-growth list names only `cc-isolated.sh` and `install.sh`, so this is drift, not a breach.

**Recommendation:** After F1, the call site should be about 3 lines and the header 1, keeping `dev-cycle.sh` close to its pre-branch size.

#### F5. A reader for one decision's evidence is hard-wired into the general cross-project digest

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:333-343`; `scripts/lib/runtime-log.sh:17-18`
**Move:** 8 (extension points)
**Confidence:** Medium
**Legibility-target:** the author of the next "revisit if this runtime file shows X" trigger

The digest "acts on $PWD's git repo … so the installed copy serves any project" (dev-cycle.sh:101-102). This branch adds an evidence reader specific to one decision, gated on one literal. That is pragmatic for a single case, and repo text controls only whether it runs, not what it reads, which is the right boundary. The pattern it sets, though, is that each future runtime-evidence trigger adds another literal, another lib and another `if` in section 2's loop.

**Recommendation:** Nothing to do now. If a second runtime trigger arrives, turn the dispatch into a small registry inside the lib, in the style of the `mig` lines in `lib/migrations.sh`: a fixed path, an evidence function and the trigger text that selects it. The dispatcher then stays closed to edits.

## What Looks Good

- **Placement and dependency direction.** The new behaviour lives in its own 95-line lib that the composition root depends on, never the other way round. The lib needs nothing from `dev-cycle-read.sh`, so it can be swapped or deleted with one `git revert` (S8).
- **Repo text selects, constants decide what is read.** The paths are constants in the lib and never come from record text. That keeps the cycle's "no general read outside the repo" boundary intact (research doc line 18).
- **Fails closed with a reason.** `rt_read` reports `RT_WHY` instead of returning empty text, and `rt_section` prints "Not readable … cannot tell" instead of a zero. The lib-missing branch also prints a banner, consistent with 6b and 7b (H2), apart from the drift gap in F1.
- **Namespaced globals.** `RT_`/`rt_` on every name avoids collisions in a script that sources several libs into one namespace.
- **The test seam announces itself.** `DEV_CYCLE_RUNTIME_ROOT` is printed in bold when active, and `DEV_CYCLE_RUNTIME_UID` does nothing without it. The production default (owner uid 0) is exercised by a test (`dev-cycle-runtime-log.bats:94-97`).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | The proxy-log path is copied into the dispatch site; drift loses the evidence silently | Coupling | `scripts/dev-cycle.sh:334` vs `scripts/lib/runtime-log.sh:17` | High |
| F2 | The lib keeps its own copies of the writers' log and pins formats; the proxy CONTRACT omits it | Coupling | `scripts/lib/runtime-log.sh:61-80`; `cc-sni-proxy.py:166-169,205`; `init-firewall.sh:278-282` | High / Medium |
| F3 | A third copy of the lib-load guard, run per record, with a merged reason | Minor | `scripts/dev-cycle.sh:335-341` | Medium |
| F4 | `dev-cycle.sh` grows from 784 to 797 lines despite the lib extraction | Minor | `scripts/dev-cycle.sh:94-97,333-343` | Medium |
| F5 | A reader for one decision's evidence is hard-wired into the general digest | Informational | `scripts/dev-cycle.sh:333-343` | Medium |

## Overall Assessment

The change keeps the system's structure sound and mostly follows it: a small, self-contained lib, dependencies pointing the right way, constants that repo text cannot steer, and fail-closed reporting. Nothing is Structural.

The most important concern is F1. The path that defines the lib's whole job is restated at the call site, and if the copies drift the only safeguard (the NOT-read banner) is skipped too. The fix is local: load once at section level, as 6b and 7b already do, and match on `RT_LOG`. That also takes care of F3 and most of F4.

F2 is the deeper coupling. The lib consumes two image-side formats that are not declared as contracts for it, and escalation 1 shows they have already diverged. A contract comment on each writer and one shared-shape test make the dependency visible from the writer's side. Both Coupling findings can be fixed in this unit.

## Goal-Alignment Note

The goal is to give decision 039's revisit trigger a readable route in the dev-cycle digest that never reports an unread file as zero. The branch achieves this for the paths and formats as they stand today. The two Coupling findings are about keeping it true. F1 covers a path change on the repo side, and F2 covers a wording or case change on the image side. In both cases the route would go back to reporting nothing or zero, without warning, which is exactly the failure the brief exists to prevent. None of the findings asks for scope beyond the brief.
