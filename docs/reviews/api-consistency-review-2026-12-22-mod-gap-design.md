Commit: 78a05213

# API Consistency Review: research/mod-gap-design (planned surfaces of units 1 and 2)

**Scope:** `cc-mod-check` as sketched, the Dockerfile sketch, and the planned `cc-isolated.sh`, test and guide changes
**Date:** 2026-12-22
**Based on:** merged code fact-check (three replicates at 78a05213)
DOC = `docs/working/research-2026-12-22-mod-gap-design.md`; CHK = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`

Nothing is Breaking. Two findings are Inconsistent and should change units 1 and 2 before they are built: the exit codes and the receipt's call sites. Four are Minor.

### Baseline Conventions
- **Exit codes.** Decision-log row 58 covers the host tools: 0 success, 1 an error, 2 bad usage. Verdict codes sit above that.
  - `cc-isolated`: 3 = the scan found a change, 4 = the scan could not finish.
  - `cc-verify`: 3 = the check failed.
  - In `scripts/` practice is mixed: `confine-tests.sh` uses 3 for "cannot do it"; `questions.sh check` uses 1 for "problems found".
- **Usage errors.** `cc-isolated`, `cc-push`, `cc-verify` and `confine-tests.sh` print the reason and the usage on stderr, then exit 2.
- **Messages.** `scripts/` tools use a `name: message` prefix. Launcher checks print `PROBE FAIL (label)`, then a closing "not starting Claude Code" line.
- **Untrusted text.** The launcher's own messages that quote container- or checkout-chosen text go through `scan_vis`; `cc-verify` uses `relay`.
- **Receipt.** `verified-live.sha256` is written only on a full pass. Its meaning is stated in the launcher header, two guides and `--list`.
- **In-container boundary scripts** live in `devcontainer-config/`. `d6.sh` is the precedent for calling `/opt/claude-workflows/scripts/…` by absolute path.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `scripts/cc-mod-check.sh` | script | `confine-tests.sh`, `health-check.sh`; `cc-verify.sh` | `scripts/*.sh`, `devcontainer-config/cc-*.sh` | Acceptable. First `cc-` name in `scripts/`; it marks a container tool (F6) |
| `--control`, `--help`/`-h` | flag | `--probe`, `--clean`, `--help`/`-h` | `scripts/confine-tests.sh:64-71`, `devcontainer-config/cc-verify.sh` | Consistent |
| `CC_MOD_CHECK_TIMEOUT` | env var | `CC_FIREWALL_LOCK_WAIT`, `CC_VERIFY_ROOT`, `FO_TIMEOUT` | `devcontainer-config/*.sh` | Consistent: `CC_` plus tool name |
| `probe_mods` | function | `probe_boundary`, `check_manifest` | `devcontainer-config/cc-isolated.sh` | Consistent |
| `PROBE FAIL (mods)` | message label | `(firewall)`, `(egress)`, `(workspace)` | `devcontainer-config/cc-isolated.sh:629-728` | Consistent |
| `CLAUDE_CODE_REFRESH` | build arg | `CLAUDE_CODE_VERSION`, `SHFMT_VERSION` | `devcontainer-config/Dockerfile:19,168` | Consistent. Dockerfile-only is fine, as `SHFMT_*` is; do not mirror it in `devcontainer.json`, or a refresh becomes two edits |
| exit 1 / exit 3 | exit code | 3 found / 4 unfinished; 3 check failed | `devcontainer-config/cc-isolated.sh:35-48`, `cc-verify.sh:20-22` | Inconsistent (F1) |

### Findings

#### F1. Exit 1 means "a mod loaded", which collides with "an error" and reverses the launcher's own pair

**Severity:** Inconsistent
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:9-10`; `docs/working/research-2026-12-22-mod-gap-design.md:260`
**Move:** 4 (error consistency), 2 (naming)
**Confidence:** High on the mismatch. Medium that row 58 should bind here, since it is written for host tools.
**Legibility-target:** for-author

Precedent: 1 = error, 3 = found, 4 = could not finish, used in `devcontainer-config/cc-isolated.sh:35-48` (3 = check failed in `devcontainer-config/cc-verify.sh:20-22`; `docs/decisions/log.md` row 58)

**Evidence:**
- CHK:9-10: `# Exit: 0 as expected; 1 the opposite, for at least one mod; 2 bad usage; 3 cannot` / `# tell (no session, out of time, or no verdict this script can read on some mod).`
- DOC:260: `It says "a mod loaded" only when the script printed its `LOADED` line, because `devcontainer exec` can also return 1.`

The one caller, `cc-isolated.sh`, documents 3 as "found" and 4 as "could not finish". The sketch uses 1 and 3 for the same two ideas, so 3 means opposite things on either side of one call. DOC:260 plans a header note about `cc-verify.sh` only and does not mention the launcher's own 3 and 4.

Exit 1 is also ambiguous. `devcontainer exec` can return it, and so does bash when `set -u` meets an unbound variable (I ran this: status 1). DOC:260 works around that by grepping the message text.

**Recommendation:** In unit 1, use 0 as expected, 1 an error, 2 bad usage, 3 the opposite verdict, 4 cannot tell. `probe_mods` can then branch on the status and F3's text contract goes away. Update C1 (DOC:78 area), the exit list (DOC:181-184), the case table (DOC:188-203), DOC:229, DOC:260 and the revisit trigger (DOC:279). Any non-zero still refuses, so safety is unchanged. If 1/3 is kept, the header must name the clash with `cc-isolated` as well as `cc-verify`.

#### F2. Moving the receipt needs two call sites, and more documents describe it than the plan lists

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253-255`; `devcontainer-config/cc-isolated.sh:976-1015`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- DOC:253: `a function `probe_mods`, about 15 lines, that `main` calls once after `probe_boundary` has passed, on a launch and on `--probe-only`; `record_verified_live` moves from the end of `probe_boundary` to after `probe_mods` passes`
- `cc-isolated.sh:980-981`: `probe_boundary "$ws"` / `exit 0`
- `cc-isolated.sh:127`: `# Called by probe_boundary on a full pass. The probe has by then asserted that the`

This adds to the fact-check's point about the test at 1509-1521 and the two printed lines. `--probe-only` exits inside its own branch, so "once" means two places in `main`. Each needs the mod check, the receipt, and the "passed" and "Recorded" lines. If one is missed, `--probe-only` either skips the mod check or records nothing. `cc-verify.sh:325` depends on that receipt and would die with "no verified-live receipt".

These descriptions would go stale and are not in unit 2's table:
- `cc-isolated.sh:68-81` (header), `:127-129` (comment), and `:967-972` (the "NOT been verified" note, which lists what must pass)
- `guides/devcontainer-setup.md:226` and the "Runtime half" bullet (about 249-254)
- `guides/cc-isolated-usage.md:1056-1061`, plus steps 6-7 of "What a launch does" (91-93)

The receipt's meaning also shifts. The mod verdict depends on the running Claude Code version, which the config hash does not identify. After an update breaks the control, `--list` still says "verified live: yes" while every launch refuses.

**Recommendation:** Put `probe_mods`, `record_verified_live` and both lines in one small function called from both sites. Add the places above to unit 2's table. Say in the guide that the receipt covers the config as built, not later Claude Code updates. Add a `--probe-only` case to the tests: a mod failure exits non-zero and writes no receipt.

#### F3. The word `LOADED` becomes an interface that neither file declares

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:260`; `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:77`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** CHK:77: `say "claude $v LOADED planted mods:$in$dud. A mod can answer calls that the deny rules and hooks refuse" >&2; exit 1; }`

The launcher would match this text, but the script's header does not mark it as parsed. The two bats files would each hold their own copy, so a rewording passes both suites and a real load is then reported as "cannot tell". The launch still refuses; only the reason is wrong.

**Recommendation:** Taking F1 removes this. Otherwise, state the line in the header as the launcher's contract, and have one test read the word from the real script.

#### F4. The script's message carries raw text from `claude` to the host terminal

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:260`; `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:60,64,78,82`
**Move:** 4 (error consistency)
**Confidence:** High on the behaviour, Medium on the weight
**Legibility-target:** for-author

**Evidence:**
- CHK:78: `[ -z "$none" ] || unsure "its log gives no verdict on:$none. $(head -c 300 "$T/err")"`
- DOC:260: `The label is `PROBE FAIL (mods)`, followed by the script's own message.`

I ran the sketch with a stub whose version line and stderr held escape sequences; both came through unchanged. The launcher filters text of this kind with `scan_vis` (`cc-exit-scan.sh:1065-1071`, used at `cc-isolated.sh:950,960`), and `cc-verify` uses `relay`. This is ordinary hygiene for colour codes and garbled output, not a hostile-session claim.

**Recommendation:** In `probe_mods`, capture the script's output and status, then print the output through `scan_vis` to stderr. Do not pipe the `devcontainer exec` call directly into the filter in a way that loses its status.

#### F5. `probe_mods` should end with the same closing line, and its failure belongs in both guides' failure lists

**Severity:** Minor
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:255,257-261`
**Move:** 4, 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `cc-isolated.sh:736`: `echo "Boundary self-probe FAILED ($failures) — not starting Claude Code." >&2`
- DOC:255: `the lists that say "seven" checks, and a troubleshooting row for the new failure`

Every existing `PROBE FAIL` is followed by a line saying Claude Code is not starting. The plan gives the new failure a label and a way forward but no such line.

The "seven" wording is in three places: `guides/devcontainer-setup.md:198`, and `guides/cc-isolated-usage.md:91` and `:1032`. `PROBE FAIL (firewall)` appears both in the usage guide's troubleshooting table and in the setup guide's "Reading a failure" list. Unit 1 adds only the build failure to that list, and unit 2 plans one row.

**Recommendation:** Print a closing "not starting Claude Code" line. Update all three "seven" lines, and add `PROBE FAIL (mods)` to both failure lists.

#### F6. Small header and usage differences to fix when the sketch becomes the script

**Severity:** Minor
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:2-5,20-25,66`
**Move:** 1, 4
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- CHK:25: `*) say "unknown argument: $1" >&2; exit 2 ;;`
- CHK:66: `run -p hi --output-format json --tools "" --strict-mcp-config …`

- **Usage errors omit the usage line.** `confine-tests.sh:75-77` and the host tools print it.
- **Where it runs is under-stated.** `scripts/` is in `CLAUDE_HOME_SRC` (`install.sh:146`), so a bare-host install also gets this script. There, with no managed file, it reports "LOADED planted mods". `confine-tests.sh` has a "WHERE THIS RUNS" section for this purpose.
- **JSON is requested but never read.** The repo rule in `/workspace/CLAUDE.md` says a call that asks for JSON is judged by its envelope. Drop the flag, or say in the comment at CHK:65 why the debug log is the verdict.
- The same rule file lists the live headless `claude -p` callers. This script becomes another, so leave the dev cycle a note rather than editing that file in the unit.

**Recommendation:** Handle all four in unit 1's script. None changes the design.

### What Looks Good
- `CC_MOD_CHECK_TIMEOUT`, `probe_mods`, `PROBE FAIL (mods)` and `CLAUDE_CODE_REFRESH` match their neighbours.
- Usage errors exit 2, and a misspelled `--control` cannot run the other mode.
- Calling the root-owned copy by absolute path follows `d6.sh`.
- Keeping `probe_mods` out of `probe_boundary` respects the existing retry contract in `main`.
- Writing the managed file with `printf` and mode 0444 matches the `/etc/cc-*` files.
- Reusing `rebuild_hint` keeps one recovery path.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Exit 1/3 collide with "error" and reverse the launcher's 3/4 | Inconsistent | CHK:9-10; DOC:260 | High / Medium |
| F2 | Receipt move: two call sites, stale descriptions not listed | Inconsistent | DOC:253-255; cc-isolated.sh:976-1015 | High |
| F3 | `LOADED` is an undeclared parsed contract | Minor | DOC:260; CHK:77 | High |
| F4 | Script output not passed through `scan_vis` | Minor | DOC:260; CHK:60,64,78,82 | High / Medium |
| F5 | Missing closing line; guide lists partly named | Minor | DOC:255,257-261 | Medium |
| F6 | Usage line, where-it-runs note, unused JSON flag | Minor | CHK:2-5,20-25,66 | High |

### Overall Assessment
The planned surfaces mostly follow this repo's conventions, and every finding can be fixed by editing the design and the sketch. F1 is cheapest to change now, before a caller, a guide and two test files depend on the codes, and it removes F3. F2 matters most for unit 2, because `cc-verify` consumes the receipt and `--probe-only` is a separate path in `main`. No existing command, flag or exit code of `cc-isolated` changes.

## Goal-Alignment Note
- **Success criterion:** every inconsistency that should change units 1 or 2 is named with a severity and location, or the report says there is none.
- **Answered:** yes. F1, F3 and F6 change unit 1; F1 to F5 change unit 2. I read the script sketch, the Dockerfile sketch, `probe_boundary`, `main`, the receipt functions, `cc-verify`'s use of the receipt, the existing launcher tests and both guides. I ran the sketch only against a stub `claude`.
- **Out of scope:** whether the control works, the `tail -n 1` gap, check timing, and a real image build or `devcontainer exec`, neither of which I could run.
- **Escalate:** none needed. F1 is a choice the author can make in the design; row 58 is written for host tools, so extending it here is a judgment, not a rule already in force.
