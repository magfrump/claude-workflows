# Research: a readable route for decision 039's runtime-log trigger

Goal: the dev cycle decides decision 039's revisit trigger from evidence, through a read-only route to `/run/cc-sni-proxy/proxy.log` (and the pins it is compared with) and nothing else outside the repo.
Problem framing: the trigger is a mechanical comparison (FAIL name and address against that name's `host-record` pins), so the route should hand the cycle the comparison, not the files. Considered and discarded: framing it as a `--check-path` permission problem (letting the cycle open the two files), which leaves the comparison to prose (S4) and adds the first non-repo path to a reader whose whole contract is "tracked files".
Project state: `--check-path` refuses untracked paths, so step 2 can only record "cannot tell" for decision 039 (cite: de858aa0 | feat/runtime-log-trigger-route | docs/working/briefs/2026-12-02-runtime-log-trigger-route.md).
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
- Symlinks: every component below the root is tested with `-L`, then the opened fd is re-checked (regular, owner), so a swap after the path checks is seen (FP-193 below).
- Zone and unpinned exact names: a FAIL for a name with no `host-record` line prints as `no-pin` rather than as the trigger; telling a zone from an exact name needs the proxy's allowlist, a third file out of scope.
- Placement: a new lib (`scripts/lib/runtime-log.sh`, 98 lines) rather than growing `dev-cycle.sh` (784 lines).

## Plan

1. Tests first (`test/scripts/dev-cycle-runtime-log.bats`), every case under a temp root.
2. `scripts/lib/runtime-log.sh` with `rt_read` and `rt_section`; `dev-cycle.sh` sources it after a record whose trigger names the log, and says "NOT read" if the lib is missing or does not parse.
3. Header text of `dev-cycle.sh` names the new output; step 2 of `skills/dev-cycle/SKILL.md` says how to decide on it.

## Pre-mortem: bypass families

- A path override reachable outside tests: any caller can export `DEV_CYCLE_RUNTIME_ROOT`. It only prefixes the two fixed paths (no free path), it keeps the root-owner check unless `DEV_CYCLE_RUNTIME_UID` is also set, and it is printed in bold in the digest, so an honest slip shows. A same-uid agent setting both on purpose is a hostile author, out of scope by S1.
- A log line crafted to look like a pinned address: a line counts only in the proxy's full shape (timestamp, `FAIL`, `sni=` hostname, `orig_dst=<dotted quad>:<port>:`), and the address compares as an exact string against that same name's pins: `203.0.113.70` against a pin of `203.0.113.7`, another name's pin, or `203.0.113.7x` never counts pinned (tested). Any other line holding `FAIL sni=` is counted as unclassified, in bold. The name in the log has passed the proxy's hostname check, so it cannot carry spaces to shift fields.
- A missing file read as "none fired": a missing, symlinked, non-regular or non-root file prints "Not readable ... cannot tell", and no `FAIL lines:` count at all (tested for both files). A readable empty log reads zero, and step 2 notes the log restarts at each firewall start.
- Residual: a FIFO swapped in after the `-f` check would block the open; only root can write those directories in the image.

## Gotchas

Failure-pattern grep: FP-034, FP-146, FP-167, FP-193
- FP-034 (fixed tmp path symlink TOCTOU) and FP-193 (an existence test followed a symlinked parent): every path component is tested, and the opened fd is re-checked after the open.
- FP-146, FP-167 (symlink hashed by target; tracked symlink to an absolute host path): no symlink is followed at all here.

Grep: `grep -inE 'silent zero|read as zero|missing file|runtime log|symlink|not root-owned|env override|override reachable' docs/failure-patterns.md`.

## Verification

- `bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok.
- shellcheck on the lib, `dev-cycle.sh` and the new bats file: clean. `scripts/hermeticity-lint --root .`: clean.
- `scripts/confine-tests.sh --probe` exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." So the suites ran under `bats` plus the hermeticity lint.
- Live: the digest in this container prints, under decision 039, `FAIL lines: 0 of 58 lines.` with every class 0 (real files, root-owned).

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
