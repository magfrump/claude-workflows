Commit: 14a8b906

# API Consistency Review: feat/mod-check-at-launch (final confirming pass)

**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, at 14a8b906
**Date:** 2026-12-23
**Based on:** Stage 1 fact-check results in `shared2.md`; pass-1 rubric `docs/reviews/code-review-rubric-2026-12-23-mod-check-at-launch.md`

**Result:** one new Minor finding, in a guide. Nothing blocks landing.

### Baseline Conventions
These come from `cc-isolated.sh`, its bats file and the two guides.
- **Functions:** `snake_case`, usually verb first. Helpers that call the CLI take the workspace, then the devcontainer args (`rebuild_hint "$ws" "${dc[@]}"`).
- **Boundary refusals:** `PROBE FAIL (<tag>): …` on stderr with indented continuation lines, then a closing `… FAILED — not starting Claude Code.` Other refusals start with `ERROR:`.
- **Rebuild advice:** printed only through `rebuild_hint`.
- **Exit status:** 1 is an error and 2 is bad usage. 3 and 4 are reserved for the exit scan.
- **Untrusted text:** goes through `scan_vis` before it reaches the terminal.
- **Tests:** `smart_devcontainer_stub` is driven by `STUB_*` variables and logs every call to `$DC_LOG`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `probe_mods` | function | `probe_boundary` | `devcontainer-config/cc-isolated.sh:615` | Consistent |
| `finish_probe` | function | `record_verified_live`, `check_manifest`, `bless_manifest` | `devcontainer-config/cc-isolated.sh:131,301,353` | Consistent, verb first |
| `PROBE FAIL (mods)` | message tag | `(firewall)`, `(egress)`, `(workspace)` | `devcontainer-config/cc-isolated.sh:615-740` | Consistent |
| `Mod check FAILED — not starting Claude Code.` | message | `Boundary self-probe FAILED (N) — not starting Claude Code.` | `devcontainer-config/cc-isolated.sh:737` | Consistent |
| `STUB_MOD_RC`, `STUB_MOD_OUT` | test variables | `STUB_IMAGE_HASH`, `STUB_FP`, `STUB_FW_MISSING` | `test/cc-isolated-functions.bats:1348-1375` | Consistent |
| `mod_run`, `assert_mods_passed`, `assert_mods_refused` | test helpers | `h6_probe`, `make_repo`, `smart_devcontainer_stub` | `test/cc-isolated-functions.bats` | Consistent |

### Findings

#### 1. The guide's ordered recovery steps leave out the recreate that the launcher tells the user to do first

**Severity:** Minor
**Location:** `guides/devcontainer-setup.md:414-432`, against `devcontainer-config/cc-isolated.sh:756-761`
**Move:** 3, trace the consumer contract (documentation drift)
**Confidence:** High on the text; the effect of a recreate is unverified without Docker
**Legibility-target:** for-author

**Evidence:**
- Launcher: `If that does not clear it, recreate the container` … `which goes back to the image's own Claude Code:`, then `If it updates itself and is refused again, stop the updates:`
- Guide: `What to do, in this order:`, then step 1 `**On exit 4, launch again,**`, step 2 `**Fetch the current version** if the image's Claude Code is old`, and step 4 `**If the image builds but the container's own update brings in a bad version,** only the DISABLE_AUTOUPDATER line is needed.`

The launcher sends the user to this section by name, and the script's exit 3 line does too. The section was written for build failures, where there is no container to recreate. For a self-updated container, which is the case this unit exists for, none of its five steps mentions a recreate. A user who follows the guide "in this order" goes to a config edit, a commit and a re-bless. The launcher offers a recreate first, and the edit only if the refusal comes back.

This is separate from the fact-check's point at `cc-isolated.sh:756`, which is about which exits print a "way forward" line.

**Recommendation:** Change step 4 only, so the later references to "1, 3, 4 or 5" still hold:
> 4. **If the image builds but the container's own update brings in a bad version,** recreate the container with the command the launcher printed (`cc-isolated --probe-only <repo>`). If it updates itself and is refused again, add only the `DISABLE_AUTOUPDATER` line. The install layer stays cached, so the image keeps the version that passed.

### What Looks Good
- **Pass-1 API findings:** all four are fixed in the current code:
  - the guide table has rows for 126, 127 and other statuses;
  - the success line and the bless line both name the self-probe and the mod check;
  - an unwritable receipt gets its own `ERROR:` line;
  - the printed status is labelled `cc-mod-check.sh exit N`.
- **Function shape:** `probe_mods` and `finish_probe` take the same arguments as `rebuild_hint`, and reuse it.
- **Exit status:** every refusal exits 1, so the header's exit table stays true.
- **`record_verified_live`:** it now reads `CC_CONFIG_HASH`, which `main` exports before any probe. Its only production caller is `finish_probe`, and both direct test callers were updated.
- **`cc-verify.sh` step 6:** it reads the `--probe-only` status and the receipt file, not the message text, so it still works.
- **Changed success text:** I found no code outside the tests that matches the old "Boundary self-probe passed" line. The negative assertions were updated with it.
- **Stub:** it accepts only the full script path as the last word, and answers 127 to anything else. That meets the repo's strict-stub rule.
- **Tests:** `bats -f 'mod check'` ran 11 of 11 passing.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Guide's recovery steps omit the recreate the launcher gives first | Minor | `guides/devcontainer-setup.md:414-432` | High |

### Overall Assessment
The change follows the launcher's conventions for function shape, message tags, streams, exit status and tests. I found no broken consumer in the repo. The one finding is a one-step guide edit, which can go in with the wording fixes already planned.

### Goal-Alignment Note
- **Answered:** launcher messages, exit statuses, function shapes, stub and test conventions, and guide wording, each compared with its neighbours. No API-consistency reason to hold the merge.
- **Out of scope:** the `scripts/cc-mod-check.sh` header, the Dockerfile, `cc-verify.sh` and `install.sh` comments, and anything that needs Docker. I did not re-file the fact-check's wording points.
- **Escalate:** nothing.
