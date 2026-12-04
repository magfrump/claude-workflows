Commit: 201a4f87

# API Consistency Review — feat/runtime-log-trigger-route (final confirming pass)

**Scope:** whole branch, `git diff de858aa0...201a4f87` excluding docs/reviews; commit messages `de858aa0..201a4f87`
**Date:** 2026-12-02
**Based on:** docs/reviews/code-fact-check-report.md (merged, k=3); earlier passes docs/reviews/api-consistency-review-2026-12-02.md and -pass2.md; rubric docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md

## Baseline Conventions

- **Unread-input lines are bold, say NOT, and carry an em dash and a reason**: `**Decision log revisit triggers were NOT checked** —` (scripts/dev-cycle.sh:402), `**Watched questions were NOT checked** —` (:434), `**Out-of-loop landings were NOT checked** —` (:654, scripts/lib/landings.sh:59), `**Migrations were NOT checked** —` (:759). Skill step text names each such line and the verdict it implies (skills/dev-cycle/SKILL.md:609, :675).
- **Truncated lists end with `… N more`** (Unicode ellipsis): scripts/dev-cycle.sh:291, scripts/lib/landings.sh.
- **Test-only env variables** use the `DEV_CYCLE_` prefix and a comment "exists only so tests can …" (`DEV_CYCLE_TODAY`, dev-cycle.sh:158; `DEV_CYCLE_SCRUBBED`, lib/dev-cycle-read.sh:41). Image-path overrides in other scripts use the `CC_` namespace, one path each (`CC_SNI_RUN_DIR`, `CC_DNSMASQ_CONF`).
- **Lib entry points** are `<topic>_section` with upper-case module globals (`landings_section`, `LANDING_CODE`, scripts/lib/landings.sh).
- **Header comment block** of dev-cycle.sh is wrapped under ~80 columns; the base (de858aa0) wrapped the "Section 6b" sentence at 75/74 columns.
- **Writer contracts**: cc-sni-proxy.py's `log()` docstring names its one consumer (init-firewall.sh's REJECT probe) and the field order it depends on.

## Name-Pattern Audit

No new public names since pass 2 except the reworded refusal reasons and the round-2 lines (pins count, address-unknown, read-failure refusal). Every new name on the branch:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `DEV_CYCLE_RUNTIME_ROOT` | env var (test-only) | `DEV_CYCLE_TODAY`, `DEV_CYCLE_SCRUBBED`, `CC_VERIFY_ROOT` | `scripts/dev-cycle.sh:158`, `scripts/lib/dev-cycle-read.sh:41`, `devcontainer-config/cc-verify.sh` | Consistent |
| `DEV_CYCLE_RUNTIME_UID` | env var (test-only) | `CC_EGRESS_OWNER_CHECK` | `devcontainer-config/init-firewall.sh` | Consistent (check stays on by default; honoured only with the root) |
| `RT_LOG`, `RT_PINS`, `RT_FD`, `RT_WHY` | lib globals | `LANDING_CODE`, `GATE_TMP`, `FILE_WHY` | `scripts/lib/landings.sh`, `scripts/lib/dev-cycle-read.sh:601` | Consistent (`RT_WHY` mirrors `FILE_WHY`) |
| `rt_open`, `rt_section`, `rt_refused` | lib functions | `landings_section`, `gate_git`, `mig_reset` | `scripts/lib/landings.sh`, `scripts/lib/migrations.sh` | Consistent (short topic prefix, as `mig_`) |
| `rt_loaded` | caller flag | — | none — searched `scripts/dev-cycle.sh` | Consistent with local lower-case flags (`found`) |
| `**Runtime evidence was NOT read** —` | digest status line | `**… were NOT checked** —` | `scripts/dev-cycle.sh:402,434,654,759` | Consistent (bold, NOT, em dash, reason, verdict) |
| `**Test override**: …` | digest status line | — | none — searched `scripts/dev-cycle.sh`, `scripts/lib/*.sh` | New; see F3 |
| `**No host-record line was read from the pins file**`, `**N FAIL line(s) carry no address**`, `**N FAIL line(s) in no known shape were not classified**`, `**N line(s) in none of the proxy's … shapes**` | digest status lines | `**… were NOT checked** —` | `scripts/dev-cycle.sh:402` | Consistent: bold, each names its verdict in the line |
| `unpinned` / `pinned` / `no-pin` / `address-unknown` | class labels | none | none — searched `scripts/dev-cycle.sh`, `scripts/lib/*.sh` | New category, glossed in the count line and step 2; see F2 on `no-pin`'s verdict |
| `… N more name and address pairs not listed` | truncation marker | `… N more` | `scripts/dev-cycle.sh:291` | Consistent (pass-2 B5 fixed) |
| `#### Runtime evidence: …` | heading | `### <record> (…)` | `scripts/dev-cycle.sh` section 2 | Consistent nesting under the record heading |

## Findings

#### F1. The dev-cycle.sh header line the branch joined is still 123 columns; the rubric marks it fixed

**Severity:** Minor
**Location:** `scripts/dev-cycle.sh:98`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** a reader of the dev-cycle.sh header; the orchestrator trusting rubric row B5's "Fixed"

Evidence:
> `# Section 6b lists each first-parent commit in the window that changes skills/, workflows/, scripts/ or hooks/ and is not a` (123 columns; base de858aa0 has it as `# nothing carries forward. Section 6b lists each first-parent commit in the` / `# window that changes skills/, workflows/, scripts/ or hooks/ and is not a`)

> `| B5 | Doc and wording: … header line 124 columns; … | … | Fixed | review round 2 |` (rubric)

Round 2 re-wrapped the runtime-evidence sentence above it but left this line joined, so pass-2 B3 is still open while the rubric records it as fixed. Cosmetic in effect; the inaccuracy that matters is the rubric row.

**Recommendation:** Split it into `# Section 6b lists each first-parent commit in the` / `# window that changes skills/, workflows/, scripts/ or hooks/ and is not a`, or mark that part of B5 open.

#### F2. `no-pin` is given a verdict ("evidence only") that the lib cannot support for an exact name

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:623-624`; `scripts/lib/runtime-log.sh:89,95`
**Move:** 3 (consumer contract against decision 039's wording), 7 (asymmetry with the other cannot-tell classes)
**Confidence:** Medium
**Legibility-target:** the cycle agent deciding decision 039's trigger when the digest shows a non-zero `no-pin`

Evidence:
> `` `no-pin` (a zone name, or a name never pinned) is evidence only. `` (SKILL.md:623-624)

> `no-pin (the name has no host-record line: a zone name, or one not pinned): %d` (runtime-log.sh:95)

> `Revisit if /run/cc-sni-proxy/proxy.log … shows FAIL sni=<exact name> for an address that is NOT among that name's host-record lines in /etc/dnsmasq.d/cc-allowlist.conf.` (docs/decisions/039-pin-resolver-to-phase-a.md:35)

> `Zone and unpinned exact names: a FAIL for a name with no host-record line prints as no-pin rather than as the trigger; telling a zone from an exact name needs the proxy's allowlist, a third file out of scope.` (docs/working/research-2026-12-02-runtime-log-trigger-route.md:38)

A FAIL reaches the proxy's FAIL branch only after `allow.allows(sni)` passed (cc-sni-proxy.py:195-205), so a `no-pin` FAIL is either a zone name or an allowlisted exact name with no pin. init-firewall.sh drops a pin when it cannot resolve a non-critical exact name (`WARNING: Failed to resolve $domain - skipping (stays blocked)`, :591). For that second case the decision's literal wording holds: the name has no host-record lines, so any address is "NOT among" them. The research doc records this as a case the lib cannot tell apart, but step 2 turns it into a settled verdict ("evidence only"). The other classes the lib cannot resolve (`address-unknown`, unclassified, no pins read) all say "cannot tell"; `no-pin` is the one that does not. The likely reading (an unresolved exact name is a known blocked state, not "the pin is not being served") may be right, but it is the cycle's call, and the digest does not show the cycle that the call exists.

**Recommendation:** In step 2: "`no-pin` is a zone name (evidence for the trigger's second sentence) or an allowlisted exact name the firewall did not pin; the digest cannot tell which. For an exact name, read the allowlist and decide." Optionally mirror this in the count gloss.

#### F3. Step 2 says each bold line names its verdict; the bold Test override line names none and step 2 does not mention it

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:51`; `skills/dev-cycle/SKILL.md:624`
**Move:** 7 (asymmetry), 3 (documentation agreement)
**Confidence:** High
**Legibility-target:** the cycle agent if the variable leaks into a real run

Evidence:
> `echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it (owner uid $own), not the image's files."` (runtime-log.sh:51)

> `Each bold line names its own verdict:` (SKILL.md:624)

This line should only appear in tests, and it is bold so an honest slip shows (research doc :49). If it does appear in a real cycle, though, it is the only bold line in the section with no instruction, and step 2's general claim does not hold for it. Fact-check item 7 says the same.

**Recommendation:** Append `: decide this trigger "cannot tell"; these are not the image's files.` to the line. Alternatively, narrow step 2's sentence to the lines it lists.

#### F4. Refusal-cause wording differs across the three places that list it

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:627-629`; `scripts/dev-cycle.sh:96-97`; `scripts/lib/runtime-log.sh:32-40,107`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** the cycle agent mapping a refusal reason to a verdict

Evidence:
> `(a missing, symlinked, non-regular, unopenable or non-root file, a failed read, or the lib missing)` (SKILL.md:628-629)

> `RT_WHY="of unreadable ownership"` … `RT_WHY="unread: a read or awk failed partway"` (runtime-log.sh:39,107)

> `or a bold "NOT read" line (one at the top` / `# of section 2 when the lib is missing)` (dev-cycle.sh:96-97), while the line itself covers `missing beside this script, a symlink, or does not parse` (:303)

Step 2 lacks "unreadable ownership", and the header names only "missing" for the lib line. Every refusal carries the same bold marker and states "cannot tell" itself, so no verdict is lost. This is what is left of pass-2 B4 and fact-check items 3 and 4.

**Recommendation:** Write "(for any reason: a missing, symlinked, …)" in step 2, and "when the lib is missing or unusable" in the header.

#### F5. The research doc's Plan still names `rt_read` and a per-record source

**Severity:** Minor
**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Move:** 3 (documentation drift; fact-check "Stale")
**Confidence:** High
**Legibility-target:** a maintainer reading the design doc to understand the lib's surface

Evidence:
> `` 2. `scripts/lib/runtime-log.sh` with `rt_read` and `rt_section`; `dev-cycle.sh` sources it after a record whose trigger names the log, … `` (research doc:44)

> `rt_open() {` (runtime-log.sh:26); `rl="$SCRIPT_DIR/lib/runtime-log.sh"; rt_loaded=0; unset RT_LOG RT_PINS` … `source "$rl"; rt_loaded=1` (dev-cycle.sh:298-301, once at the top of section 2)

The lib's header points readers to this doc ("design in docs/working/research-…"), so its function names and load point are the first thing a maintainer reads. The review-round sections lower in the doc describe the change, but the Plan line was left as written.

**Recommendation:** Change the Plan line to `rt_open`, `rt_section`, `rt_refused`, with the lib sourced once at section 2 and dispatch on `rt_loaded`. Or add "(superseded; see Review round 1/2)".

#### F6. The proxy's writer contract still names only the REJECT probe as a consumer

**Severity:** Informational
**Location:** `devcontainer-config/cc-sni-proxy.py:167-171` (not changed by the branch); `test/scripts/dev-cycle-runtime-log.bats:158-164`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** a maintainer changing the proxy's log format

Evidence:
> `CONTRACT: init-firewall.sh's verification probe greps this log for REJECT sni=<name> orig_dst=<ip>:<port> — keep that field order and spelling stable, or change the probe in the same commit.` (cc-sni-proxy.py:168-170)

> `grep -qF 'log(f"FAIL sni={sni} orig_dst={orig}: ' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"` (bats:159)

The branch adds a second consumer of the timestamp, `FAIL`, `ALLOW`, `REJECT` and `listening` shapes. The bats writer-grep catches a format change at test time, and a drift also prints aloud as "cannot tell". Only the writer's own docstring is silent on it. Editing devcontainer-config is an enforcement-file change (live-verify trailer), which explains leaving it out of this branch.

**Recommendation:** When the proxy is next touched, add "and scripts/lib/runtime-log.sh reads the FAIL/ALLOW/REJECT/listening shapes (bats: dev-cycle-runtime-log)" to the CONTRACT line.

## What Looks Good

- Every round-1 and round-2 API finding I checked is fixed in code. Refusals use the digest's bold `**… NOT read** —` form with a reason and a verdict (bats:73,90,98,103,180). The `…` truncation marker matches the digest (runtime-log.sh:105, bats:127). The other-shapes line now carries its own verdict and uses the same "asyncio warnings" wording as step 2. `address-unknown` says "cannot tell" in both the digest and step 2. The bats test name no longer says "not readable".
- The refusal grammar works for every `RT_WHY` value ("is reached through a symlink (…)", "is of unreadable ownership", "is unread: a read or awk failed partway").
- Dispatch keys on `rt_loaded`, and section 2 clears `RT_LOG`/`RT_PINS` before sourcing, so the caller's environment is not part of the contract (bats:151).
- The count line keeps every class in fixed order with a gloss, and the pins count makes a pins-format drift visible. Pair listing ranks the trigger's class first, matching the gloss "unpinned are listed first".
- The test-only variables follow the `DEV_CYCLE_` convention, the owner stays root unless the test names one (bats:101-103), and use of the root is announced.
- The paths are constants and are pinned by `grep -qx` in bats:110-111. The writers' format strings are pinned in bats:158-164.
- The lib keys `unpinned` on `orig_dst`, the only address a FAIL line carries. That matches decision 039's "for an address" (security escalation; no consistency issue).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Header line still 123 columns; rubric B5 says fixed | Minor | `scripts/dev-cycle.sh:98` | High |
| F2 | `no-pin` "evidence only", though the lib cannot tell a zone from an unpinned exact name (literal trigger) | Minor | `skills/dev-cycle/SKILL.md:623-624`; `runtime-log.sh:89,95` | Medium |
| F5 | Research doc Plan names `rt_read` and per-record sourcing | Minor | `docs/working/research-…-trigger-route.md:44` | High |
| F3 | Bold Test override line names no verdict, against step 2's "each bold line" | Informational | `runtime-log.sh:51`; `SKILL.md:624` | High |
| F4 | Refusal-cause lists differ (step 2, header, lib) | Informational | `SKILL.md:627-629`; `dev-cycle.sh:96-97` | High |
| F6 | Proxy's CONTRACT docstring omits the new consumer | Informational | `cc-sni-proxy.py:167-171` | High |

## Overall Assessment

The branch's consumer surface is now consistent with the digest's conventions. Refusals match the `**… NOT …** —` family, truncation uses `… N more`, test variables use `DEV_CYCLE_`, and every bold line in the evidence block (except the test-only override) tells the cycle what to decide. The previous passes' API findings are fixed in code. Nothing is Breaking or Inconsistent. The only finding with a decision behind it is F2. Step 2 settles the `no-pin` class as "evidence only", while the design doc concedes that the class mixes zone names with allowlisted exact names the firewall did not pin, and the decision's literal wording covers the latter. A one-sentence change to step 2 fixes it. F1 is a rubric row that overclaims, and F3–F6 are wording. All are fixable in place, and none blocks merge.

## Goal-Alignment Note

The goal is to give decision 039's trigger a readable route that never reads an unread file or an unparseable line as zero. The surface serves that goal. The digest prints a bold, self-explaining verdict for every case where the lib cannot classify a line, and the only gap is the `no-pin` class (F2): there the skill's instruction is more confident than the evidence. Closing F2 keeps the "cannot tell, never a silent not-fired" principle uniform across all classes. The other findings do not affect whether the trigger can be decided correctly.
