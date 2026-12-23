Commit: a364e5dd

# API Consistency Review: feat/mod-check-at-launch

**Scope:** `git diff main...HEAD` (launcher, two guides, bats file, research doc)
**Date:** 2026-12-23
**Based on:** the Stage 1 fact-check results in shared1.md. Its stale and "mostly accurate" items are not re-reported, except where finding 2 adds a user-visible line to them.

**Result:** nothing Breaking or Inconsistent; four Minor findings.

I ran `bats -f 'mod check'` (9 of 9 pass) and one stubbed run of `finish_probe` with an unwritable receipt path. Nothing was run against Docker.

### Baseline Conventions
- **Failure headline:** `PROBE FAIL (<check>): <what was seen>` on stderr, with detail indented two spaces and commands indented four or more.
- **Failure footer:** `<thing> FAILED … — not starting Claude Code.` on stderr.
- **Other refusals:** `ERROR: …`, then a way forward. Progress and success lines go to stdout, and progress lines end in ` …`.
- **Launcher status:** 0 to 4, documented in the header. A launch-time refusal is 1; 3 and 4 belong to the exit scan.
- **Functions:** snake_case verb_noun. Helpers that take the devcontainer args use `ws`, then `"${dc[@]}"` (`rebuild_hint`).
- **Container-chosen text:** passes through `scan_vis`.
- **Tests:** `STUB_<AREA>_<WHAT>` variables, one shared `smart_devcontainer_stub`, `assert_*` helpers, `# --- section ---` headers, and a `topic: behaviour` title prefix.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `probe_mods` | function | `probe_boundary`, `rebuild_hint` | `devcontainer-config/cc-isolated.sh:587,614` | Consistent; arguments match `rebuild_hint` |
| `finish_probe` | function | `probe_boundary`, `record_verified_live` | `devcontainer-config/cc-isolated.sh:130,614` | Consistent (verb_noun) |
| `PROBE FAIL (mods)` | message tag | `(egress)`, `(workspace)`, `(firewall)` | `devcontainer-config/cc-isolated.sh:636,653,728` | Consistent |
| `Mod check FAILED — not starting Claude Code.` | message | `Boundary self-probe FAILED (N) — not starting Claude Code.` | `devcontainer-config/cc-isolated.sh:736` | Same shape; the umbrella term is unsettled (finding 2) |
| `STUB_MOD_RC`, `STUB_MOD_OUT` | test variables | `STUB_FW_BRICKED`, `STUB_FW_MISSING`, `STUB_IMAGE_HASH` | `test/cc-isolated-functions.bats:1350-1352` | Consistent, and documented in the same comment |
| `assert_mods_passed`, `assert_mods_refused` | test helpers | `assert_profile_refused`, `assert_refused_untouched` | `test/cc-isolated-functions.bats:258,502` | Consistent |
| `mod_run` | test helper | `h6_probe`, `scan_repo`, `session_stub` | `test/cc-isolated-functions.bats:1389,1723,2805` | Consistent |
| `mod check: …` | test titles | `exit scan: …`, `launch: …`, `bless: …` | `test/cc-isolated-functions.bats:1142,1237,1736` | Consistent |

### Findings

#### 1. The guide section the refusal points to does not list every status the refusal can print

**Severity:** Minor
**Location:** `guides/devcontainer-setup.md:401-411`; message at `devcontainer-config/cc-isolated.sh:752,759`
**Move:** 3, consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Guide: "`scripts/cc-mod-check.sh` prints what it saw and exits with one of these. The launcher makes the plain run, shows the status in its `PROBE FAIL (mods)` line, and itself exits 1:". The table then has rows for 2, 3 and 4 only.
- Launcher: `126|127) why="the check script is missing or cannot run: run devcontainer-config/install.sh first" ;;`, and it closes with `(guides/devcontainer-setup.md, \"When the mod check fails\")`.

The new sentence makes this table the key to the number in the launcher's line. That number can also be 126, 127, or another status such as 1; the new tests cover 1, 126 and 127. Someone who sees `(exit 127)` follows the printed pointer and finds no row. The 126/127 meaning is only in `guides/cc-isolated-usage.md`, which the message does not name.

**Recommendation:** Add one row: `| 126, 127 or another number, at launch only | (the launcher's line) | The script did not run or did not finish. 126 or 127: the image lacks it or cannot run it; run install.sh, then launch again. |`. The exit 2 row is next to it, so the fact-check's stale item can be fixed in the same edit.

#### 2. "Self-probe" sometimes includes the mod check and sometimes does not

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:332,760,768,998-999`; `guides/cc-isolated-usage.md:91,1030-1032,1056`
**Move:** 2, naming
**Confidence:** High on the mixed use, Medium on its importance
**Legibility-target:** for-author

Precedent: one term, "self-probe", for everything the receipt vouches for, used in `devcontainer-config/cc-isolated.sh:112,119,332`

**Evidence:**
- Included: `echo "Boundary self-probe passed (canary invisible · … · firewall complete · mods refused)."`. The guide also lists "Mods refused" under "## The boundary self-probe".
- Separate: `echo "Mod check FAILED — not starting Claude Code."`; header line 19, "self-probe and the mod check"; guide step 6, "Run the **boundary self-probe**, then the **mod check**".
- Not updated: `echo "Verified live:  yes (this exact config has passed a live self-probe before)"`. This is printed to the user by every bless of a verified config.

After a refusal, a user cannot tell from the wording whether "the self-probe" passed. The mod check failed, but the success line counts mods as part of the self-probe.

**Recommendation:** Keep the two-part wording, which most of the diff already uses.
- Change line 768 to `Boundary self-probe and mod check passed (…)`.
- Change line 332 to `has passed a live self-probe and mod check before`. Fix the comments at 112 and 119 in the same edit.
- Update two **negative** assertions with it, or they pass without testing anything: `test/cc-isolated-functions.bats:1625` (`!= *"Boundary self-probe passed"*`) and `:3503` (`!= *"self-probe passed"*`).
- Update the expected output in the research doc's "For the dev cycle" section.
- If you would rather not touch the success line, changing only line 332 and the two comments is an acceptable minimum.

#### 3. A receipt that cannot be written now refuses the launch without the launcher's own refusal message

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:765-770`
**Move:** 4, error consistency
**Confidence:** High (reproduced)
**Legibility-target:** for-author

**Evidence:** `record_verified_live || return 1`. With the receipt path unwritable, the output after the passing mod check was only:
```
devcontainer-config/cc-isolated.sh: line 131: …/verified-live.sha256: Is a directory
rc=1
```

The other refusals in the launch path that I read print `ERROR:` or `PROBE FAIL`, say that nothing starts, and give a way forward. The research doc lists stopping here as a deliberate new behaviour, so this is a new refusal path. It shows only a raw bash error right after a line saying mods were refused. H2 asks for a loud refusal that names a way forward.

**Recommendation:** Replace the line with:
```bash
record_verified_live || { echo "ERROR: could not write $(verified_path) — not starting Claude Code. Make it writable, then rerun." >&2; return 1; }
```

#### 4. The printed "(exit 3)" and "(exit 4)" use numbers the launcher documents with other meanings

**Severity:** Minor
**Location:** `devcontainer-config/cc-isolated.sh:754`, against the header at `:46-48`
**Move:** 4, error consistency
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `printf 'PROBE FAIL (mods): %s (exit %s)\n%s\n' "$why" "$rc" "$out" | scan_vis >&2`
- Launcher header: `3  the exit scan found a change the session made to what host git reads`

The message is printed by `cc-isolated`, whose `--help` defines 3 and 4 as exit-scan results, while the process actually exits 1. The status itself is handled correctly; only the label is ambiguous. No other `PROBE FAIL` line prints a number, so nothing tells the reader whose exit it is.

**Recommendation:** Print `(cc-mod-check.sh exit %s)`. The `assert_mods_refused` headlines need the same text. The guides quote only `PROBE FAIL (mods)`, so they need no change for this.

### What Looks Good
- `probe_mods` and `finish_probe` take `ws` and then the devcontainer args, as `rebuild_hint` does, and reuse it rather than printing a second rebuild recipe.
- The launcher's status stays 1 for every refusal, so the exit codes in the header are unchanged.
- `probe_boundary` no longer writes the receipt. Its only non-test callers are in `main`, and each path that passes now reaches `finish_probe`.
- `cc-verify.sh` step 6 depends on `--probe-only`'s status and the receipt file, not on the message text, so its contract holds.
- Container output goes through `scan_vis` on both the pass and the refusal path.
- The stub treats a wrong path or an extra argument as "not found", which meets the repo's rule that a stub is at least as strict as the real tool.
- Replacing "seven" with "all of these" in the guides removes a count that would go stale again.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Guide table lacks 126, 127 and other statuses the launcher prints | Minor | `guides/devcontainer-setup.md:401` | High |
| 2 | "Self-probe" both includes and excludes the mod check; line 332 not updated | Minor | `devcontainer-config/cc-isolated.sh:332,768` | High / Medium |
| 3 | Unwritable receipt refuses with only a raw bash error | Minor | `devcontainer-config/cc-isolated.sh:767` | High |
| 4 | Printed "exit 3/4" collides with the launcher's documented codes | Minor | `devcontainer-config/cc-isolated.sh:754` | Medium |

### Overall Assessment
The change is consistent with the launcher's conventions: function shape, message tags, streams, exit status and test style all follow their neighbours. No existing consumer breaks. All four findings are wording or message fixes that can be made in place. Findings 1 and 3 are the most useful, because each affects someone who has just been refused a launch. None needs a design change.

### Goal-Alignment Note
- **Answered:** the launcher's messages, exit statuses, function shapes, stub and test conventions, and guide wording, all compared with existing conventions. From an API-consistency view nothing blocks landing.
- **Out of scope:** the `scripts/cc-mod-check.sh` header; whether the check covers enough; behaviour that needs Docker.
- **Escalate:** nothing new. The fact-check's open point, that an earlier receipt survives a refusal so `--list` still says "verified live: yes", is a decision about what the receipt means, not a naming fix. The guide already says the receipt does not cover later self-updates.
