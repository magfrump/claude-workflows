Commit: a8978063

# Architecture Review: feat/runtime-log-trigger-route (pass 2, round-1 fix range)

**Scope:** `git diff aa43fe31..a8978063` excluding `docs/reviews/` (the round-1 fix commit 17b960b7): `scripts/lib/runtime-log.sh`, `scripts/dev-cycle.sh` section 2 and header, `skills/dev-cycle/SKILL.md` step 2, `test/scripts/dev-cycle-runtime-log.bats`, the research doc's Review round 1 section. Writers read for context: `devcontainer-config/cc-sni-proxy.py`, `devcontainer-config/init-firewall.sh` (`compose_dnsmasq_conf`).
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (pass 2, k=1), pass 1's `docs/reviews/architecture-review-2026-12-02.md`, and escalations E1 and E2 in the shared review context (assessed here as F1 and F2).
**Severity mapping:** Structural = Must Fix, Coupling = Must Address, Minor/Informational = Consider. **Legibility-target** names the reader who must be able to see the rule or the dependency after the fix.

Trigger categories: cross-cutting concern (the lib's load moved to section level of the digest's composition root) and public API (the lib's surface changed: `rt_read`/`RT_TEXT` replaced by `rt_open`/`RT_FD`, new `rt_refused`; the caller now reads `RT_LOG`). In scope, full review of the range.

Trust-boundary cross-reference: `docs/reviews/security-review-2026-12-02.md` (Commit: `aa43fe31`) is the newest security review for this branch. Its map names B3 `[repo decision-record text] → [trig | grep -qF fixed path] → [decision to run rt_section]` and B4 `[process environment: DEV_CYCLE_RUNTIME_ROOT / DEV_CYCLE_RUNTIME_UID] → [rt_section prefix/owner]`. F1 sits on B3's transition point; the security review predates this diff, so the boundary may be stale (B3's transition is now a bash match on `$RT_LOG`, not a grep).

## Pass-1 findings: status

| Pass 1 | Status at a8978063 | Evidence |
|---|---|---|
| F1 duplicated path at the dispatch site | Fixed. One literal (`runtime-log.sh:20`); the dispatch matches `$RT_LOG` (`dev-cycle.sh:343`); the header is a pointer (`:94-96`). The way the caller tests "lib loaded" opens a new gap: F1 below. | `[[ -z "${RT_LOG-}" \|\| "$t" != *"$RT_LOG"* ]] \|\| rt_section` |
| F2 writer formats not declared | Fixed as claimed, by a different tie: the bats case at `dev-cycle-runtime-log.bats:155-162` greps the writers' format strings, and lines in none of the proxy's shapes are counted aloud (`runtime-log.sh:76,95-96`). The proxy CONTRACT docstring is unchanged on purpose (enforcement file); the tie is legible at test time rather than read time, which is acceptable. The pins side got the test tie but no runtime count: F2 below. | `grep -qF 'echo "host-record=$name,$ip"' "$REPO_ROOT/devcontainer-config/init-firewall.sh"` |
| F3 per-record lib load, merged reason | Fixed. Loaded once at `dev-cycle.sh:295-300`; the banner now names "a symlink" too. The guard is still a third hand-written copy (extraction was optional; see F4). | |
| F4 `dev-cycle.sh` growth | Partly: 784 at base, 798 now (+14; +1 over pass 1). F4 below. | |
| F5 one decision's reader in the general digest | Unchanged, by design (nothing to do until a second runtime trigger). | |

## Dependency Map

- `scripts/dev-cycle.sh` (composition root) sources `lib/runtime-log.sh` once at the top of section 2 behind the `-f`/`! -L`/`bash -n` guard, and in the per-record loop calls `rt_section` when the captured trigger text contains `$RT_LOG`. The dependency still points orchestrator → lib; the lib uses nothing from `dev-cycle-read.sh`.
- The caller now depends on two lib names: the data constant `RT_LOG` (as both the match string and the "lib is loaded" sentinel) and the function `rt_section`.
- Inside the lib: `rt_section` → `rt_open` (out-parameters `RT_FD`, `RT_WHY`) → one `{ cat; printf '\n\037\n'; cat; } | awk` stream; refusals go through `rt_refused`.
- Out-of-repo data dependencies are unchanged: the proxy log written by `cc-sni-proxy.py` `log()` (`:167`, FAIL wording `:205`) and the pins written by `init-firewall.sh` `compose_dnsmasq_conf` (`:232-283`). A bats case now ties both writers' strings to the test suite at commit time.

## Findings

#### F1. The dispatch infers "the lib is loaded" from the lib's data constant, which the environment can supply

**Severity:** Coupling
**Location:** `scripts/dev-cycle.sh:295-300` and `:343`; `scripts/lib/runtime-log.sh:20`
**Move:** 3 (module boundary), 7 (coupling surface)
**Confidence:** High (executed: see below)
**Legibility-target:** the next maintainer of section 2's loader, and any reader of why a missing lib can kill the whole digest

Evidence:
```bash
# dev-cycle.sh:295-300
rl="$SCRIPT_DIR/lib/runtime-log.sh"
if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then
  # shellcheck source=lib/runtime-log.sh
  source "$rl"
else
  echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: decide any trigger naming a runtime log \"cannot tell\"."; echo
fi
# dev-cycle.sh:343
  [[ -z "${RT_LOG-}" || "$t" != *"$RT_LOG"* ]] || rt_section
```
Probe (copy of `scripts/` with the lib removed, run from the worktree with `RT_LOG=/run/cc-sni-proxy/proxy.log` in the environment; output in the scratch dir `arch/probe-out.txt`): `exit=127`, after the banner at line 45 of the output, `dev-cycle.sh: line 343: rt_section: command not found`. `scrub_reexec` (`dev-cycle-read.sh:142-147`) keeps the environment, so an exported `RT_LOG` reaches the loop.

The guard's two branches do not leave the caller in two distinguishable states: the "not loaded" branch leaves whatever `RT_LOG` the environment held, and `:343` uses `RT_LOG`'s emptiness as the "loaded" test. So the caller depends on a lib-internal fact (that `RT_LOG` is set exactly when `rt_section` exists), and an ambient variable breaks it. The consequence is not a lost section but a dead digest (exit 127 ends every later section, for any project the installed copy serves), against the branch's own "say so once" design. It is loud, so H2 holds, but it is the one path where the lib's absence is not reported in the shape the skill tells the cycle to expect. This also widens B3 (Commit `aa43fe31`, `docs/reviews/security-review-2026-12-02.md` — security review predates this diff; boundary may be stale): the decision to run `rt_section` now takes an environment input that B4 does not list.

**Recommendation:** Let the caller own its load state: set a local flag in the success branch (`rt_ok=1`) and dispatch on `[[ -n "$rt_ok" && "$t" == *"$RT_LOG"* ]]`, or clear `RT_LOG` before the guard; `declare -F rt_section` is an equivalent test. Extend the lib-missing bats case (`dev-cycle-runtime-log.bats:146-153`) to export `RT_LOG`, so it covers the path.
**Security implication:** none moved; the fix removes an unintended environment input from B3's dispatch rather than relocating the crossing.

#### F2. The pins side has no runtime tripwire for a format or version skew, unlike the log side

**Severity:** Coupling
**Location:** `scripts/lib/runtime-log.sh:62-71` (pins parse) and `:92-93` (summary line); writer `devcontainer-config/init-firewall.sh:282`
**Move:** 7 (coupling surface: content coupling to another subsystem's output)
**Confidence:** Medium (the consequence is certain; the likelihood of a skew is low)
**Legibility-target:** the cycle reading the digest when the image's pins file and the installed lib disagree

Evidence:
```awk
# runtime-log.sh:62-63
    !inlog {
      if ($0 !~ /^host-record=/) next
```
```bash
# init-firewall.sh:282
    echo "host-record=$name,$ip"
```
Round 1 gave the log side two guards: the bats writer-string case (source to source, at one commit) and a runtime count of lines in none of the proxy's shapes (`:76,95-96`), which also catches a skew between the running image and the installed lib. The pins side got only the first. The lib reads the image's file, built from whatever commit the image was built at, while the installed digest can be newer or older. If the pins format changes on one side, every line fails `^host-record=` without a count, `named[]` stays empty, every FAIL classes as `no-pin`, and the summary reads `unpinned ...: 0`: the trigger's own number reads as "not fired", which is the silent zero the brief exists to prevent. Refusing on zero `host-record` lines would be wrong: `compose_dnsmasq_conf` legitimately writes none when no pins are configured (`:275-283` loops over an empty `$pins`).

**Recommendation:** Print the pin count in the summary (for example "against N host-record pins for M names"), so zero pins is visible and the cycle can tell "no pins configured" from "pins not recognised" by reading the image's profile; optionally count `host-record=` lines that yield no name or no address as unrecognised, in the same bold shape as the log side. One test with a pins file of only `server=` lines asserts the count prints 0.

#### F3. The two inputs are merged into one stream with an in-band separator line

**Severity:** Minor
**Location:** `scripts/lib/runtime-log.sh:57-61`
**Move:** 7 (coupling between two grammars)
**Confidence:** Medium
**Legibility-target:** whoever next changes the awk program or adds a third input

Evidence:
```bash
# runtime-log.sh:60-61
  { cat <&"$pfd"; printf '\n\037\n'; cat <&"$lfd"; } | LC_ALL=C awk '
    !inlog && $0 == "\037" { inlog = 1; next }
```
The merge makes the pins grammar carry a reserved line (`\037`) and relies on the injected leading `\n` to survive a pins file without a trailing newline. Neither can bite today: the writer emits only directives, comments and `host-record=` lines whose names pass `HOST_RE`, and the extra blank line is skipped by the `^host-record=` test. But the program's mode is now carried in data rather than in awk's own file boundary, and a third input (for example the proxy's allowlist, which F5 of pass 1 anticipates for telling a zone from an exact name) would need a second sentinel. awk can take the two checked fds as file operands (`awk '...' /dev/fd/"$pfd" /dev/fd/"$lfd"` with `FILENAME`/`FNR==NR`), which keeps the stream-from-checked-fds property without an in-band marker. On Linux, opening `/dev/fd/N` reopens the inode already checked, not the path.

**Recommendation:** Consider switching to file operands when the awk is next touched; not needed in this unit.

#### F4. `dev-cycle.sh` is 14 lines over its base, and the loader guard is still a third copy

**Severity:** Informational
**Location:** `scripts/dev-cycle.sh:292-300` (compare with `:651-657` and `:755-763`)
**Move:** 2; S8 (small units)
**Confidence:** Medium
**Legibility-target:** the next author adding a lib-backed digest section

Evidence: `git show de858aa0:scripts/dev-cycle.sh | wc -l` gives 784; the branch gives 798. The call site shrank to 3 lines (`:341-343`), but the section-level loader is 9 lines, a third hand-written instance of the `-f`/`-L`/`bash -n`/`source` idiom (6b at `:651-657`, 7b at `:755-763`). The research doc records the overrun against the brief's size (diff line 13). This is drift, not a breach: S8's no-growth list does not name `dev-cycle.sh`.

**Recommendation:** If F1's fix touches the loader, a shared `load_lib NAME BANNER` helper for the three sites would return the net growth to near zero; otherwise leave it for a cleanup unit.

## What Looks Good

- **One literal, one load.** Pass 1's F1 and F3 are fixed the way the sibling sections (6b, 7b) already work: the lib is sourced once at section level, its absence is announced once, and the dispatch matches on the lib's own `RT_LOG`. The header at `dev-cycle.sh:94-96` is now a pointer, as recommended.
- **The lib's surface got narrower in the right place.** `rt_read`/`RT_TEXT` (the whole file in a bash variable, then into awk through `ENVIRON`) became `rt_open`/`RT_FD`; the text never passes through the caller, and the fd is closed on every refusal path (`:42`, `:55`) and after the stream (`:102`).
- **Format drift is loud on the log side.** The "none of the proxy's shapes" count with five quoted lines turns a changed writer format into visible noise instead of zero, and the writer-strings bats case names the dependency from the writers' side at test time. Keeping `cc-sni-proxy.py` (an enforcement file) unedited for a comment is a proportionate call; the test is the tie that fails.
- **One refusal shape.** `rt_refused` gives every refusal the digest's standard bold "NOT read" form, and the skill's step 2 names the same strings and classes the lib prints (`unpinned`, `pinned`, `no-pin`, `address-unknown`, the two bold counts, the NOT-read line).
- **Unpinned-first ordering** puts the trigger's own pairs above the 30-line cut, so truncation cannot hide the evidence that decides the trigger.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | The dispatch uses `RT_LOG` as the "lib loaded" sentinel; an exported `RT_LOG` with the lib missing kills the digest (exit 127) | Coupling | `scripts/dev-cycle.sh:295-300,343` | High |
| F2 | No runtime count on the pins side: a pins-format skew reads as `unpinned: 0` | Coupling | `scripts/lib/runtime-log.sh:62-71,92-93` | Medium |
| F3 | Two inputs merged with an in-band `\037` line instead of awk file operands | Minor | `scripts/lib/runtime-log.sh:57-61` | Medium |
| F4 | `dev-cycle.sh` +14 lines over base; loader guard is a third copy | Informational | `scripts/dev-cycle.sh:292-300` | Medium |

## Overall Assessment

The round-1 fix improves the structure: one path literal, one section-level load in the shape the digest's other lib-backed sections already use, a narrower lib surface that streams from checked fds, and a test that names the writers' formats. Pass 1's F1-F3 are fixed as claimed. Nothing is Structural. The most important remaining concern is F1: the caller tests the lib's presence through the lib's own data constant, so an ambient `RT_LOG` turns a missing lib from one banner into a dead digest; it is a two-line fix plus one test line. F2 is the pins-side half of pass 1's F2: the log side now fails loudly on drift, the pins side can still read a skew as the trigger's zero, and printing the pin count closes it without refusing the legitimate no-pins state. Both Coupling findings can be fixed in this unit.

## Goal-Alignment Note

The goal is a readable route for decision 039's revisit trigger that never reports an unread or unrecognised input as zero. After round 1 the route holds for every log-side failure and every file-level refusal. F2 is the one remaining way the trigger's deciding number can read 0 without saying why (pins not recognised), and F1 is the one way the lib's absence is not reported in the promised "say so once" shape. Both are inside the brief's scope; F3 and F4 are optional and need no change for this unit to meet its goal.
