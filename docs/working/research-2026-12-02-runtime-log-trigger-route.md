# Research: a readable route for decision 039's runtime-log trigger

Goal: the dev cycle decides decision 039's revisit trigger from evidence, through a read-only route to `/run/cc-sni-proxy/proxy.log` (and the pins it is compared with) and nothing else outside the repo.
Problem framing: the trigger is a mechanical comparison (FAIL name and address against that name's `host-record` pins), so the route should hand the cycle the comparison, not the files. Considered and discarded: framing it as a `--check-path` permission problem (letting the cycle open the two files), which leaves the comparison to prose (S4) and adds the first non-repo path to a reader whose whole contract is "tracked files".
Project state: `--check-path` refuses any path that is not tracked (or a gitignored file under `docs/working/`), so step 2 can only record "cannot tell" for decision 039 (cite: de858aa0 | feat/runtime-log-trigger-route | docs/working/briefs/2026-12-02-runtime-log-trigger-route.md).
Task status: implemented and tested on the branch; review-fix loop below.

## What exists

- Decision 039's `## Revisit triggers`: revisit if the proxy log shows `FAIL sni=<exact name>` for an address not among that name's `host-record` lines in `/etc/dnsmasq.d/cc-allowlist.conf`; a FAIL at a pinned address is residual 1 (a dead pin), not the trigger.
- The digest's section 2 (`scripts/dev-cycle.sh`) prints every record's trigger text and never reads evidence; `check_path` allows tracked files and ignored files under `docs/working/` only.
- The log's writer, `devcontainer-config/cc-sni-proxy.py`: `log()` prints `%Y-%m-%dT%H:%M:%S <msg>`; the FAIL line is `FAIL sni=<name> orig_dst=<ip>:<port>: <error> (...)`. The name has passed `normalise_name` (lower-case hostname labels) and the allowlist; `orig_dst` is `inet_ntoa` of the kernel's original destination, or `unknown`. The daemon opens the log as root (`os.open(..., 0o644)`) before dropping to `ccproxy`, with `O_TRUNC`: the log restarts each firewall start.
- The pins' writer, `devcontainer-config/init-firewall.sh` (`compose_dnsmasq_conf`): one `host-record=<name>,<ipv4>` per address, as root. In this container both files are `root:root` 0644 under `root:root` 0755 directories.
- Test overrides of image paths elsewhere are env variables (`CC_SNI_RUN_DIR`, `CC_DNSMASQ_CONF` in `init-firewall.sh`); the digest's own test-only variable is `DEV_CYCLE_TODAY`.

## Invariants

- The cycle gets no general way to read outside the repo: the two paths are constants in `scripts/lib/runtime-log.sh`; repo text decides only whether the section prints (a trigger naming the log), never what is read.
- A file that cannot be read is "not readable", never zero (H2).
- `GATE_CODE` already covers `scripts/lib/`, so the new lib is gate code with no change to that pattern (H1's success line).
- Existing digest tests are untouched: a record that does not name the log reads nothing outside the repo.

## Divergent design: the route's shape

Seeded with `docs/constraints.md` and the brief's own constraints (fixed root-owned paths, refuse symlinks, non-regular and non-root files, hermetic tests).

| Option | Verdict |
|---|---|
| [1] A digest subsection under the record, printing FAIL counts by name and address, classed against the pins | **chosen** |
| [2] A fixed allowance in `--check-path` for exactly the two absolute paths; the cycle reads and compares | pruned: S4 (the comparison stays prose), and it gives the cycle raw outside-repo reads through the reader whose contract is tracked files |
| [3] A new `--check-runtime` mode printing the same counts | pruned: dominated by [1]; S6/S10, step 2 must remember to call it, while the digest already runs every cycle |
| [4] A FAIL count line in the release paste | pruned: the owner chose against it (Q-376 line B7, "let it read") and it spends a host paste (S10) |
| [5] Status quo, "cannot tell" every cycle | pruned: S5's motive is real, the trigger can never fire as things stand |

Path A: [1] dominates. Smaller choices, one line each:
- Test override: `DEV_CYCLE_RUNTIME_ROOT` prefixes both fixed paths and `DEV_CYCLE_RUNTIME_UID` (honoured only with it) sets the owner; the owner stays root unless the test names one, and the section prints a bold "Test override" line whenever the root is set. Alternatives (a PATH-shimmed `stat`, owner taken from the parent directory) are less direct.
- Symlinks: every component below the root is tested with `-L`, then the opened fd is re-checked (regular, owner), so a swap to a non-regular or non-root file after the path checks is seen; a component swapped for a symlink to another root-owned file after the walk is not, and only root can make that swap (FP-193 below).
- Zone and unpinned exact names: a FAIL for a name with no `host-record` line prints as `no-pin` rather than as the trigger; telling a zone from an exact name needs the proxy's allowlist, a third file out of scope.
- Placement: a new lib (`scripts/lib/runtime-log.sh`, 127 lines after the final-pass fixes, by `wc -l`) rather than growing `dev-cycle.sh` (784 lines at the base, 802 after). Lines changed in `scripts/` and `skills/` (not tests, not this doc): 167 added, 3 removed, above the brief's "about 60-120": the review rounds added the case folding, the class-rank sort, the unrecognised-line count, the streamed read and the once-per-section lib load.

## Plan

1. Tests first (`test/scripts/dev-cycle-runtime-log.bats`), every case under a temp root.
2. `scripts/lib/runtime-log.sh` with `rt_open`, `rt_section` and `rt_refused`; `dev-cycle.sh` sources it once at the top of section 2 (a bold "NOT read" line there if the lib is missing, a symlink or unparseable) and calls `rt_section` after a record whose trigger names `RT_LOG`. (Plan as built after the review rounds; the first commit had `rt_read` and a per-record load.)
3. Header text of `dev-cycle.sh` names the new output; step 2 of `skills/dev-cycle/SKILL.md` says how to decide on it.

## Pre-mortem: bypass families

- A path override reachable outside tests: any caller can export `DEV_CYCLE_RUNTIME_ROOT`. It only prefixes the two fixed paths (no free path), it keeps the root-owner check unless `DEV_CYCLE_RUNTIME_UID` is also set, and it is printed in bold in the digest, so an honest slip shows. A same-uid agent setting both on purpose is a hostile author, out of scope by S1.
- A log line crafted to look like a pinned address: a line counts only in the proxy's full shape (timestamp, `FAIL`, `sni=` hostname, `orig_dst=<dotted quad>:<port>:`), and the address compares as an exact string against that same name's pins: `203.0.113.70` against a pin of `203.0.113.7`, another name's pin, or `203.0.113.7x` never counts pinned (tested). Any other line holding `FAIL sni=` is counted as unclassified, in bold. The name in the log has passed the proxy's hostname check, so it cannot carry spaces to shift fields.
- A missing file read as "none fired": a missing, symlinked, non-regular or non-root file prints "**Runtime evidence was NOT read** ... cannot tell", and no `FAIL lines:` count at all (missing and symlink tested on both files; FIFO on the log; wrong owner on the pins file, read first). A readable empty log reads zero, and step 2 notes the log restarts at each firewall start.
- Residual: a FIFO swapped in after the `-f` check would block the open; only root can write those directories in the image.

## Gotchas

Failure-pattern grep: FP-034, FP-146, FP-167, FP-193
- FP-034 (fixed tmp path symlink TOCTOU) and FP-193 (an existence test followed a symlinked parent): every path component is tested, and the opened fd is re-checked after the open.
- FP-146, FP-167 (symlink hashed by target; tracked symlink to an absolute host path): no symlink in either path is followed: every component is refused if it is one; only `/dev/fd/N` (the open file itself) and the test-only root prefix are followed.

Grep: `grep -inE 'silent zero|read as zero|missing file|runtime log|symlink|not root-owned|env override|override reachable' docs/failure-patterns.md`.

## Verification

- `bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok before review, 138 after round 1, 140 after round 2 and after the final-pass fixes.
- shellcheck on the lib, `dev-cycle.sh` and the new bats file: clean. `scripts/hermeticity-lint --root .`: clean.
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suites ran under `bats` plus the hermeticity lint.
- Live: the digest in this container prints, under decision 039, `FAIL lines: 0 of 58 lines.` (58 at that moment; the log grows) with every class 0 (real files, root-owned).

## Review round 1

Pass 1 of `/code-review` (rubric `docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md`) found no red and eight ambers; all are fixed in the round-1 commit:
- The trigger test was `trig | grep -q` under `pipefail`: grep's early exit could kill `trig` with SIGPIPE past about 4 KB and drop the section with no line at all. Now the trigger text is captured once and matched in bash; a bats case uses an 84,000-byte section.
- Pin names fold to lower case (the proxy logs lower-cased names; init-firewall.sh admits capitals).
- The pair listing sorts by class rank, `unpinned` first, so the trigger's own pairs are never the ones cut at 30.
- The log path is matched through the lib's `RT_LOG`; the lib loads once at section 2, and a missing lib prints one bold "NOT read" line there.
- Writer-format drift: a bats case holds the writers' format strings (`cc-sni-proxy.py`'s FAIL f-string and timestamp, init-firewall.sh's `host-record` echo), and a line in none of the proxy's ALLOW, REJECT, FAIL or startup (listening) shapes is counted in bold (the real log holds asyncio warnings, so the count is honest noise, not zero). The proxy's CONTRACT docstring is not edited to name this reader: `cc-sni-proxy.py` is an enforcement file (a live-verified trailer and an image rebuild for a comment), and the bats case is the tie that fails.
- A refusal now prints the digest's bold "**Runtime evidence was NOT read** —" shape; the skill's step 2 says unclassified lines mean "cannot tell", as the digest does.
- The log and pins stream straight from the checked fds into one awk (no copy in bash memory, no environment-size limit).

Failure-pattern skip: the two review-round fix(...) commits (17b960b7, d3662b70) repair this branch's own unmerged code (a pipe exit status and a case fold caught in review), not a shipped failure; FP-034 and FP-193 already name the path-resolution shape.

## Review round 2

Pass 2 (`--loop-pass` over the round-1 fix) found no red; its ambers are fixed in the round-2 commit:
- With the lib missing and an `RT_LOG` in the caller's environment, the digest called an undefined `rt_section` and died. Section 2 now unsets `RT_LOG`/`RT_PINS` before sourcing and dispatches on `rt_loaded`; the lib-missing bats case exports `RT_LOG` and counts the NOT-read line once.
- A read or awk failure partway printed a zero summary before the digest died. The summary is now captured and printed only on success; otherwise the bold refusal (a bats case with a failing `awk` shim).
- Pins-format drift was silent. The summary prints the number of host-record lines read, and a bold "cannot tell" when FAIL lines exist and no pin was read.
- `address-unknown` could hide a pinned name's failure; it now gets a bold "cannot tell" line, and step 2 says so.
- Wording: refusal reasons read as English after "is" ("not openable", "of unreadable ownership"); the cut list uses the digest's "…"; the stale test name is fixed; step 2 lists every refusal cause.
- Not changed: the in-band `\037` separator (architecture pass 2, Minor): a pins line equal to it would turn the rest into loud "other" lines, and the root writer's name and address checks cannot emit one.

## Final confirming pass

The final pass (k=3 fact-check, four critics, Stage 2.5 on three routed claims; rubric `docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md`) found no red and no Incorrect. Fixed after it, without a further review pass (the loop's third iteration; each fix is small and has a bats case or is wording):
- "Never a partial zero" depended on the caller's `pipefail`: `rt_section` now sets it for itself (`local -`), and the failure bats case runs without it for a failing `awk` and a failing `cat`.
- The pair list's `sort | cut | head` child could fail unseen: the first 30 pairs are now picked inside awk (rank, then name and address; 3 s at a synthetic 200,000 distinct pairs).
- `no-pin`: step 2 now says the digest cannot split a zone name (not the trigger) from an exact name that went unpinned (the trigger's words, not its reason) and has the cycle look the name up in the tracked egress profiles and decide "cannot tell" for an exact one. Reading the proxy's allowlist would be a third outside file, out of the brief's scope.
- Wording: the Plan line, the NOT-read cause lists, the header's lib-missing causes and wrap, the Test-override line, the fd re-check comment (a FIFO swapped in after `-f` would block, root only), the counts above.
- Residual, recorded: the classifier keys on the FAIL line's `orig_dst` (the client's destination), the only address the line carries, as decision 039's wording does; a client dialling a stale address for a pinned name also reads `unpinned`, so the trigger errs toward firing.

## Files read

Last verified: 2026-12-02
docs/decisions/039-pin-resolver-to-phase-a.md
scripts/dev-cycle.sh
scripts/lib/dev-cycle-read.sh
scripts/lib/landings.sh
skills/dev-cycle/SKILL.md
docs/constraints.md
docs/roadmap.md
docs/failure-patterns.md
devcontainer-config/cc-sni-proxy.py
devcontainer-config/init-firewall.sh
test/init-firewall-rules.bats
test/scripts/dev-cycle.bats
hooks/live-verify-gate.sh
workflows/research-plan-implement.md

## For the dev cycle

Decision 039's trigger now has evidence in the digest: read section 2's "Runtime evidence" under the record; `unpinned` above zero fires it. No question for the owner.
