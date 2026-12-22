# Security Review — research/mod-gap-design (mod-gap fix design)

**Scope:** `git diff main...HEAD`. Judged as designs for shipped code: `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt` and the Dockerfile and launcher sketches in DOC.
**Date:** 2026-12-22
**Based on:** merged code fact-check results (three replicates), and S1/H1 from main

Commit: f5788ccc

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`. CHECK = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`.

**Probes I ran.** Eight logged-out runs of Claude Code 2.1.354 under the branch's own `etcredir`, with a temp config and every IP connect made to fail. All of them finished. Outputs are in my scratch directory `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/review/sec2` (`out.txt` holds the first six runs; the two renamed-call runs were only printed). No repo file was changed.

### Trust Boundary Map

```
B1 (new): [mods in node-writable skills/plugin folders, --plugin-dir, --plugin-url] → [policy plugin reading root-owned /etc/claude-code/managed-settings.json] → [session tool-call chain, above deny rules and hooks]
B2 (new): [self-updated Claude Code in the node-writable npm prefix] → [cc-mod-check, run from root-owned /opt/claude-workflows/scripts] → [launcher's decision to start a session]
B3 (new): [image build: npm "latest" + Dockerfile] → [--control step, then check step] → [image every project runs]
B4: [loop-authored change to cc-mod-check.sh] → [self-merge floor, then the owner's release review] → [root-owned image payload]
```

```
S1: mod files in user/project/plugin folders — runtime-mutable — UNTRUSTED for the tool-call chain
S2: user-tier settings.json, --settings       — runtime-mutable — UNTRUSTED for policy; measured unable to undo the file
S3: /etc/claude-code/managed-settings.json    — deploy-time     — trusted for policy (root-owned)
S4: the installed Claude Code version         — runtime-mutable — trusted to run (replacing it on purpose is out of scope, S1);
                                                                  UNTRUSTED for "still enforces the option"
S5: server-side feature flags                 — runtime-mutable — unclassified: effect on the option not observed
S6: CC_MOD_CHECK_TIMEOUT, PATH                — environment     — trusted for availability; PATH tampering is out of scope (S1)
```

The control (B1) sits on the right side of the boundary: root-owned, outside the volume, readable by `node`. The weak point is B2. The launch check is the only thing that notices an update which drops enforcement, and it infers "refused" from an absence.

### Findings

#### 1. The launch check reads a missing marker as a refusal, so one API change disarms it silently

**Severity:** Medium
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:21,32,37-42`; `docs/working/research-2026-12-22-mod-gap-design.md:98,179-181,224`
**Boundary:** B2
**Move:** 3 (error path), 11 (bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
```
n=0; for m in m1 m2; do [ -e "loaded-$m" ] && n=$((n + 1)); done
...
  refused0) echo "cc-mod-check: claude $v refused both planted mods" ;;
```

This adds a fix, and evidence for it, to the fact-checkers' defect. The defect is an honest-update failure, so it is in scope. An update that changes `$.fs.write` makes the launch check pass forever, and a later update that drops the option is then admitted unnoticed. That breaks H2 ("nothing ships present-but-inert") and DOC's own C3 ("where the check cannot tell, exits non-zero"). `--control` covers only the version in the image, and the launch check exists for the versions after it.

A positive signal already exists. With `--debug-file`, Claude Code logs one verdict per mod. I ran both cases with the write call renamed, so no marker appeared in either:

| Case | Marker files | Debug line for each probe mod |
|---|---|---|
| no managed file | none | `judged by core alone: admitted` |
| long-id file | none | `judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default` |

**Recommendation:** Pass `--debug-file "$T/debug.log"`. Exit 0 in launch mode only if every probe mod has a `plugin.register: cc-probe-…` line saying it was left out. A marker file or an `admitted` line is exit 1. A missing or unrecognised line is exit 3. The cost is that a reworded debug line refuses a launch until the script is updated, so the exit 3 message should say that. Add two stub cases: "finishes, no marker, no verdict line" → 3, and "finishes, no marker, admitted line" → 1. Today the stored case `finishes, no mod loaded: exit 0` locks in the wrong behaviour. Correct DOC:98, :181 and :224.

#### 2. The plan adds a gate without deciding whether it is gate code under H1

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-mod-gap-design.md:253`
**Boundary:** B4
**Move:** 5 (invert the access control model)
**Confidence:** Medium (the text is clear; whether this script counts is a policy reading)
**Legibility-target:** for-author

**Evidence:**
```
**Policy, per path.** The self-merge floor refuses none of these paths (checked with two of its rules, the read-as-truth list and the gate-code list in `scripts/lib/dev-cycle-read.sh`; ...
```

H1's success line on main reads: "a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`". `cc-mod-check.sh` decides whether an image is built and whether a session starts, so on a plain reading it is a gate. The floor does not refuse the path because nobody has added it yet, so DOC's check cannot settle the question. If it stays off the list, a later loop can self-merge a well-meant loosening, such as turning exit 3 into a warning to stop a flaky launch.

Two things reduce the risk. The running copy is the root-owned payload, so H1's main clause holds. The owner also reviews the release diff. `devcontainer-config/cc-isolated.sh` is not on the list either, so there is precedent for leaving it off.

**Recommendation:** State the decision in DOC. Either add the path to GATE_CODE, in which case that edit is itself under `scripts/lib/` and cannot self-merge, so split it out and file it for the owner. Or record why launcher checks are outside GATE_CODE, naming the owner's release review as the compensating control. "Needs the owner: nothing" (DOC:296) holds only on the second reading.

#### 3. The launch check skips the load paths outside text is most likely to use

**Severity:** Low
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:17,31`
**Boundary:** B1, B2
**Move:** 11
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
for m in m1 cfg/skills/m2; do
```

DOC's threat names "a plugin's own update", which arrives through the plugin cache. The check plants mods only through `--plugin-dir` and the user skills folder. On 2.1.354 all four paths of the main probe set are judged at the same `plugin.register` step as tier `user`, so a loss on one path alone is unlikely. That is why this is Low. It is still an assumption about future versions, which is what the check is there to avoid.

**Recommendation:** Plant the cache mod and the trusted-project mod in the same session. `phase()` in `tools/managed-file.sh.txt` already has the fixtures, and no extra session is needed. With finding 1's fix, a cache fixture that stops being recognised gives exit 3 rather than a false pass. If this is left out, list it as a residual risk in DOC.

#### 4. The check runs with feature flags off, and real sessions run with them on

**Severity:** Low
**Location:** `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt:25-26`; `docs/working/research-2026-12-22-mod-gap-design.md:77`
**Boundary:** B2
**Move:** 1 (trust boundaries)
**Confidence:** Low (no flag is known to affect this option)
**Legibility-target:** for-author

**Evidence:**
```
    CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 timeout -k 5 "${CC_MOD_CHECK_TIMEOUT:-60}" claude "$@"
```

`devcontainer.json` leaves this variable unset on purpose, because setting it turns off flag evaluation. I ran the file with the variable unset and the network blocked. Both mods were still refused, and the control still loaded both. The difference was one more built-in plugin (`cc-plugin-telemetry`) and four connection attempts. So the variable itself does not matter on 2.1.354. What remains unobserved is flag values actually fetched for a logged-in account, which could change behaviour with no version change.

**Recommendation:** Keep the variable, since it makes the check fast and offline. Add "server-side flags for a logged-in account" to DOC's "What stays inferred", and cite the offline result.

### Untested bypass candidates

- **Flag values fetched for a logged-in account, or cached in the real config directory:** needs a login and network.
- **Synced account plugins and dev-mods auto-enable:** need a login or a live session. DOC already lists both as inferred.
- **A mod's top-level code running before the policy judges it:** my probe tried to write a file from module top level through Node's `process`. Nothing was written even in the control where the mod loaded, so the probe cannot tell. A unit 1 probe that uses an API available at module top level would settle it.
- **A Claude Code update followed by nested `claude -p` runs in the same session:** disclosed and accepted at DOC:170. A long `/loop` session widens that window, but not beyond what S1 tolerates.

**Tested, and closed on 2.1.354:** a user-tier `settings.json` that sets the option `false` under both ids, sets the top-level key `false`, and disables the policy plugin under both ids. Both mods stayed out, with the traffic variable set and unset. DOC:77 lists the option in the user's own `settings.json` as "not tried", so that item can now be marked measured.

**Out of scope (constraints S1), Informational:** replacing `claude`, shadowing it on `PATH`, or forging the check's marker files all need a deliberately hostile loop.

### Endorsement Claims

- **Claim:** The user-tier `settings.json` described above does not undo the long-id managed file on 2.1.354 for the `--plugin-dir` and user-skills paths.
  **Location:** `docs/working/research-2026-12-22-mod-gap-design.md:63-68,77`
  **Evidence:** executed
  **Verified:** two traced logged-out runs; no marker files, and both probe mods logged as left out.
  **Not verified:** the same file at the real root-owned path, or in a logged-in session.
  **route: code-fact-check**
- **Claim:** The sketched build steps place the check script and the policy file where `node` has no write permission, and run both checks as `node`.
  **Location:** `docs/working/research-2026-12-22-mod-gap-design.md:202-211`
  **Evidence:** read-static
  **Verified:** the sketch, plus the `chown`/`chmod` block at the end of `devcontainer-config/Dockerfile`, which makes `/opt/claude-workflows` root-owned and `*.sh` mode 0555.
  **Not verified:** an actual image build (no Docker here).

The check itself is left out of this section because it has untested bypass candidates.

### Primitive sweep

Primitive: process exec of `claude`, and shell text built with `printf`, in CHECK

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| CHECK:25-26 `env -i … claude "$@"` | S4, S6 | `env -i`, `timeout -k`, arguments passed as argv | findings 1 and 4 |
| CHECK:28 `run --version` | S4 | output only printed | cleared: never decides the result |
| CHECK:29 `run plugin validate` | S4 | non-zero exit → 3 | cleared: fails closed |
| CHECK:31 `run -p hi` | S4 | `--tools ""`, `--strict-mcp-config`, no login | finding 1 (how its result is read) |
| CHECK:21,23 `$T` placed in module and hook text | `mktemp -d` path | none | cleared: path comes from `mktemp` under the caller's `TMPDIR`, no outside text |
| CHECK:15 `rm -rf -- "$T"` | `mktemp -d` path | trap set only after `mktemp` and `cd` succeed | cleared |

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Launch check reads a missing marker as a refusal | Medium | B2 | CHECK:21,32,37-42 | High |
| 2 | New gate not decided against H1's GATE_CODE line | Medium | B4 | DOC:253 | Medium |
| 3 | Launch check covers two of five load paths | Low | B1, B2 | CHECK:17,31 | Medium |
| 4 | Check runs with feature flags off | Low | B2 | CHECK:25-26 | Low |

### Overall Assessment

The choice of control is sound: a root-owned file outside the session's reach, which held against every user-tier override tried here and on the branch. No finding questions the architecture, and all four can be fixed in the doc and the sketch. Fix finding 1 first. The design rests its "holds after an update" claim on the launch check, and as sketched that check can go quiet and keep reporting success. The debug log gives it a positive signal for no extra session. Finding 2 needs one sentence or one split unit before the build briefs are filed. Beyond these, there are no findings within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a security review structured per the security-reviewer skill, returned in the final message."
- **Answered:** the control, the build check, the launch check, the merge policy for the new gate, and fact-check escalations 1 to 4.
- **Out of scope:** hostile same-uid loops (S1); the `hooks` symlink gap, which DOC files separately; the throwaway probe scripts as code.
- **Escalate:** whether `scripts/cc-mod-check.sh` belongs in GATE_CODE (finding 2). It decides whether unit 1 can self-merge as planned.
