Commit: a8978063

# Security Review — feat/runtime-log-trigger-route, pass 2 (round-1 fix range)

**Scope:** `git diff aa43fe31..a8978063` excluding docs/reviews (the round-1 fix commit 17b960b7): `scripts/lib/runtime-log.sh`, `scripts/dev-cycle.sh` (section 2), `skills/dev-cycle/SKILL.md` step 2, `test/scripts/dev-cycle-runtime-log.bats`, research doc's Review round 1. Partial scope: commits de858aa0..aa43fe31 are context only.
**Date:** 2026-12-02
**Based on:** `docs/reviews/code-fact-check-report.md` (pass 2, k=1) and its escalations E1, E2; pass 1's `docs/reviews/security-review-2026-12-02.md` (context).
**Threat model:** `docs/constraints.md` on main: H1, H2, S1 (a deliberately hostile same-uid author, branch or planted environment is out of scope).

No HALT block: no escalation pattern matched.

## Trust Boundary Map

```
B1: [/run/cc-sni-proxy/proxy.log, appended by ccproxy through root's fd] → [rt_open path+fd checks → awk shape classifier, 200-byte quote] → [digest text an agent reads]
B2: [/etc/dnsmasq.d/cc-allowlist.conf, written by root's init-firewall.sh] → [rt_open path+fd checks → awk host-record parser, \037 separator] → [pin table in awk]
B3: [decision record `## Revisit triggers` text (repo text)] → [trig awk → `"$t" != *"$RT_LOG"*` substring test] → [whether rt_section runs]
B4 (new): [caller environment: RT_LOG, DEV_CYCLE_RUNTIME_ROOT/UID, exported functions] → [section-2 `source` of the lib (overwrites RT_LOG only when the lib loads)] → [record-loop dispatch to rt_section]
B5: [digest stdout/stderr, including B1 text] → [scrub_reexec's perl scrub (C0 incl. \037, C1, bidi, tags; 4096-byte line cut)] → [the dev-cycle skill / agent]
```

| Label | Source | Mutability | Trust (per sink class) |
|---|---|---|---|
| S1 | proxy.log lines | runtime-mutable (appended while running; hostnames chosen by whatever a client connects to) | UNTRUSTED for the prompt/markdown sink (quoted lines, listed names); used for counts only after the shape check |
| S2 | cc-allowlist.conf lines | deploy-time (rewritten at each firewall start by root; names pass HOST_RE, addresses an IPv4 regex) | trusted for parsing; its *format* is unmodelled input under H2 |
| S3 | decision record trigger text | runtime-mutable repo text | UNTRUSTED for exec/path sinks (none reached); used only as a boolean gate and printed as quoted data |
| S4 | caller env `RT_LOG` | runtime env, set by whoever starts the digest | UNTRUSTED for dispatch (Finding 1) |
| S5 | caller env `DEV_CYCLE_RUNTIME_ROOT`/`_UID` | runtime env (test seam) | UNTRUSTED for path sinks; honoured with a bold banner (pre-existing, outside this range) |
| S6 | `$SCRIPT_DIR/lib/runtime-log.sh` | install-time code (the installed copy, H1) | trusted for `source` after `-f`, `! -L`, `bash -n` |
| S7 | code constants (`RT_LOG`, `RT_PINS`, awk program, `"sort \| cut -f 2- \| head -n 30"`, RT_WHY strings) | code-constant | trusted (all sinks) |

What crosses: two root-owned runtime files (B1, B2) become counts and up to five quoted lines in a digest an agent reads; repo text (B3) only decides whether the section runs. The fix adds B4: the record loop now dispatches on a shell variable that the lib sets only when it loads, so with the lib absent the caller's environment decides the dispatch.

## Findings

#### 1. With lib/runtime-log.sh absent and `RT_LOG` exported by the caller, the record loop calls an undefined `rt_section` and the whole digest dies (exit 127) — escalation E1 confirmed

**Severity:** Low
**Location:** `scripts/dev-cycle.sh:295-300`, `scripts/dev-cycle.sh:343`
**Boundary:** B4
**Move:** 3 (error path), 1 (trust boundaries)
**Confidence:** High (mechanism executed); Low (likelihood: needs a caller environment that exports `RT_LOG` and an install missing the lib)
**Legibility-target:** for-author

**Evidence:**
```
rl="$SCRIPT_DIR/lib/runtime-log.sh"
if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then
  # shellcheck source=lib/runtime-log.sh
  source "$rl"
else
  echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: decide any trigger naming a runtime log \"cannot tell\"."; echo
fi
...
  [[ -z "${RT_LOG-}" || "$t" != *"$RT_LOG"* ]] || rt_section
```
Executed (fact-check `fc/envprobe-out.txt`): `scripts/dev-cycle.sh: line 343: rt_section: command not found`; this review's reduction `RT_LOG=/run/cc-sni-proxy/proxy.log bash -c 'set -euo pipefail; t="see /run/cc-sni-proxy/proxy.log"; [[ -z "${RT_LOG-}" || "$t" != *"$RT_LOG"* ]] || rt_section; echo after'` → `rt_section: command not found`, `rc=127`, no `after`.

`RT_LOG` is the lib's constant, but the dispatch reads it as a plain shell variable, which an exported environment variable of that (generic) name also fills; `scrub_reexec` re-execs with the environment intact. When the lib loads, `source` overwrites it, so the bug exists only on the lib-missing path the round-1 fix was meant to make "say so once". It fails loudly (exit 127, and the skill stops the cycle on a non-zero digest), so H2 holds and no security property is breached; the cost is a whole cycle lost for an honest environment collision, and a short `RT_LOG` value would match nearly every trigger. The lib-missing bats case (`test/scripts/dev-cycle-runtime-log.bats:146-153`) runs with `RT_LOG` unset, so it does not cover this.

**Recommendation:** Dispatch on the function, not the variable: `declare -F rt_section >/dev/null && [[ "$t" == *"$RT_LOG"* ]] && rt_section` (written so set -e is not tripped), or `unset RT_LOG RT_PINS` before the `if`. Add the bats case with `RT_LOG` exported and the lib removed.

#### 2. Round 1 dropped the "read failed" refusal: a read or awk failure in the streamed pipeline prints a zero summary line, then ends the digest non-zero instead of a per-trigger "NOT read"

**Severity:** Low
**Location:** `scripts/lib/runtime-log.sh:60-102` (old `rt_read`'s `elif ! RT_TEXT="$(cat <&"$fd")"; then RT_WHY="read failed"` removed)
**Boundary:** B1, B2
**Move:** 3 (error path)
**Confidence:** High (executed with a PATH-shimmed `cat` and `awk`); Low likelihood (a read error on a tmpfs/regular root file is rare; awk exhaustion on a very large log is the realistic trigger)
**Legibility-target:** for-author

**Evidence:**
```
  { cat <&"$pfd"; printf '\n\037\n'; cat <&"$lfd"; } | LC_ALL=C awk '
  ...
    }'
  exec {pfd}<&- {lfd}<&-
}
```
Probe (scratch `sec/probe.sh`: `set -euo pipefail; source lib; false || rt_section; echo AFTER`), shim `cat` that reads then exits 1:
```
cat: read error
FAIL lines: 0 of 0 lines. unpinned (an address not among the name's host-record lines: the trigger): 0; pinned (residual 1, a dead pin, not the trigger): 0; no-pin (...): 0; address-unknown (...): 0.
rc=1
```
Shim `awk` exiting 2 → no summary, `rc=2`.

The brace group runs in a pipeline subshell that inherits errexit, so a failing first `cat` also suppresses the separator and the log; awk then sees only pins and prints "0 of 0 lines … unpinned 0" before pipefail ends the digest. Fail-closed still holds end to end: `scrub_reexec` returns the body's status (`exit "${PIPESTATUS[0]}"`) and the skill says "If the digest fails (non-zero exit or a missing section), stop the cycle" (`skills/dev-cycle/SKILL.md:459`). But two things regressed against the pre-fix code and the lib's own contract ("otherwise the section prints a bold "NOT read" line with the reason, never a zero"): a zero line is printed for a file that was not fully read, and one unreadable runtime file now stops the whole cycle rather than yielding one "cannot tell".

**Recommendation:** Capture the bounded awk output and print it only on success, refusing otherwise, e.g. `if out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '…' )"; then printf '%s\n' "$out"; else RT_WHY="read failed"; rt_refused "the log or pins"; fi` (the output is ~40 lines, so C1's streaming gain is kept), and add a bats case with a failing `cat` shim.

#### 3. A pins file with zero recognised `host-record=` lines is silent: every FAIL reads `no-pin` and the trigger reads 0 — escalation E2

**Severity:** Low
**Location:** `scripts/lib/runtime-log.sh:62-71`, `:92-93`
**Boundary:** B2
**Move:** 2 (implicit assumption), 11 (bypass enumeration of the classifier)
**Confidence:** Medium (traced; reachable only through writer-format drift or an image whose init-firewall.sh differs from the installed scripts)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    !inlog {
      if ($0 !~ /^host-record=/) next
```
and the summary prints no pin count:
```
      printf "FAIL lines: %d of %d lines. unpinned (...): %d; pinned (...): %d; no-pin (...): %d; address-unknown (...): %d.\n", \
        fails, lines, cnt["unpinned"], cnt["pinned"], cnt["no-pin"], cnt["address-unknown"]
```
A count of skipped pins lines would be noise (the live file holds 46 lines, 23 of them `host-record=`; the rest are `server=`, comments and options). The missing signal is the count of pins read. If the writer's format drifts (say `address=/name/ip`), or phase A pins nothing, every FAIL lands in `no-pin` and the skill reads "`unpinned` above zero fires the trigger" as not fired. The bats writer grep (`dev-cycle-runtime-log.bats:160`) guards drift inside this repo only, not an installed copy that reads an image built from another revision. This is an H2 legibility gap ("unmodelled input … names what went unenforced"), not a security breach: an unserved pin makes egress fail closed.

**Recommendation:** Add the number of host-record lines read to the summary line, and print it in bold with "cannot tell for unpinned" when it is 0 and there are FAIL lines.

#### 4. Out-of-scope and legibility notes (Informational)

**Severity:** Informational
**Location:** `scripts/lib/runtime-log.sh:37,39,106`; `scripts/dev-cycle.sh:343`
**Boundary:** B4, B5
**Move:** 1, 3
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
  { exec {RT_FD}<"$base$1"; } 2>/dev/null || { RT_WHY="cannot be opened"; return 1; }
  elif ! u="$(stat -L -c %u -- "/dev/fd/$RT_FD" 2>/dev/null)"; then RT_WHY="its owner cannot be read"
  echo "**Runtime evidence was NOT read** — $1 is $RT_WHY. ...
```
Executed (log `chmod 000`): `**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log is cannot be opened.`

- The refusal template "$1 is $RT_WHY" makes "is cannot be opened" and "is its owner cannot be read". It still fails closed and bold; reword those two reasons ("unopenable", "of unreadable ownership") or the template.
- With the lib missing, an environment exporting both `RT_LOG` and a `rt_section` function (`BASH_FUNC_rt_section%%`) would run caller-supplied code in the digest. That needs a planted environment: out of scope (constraints S1), not counted toward HALT. Finding 1's fix (dispatch only on a function the lib defined, or `unset`) narrows this as a side effect only if it also checks the lib loaded, e.g. a `rt_loaded=1` set after `source`.

## Untested bypass candidates

Guardrail: the awk shape classifier (the "never reads as zero" guard) and rt_open.

- **Writer-format drift between the installed scripts and the running image** (e.g. a newer proxy logs `FAIL` as a `REJECT … connect failed` line): such a line has `$2 == "REJECT"` and would be skipped silently. Traced statically; not executed across versions, because the bats writer grep only holds this repo's copy.
- **A partial last line while the proxy is appending** during the read: expected to land in `bad` or `other` (loud). Not executed.
- **A log so large that awk exhausts memory** (`by[]` grows per distinct name/address pair): leads to Finding 2's failure mode. Not executed (performance's domain).

Tested and recorded: a pins file without a trailing newline (classified correctly); a pins line that is a lone `\037` (the remaining pins and the real separator count as bold "other" lines, so it is loud and not silent; the root writer's HOST_RE and IPv4 checks prevent it); a log that is a FIFO, unreadable, or owned by the wrong uid (each gives a bold NOT read, and the digest goes on); CRLF and leading-whitespace log lines (traced: CR makes `$2` unequal, which counts as "other"; leading blanks are ignored by field splitting).

## Endorsement Claims

- **Claim:** rt_section closes both opened fds on the success path, and the fd it opened on each refusal path, leaving no descriptor open after it returns.
  **Location:** `scripts/lib/runtime-log.sh:42,55,102`
  **Evidence:** executed
  **Verified:** `ls /proc/$$/fd` after `rt_section` printed `0 1 2 255` for a classified run, a log refused as unopenable, as a FIFO, and the pins refused for owner uid.
  **Not verified:** the fds held by the awk-spawned `sort | cut | head` children while they run (inherited read-only, process-lifetime), and the set -e exit path (the process ends, so nothing persists).
  **route: code-fact-check**

- **Claim:** A pins file lacking a trailing newline yields the same classification as one with it, because the separator printf starts with `\n`.
  **Location:** `scripts/lib/runtime-log.sh:60-61`
  **Evidence:** executed
  **Verified:** probe b gave `unpinned … 1; pinned … 1` with the pins line unterminated.
  **Not verified:** pins files with CRLF endings (root's writer emits LF; not run).

- **Claim:** Log text reaches the digest only as at most five lines cut at 200 bytes, each prefixed `  > `, plus name/address pairs whose names passed the proxy's `LABEL` hostname check, and all of it passes through the scrub, which deletes `\037` and other C0 controls.
  **Location:** `scripts/lib/runtime-log.sh:76,96,98`; `scripts/lib/dev-cycle-read.sh` `scrub`; `devcontainer-config/cc-sni-proxy.py:69-77`
  **Evidence:** read-static
  **Verified:** read the awk quoting, `scrub()`'s `tr/\000-\010\013-\037\177//d`, `scrub_reexec`, and `normalise_name`'s LABEL regex.
  **Not verified:** the text of the Python/asyncio warning lines the proxy can emit (the quoted "other" lines), which this review did not enumerate; a 200-byte cut can leave invalid UTF-8, a case the scrub documents as uncovered (it cannot form a control).
  **route: code-fact-check**

- **Claim:** The trigger print change (`t="$(trig < "$f")"`, then `printf … | sed` when non-empty) prints the same lines as the old `trig < "$f" | sed`, an empty section included.
  **Location:** `scripts/dev-cycle.sh:341-342`
  **Evidence:** read-static
  **Verified:** `trig` prints only `NF` lines, so command substitution removes no blank line, and an empty `$t` prints nothing either way.
  **Not verified:** a record containing NUL bytes (`$(...)` drops them with a bash warning on stderr; the scrub dropped them before). The digest text should be identical, but this was not executed.

## Primitive sweep

Primitive: file open (path)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:37` `exec {RT_FD}<"$base$1"` | S7 (+S5 prefix) | per-component `-L` walk, `-e`, `-f`, then fd `-f` and owner via `/dev/fd` | cleared; S5 seam is pre-existing (bold banner, outside range) |
| `scripts/lib/runtime-log.sh:60` `cat <&"$pfd"`, `cat <&"$lfd"` | S2, S1 (checked fds) | rt_open | Finding 2 (failure path) |

Primitive: process exec / shell string
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:98-99` awk `print … \| "sort \| cut -f 2- \| head -n 30"` | S7 | static command string; data goes to stdin | cleared |
| `scripts/lib/runtime-log.sh:39` `stat -L -c %u -- "/dev/fd/$RT_FD"` | S7 (fd number bash assigned) | `--` | cleared |
| `scripts/dev-cycle.sh:296` `bash -n -- "$rl"` | S6 | `--` | cleared |

Primitive: code load / dispatch
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/dev-cycle.sh:298` `source "$rl"` | S6 | `-f`, `! -L`, `bash -n` | cleared (installed copy, H1) |
| `scripts/dev-cycle.sh:343` `… \|\| rt_section` | S4 (when lib absent), S3 | none on the function's existence | Finding 1 |

Primitive: untrusted text into agent-read output (markdown/prompt sink)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/runtime-log.sh:96` `print "  > " O[i]` | S1 | 200-byte cut, prefix, scrub | cleared (endorsement 3) |
| `scripts/lib/runtime-log.sh:98` name/address pairs | S1 | proxy LABEL check plus awk `sni=` regex | cleared |
| `scripts/dev-cycle.sh:342` `printf '%s\n' "$t" \| sed 's/^/> /'` | S3 | scrub; "Printed repo text is data" | cleared (unchanged behaviour, endorsement 4) |
| `scripts/lib/runtime-log.sh:106` refusal line | S7 + uid number | none needed | Finding 4 (wording only) |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | E1: lib missing + exported `RT_LOG` → `rt_section: command not found`, digest exit 127 | Low | B4 | `scripts/dev-cycle.sh:295-300,343` | High (executed) |
| 2 | Dropped "read failed" refusal: a pipeline read/awk failure prints a zero line, then the digest exits non-zero | Low | B1, B2 | `scripts/lib/runtime-log.sh:60-102` | High (executed) |
| 3 | E2: zero recognised `host-record` lines is silent; every FAIL reads `no-pin` | Low | B2 | `scripts/lib/runtime-log.sh:62-71,92-93` | Medium |
| 4 | Refusal wording "is cannot be opened"; env-exported `rt_section` out of scope (S1) | Informational | B4, B5 | `scripts/lib/runtime-log.sh:37,39,106` | High |

## Overall Assessment

The round-1 fix improves the security posture. Reading straight from the checked fds closes C1/C2. The fd lifecycle leaks nothing on any return path (executed). The `\037` separator cannot be forged by the root writer, and if it were, the result would be loud. Log text reaches the digest bounded, prefixed and scrubbed. No finding breaches H1 or H2: every failure mode found ends loud (exit 127, a non-zero digest the skill stops on, or a bold refusal). The three Low findings are error-path legibility, each fixable in place in a few lines. The most important is Finding 1 (E1): dispatch on the lib's function, not on a variable the caller's environment can fill. Next is Finding 2: restore a per-trigger "NOT read" for a failed read rather than printing a zero line before the digest dies. Not a categorical all-clear: no findings above Low within the code paths read, and endorsement claims 1 and 3 are pending execution verification.

## Goal-Alignment Note

The goal is a readable route for decision 039's trigger that never reads an unread or unmodelled file as zero. The round-1 fix serves it, and this review found nothing that turns a runtime file into a silent zero on a reachable path. Findings 2 and 3 are the two places the "never zero" promise is weakest (a zero line printed before a fatal exit; zero pins read with no mention), and both are cheap to close. Finding 1 is a regression on the lib-missing path that round 1 introduced. None is a merge blocker from a security standpoint. Findings 1 and 2 are worth fixing in this loop, because each is a few lines plus one bats case.
