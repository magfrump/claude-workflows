Commit: a8978063

# Code Fact-Check Report

**Commit:** a8978063
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route, branch feat/runtime-log-trigger-route)
**Scope:** partial, round-1 fix range `git diff aa43fe31..a8978063` excluding docs/reviews (commit 17b960b7): docs/working/research-2026-12-02-runtime-log-trigger-route.md (changed lines and the Review round 1 section), scripts/dev-cycle.sh (header and section 2), scripts/lib/runtime-log.sh (whole), skills/dev-cycle/SKILL.md step 2, test/scripts/dev-cycle-runtime-log.bats (test names vs assertions), and the commit message of 17b960b7. Writer claims checked against devcontainer-config/cc-sni-proxy.py and devcontainer-config/init-firewall.sh. Commits de858aa0..aa43fe31 are context only.
**Checked:** 2026-12-03
**Total claims checked:** 41
**Summary:** 33 verified, 5 mostly accurate, 1 stale, 2 incorrect, 0 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`). Claims 2a and 6b (a line count and a byte size quoted for artifacts that do not have them) are the same class as the logged "specific measured value quoted from an artifact set that does not contain it" entries, and 2a recurs pass 1's Claim 10a (the same doc line, then "98 lines" for a 95-line file). Both are miscounts of the author's own artifacts, not fabricated symbols, so nothing is appended to the log.

Execution logs, all under `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-2/fc/`:
- `bats-three-suites.txt` (+ `bats-ts.txt`): `timeout 900 bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`, cwd the worktree, exit 0, 2026-12-03T07:20:04Z.
- `old-pipe-buffer.txt` (+ `old-ts.txt`): the new bats file run with `bats -f 'pipe buffer'` against `git archive aa43fe31 scripts` extracted to `fc/old/`, exit 1, 2026-12-03T07:22:28Z.
- `old-threshold.txt`, `old-threshold-multiline.txt`: the same test at 3.5 KB to 84 KB, one-line and multi-line filler, against aa43fe31's scripts, 2026-12-03T07:22:45Z and 07:22:57Z (file mtimes; each `bats` under `timeout 300`; another session's health-check suite was running at the same time, so timing-sensitive results may be skewed by load).
- `live-digest.txt` (+ `live-ts.txt`): `env -u DEV_CYCLE_RUNTIME_ROOT -u DEV_CYCLE_RUNTIME_UID timeout 300 bash scripts/dev-cycle.sh`, cwd the worktree, exit 0, 2026-12-03T07:23:36Z; reads the real `/run` and `/etc` files read-only (time-varying input: the proxy log as of that time, 71 lines).
- `envprobe-out.txt` (+ `envprobe-ts.txt`): a copy of `scripts/` with `lib/runtime-log.sh` removed, run as `RT_LOG=/run/cc-sni-proxy/proxy.log timeout 120 bash .../scripts/dev-cycle.sh` in a fresh temp repo holding one record naming the log, exit 127, 2026-12-03T07:24:15Z.

Every process I started ran under `timeout` and had exited before this report was written (checked with `ps`).

---

## Claim 1: "every component below the root is tested with `-L`, then the opened fd is re-checked (regular, owner), so a swap to a non-regular or non-root file after the path checks is seen; a component swapped for a symlink to another root-owned file after the walk is not, and only root can make that swap"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:37`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rt_open's walk and post-open checks and the image's directory ownership as observed in this container; does not establish ownership in images other than this one, nor execute a real race.
**Legibility-target:** for-orchestrator-synthesis

The walk tests each prefix, `[[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }` (`scripts/lib/runtime-log.sh:32`), and after `exec {RT_FD}<"$base$1"` (`:37`) the checks run on the fd: `if [[ ! -f "/dev/fd/$RT_FD" ]]; then RT_WHY="not a regular file"` / `elif ! u="$(stat -L -c %u -- "/dev/fd/$RT_FD" ...` / `elif [[ "$u" != "$2" ]]` (`:38-40`), so they see the opened inode, not the path. A swap of a component to a symlink pointing at another root-owned regular file would pass both (paraphrased — no quote available because the claim covers the absence of any post-open path re-walk in `rt_open`, `:26-43`, read whole). `ls -ld` shows `/run/cc-sni-proxy` and `/etc/dnsmasq.d` as `drwxr-xr-x root root` (paraphrased — no quote available because this is directory metadata, not file text).

**Evidence:** `scripts/lib/runtime-log.sh:26-43`; `ls -ld /run/cc-sni-proxy /etc/dnsmasq.d`

---

## Claim 2a: "a new lib (`scripts/lib/runtime-log.sh`, 106 lines after review round 1)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's line count at a8978063 and aa43fe31; does not establish that the other counts on this line are wrong (see 2b, 2c).
**Legibility-target:** for-author

`wc -l scripts/lib/runtime-log.sh` gives 107 at a8978063 (103 non-blank); `git show aa43fe31:scripts/lib/runtime-log.sh | wc -l` gives 95. No count method tried gives 106 (106 is the bats file's size at d4ffb3ff). The file's last line is `rt_refused() {`…`}` closing at `scripts/lib/runtime-log.sh:107`. Fix: say 107 lines. Recurrence of pass 1's A8 (the same line said 98 for a 95-line file).

**Evidence:** `scripts/lib/runtime-log.sh:1-107`; commands `wc -l scripts/lib/runtime-log.sh` and `git show "${c}:scripts/lib/runtime-log.sh" > fc/rl-$c.sh; wc -l` for c in aa43fe31 a8978063, cwd the worktree, exit 0, ~2026-12-03T07:19Z, outputs kept as `fc/rl-aa43fe31.sh` (95 lines) and `fc/rl-a8978063.sh` (107 lines)

---

## Claim 2b: "rather than growing `dev-cycle.sh` (784 lines at the base, 798 after)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `wc -l` at de858aa0 (the branch base) and a8978063; does not establish any count at intermediate commits beyond aa43fe31 (797).
**Legibility-target:** for-orchestrator-synthesis

`git show de858aa0:scripts/dev-cycle.sh | wc -l` → 784; `wc -l scripts/dev-cycle.sh` at a8978063 → 798 (aa43fe31: 797).

**Evidence:** `scripts/dev-cycle.sh:1-798`; same command batch as 2a, output in this session's transcript (784 / 797 / 798)

---

## Claim 2c: "Lines changed outside tests: 139 added, 3 removed"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git diff --numstat de858aa0..a8978063` excluding docs and test (17+107+15 added, 3+0+0 removed); does not establish the count if docs/working is counted as "outside tests" (it would add 102).
**Legibility-target:** for-orchestrator-synthesis

numstat: `17 3 scripts/dev-cycle.sh`, `107 0 scripts/lib/runtime-log.sh`, `15 0 skills/dev-cycle/SKILL.md` = 139 added, 3 removed.

**Evidence:** `git diff --numstat de858aa0..a8978063 -- . ':!docs' ':!test'`, cwd the worktree, exit 0

---

## Claim 3: "a missing, symlinked, non-regular or non-root file prints \"**Runtime evidence was NOT read** ... cannot tell\", and no `FAIL lines:` count at all (missing and symlink tested on both files; FIFO on the log; wrong owner on the pins file, read first)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal text and the test coverage list; does not establish coverage of the "cannot be opened" and "its owner cannot be read" reasons, which no test exercises.
**Legibility-target:** for-orchestrator-synthesis

`rt_refused` prints `"**Runtime evidence was NOT read** — $1 is $RT_WHY. Decide this trigger \"cannot tell\": an unread file is not zero FAIL lines."` (`scripts/lib/runtime-log.sh:106`) and `rt_section` returns before the awk on either refusal (`:53`, `:55`). The bats cases assert missing log and missing pins (`test/scripts/dev-cycle-runtime-log.bats:70-77`), symlinked pins and log (`:80-87`), FIFO on the log (`:96-97`), and wrong owner on the pins file (`:100-103`), each with `!= *"FAIL lines:"*`; all pass (`ok` in `bats-three-suites.txt`).

**Evidence:** `scripts/lib/runtime-log.sh:45-56,105-107`; `test/scripts/dev-cycle-runtime-log.bats:67-104`; `fc/bats-three-suites.txt`

---

## Claim 4: "`bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok before review, 138 ok after review round 1."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 138-ok count at a8978063; does not re-establish the pre-review 132 (outside this range).
**Legibility-target:** for-orchestrator-synthesis

The run ends `ok 138 rubric_lines warms the answers index once; ...` and `grep -c '^ok'` gives 138 with no `not ok` line; exit 0.

**Evidence:** `fc/bats-three-suites.txt`; command in the header list, exit 0, 2026-12-03T07:20:04Z

---

## Claim 5: "Pass 1 of `/code-review` ... found no red and eight ambers; all are fixed in the round-1 commit"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's counts and the fix status of each amber (each checked under Claims 6-12 below); does not establish that the fixes are free of new defects.
**Legibility-target:** for-orchestrator-synthesis

The rubric header reads `0 red, 8 amber open` and rows A1-A8 each carry `Fixed | review round 1` (`docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md:5,21-28`). Each amber's change is present in 17b960b7 (paraphrased — no quote available because the mapping spans the whole round-1 diff; see Claims 6-12).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md:1-28`

---

## Claim 6a: "The trigger test was `trig | grep -q` under `pipefail`: grep's early exit could kill `trig` with SIGPIPE past about 4 KB and drop the section with no line at all. Now the trigger text is captured once and matched in bash"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:72` (same claim in commit 17b960b7's message: "grep -q under pipefail could drop the section silently past ~4 KB")
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the mechanism (old code drops the section, new code does not) and "could ... past about 4 KB" as a lower bound of possibility; does not establish a miss rate at 4-10 KB, where my 3-run trials saw none (pass 1's rubric A1 records 5-38% at 4-64 KB).
**Legibility-target:** for-orchestrator-synthesis

The old line was `if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then` (aa43fe31 `scripts/dev-cycle.sh:334`, quoted from the diff) under `set -euo pipefail` (`scripts/dev-cycle.sh:110`). The new code is `t="$(trig < "$f")"` and `[[ -z "${RT_LOG-}" || "$t" != *"$RT_LOG"* ]] || rt_section` (`scripts/dev-cycle.sh:340,343`), with no pipe. Against aa43fe31's scripts the new 84 KB test fails (`# run 1`); 35 KB multi-line fails on run 2; 3.5, 4.9, 10.5 KB and a one-line 66.5 KB pass all 3 runs (`old-threshold*.txt`). The awk is mawk (`readlink -f $(command -v awk)` → `/usr/bin/mawk`), whose pipe output flushes in blocks, so a miss past one block is possible but racy (paraphrased — no quote available because this is stdio buffering behaviour inferred from the trials, not repo text).

**Evidence:** `scripts/dev-cycle.sh:110,338-343`; `fc/old-pipe-buffer.txt` (exit 1, 2026-12-03T07:22:28Z, cwd `fc/old`); `fc/old-threshold.txt`; `fc/old-threshold-multiline.txt`

---

## Claim 6b: "a bats case uses a 96 KB section"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:72`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the filler size the test builds; does not affect the test's validity (84,000 bytes is still past the 64 KiB pipe buffer, and it fails on old code).
**Legibility-target:** for-author

The test builds `big="$(printf 'filler %.0s' $(seq 1 12000))"` (`test/scripts/dev-cycle-runtime-log.bats:141`): 7 bytes × 12000 = 84,000 bytes (`python3 -c "print(len('filler '*12000))"` → `84000`), about 84 KB / 82 KiB, not 96 KB. Fix: say 84 KB.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:140-144`; python3 one-liner, exit 0, output in this session's transcript (84000)

---

## Claim 7: "Pin names fold to lower case (the proxy logs lower-cased names; init-firewall.sh admits capitals)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pins side's fold and both writer facts; does not establish case handling of the log side, which needs none (the proxy's names are already lower case, and `$3 ~ /^sni=[a-z0-9]...` rejects upper case to the bold unclassified count).
**Legibility-target:** for-orchestrator-synthesis

Lib: `if (F[j] ~ /[A-Za-z]/ && F[j] !~ /:/) {` / `nm = tolower(F[j]); named[nm] = 1` (`scripts/lib/runtime-log.sh:66-67`). Proxy: `name = raw.decode("ascii").lower().rstrip(".")` (`devcontainer-config/cc-sni-proxy.py:72`). Firewall: `HOST_LABEL='[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?'` (`devcontainer-config/init-firewall.sh:134`). The bats case with `DL.Example.TEST` and `UP.EXAMPLE.TEST` pins passes.

**Evidence:** `scripts/lib/runtime-log.sh:62-71`; `devcontainer-config/cc-sni-proxy.py:69-75`; `devcontainer-config/init-firewall.sh:134-135`; `test/scripts/dev-cycle-runtime-log.bats:113-119`; `fc/bats-three-suites.txt`

---

## Claim 8: "The pair listing sorts by class rank, `unpinned` first, so the trigger's own pairs are never the ones cut at 30."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order of the listed pairs; does not establish that every unpinned pair is listed when there are more than 30 unpinned pairs (then unpinned pairs are cut too, which the "never" does not strictly allow; the overflow line says how many).
**Legibility-target:** for-orchestrator-synthesis

`rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4` and `print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30"` (`scripts/lib/runtime-log.sh:97-98`). The bats case with 31 no-pin pairs and one unpinned passes; without the rank, `- no-pin` sorts before `- unpinned` and the unpinned pair would be cut (paraphrased — no quote available because this is the counterfactual of the old `sort | head -n 30`, aa43fe31 `runtime-log.sh:91`).

**Evidence:** `scripts/lib/runtime-log.sh:91-101`; `test/scripts/dev-cycle-runtime-log.bats:121-127`; `fc/bats-three-suites.txt`

---

## Claim 9: "The log path is matched through the lib's `RT_LOG`; the lib loads once at section 2, and a missing lib prints one bold \"NOT read\" line there."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:75`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the match, the single source and the lib-missing line in a normal environment; does not establish behaviour when the caller's environment already exports `RT_LOG` and the lib is missing: then the record loop calls an undefined `rt_section` and the digest exits 127 (executed; see Escalations).
**Legibility-target:** for-orchestrator-synthesis

`rl="$SCRIPT_DIR/lib/runtime-log.sh"` / `if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then` / `source "$rl"` / `else` / `echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: ..."` (`scripts/dev-cycle.sh:295-300`), outside the record loop; the loop tests `"$t" != *"$RT_LOG"*` (`:343`). The bats lib-missing case passes; `envprobe-out.txt` shows `line 343: rt_section: command not found` with exit 127 when `RT_LOG` is inherited.

**Evidence:** `scripts/dev-cycle.sh:292-344`; `fc/bats-three-suites.txt`; `fc/envprobe-out.txt` (exit 127, 2026-12-03T07:24:15Z)

---

## Claim 10: "a bats case holds the writers' format strings (`cc-sni-proxy.py`'s FAIL f-string and timestamp, init-firewall.sh's `host-record` echo), and a line in none of the proxy's ALLOW, REJECT, FAIL or startup (listening) shapes is counted in bold (the real log holds asyncio warnings ...). ... `cc-sni-proxy.py` is an enforcement file"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:76`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four format strings the bats case greps, the bold count, the live warnings and the enforcement-file list; does not establish that the ALLOW and REJECT formats are held by any test (they are not; a change there shows as the bold "other" count instead).
**Legibility-target:** for-orchestrator-synthesis

The bats case greps `log(f"FAIL sni={sni} orig_dst={orig}: `, `log(f"listening on `, `time.strftime("%Y-%m-%dT%H:%M:%S"), msg` and `echo "host-record=$name,$ip"` (`test/scripts/dev-cycle-runtime-log.bats:156-160`), present at `devcontainer-config/cc-sni-proxy.py:205,221,171` and `devcontainer-config/init-firewall.sh:282`. The live digest prints `**2 line(s) in none of the proxy's ALLOW, REJECT, FAIL or listening shapes**` quoting `Task was destroyed but it is pending!` (`live-digest.txt`). `hooks/live-verify-gate.sh:116` lists `cc-sni-proxy\.py` in its `enforcement=` pattern.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:155-161`; `devcontainer-config/cc-sni-proxy.py:167-171,205,221`; `devcontainer-config/init-firewall.sh:282`; `hooks/live-verify-gate.sh:116`; `fc/live-digest.txt`

---

## Claim 11: "A refusal now prints the digest's bold \"**Runtime evidence was NOT read** —\" shape; the skill's step 2 says unclassified lines mean \"cannot tell\", as the digest does."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rt_refused's text and the skill/digest agreement on unclassified FAIL lines; does not establish agreement on the refusal-cause list (see Claim 30).
**Legibility-target:** for-orchestrator-synthesis

`echo "**Runtime evidence was NOT read** — $1 is $RT_WHY. ..."` (`scripts/lib/runtime-log.sh:106`); the digest's unclassified line `"**%d FAIL line(s) in no known shape were not classified**: decide \"cannot tell\" for what they may hide.\n"` (`:94`) and the skill's `Unclassified \`FAIL\` lines (bold) mean "cannot tell" for what they may hide.` (`skills/dev-cycle/SKILL.md:625-626`).

**Evidence:** `scripts/lib/runtime-log.sh:94,106`; `skills/dev-cycle/SKILL.md:625-626`

---

## Claim 12: "The log and pins stream straight from the checked fds into one awk (no copy in bash memory, no environment-size limit)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:78`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the read path in rt_section; does not establish awk's own memory use, which still holds every distinct name/address pair and up to 5 quoted lines.
**Legibility-target:** for-orchestrator-synthesis

`{ cat <&"$pfd"; printf '\n\037\n'; cat <&"$lfd"; } | LC_ALL=C awk '` (`scripts/lib/runtime-log.sh:60`), where `pfd`/`lfd` are the fds rt_open checked (`:53-56`); no `ENVIRON` or here-string remains (paraphrased — no quote available because the claim covers the absence of the old `RT_PINS_TXT` env pass and `<<< "$log"`, removed in the diff, `runtime-log.sh` read whole).

**Evidence:** `scripts/lib/runtime-log.sh:45-103`

---

## Claim 13: "Failure-pattern skip: the review-round fix(...) commit repairs this branch's own unmerged code (a pipe exit status and a case fold caught in review), not a shipped failure; FP-034 and FP-193 already name the path-resolution shape."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the unmerged status, the line's gate form and both FP entries' cause; does not establish that the skip is the right call (a judgment), nor that the fix commit's other repairs (sort, format tie) are covered by the parenthetical.
**Legibility-target:** for-orchestrator-synthesis

`git merge-base --is-ancestor 4cb6e0e1 main` → not an ancestor (unmerged). The gate looks for `fp_has "Failure-pattern skip:"` (`scripts/build-loop.sh:1784`). `docs/failure-patterns.md:176` reads `**FP-034** ... symptom:fixed-tmp-path-symlink-toctou cause:path-resolution` and `:335` reads `**FP-193** ... cause:path-resolution`.

**Evidence:** `scripts/build-loop.sh:1784-1789`; `docs/failure-patterns.md:176,335`

---

## Claim 14: "A record whose trigger names lib/runtime-log.sh's fixed log (decision 039's) is followed by \"Runtime evidence\": its FAIL lines by class and by name and address, or a bold \"NOT read\" line; the lib's header says more."

**Location:** `scripts/dev-cycle.sh:94-96`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib-present path; does not establish the lib-missing path, where no record is followed by anything and the single NOT-read line prints at the top of section 2.
**Legibility-target:** for-author

With the lib loaded, `rt_section` prints after the record (`scripts/dev-cycle.sh:343`) either the `FAIL lines:` summary and pairs or `rt_refused`'s bold line. With the lib missing, `RT_LOG` is unset, `[[ -z "${RT_LOG-}" ...` short-circuits, and the bold line was printed once before the loop (`:299`), not after the record. Precise version: "...or a bold NOT read line (once, at the top of section 2, when the lib itself is missing)". The trigger printing is unchanged in effect: `t="$(trig < "$f")"` / `[[ -z "$t" ]] || printf '%s\n' "$t" | sed 's/^/> /'` (`:340-341`) drops only trailing newlines, and `trig` prints only `NF` lines (`:302`), so no blank line is lost.

**Evidence:** `scripts/dev-cycle.sh:94-96,292-344`

---

## Claim 15: "lib/runtime-log.sh, beside the reader lib: runtime evidence for a trigger that names its fixed log (decision 039). Without it, say so once, here."

**Location:** `scripts/dev-cycle.sh:293-294`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the location and the once-only message; does not establish what follows for a matching record when the lib is missing and `RT_LOG` is inherited from the environment (exit 127; see Claim 9 and Escalations).
**Legibility-target:** for-orchestrator-synthesis

`READ_LIB="$SCRIPT_DIR/lib/dev-cycle-read.sh"` (`scripts/dev-cycle.sh:118`) and `rl="$SCRIPT_DIR/lib/runtime-log.sh"` (`:295`) share `scripts/lib/`. The else-branch `echo` (`:299`) is outside the record loop, so it prints once; the bats lib-missing case passes.

**Evidence:** `scripts/dev-cycle.sh:113-121,292-300`; `fc/bats-three-suites.txt`

---

## Claim 16: "A trigger naming the lib's fixed log gets its evidence (read-only)."

**Location:** `scripts/dev-cycle.sh:342`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the substring match against `RT_LOG` on the captured trigger text and that the lib only reads; does not establish the inherited-`RT_LOG`, lib-missing case (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

`[[ -z "${RT_LOG-}" || "$t" != *"$RT_LOG"* ]] || rt_section` (`scripts/dev-cycle.sh:343`); the lib only opens with `<` and runs `cat`, `stat`, `awk`, `sort`, `cut`, `head` (`scripts/lib/runtime-log.sh:37,39,60,98`). The 84 KB trigger case passes three runs on the new code.

**Evidence:** `scripts/dev-cycle.sh:340-343`; `scripts/lib/runtime-log.sh:26-107`; `fc/bats-three-suites.txt`

---

## Claim 17: "Sourced by dev-cycle.sh at section 2, which calls rt_section after a decision record whose `## Revisit triggers` text names RT_LOG: repo text decides only whether this runs, never what it reads."

**Location:** `scripts/lib/runtime-log.sh:4-7`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the call site and that both paths are constants; does not establish that `DEV_CYCLE_RUNTIME_ROOT` (environment, not repo text) cannot change what is read (it can, by design, see Claim 21).
**Legibility-target:** for-orchestrator-synthesis

`source "$rl"` (`scripts/dev-cycle.sh:298`) under `## 2. Revisit triggers` (`:292`); call at `:343`; `RT_LOG=/run/cc-sni-proxy/proxy.log` and `RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf` (`scripts/lib/runtime-log.sh:20-21`) are the only paths `rt_section` passes to `rt_open` (`:53,55`).

**Evidence:** `scripts/dev-cycle.sh:292-343`; `scripts/lib/runtime-log.sh:20-21,45-56`

---

## Claim 18: "the SNI proxy's log (created by root, written by the proxy as ccproxy through root's fd) and the resolver's pins (written by root's init-firewall.sh)"

**Location:** `scripts/lib/runtime-log.sh:7-9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the writers in this repo's source; does not establish that the running image was built from this source.
**Legibility-target:** for-orchestrator-synthesis

`log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)` before `os.fork()` (`devcontainer-config/cc-sni-proxy.py:260-261`), then in the child `os.dup2(log_fd, 1)` (`:287`) and later `os.setuid(pw.pw_uid)` (`:301`); started with `--user ccproxy ... --log "$SNI_LOG"` (`devcontainer-config/init-firewall.sh:1286-1287`). Pins: `compose_dnsmasq_conf ... > "$DNSMASQ_CONF"` (`devcontainer-config/init-firewall.sh:995`) with `DNSMASQ_CONF="${CC_DNSMASQ_CONF:-/etc/dnsmasq.d/cc-allowlist.conf}"` (`:624`). Live files are `root root` (`ls -ld`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:252-306`; `devcontainer-config/init-firewall.sh:624,995,1286-1287`

---

## Claim 19: "Each is read only when no component of its path is a symlink and the opened file is a regular file owned by root; otherwise the section prints a bold \"NOT read\" line with the reason, never a zero."

**Location:** `scripts/lib/runtime-log.sh:9-12`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every return-1 path of rt_open and both refusal sites; does not establish behaviour when the awk pipeline itself fails after both opens (set -e ends the digest non-zero, which the dev-cycle.sh header covers: "a failed step exits non-zero mid-digest").
**Legibility-target:** for-orchestrator-synthesis

Every failure sets `RT_WHY` and returns 1 (`scripts/lib/runtime-log.sh:32,34,36,37,38-42`); both callers do `rt_refused ...; return 0` before any count (`:53,55`). The refusal tests assert `!= *"FAIL lines:"*` and pass.

**Evidence:** `scripts/lib/runtime-log.sh:26-56`; `test/scripts/dev-cycle-runtime-log.bats:67-104`; `fc/bats-three-suites.txt`

---

## Claim 20: "The formats are the writers' (cc-sni-proxy.py's FAIL line, compose_dnsmasq_conf's host-record line); a bats case holds the writers' format strings, and a line in none of the proxy's ALLOW, REJECT, FAIL or listening shapes is counted aloud, so a changed format never reads as zero."

**Location:** `scripts/lib/runtime-log.sh:12-15`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers proxy-side drift (counted aloud) and repo-side drift of the four held strings (a failing test); does not establish "never" for a pins-format change seen only in the digest, nor for a FAIL line reworded into an ALLOW/REJECT/listening-shaped line.
**Legibility-target:** for-author

Proxy side holds: a line without `FAIL sni=` whose `$2` is not `ALLOW`/`REJECT`/`listening` goes to `other` (`scripts/lib/runtime-log.sh:76`), printed in bold (`:95`). Pins side has no aloud count: a pins line not matching `/^host-record=/` is skipped silently (`:63`), so a pins file in a changed format makes every FAIL `no-pin` and `unpinned` (the trigger) reads 0 in the digest; only the bats grep of `echo "host-record=$name,$ip"` (`test/scripts/dev-cycle-runtime-log.bats:160`) catches that, and only for a change made in this repo's source. Precise version: "...the proxy side is counted aloud; the pins format is held only by the bats case".

**Evidence:** `scripts/lib/runtime-log.sh:60-101`; `test/scripts/dev-cycle-runtime-log.bats:155-161`

---

## Claim 21: "DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need; when the root is set the section says so in bold."

**Location:** `scripts/lib/runtime-log.sh:16-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prefixing, the UID gating and the bold line; does not establish the "only so tests" intent (rationale, not checkable).
**Legibility-target:** for-orchestrator-synthesis

`if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then` / `own="${DEV_CYCLE_RUNTIME_UID:-0}"` / `echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, ..."` (`scripts/lib/runtime-log.sh:49-52`); UID is read nowhere else (paraphrased — no quote available because the claim covers absence of other reads, `runtime-log.sh` read whole). `base="${DEV_CYCLE_RUNTIME_ROOT-}"` prefixes every path (`:27`). The first bats case asserts `*"Test override"*` and passes.

**Evidence:** `scripts/lib/runtime-log.sh:27,45-52`; `test/scripts/dev-cycle-runtime-log.bats:39-46`; `fc/bats-three-suites.txt`

---

## Claim 22: "rt_open PATH OWNER: open the file on fd RT_FD, or set RT_WHY and return 1. The fd is re-checked after the open, so a swap to a non-regular or non-root file after the path checks is seen (the directories are root's)."

**Location:** `scripts/lib/runtime-log.sh:23-25`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the contract (fd on success, closed on post-open failure) and what the fd checks see; does not establish a component swapped for a symlink to another root-owned file (not seen, as the research doc says), and leaves `RT_FD` holding a stale number on pre-open failures (harmless: callers use it only on success).
**Legibility-target:** for-orchestrator-synthesis

On success `[[ -z "$RT_WHY" ]] && return 0` leaves `RT_FD` open; on a post-open failure `exec {RT_FD}<&-; return 1` (`scripts/lib/runtime-log.sh:41-42`); pre-open failures return before `exec` (`:32-37`). The checks act on `/dev/fd/$RT_FD` (`:38-39`), i.e. the opened inode; the owner and FIFO refusals are exercised by passing bats cases. Directories: `root root 0755` (Claim 1).

**Evidence:** `scripts/lib/runtime-log.sh:23-43`; `test/scripts/dev-cycle-runtime-log.bats:96-103`; `fc/bats-three-suites.txt`

---

## Claim 23: "One stream, read straight from the checked fds: the pins, a lone US (\\037) line, then the log. Sorted by class rank, so the trigger's pairs are listed first."

**Location:** `scripts/lib/runtime-log.sh:57-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stream layout, a pins file with or without a trailing newline, and the sort; does not establish safety if a pins line were exactly `\037` (the writer cannot emit one: every line is a fixed string, `server=/<HOST_RE name>/<ipv4>` or a validated `host-record`; the live file has 0 such lines).
**Legibility-target:** for-orchestrator-synthesis

`printf '\n\037\n'` (`scripts/lib/runtime-log.sh:60`) first ends an unterminated last pins line, then emits the separator; a terminated file just gains an empty line, which `if ($0 !~ /^host-record=/) next` skips (`:63`). `!inlog && $0 == "\037" { inlog = 1; next }` (`:61`). `grep -cx $'\037' /etc/dnsmasq.d/cc-allowlist.conf` → 0; its last byte is `\n`. Sort: Claim 8. Live digest output matches.

**Evidence:** `scripts/lib/runtime-log.sh:57-101`; `devcontainer-config/init-firewall.sh:232-284`; `fc/live-digest.txt`

---

## Claim 24: "after a record whose trigger names `/run/cc-sni-proxy/proxy.log` comes **Runtime evidence**, the log's `FAIL` lines by name and address against the `host-record` pins in `/etc/dnsmasq.d/cc-allowlist.conf` (`scripts/lib/runtime-log.sh`; those two fixed root-owned files are the only reads outside the repo, and the cycle opens neither itself)"

**Location:** `skills/dev-cycle/SKILL.md:618-622`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the digest's output for a matching record and that step 2 asks the cycle to read neither file itself; does not establish "the only reads outside the repo" for the whole digest (unchanged text, not traced in this pass).
**Legibility-target:** for-orchestrator-synthesis

The live digest prints `#### Runtime evidence: \`/run/cc-sni-proxy/proxy.log\` against \`/etc/dnsmasq.d/cc-allowlist.conf\`` under decision 039 (`live-digest.txt`). The skill names the two paths only at `skills/dev-cycle/SKILL.md:619,621` (`rg -n 'proxy.log|cc-allowlist'`), so no step tells the cycle to open them.

**Evidence:** `skills/dev-cycle/SKILL.md:618-632`; `fc/live-digest.txt`

---

## Claim 25: "`unpinned` above zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger; `no-pin` (a zone name, or a name never pinned) and `address-unknown` are not the trigger's first sentence, so weigh them as evidence only."

**Location:** `skills/dev-cycle/SKILL.md:622-625`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the class definitions against the lib and decision 039's trigger text; does not establish whether a FAIL for an exact name with no `host-record` line falls under the first sentence (read vacuously it could; the record's "the pin is not being served" reading says not).
**Legibility-target:** for-orchestrator-synthesis

Lib: `if (ip == "unknown") c = "address-unknown"` / `else if (!(name in named)) c = "no-pin"` / `else if ((name SUBSEP ip) in pin) c = "pinned"` / `else c = "unpinned"` (`scripts/lib/runtime-log.sh:85-88`). Decision 039: "Revisit if ... shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines ... A FAIL for a pinned address is residual 1 (a dead pin), not this trigger. Also revisit if a zone name shows the herald-style rotation" (`docs/decisions/039-pin-resolver-to-phase-a.md`, `## Revisit triggers`).

**Evidence:** `scripts/lib/runtime-log.sh:78-90`; `docs/decisions/039-pin-resolver-to-phase-a.md` (Revisit triggers section)

---

## Claim 26: "Unclassified `FAIL` lines (bold) mean \"cannot tell\" for what they may hide."

**Location:** `skills/dev-cycle/SKILL.md:625-626`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bold count and its wording; does not establish that those lines are listed (they are counted, not quoted).
**Legibility-target:** for-orchestrator-synthesis

`if (bad) printf "**%d FAIL line(s) in no known shape were not classified**: decide \"cannot tell\" for what they may hide.\n", bad` (`scripts/lib/runtime-log.sh:94`); asserted at `test/scripts/dev-cycle-runtime-log.bats:63`, passing.

**Evidence:** `scripts/lib/runtime-log.sh:84,94`; `fc/bats-three-suites.txt`

---

## Claim 27: "Lines in none of the proxy's shapes (bold) are usually asyncio warnings: read the first five, quoted there"

**Location:** `skills/dev-cycle/SKILL.md:626-627`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bold count, the five-line cap, the quoting, and the live log's content as of 2026-12-03T07:23Z; does not establish "usually" beyond this container's log.
**Legibility-target:** for-orchestrator-synthesis

`if (++other <= 5) O[other] = substr($0, 1, 200)` (`scripts/lib/runtime-log.sh:76`), `for (i = 1; i <= other && i <= 5; i++) print "  > " O[i]` (`:96`). Live: two such lines, `Task was destroyed but it is pending!` and a `task: <Task pending ...` repr, both quoted (`live-digest.txt`); the proxy's stderr goes to the log (`os.dup2(log_fd, 2)`, `devcontainer-config/cc-sni-proxy.py:288`).

**Evidence:** `scripts/lib/runtime-log.sh:74-77,95-96`; `devcontainer-config/cc-sni-proxy.py:286-288`; `fc/live-digest.txt`

---

## Claim 28: "**Runtime evidence was NOT read** (a missing file, a symlink, a file that is not regular or not root's, or the lib missing) means \"cannot tell\", never zero FAIL lines."

**Location:** `skills/dev-cycle/SKILL.md:628-631`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed causes and the "never zero" property; does not establish that the list is complete (it is not).
**Legibility-target:** for-author

The lib also refuses with `RT_WHY="cannot be opened"` (`scripts/lib/runtime-log.sh:37`), `"its owner cannot be read"` (`:39`), and `"missing (or a directory above it is unreadable)"` (`:34`); the lib-missing line also fires for a symlinked or unparseable lib (`scripts/dev-cycle.sh:296,299`). Precise version: add "a file that cannot be opened or whose owner cannot be read, or the lib missing, a symlink or unparseable".

**Evidence:** `scripts/lib/runtime-log.sh:26-43`; `scripts/dev-cycle.sh:295-300`

---

## Claim 29: "The log restarts empty each time the firewall starts, so zero covers only the time since then."

**Location:** `skills/dev-cycle/SKILL.md:631-632`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the truncation on each proxy start from init-firewall.sh; does not establish whether anything else restarts the proxy.
**Legibility-target:** for-orchestrator-synthesis

`os.O_TRUNC` on open (`devcontainer-config/cc-sni-proxy.py:260`), and init-firewall.sh starts the daemon with `--log "$SNI_LOG"` on every run (`devcontainer-config/init-firewall.sh:1286-1287`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:260`; `devcontainer-config/init-firewall.sh:1283-1290`

---

## Claim 30: test name "a readable empty log reads zero; a missing log or pins file reads not readable, never zero"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:67`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the name's wording against its assertions; does not dispute what the test checks (empty log reads zero, missing files refused with no count).
**Legibility-target:** for-author

The name quotes the old output ("not readable"); round 1 changed the assertions to `*"**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log is missing (or a directory above it is unreadable)."*` (`test/scripts/dev-cycle-runtime-log.bats:72`), and the string "Not readable" no longer exists in the lib. Fix: "...reads NOT read, never zero".

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:67-77`

---

## Claim 31: test name "a symlinked log or pins file, a symlinked directory above it, a FIFO or a file not owned by the owner is refused"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named case; does not establish a symlinked directory above the pins file (only the log's directory is tested).
**Legibility-target:** for-orchestrator-synthesis

Pins symlink `:80-84`, log symlink `:85-89`, directory symlink `ln -s "$BATS_TEST_TMPDIR/realdir" "$RT/run/cc-sni-proxy"` `:93-94`, FIFO `mkfifo` `:95-97`, owner `unset DEV_CYCLE_RUNTIME_UID` `:100-103`; passes.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:79-104`; `fc/bats-three-suites.txt`

---

## Claim 32: test name "a pin name in capitals still matches the proxy's lower-cased name"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers mixed-case and all-upper pins; does not establish anything about upper-case log names (the proxy cannot write them).
**Legibility-target:** for-orchestrator-synthesis

Pins `DL.Example.TEST` and `UP.EXAMPLE.TEST`, log lower case; asserts `unpinned ...: 1; pinned ...: 1; no-pin ...: 0;` (`test/scripts/dev-cycle-runtime-log.bats:114-118`); passes.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:113-119`; `fc/bats-three-suites.txt`

---

## Claim 33: test name "past 30 pairs the unpinned ones are listed first, and the count names the rest"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:121`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 31 no-pin + 1 unpinned pairs; does not test pinned or address-unknown ordering.
**Legibility-target:** for-orchestrator-synthesis

Asserts `*"- unpinned dl.example.test 198.51.100.9: 1"*` and `*"... 2 more name and address pairs not listed"*` (`test/scripts/dev-cycle-runtime-log.bats:125-126`); 32 pairs, 30 listed, 2 more. Without the rank the unpinned pair sorts last and is cut, so the assertion discriminates (Claim 8).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:121-127`; `fc/bats-three-suites.txt`

---

## Claim 34: test name "lines in none of the proxy's shapes are counted aloud; ALLOW, REJECT and listening are not"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:129`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one each of listening, ALLOW, REJECT, a non-FAIL ERROR line and a traceback; does not test the 5-line cap or the 200-byte cut.
**Legibility-target:** for-orchestrator-synthesis

Five lines in, asserts `*"FAIL lines: 0 of 5 lines."*`, `*"**2 line(s) in none of the proxy's ALLOW, REJECT, FAIL or listening shapes**"*` and `*"  > Traceback (most recent call last):"*` (`test/scripts/dev-cycle-runtime-log.bats:135-137`); passes.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:129-138`; `fc/bats-three-suites.txt`

---

## Claim 35: test name "a trigger section past the pipe buffer still gets its evidence"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:140`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an 84,000-byte one-line filler (past the 65,536-byte pipe buffer) and that the case fails on aa43fe31's code; does not establish detection of the race at smaller sizes (Claim 6a).
**Legibility-target:** for-orchestrator-synthesis

The case runs `sec` three times and asserts `FAIL lines: 0 of 0 lines.` each time (`test/scripts/dev-cycle-runtime-log.bats:143`). New code: passes. Old code: `not ok 1 ... # run 1`, exit 1.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:140-144`; `fc/bats-three-suites.txt`; `fc/old-pipe-buffer.txt`

---

## Claim 36: test name "a missing lib/runtime-log.sh is reported once, never as no evidence"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:146`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers presence of the NOT-read line and absence of a `#### Runtime evidence` heading; does not assert "once" (no count is taken), and the fixture holds a single record, so a per-record repeat could not show anyway.
**Legibility-target:** for-author

Asserts `[[ "$output" == *"**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script"* ]]` and `[[ "$output" != *"#### Runtime evidence"* ]]` (`test/scripts/dev-cycle-runtime-log.bats:150-151`). The code does print it once (Claim 15), but the test does not check that. Precise version: add a count assertion (e.g. `grep -c` equals 1 with two matching records) or drop "once".

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:146-153`; `fc/bats-three-suites.txt`

---

## Claim 37: test name "the lib's formats are the writers' own (cc-sni-proxy.py, init-firewall.sh)"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:155`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the writers still hold four literal strings; does not compare them with the lib's patterns, and does not hold the ALLOW and REJECT shapes the lib also depends on.
**Legibility-target:** for-author

The body only `grep -qF`s the writers (`test/scripts/dev-cycle-runtime-log.bats:156-160`); nothing reads `scripts/lib/runtime-log.sh`. A lib-side edit (e.g. a changed `$4 ~ /^orig_dst=/`) would pass. It works as a tripwire on the writer side, which is what the commit message claims ("ties the writers' formats"). Precise version: "the writers still emit the formats the lib parses".

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:155-161`; `scripts/lib/runtime-log.sh:75-82`

---

## Claim 38: 17b960b7 message: "The trigger text is captured once and matched against the lib's RT_LOG ...; the lib loads once at section 2. Pin names fold to lower case; pairs sort unpinned first; lines in none of the proxy's shapes are counted and the first five quoted; refusals use the bold NOT-read shape; both files stream from the checked fds into one awk. A bats case ties the writers' formats."

**Location:** commit 17b960b7 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change as present in the diff (Claims 6a-12, 23, 27); does not cover the "~4 KB" threshold separately (Claim 6a) or the inherited-`RT_LOG` case (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

Each item maps to diff hunks: capture and match `scripts/dev-cycle.sh:340-343`; load `:295-300`; fold `scripts/lib/runtime-log.sh:66-67`; rank `:97-98`; other-lines `:76,95-96`; refusal `:106`; stream `:60`; format case `test/scripts/dev-cycle-runtime-log.bats:155-161`. All related bats cases pass.

**Evidence:** `git log -1 --format=%B 17b960b7`; files cited; `fc/bats-three-suites.txt`

---

## Claim 39: 17b960b7 message: "Notes: the proxy's CONTRACT docstring is left unedited (enforcement file); the bats format case is the tie instead."

**Location:** commit 17b960b7 (message Notes line)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that cc-sni-proxy.py is unchanged in the range and is on the enforcement list; does not establish that the docstring would need a live-verify trailer for a comment-only change beyond the gate's path pattern.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat aa43fe31..a8978063` lists no `devcontainer-config/` file; the docstring still reads `CONTRACT: init-firewall.sh's verification probe greps this log for \`REJECT sni=<name> orig_dst=<ip>:<port>\`` (`devcontainer-config/cc-sni-proxy.py:168-170`); `hooks/live-verify-gate.sh:116` matches `cc-sni-proxy\.py`.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:167-171`; `hooks/live-verify-gate.sh:116`

---

## Claim 40: "The real log holds asyncio warnings, so the count is honest noise, not zero" (live digest, as the research doc's Verification also records a live run)

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the live log as of 2026-12-03T07:23:36Z (time-varying input; 71 lines, 0 FAIL, 2 other); does not establish the doc's "58 at that moment" figure (`:66`), which is historical and not re-checkable.
**Legibility-target:** for-orchestrator-synthesis

Live digest: `FAIL lines: 0 of 71 lines. ... address-unknown (the proxy logged no address): 0.` then the bold two-line "other" count quoting the asyncio warnings (`live-digest.txt`). True as of that timestamp.

**Evidence:** `fc/live-digest.txt`; `fc/live-ts.txt` (exit 0)

---

## Claim 41: "Placement ... review round 1 added the case folding, the class-rank sort, the unrecognised-line count, the streamed read and the once-per-section lib load."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named addition is in 17b960b7; does not establish that they account for the whole growth over "about 60-120".
**Legibility-target:** for-orchestrator-synthesis

All five appear in the diff (paraphrased — no quote available because each is cited under Claims 7, 8, 27, 12 and 9 respectively).

**Evidence:** `scripts/lib/runtime-log.sh:60-101`; `scripts/dev-cycle.sh:292-300`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2a** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`): the lib is 107 lines at a8978063, not 106 (recurrence of pass 1's A8 line-count miss on the same line).
- **Claim 6b** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:72`): the bats filler is 84,000 bytes (~84 KB), not 96 KB.

### Stale
- **Claim 30** (`test/scripts/dev-cycle-runtime-log.bats:67`): test name still says "not readable"; the output is now "NOT read".

### Mostly Accurate
- **Claim 14** (`scripts/dev-cycle.sh:94-96`): when the lib is missing, no record is followed by anything; the NOT-read line prints once at the top of section 2.
- **Claim 20** (`scripts/lib/runtime-log.sh:12-15`): "never reads as zero" holds aloud for the proxy side only; a pins-format change makes `unpinned` read 0, caught only by the bats grep.
- **Claim 28** (`skills/dev-cycle/SKILL.md:628-631`): the cause list omits "cannot be opened", "owner cannot be read", and a symlinked or unparseable lib.
- **Claim 36** (`test/scripts/dev-cycle-runtime-log.bats:146`): the test does not assert "once".
- **Claim 37** (`test/scripts/dev-cycle-runtime-log.bats:155`): the test checks the writers only, not the lib against them, and not ALLOW/REJECT.

### Unverifiable
- none

## Escalations

- **E1** (`scripts/dev-cycle.sh:343`, with `:295-300`): when lib/runtime-log.sh is missing, a symlink or unparseable and the caller's environment exports `RT_LOG` (non-empty), the record loop calls the undefined `rt_section` and the digest dies with exit 127 (`rt_section: command not found`, executed in `fc/envprobe-out.txt`). It fails loudly, not silently, so H2 holds; but it contradicts the "say so once" design and the lib-missing bats case does not cover it. Addressee: security-reviewer / orchestrator (correctness; e.g. clear `RT_LOG` before the source, or test `declare -F rt_section`). Raised by this replicate only.
- **E2** (`scripts/lib/runtime-log.sh:63`): a pins line not matching `^host-record=` is skipped without a count, so a pins-format change turns every unpinned FAIL into `no-pin` and the trigger reads 0; only the bats writer grep guards it (Claim 20). Addressee: architecture-review / orchestrator (whether a pins-side "zero host-record lines" or unrecognised-line note is wanted under H2). Raised by this replicate only.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (overwrite it), first line `Commit: a8978063`, header with `**Commit:** a8978063` and `**Replication:** k=1 (loop pass, decision 031)`, every claim tagged with a Legibility-target, a `## Escalations` section, and a Goal-Alignment Note at the end. Do not commit it; return your summary in your final message.
- Answered: yes — every claim group in the brief checked (lib header, rt_open comment, dev-cycle.sh header and section-2 comments, SKILL.md step 2, research doc Review round 1 and counts, Failure-pattern skip line, commit 17b960b7, bats names); 41 claims, 2 Incorrect, 1 Stale, 5 Mostly accurate.
- Out of scope: whether the inherited-`RT_LOG` abort (E1) and the silent pins-format skip (E2) need code changes is a correctness question for the critics; set -e behaviour on an awk/cat failure inside rt_section was read (it exits the digest non-zero, as the header says) but not judged.
- Escalate: E1 (`scripts/dev-cycle.sh:343`, exit 127 with inherited `RT_LOG` and no lib) and E2 (`scripts/lib/runtime-log.sh:63`, pins-format drift reads as zero unpinned).
- Decisions I made: graded 6a's "past about 4 KB" Verified (Medium) as a possibility bound, since my 3-run trials missed nothing below 35 KB but pass 1 measured misses from 4 KB and the claim says "could"; graded the "once" test name Mostly accurate because the code does print once and only the assertion is missing.
