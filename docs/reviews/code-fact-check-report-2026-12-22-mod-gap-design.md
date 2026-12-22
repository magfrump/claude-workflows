# Code Fact-Check Report

**Commit:** 20ce8c04
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace/.worktrees/wt-2026-12-22-mod-gap-design
**Scope:** `git diff main...HEAD` (branch `research/mod-gap-design`): the design doc, `runs/mod-gap-design-2026-12-22/tools/*` headers, the commit message
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 31
**Summary:** 20 verified, 9 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Path shorthand:
- `R/` = `runs/mod-gap-design-2026-12-22/`
- `DOC` = `docs/working/research-2026-12-22-mod-gap-design.md`
- `FC/` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-mod-gap-design/review/fc1/` (my scratch directory; captured outputs are in `FC/logs` and `FC/results`)

**Execution provenance, shared by the executed claims.** cwd was `FC/`, on Claude Code 2.1.354, logged out. Everything ran under `timeout`. No process was left running.

| Command | Exit | UTC time | Output |
|---|---|---|---|
| `bash tools/managed-file.sh FC` | 0 | 02:13:49 to 02:15:55 | `FC/results/managed-file.txt` |
| `bash tools/managed-file-2.sh FC`, then `bash tools/mod-check-cases.sh FC` | 0, 0 | 02:16:11 to 02:17:15 | `FC/results/managed-file-2.txt`, `FC/results/mod-check-cases.txt` |
| `bash tools/hang.sh FC` (stub `claude`, unmodified sketch) | 0 | 02:13:49 to 02:15:54 | `FC/logs/hang.txt` |
| sketch under `etcredir` with a mode-000 file | 1 | 02:17:15 | `FC/logs/unread.txt` |
| `python3 tools/sketch.py` (cwd: worktree) | 0 | 02:17:20 | `FC/logs/sketch.txt` |
| `bash tools/floor.sh` | 0 | about 02:13 | `FC/logs/floor.txt` |
| three Python calls under `etcredir` | 0 | 02:17:48 | `FC/logs/etcredir-hdr.txt` |

My re-run left out the optional `real/` plugin copies. I compared mods loaded, hooks run and `claude -p` rc per phase against the stored results: 21 of 21 and 7 of 7 phases are identical (`FC/logs/mf2.txt`).

---

## Claim 1: "docs(research): design the mod-gap fix … shows the file works under the plugin's long id only"

**Location:** commit `20ce8c04` message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file route on 2.1.354 through the tracer; does not establish root-owned behaviour (the message says so) or the flag route, where the short id does work.

`file-short` prints `probe-dir: LOADED` and `file-long` prints `probe-dir: not loaded` (`R/results/managed-file.txt:39,68`). My re-run agrees.
**Evidence:** `R/results/managed-file.txt:30-83`, `FC/results/managed-file.txt`

## Claim 2: Summary, "The file stopped the mod on five load paths"

**Location:** `DOC:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `--plugin-dir`, user skills, trusted project skills, plugin cache and `--plugin-url`; does not establish synced plugins, dev-mods or untrusted projects.

`more-paths-empty: probe-url: LOADED` against `more-paths-long: probe-url: not loaded` (`R/results/managed-file-2.txt`, last two phases). The other four paths flip between `control-nofile` and `file-long` (`R/results/managed-file.txt:18-21,68-71`).
**Evidence:** as cited; `FC/results/managed-file-2.txt`

## Claim 3: "the 564 stored permission verdicts came out the same with it in place" / "564 of 564 stored verdicts unchanged"

**Location:** `DOC:11`, `DOC:86`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the stored summary line and which fixture was used; does not establish the verdicts under the exact file the doc ships. I did not re-run the 564.

The count is right: `564 verdicts, all as expected` (`R/results/retest-under-file.txt:3`), and the expected TSV has 564 lines. "It" is not the picked file, though. The run used `etc/both standing in for /etc/claude-code` (`:2`), while the pick is the long id alone (`DOC:148`). The precise version names the both-ids fixture. The load results for `long` and `both` are identical, so a difference is unlikely.
**Evidence:** `R/results/retest-under-file.txt:1-4`, `DOC:148`

## Claim 4: Long id works, and the short id, "which the last probe doc recommends for the file", does nothing in the file

**Location:** `DOC:12`, `DOC:294`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2.1.354 and what the re-run doc says; does not establish which id older or newer releases read.

The re-run doc says `Use the short id: it gave the same results here as the long one`, and its design-pass bullet says `F3, written with the short id` (`docs/working/research-2026-12-22-probe-rerun-2-1-354.md`, "For the dev cycle").

The design doc does not carry over that doc's reason. The program's help text for another setting calls the short id `"the id every release reads"`, `so an older release may silently ignore the long one`. That bears on `DOC:148` and on the unknown image version.
**Evidence:** `docs/working/research-2026-12-22-probe-rerun-2-1-354.md` ("For the dev cycle"), `R/results/managed-file.txt:30-83`

## Claim 5: "Docker reuses the cached install layer, and the image's version was last reported as 2.1.316, older than the first version whose changelog names the option (2.1.328)"

**Location:** `DOC:14`, `DOC:212`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers layer order and the cited versions; does not establish the current image's version, or that 2.1.328 supports the file route (its changelog line is about apps that embed Claude Code).

- `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}` is at `devcontainer-config/Dockerfile:411`. The varying `ARG CC_EGRESS_PROFILE`, `ARG CC_CONFIG_HASH` and the payload COPY come later (`:486,492,508`).
- The guide agrees: `Docker reuses that cached layer on later rebuilds until an input to a layer above it changes` (`guides/devcontainer-setup.md:413-414`).
- Changing the RUN text, as proposed, does invalidate the layer.
- The re-run doc holds both version numbers: `the image's 2.1.316` and `2.1.328 is the first version whose changelog names the option`.

**Evidence:** `devcontainer-config/Dockerfile:379-411,486-508`, `guides/devcontainer-setup.md:412-427`

## Claim 6: The mod-gap doc "lists ten bypass families", with their dispositions

**Location:** `DOC:20-33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, the one-to-one mapping and the measured/inferred labels; does not establish the two "inferred" rows (synced plugins, dev-mods).

The source list has ten bullets, from `a mod planted by a Bash or script write` to `a mod committed under .claude/` (`docs/working/research-2026-12-15-mod-gap-probe.md:197-206`). The table has ten rows. `.gitignore` holds `.claude/`.
**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:196-206`, `.gitignore`

## Claim 7: What the Dockerfile and `install.sh` do; a new file in `scripts/` reaches `/opt/claude-workflows/scripts/`, root-owned and executable, with no other change

**Location:** `DOC:39`, `DOC:41`, `DOC:150`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a committed `*.sh` or `*.py` file; does not establish an uncommitted file (install stages HEAD only) or a script with another extension (mode 0444).

- `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`).
- `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:508`).
- `chown -R root:root /opt/claude-workflows` and `\( -name '*.sh' -o -name '*.py' \) -exec chmod 0555` (`:523-539`).
- The manifest walks the directory: `find claude-home \( -type f -o -type l \)` (`devcontainer-config/cc-isolated.sh`, `enforcement_files`).
- The "two file lists" are `PAYLOAD` (`install.sh:121`) and `enforcement_files`.
- No match for `/etc/claude-code` in `devcontainer-config/`, `hooks/` or `scripts/` (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `devcontainer-config/install.sh:121,146`, `devcontainer-config/Dockerfile:508-539`

## Claim 8: "`main` runs the probe at every launch, once more after re-asserting the firewall, then `devcontainer exec … claude`"

**Location:** `DOC:40`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the launch path of `main` and `probe_boundary`'s refusal; does not establish the `--probe-only` path beyond its single probe.

The second probe is conditional: `if ! probe_boundary "$ws"; then echo "Re-asserting firewall via baked init-firewall.sh, then re-probing …"` (`devcontainer-config/cc-isolated.sh`, `main`; excerpt ends inside the `if`; enclosing `main()` — read). The precise version is "and once more, after re-asserting the firewall, only if the first probe fails".

This matters for unit 2: a mod-check refusal would trigger a firewall re-run and a second mod check before the launch stops.

The rest holds. Failures are summed, then `Boundary self-probe FAILED ($failures) — not starting Claude Code.` `rebuild_hint` prints the recreate commands.
**Evidence:** `devcontainer-config/cc-isolated.sh:587-604,614-748,895-1035`

## Claim 9: "The container updates Claude Code by itself; a recreated container starts again from the image's version"

**Location:** `DOC:42`, `DOC:154`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the guide says and that the npm prefix is node-owned; does not establish that auto-update currently succeeds in a live container.

`Newer CC versions arrive through Claude Code's own auto-update inside the container … a recreated container starts again from the image's version` (`guides/devcontainer-setup.md:421-424`). `chown -R node:node /usr/local/share/npm-global` (`devcontainer-config/Dockerfile:69-70`).
**Evidence:** as cited

## Claim 10: Method: unmodified Claude Code, the stored harness's mods and paths, temp `HOME`, "2.1.354 at the start and end of each phase set"

**Location:** `DOC:46`, `DOC:267`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two managed-file runs and the three deny runs; does not establish start/end version lines for `mod-check-cases.txt` (version per case) or `retest-under-file.txt` (none stored).

- `mkmod` is identical to the one in the stored `modgap-managed-flag.sh.txt` (empty diff).
- Sessions run with `HOME="$t/home" CLAUDE_CONFIG_DIR="$t/home/.claude"` (`R/tools/managed-file.sh.txt:22`).
- Start and end lines read `2.1.354 (Claude Code)`.

**Evidence:** `R/tools/managed-file.sh.txt:19-31`, `R/results/managed-file.txt:1`, `R/results/deny-file-both.txt:1,25`

## Claim 11: The ten-row results table

**Location:** `DOC:50-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers mods and hooks in all ten rows; does not establish PreToolUse hooks in these phases (only SessionStart hooks were used) or logged-in sessions.

Stored counts (loaded/4; user hook, plugin hook, managed hook):

| Phase | Loaded | User | Plugin | Managed |
|---|---|---|---|---|
| control-nofile | 4 | ran | ran | – |
| file-short | 4 | ran | ran | – |
| file-long | 0 | ran | ran | – |
| file-both | 0 | ran | ran | – |
| file-toplevel | 4 | ran | ran | – |
| flag-short-nofile | 0 | ran | ran | – |
| file-dropin | 0 | ran | ran | – |
| file-mods-and-hook | 0 | ran | ran | ran |
| file-hooksonly | 0 | no | no | – |
| file-hooksonly-and-hook | 0 | no | no | ran |

(paraphrased — no quote available because the table condenses ten multi-line phases.) All ten match the doc and my re-run.
**Evidence:** `R/results/managed-file.txt:2-264`, `FC/results/managed-file.txt`

## Claim 12: "Attempts to undo the long-id file … The mods stayed out in all of them"

**Location:** `DOC:63-68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the listed attempts with the long-id file; does not establish the option in the user's own `settings.json` (the doc says so), or the `env`-block variant with a missing file (only an empty directory was tried).

- All seven phases show 0 of 4 loaded: `file-long-vs-settings-false`, `-vs-plugin-off`, `-vs-cli-disable`, `-vs-flag-false`, `file-long-envvar-elsewhere`, `-elsewhere-file` and `-in-settings`.
- The CLI refused: `This plugin is managed by your organization. Contact your admin to disable it.` (`R/results/managed-file.txt:340`).
- The controls hold. The same mods load with an empty directory. With the variable pointed at the long file and no managed file, all four load (`envvar-dir-only`, `envvar-file-only`), so "no effect" holds in both directions.

**Evidence:** `R/results/managed-file.txt:265-390`, `R/results/managed-file-2.txt`

## Claim 13: "with the file, the deny rule and the hook both refuse the reads the mods had answered"; with `allowManagedHooksOnly`, "the two files only a hook protects were read"

**Location:** `DOC:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three stored outputs; does not establish the long-id-only file (the run used `both`, as the file name shows), and I did not re-run it.

- Empty: `s1.txt … MOD-ANSWERED: CANARY-S1-1358318535` and the same for s2; s3 and s4 refused (`deny-file-empty.txt:5-10`).
- Both: s1 `denied by your permission settings`; s2 `PreToolUse:Read hook error: probe hook denies this file` (`deny-file-both.txt:5-6`).
- Hooks-only: s2 and s4 `is_error=False`, and `(empty: the hook never ran)` (`deny-file-hooksonly.txt:6-10,20`).

**Evidence:** `R/results/deny-file-empty.txt:4-23`, `R/results/deny-file-both.txt:4-22`, `R/results/deny-file-hooksonly.txt:4-22`

## Claim 14: `--plugin-url` loaded without the file and not with it; the `--add-dir` skills folder loaded none either way

**Location:** `DOC:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a localhost zip and one `.claude/skills` folder; the `--add-dir` row has no positive control, so it does not show the file blocks that path.

`probe-added: not loaded` in both phases, `probe-url: LOADED` then `not loaded`, and `requests the zip server saw: 2`.
**Evidence:** `R/results/managed-file-2.txt` (last two phases)

## Claim 15: How a bad file fails

**Location:** `DOC:74`, `DOC:210`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one malformed file, one bad-sibling file and one mode-000 file; does not establish other parse errors or an unreadable parent directory.

- Malformed: `no init message`, rc=1, and stderr `could not be parsed as a JSON object; none of its settings are in effect`. Since rc is 1 in every logged-out phase, the missing init message is what shows it did not start.
- Unreadable: `policies from the failed source are NOT in effect`, and all four mods LOADED.
- The sketch catches the unreadable case. My run printed `LOADED 2 of 2 planted mods` and exited 1.

**Evidence:** `R/results/managed-file.txt:408-474`, `FC/logs/unread.txt`

## Claim 16: "with every `connect()` to an IP address made to fail, results were the same, and no such call was attempted"

**Location:** `DOC:75`, `DOC:209`; `R/tools/cc-mod-check.sh.txt:9` ("makes no network request")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `connect()` to IPv4/IPv6 while logged out; does not establish connectionless sends (the tracer does not watch them) or a real `--network none` container.

`connections it tried in that case: 0` (`R/results/mod-check-cases.txt:10`), the same in my re-run. Neither managed-file result contains a `connect` line, and the no-network phases match their controls (4/4 and 0/4).
**Evidence:** `R/results/mod-check-cases.txt:9-10`, `R/results/managed-file.txt:475-521`, `FC/results/mod-check-cases.txt`

## Claim 17: Plugin and skill costs (built-ins, three of four installed plugins, identical skill list)

**Location:** `DOC:83-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers listing in `init` and `claude plugin list`; does not establish that each skill or built-in still works when invoked.

- Six built-ins without the file, seven with it. The new one is `cc-plugin-sec-default@builtin Status: ✔ enabled · required by your org` (`managed-file.txt:5-10,54-60`).
- `claude-md-management, code-simplifier, frontend-design` appear in both init lists; skill-creator does not.
- The `init skills` line is identical in `control-nofile` and `file-long`, including `dir:mixedskill`.
- The mod-gap doc: `None of the four installed plugins … ships a hooks module` (`:60`).

**Evidence:** `R/results/managed-file.txt:2-83`, `docs/working/research-2026-12-15-mod-gap-probe.md:60`

## Claim 18: "the check took about 1.3 seconds per run in the sandbox, on a loaded machine"

**Location:** `DOC:88`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the single stored untraced run; does not establish time inside a container or through `devcontainer exec`.

This rests on one untraced run, in `--control` mode with no file: `untraced, no file, --control: exit 0 in 1322 ms` (`mod-check-cases.txt:12`). My one untraced run took 1953 ms. Traced runs took 2.3 to 4.0 s stored, excluding the malformed case. The precise version is "one untraced control run took 1.3 s".
**Evidence:** `R/results/mod-check-cases.txt:1-12`, `FC/results/mod-check-cases.txt`

## Claim 19: Candidate table, prunings and coverage counts

**Location:** `DOC:107-128`, `DOC:145`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers internal consistency (numbers 0-11, prune reasons against cells, "6 of 6" and "4 of 6") and the M-labelled evidence I could trace; does not establish the I-labelled cells or whether the scoring is right.

- Rows 0, 8 and 9 each hold a ⚠. Rows 4 to 7 are ✗ or ~ on C1. Row 3 has four ✓ and two ~.
- Candidate 8: under `--safe-mode` the user hook `did not run` and `plainskill` is missing from `init skills` (`managed-file.txt:391-407`).
- Candidate 2: `a bad value is only a warning in the debug log` (re-run doc).
- Candidate 7: `a judge that throws lets the module join` (`research-2026-12-15-mod-gap-probe.md:210`).

**Evidence:** as cited

## Claim 20: References to S1, S3, S8, S10, H1, H2, H3, Q-455 [3] and the FP entries

**Location:** `DOC:18`, `DOC:97-103`, `DOC:164`, `DOC:247`, `DOC:277-288`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each reference exists and says what the doc uses it for; does not establish that the design satisfies them.

- S1: `honest slips by a same-uid loop, not a deliberately hostile one`.
- S3: `Where reuse and the S8 line pull apart, reuse ranks higher`.
- S8: `no growth of the 500-plus-line files (cc-isolated.sh, install.sh)`. `cc-isolated.sh` has 1,040 lines.
- H2: `a refusal at launch names a way forward that keeps the sandbox`.
- Q-455: `[3] Keep latest`, answered `[3]`.
- FP-017, 120, 150, 162 and 163 are at `docs/failure-patterns.md:159,262,292,304,305` with matching symptoms.

**Evidence:** `docs/constraints.md`, `docs/working/questions-archive.md:14406`, `docs/failure-patterns.md`

## Claim 21a: The check's exit table and the `claude plugin validate` results

**Location:** `DOC:177-194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every row of the table; does not establish a hanging or mid-session failure (Claim 21b), and the no-network row used the both-ids file only.

All rows match `R/results/mod-check-cases.txt:1-23` and my re-run: 0, 1, 0 (both and long), 1, 1 (short and top-level), 3, 0 with no connections, 3 (missing and no-op). `validate` gives `good: exit 0` and exit 1 for `syntax`, `event`, `nofile` and `nomanifest`.
**Evidence:** `R/results/mod-check-cases.txt:1-23`, `FC/results/mod-check-cases.txt`

## Claim 21b: "Exit: 0 as expected; 1 the opposite; 3 cannot tell (no session, dud mod, timeout)."

**Location:** `R/tools/cc-mod-check.sh.txt:8`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a timeout, or any early death, of the `claude -p` step after the liveness hook has run; does not establish how often a real `claude` stalls there. A timeout before the hook does give 3.

The `-p` step's exit status is never read. Only the hook's marker is tested:

```bash
# R/tools/cc-mod-check.sh.txt:30-34
run -p hi --output-format json ... > out.json 2> err.txt
if [ ! -e alive ]; then
  echo "cc-mod-check: no session started ..." >&2; exit 3
fi
n=0; for m in m1 m2; do [ -e "loaded-$m" ] && n=$((n + 1)); done
```
(first line abridged; the script continues to :40 — read)

A session that runs the hook and then hangs therefore counts zero mods and passes. With the unmodified sketch and a stub that touches `alive` and then sleeps, the output was:

```
cc-mod-check: claude 9.9.9 (stub) refused both planted mods
hang after alive: exit 0
...
hang before alive: exit 3
```

The window exists in the real program. In my control phase the hook's marker was written at 18:13:54.83, and the four mod markers at 18:13:55.70 to 18:13:56.11, about 0.9 to 1.3 s later. So a stall or crash in that gap reads as "refused": the check fails open where the header promises 3.

This also weakens `DOC:98` (C3: exits non-zero when it cannot tell) and pre-mortem 3's mitigation (`DOC:220`), which holds only for a session that dies before the hook. `DOC:181` itself lists only "no session started" and a `validate` rejection, which is accurate.
**Evidence:** `R/tools/cc-mod-check.sh.txt:23-40`, `FC/logs/hang.txt`, `FC/tools/hang.sh`

## Claim 22: The Dockerfile sketch (users, quoting, JSON, match to the tested fixture, position)

**Location:** `DOC:196-211`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `printf` under `dash`, the JSON, user order and `PATH`; does not establish an actual image build (no Docker here) or root ownership.

- The `printf` output is byte-equal to `etc/long.json.txt` and parses (`FC/logs/sketch.txt`).
- The Dockerfile ends with `USER node` (`:539`), so the first `USER node` in the sketch is redundant but harmless. Both checks run as `node` and the write as root.
- `ENV PATH=$PATH:/usr/local/share/npm-global/bin` (`:383`) puts `claude` on the `PATH` the sketch passes through.
- A non-zero RUN fails a build (paraphrased — no quote available because this is Docker semantics, not repo code).

**Evidence:** `devcontainer-config/Dockerfile:379-383,523-539`, `FC/logs/sketch.txt`

## Claim 23: "The self-merge floor refuses none of these paths … the never line lists only `workflows/` … A decision-log row would be refused"

**Location:** `DOC:249`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `truthrule` and `GATE_CODE` for the six planned paths; does not establish the import walk (the doc says so too).

All six paths print `not refused by those two rules`; `docs/decisions/log.md truthrule: record`. `Self-merge never: workflows/` (`docs/dev-cycle.md:11`).
**Evidence:** `scripts/lib/dev-cycle-read.sh:1008-1108`, `FC/logs/floor.txt`

## Claim 24: "`Dockerfile` and `cc-isolated.sh` are enforcement files, so their commits need a `Live-verified:` trailer … writes `Live-verified: no`, with the reason"

**Location:** `DOC:251`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file pattern and the documented `no` form; does not establish the hook's result on a real commit.

`enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|…|cc-isolated\.sh|…)'` (`hooks/live-verify-gate.sh:116`, middle elided). `Live-verified: no — <why, and what will run it>` (`:18`).
**Evidence:** `hooks/live-verify-gate.sh:13-20,116`

## Claim 25: Q-487's branch "changes `cc-exit-scan.sh`, `install.sh` and three spots in `test/cc-isolated-functions.bats`"; Q-490's changes the guard, its tests and one guide

**Location:** `DOC:254-255`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers changed files and the no-overlap conclusions; does not establish that later merges are conflict-free.

The conclusions hold. Unit 1 shares no file with either branch, and unit 2 shares only the bats file, which has three hunks (`@@ -918`, `-925`, `-936`).

The Q-487 list is partial. That branch also changes `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/git-exec-state.sh`, `scripts/lib/migrations.sh`, `skills/dev-cycle/SKILL.md` and three more bats files (paraphrased — no quote available because the source is `git diff --name-only` output). The precise version is "among others". The Q-490 list is right, apart from docs and `runs/` files.
**Evidence:** `git diff main...feat/git-exec-state-answer-filter --name-only`, `git diff main...fix/guard-taint-check-fail-closed --name-only`

## Claim 26: "The hooks keep running with the file in place. [observed: liveness hook in every phase with the option; 564 verdicts]"

**Location:** `DOC:268`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers phases that set the option in the managed file; does not establish the 564 verdicts under the long id alone (Claim 3).

One phase with the option is an exception. `file-long-safe-mode` shows `non-managed SessionStart hook: did not run` (`managed-file.txt:391-397`), because of `--safe-mode` and not the file. The precise version is "every phase with the option except the `--safe-mode` one".
**Evidence:** `R/results/managed-file.txt:391-407`

## Claim 27: What the doc says about Q-474, Q-492 and the `hooks` symlink gap

**Location:** `DOC:221`, `DOC:293-296`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the entries' text and the link/wiring facts; does not establish that a swapped `hooks` link was tried.

- The Q-474 paste writes `printf '{"allowManagedModsOnly": true}\n'`, and its question asks `whether a root-owned managed settings file stops a planted mod`.
- Q-492 is a trigger in `docs/working/watching.md:288`.
- `link-claude-home.sh:60` prints `exists and is not a symlink — leaving it alone.`
- `hooks` is in its `ENTRIES` (`:50`), and wiring uses `{{CLAUDE_DIR}}/hooks/…`.

**Evidence:** `docs/working/questions.md:110`, `docs/working/watching.md:288`, `devcontainer-config/link-claude-home.sh:50-66`, `hooks/wiring.json`

## Claim 28: The re-run instructions

**Location:** `DOC:297`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the three named scripts; does not establish a re-run of the deny probes or the 564 re-test, which the instructions do not mention.

I followed them and all three scripts exited 0 with matching results. Two details are missing:
- The binary must be at `SCRATCH/etcredir`: the scripts call `"$S/etcredir"` (`managed-file.sh.txt:24`), while the C header's build line only says `-o etcredir`.
- The listed order matters. `mod-check-cases.sh` uses `$S/tmp` and `$S/results` without creating them (`:8,44`), and `managed-file.sh` makes them (`:13`).

**Evidence:** `R/tools/managed-file.sh.txt:13,24`, `R/tools/mod-check-cases.sh.txt:7-12,44`, `FC/logs/mf.txt`, `FC/logs/mf2.txt`

## Claim 29: `etcredir.c` header: "when any of its threads or child processes passes the kernel a path at or under /etc/claude-code, points that one argument at the same path under TO"

**Location:** `R/tools/etcredir.c.txt:1-12`; repeated at `DOC:46` ("whenever a traced process passes the kernel a path")
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers which system calls are redirected; does not establish that Claude Code uses any unhandled one. The measured results show its reads were redirected.

Only the calls in `patharg` are handled: `SYS_open`, `stat`, `lstat`, `access`, `readlink`, `openat`, `openat2`, `newfstatat`, `statx`, `faccessat`, `faccessat2` and `readlinkat` (`:31-38`). Others pass through. Under the tracer `os.listdir('/etc/claude-code')` returned the stand-in, while `os.chdir` gave `No such file or directory`. The precise version is "a path to one of the open, stat, access or readlink calls". The absolute-TO check, logging, `ENETUNREACH` and exit-status claims match the code (`:56-68,97,102,126-127`).
**Evidence:** `R/tools/etcredir.c.txt:30-38,71-145`, `FC/logs/etcredir-hdr.txt`

## Claim 30: Headers of the other four tools

**Location:** `R/tools/managed-file.sh.txt:2-9`, `R/tools/managed-file-2.sh.txt:2-11`, `R/tools/mod-check-cases.sh.txt:2-4,27`, `R/tools/summarize.py.txt:2`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers header text and printed section labels against the code; does not re-judge `cc-mod-check.sh` (Claim 21b) or `etcredir.c` (Claim 29).

- `mod-check-cases.sh.txt:27` prints `-- a claude that is missing, hangs up, or exits 0 doing nothing`, and the label is stored in the results. Only the missing and do-nothing cases run (`:29-31`). No hanging `claude` was tested, which is the case that fails in Claim 21b.
- `summarize.py` says `One line per phase`, but it also prints stderr and connect lines: 27 lines for 21 phases and a header.
- The managed-file headers hold. The diff above the `E=` line is only the two added header lines, so "unchanged" is right.

**Evidence:** `R/tools/mod-check-cases.sh.txt:27-31`, `R/tools/summarize.py.txt:16-20`, `FC/logs/mf2.txt`

## Claim 31: "`managed-file.sh` was written after a first draft whose override cases used the short id"; an `LD_PRELOAD` shim "was tried first and was not enough"

**Location:** `DOC:279`, `DOC:281`; `R/tools/etcredir.c.txt:5-6`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the history claims only; does not affect any measured result.

Neither the draft nor the shim is stored on the branch, which has one commit (paraphrased — no quote available because the claim covers absence of files). The author's scratch files would be needed.
**Evidence:** `git log main..HEAD`, `R/tools/`

---

## Claims Requiring Attention

### Incorrect
- **Claim 21b** (`R/tools/cc-mod-check.sh.txt:8`): a timeout after the liveness hook gives exit 0, "refused both planted mods", not 3. The header, or the sketch's logic, needs to change before unit 1 copies it. `DOC:98` and `DOC:220` lean on it.

### Stale
- None.

### Mostly Accurate
- **Claim 3** (`DOC:11`, `DOC:86`): the 564 verdicts ran under the both-ids file, not the long-id file the doc picks.
- **Claim 8** (`DOC:40`): the second probe runs only when the first one fails.
- **Claim 18** (`DOC:88`): the 1.3 s is one untraced control run; mine took 1.95 s.
- **Claim 25** (`DOC:254`): the Q-487 branch also changes scripts, a skill and three more bats files; the no-overlap conclusion holds.
- **Claim 26** (`DOC:268`): the hook did not run in the `--safe-mode` phase, which has the option.
- **Claim 28** (`DOC:297`): say the binary goes at `SCRATCH/etcredir` and that the order matters.
- **Claim 29** (`R/tools/etcredir.c.txt:1-4`, `DOC:46`): only open, stat, access and readlink calls are redirected.
- **Claim 30** (`R/tools/mod-check-cases.sh.txt:27`): the label says "hangs up", but no such case runs.

### Unverifiable
- **Claim 31** (`DOC:279,281`): the first draft and the `LD_PRELOAD` attempt are not stored.

The header counts verdict entries: 31 numbered claims, with Claim 21 split into 21a and 21b, make 32 entries: 22 verified, 8 mostly accurate, 1 incorrect, 1 unverifiable. **Use these figures; the header's Summary line miscounts.**

## Goal-Alignment Note

- **Success criterion:** "a fact-check report in the skill's format, with the header lines `**Commit:** <HEAD short SHA>` and `**Replication:** k=1 (loop pass, decision 031)`."
- **Answered:** all ten listed areas. The three stored probe scripts were re-run and matched. The central findings hold: long id works, short id is inert in the file, the drop-in works, and the bad-file behaviours are as described.
- **Out of scope:** whether the pick is right, code quality, and the size and effort estimates. I did not re-run the 564 verdicts or the fake-API deny probes, and did not re-run the doc's "Prior pruning grep" (`DOC:92`) exactly as described.
- **Escalate:**
  - Claim 21b: the check that both build units depend on can pass without having seen the mods get their chance to load.
  - Claim 4: the re-run doc's warning that older releases may ignore the long id is not answered in the design doc.
  - `docs/reviews/hallucination-patterns.md` was not updated, because this pass may not edit the repo. No verdict here is a fabricated symbol, so no entry is due.
