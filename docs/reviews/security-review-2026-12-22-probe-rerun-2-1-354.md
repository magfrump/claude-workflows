# Security Review — research/probe-rerun-2-1-354

**Scope:** `git diff main...HEAD` (54 new files), reviewed commit 34b2a527
**Date:** 2026-12-22
**Based on:** the fact-check summary in the brief (its items are not re-filed)
**Commit:** 34b2a527

No HALT pattern matched. The probes and committed outputs are clean. All four Medium findings are about how far the doc's security conclusions reach, and all are text edits.

`DOC` = `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`; `RUN` = `runs/probe-rerun-2-1-354-2026-12-22`.

## Trust Boundary Map

```
B1: [probe scripts + env]        → [mktemp dir, env -i / exported HOME] → [real claude binary]
B2: [claude process]             → [fake API on 127.0.0.1, or logged out] → [network / quota]
B3: [scratch outputs]            → [assemble.sh mask]                   → [committed runs/ files]
B4: [Bash command text]          → [auto-approve hook, native matcher, write guard] → [shell]
B5: [user-tier mods/settings]    → [managed tier + built-in policy plugin] → [session policy]
B6: [measured rows]              → [the doc's conclusions]              → [next loop / owner acts] (new)
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: script constants (BASE, managed JSON, LIVE_EXTRA) | code-constant | trusted for argv, printf and file paths |
| S2: `mktemp` paths | run-time, script-made | trusted for paths; one shell-string use (see sweep) |
| S3: scripted commands (`p9-cmds.json`) | code-constant | UNTRUSTED for a real shell; a stub shell receives them |
| S4: Claude Code outputs and debug logs | run-time | UNTRUSTED for publication; masked, then committed |
| S5: user-tier settings and plugins in a real container | runtime-mutable | UNTRUSTED toward the managed tier |

The PR changes no enforcement code. Its security effect is through B6: the narrowing loop, the Q-474 paste and the mod-gap design will copy its conclusions.

## Findings

#### 1. "Closes the `${HOME}` spelling, and only that" can shrink the narrowing below what is needed

**Severity:** Medium
**Location:** DOC:18, DOC:164 (basis: DOC:86-91)
**Boundary:** B4, B6
**Move:** 11 (enumerate bypasses)
**Confidence:** High that the hook approves these; Medium that native matching would prompt for them (not measured)
**Legibility-target:** the loop building `fix/auto-approve-narrowing`

DOC:164: "Its criterion 4 is worth keeping for `${HOME}`, where the hook turns a prompt into a run. Its benefit is smaller than its motive says: for `$HOME` the native deny already holds for `cp`, `mv`, `sed -i` and `tee`".

P9 tried only `~`, `$HOME` and `${HOME}`. Criterion 4 covers any target the hook "cannot resolve to a literal path". I fed the shipped hook strings with matching allow rules. It answered `allow` for:
- `cp a.txt $CLAUDE_CONFIG_DIR/x.json`, plus the quoted and `${…}` forms
- `tee $D/x.json` and `sed -i s/a/b/ $D`
- `cp a.txt ~/.qpp/x*.json` and `cp a.txt ~node/.qpp/x.json`

It gave no answer for `$(echo x)`. The branch's own row shows native matching prompts for an arbitrary variable on a read (`expected/retest-verdicts.tsv`: `p5-rules	PROMPTED	-	'f=x.q092-ca; cat ${f}nary'`). So other variables probably behave like `${HOME}`: prompt natively, run with the hook. A builder who special-cases `${HOME}` leaves those open.

The `$HOME` half also rests on one rule form. P9's deny is `Edit(~/.qpp/**)`. Three of the four shipped `Edit` denies use the absolute form (`hooks/wiring.json:142`: `"Edit(/{{CLAUDE_DIR}}/settings*.json)"`), and no P9 row pairs `$HOME` with that form. Native handling is already uneven: `cp … $HOME/…` is DENIED but `echo x > $HOME/…` is PROMPTED.

Mitigation: for the shipped policy paths, the trusted-writes guard denied `cp` and `install` in every spelling I tried, including `$CLAUDE_CONFIG_DIR`. The exposure is other `Edit` denies.

**Recommendation:** Say that `${HOME}` is the only unresolvable spelling *measured*, and that criterion 4 should stay general (any variable, glob or `~user` target, `$HOME` included). Add that `$HOME` was measured against a `~/` rule only.

#### 2. F3 is called "the candidate to beat", but turning off the policy plugin itself was not tried or listed

**Severity:** Medium
**Location:** DOC:116, DOC:118, DOC:170
**Boundary:** B5, B6
**Move:** 5, 11
**Confidence:** Medium (the gap is certain; whether the bypass works is unknown)
**Legibility-target:** the mod-gap design pass; owner on Q-474

DOC:116: "a non-managed settings file cannot switch it off". F4 only set the option to `false`. F3's enforcement is done by a plugin, as the log shows: `judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default`. The untested question is whether user-tier `enabledPlugins: {"cc-plugin-sec-default@builtin": false}`, or `claude plugin disable`, unseats it.

This can happen by accident. The 2.1.353 changelog says: "Changed `claude plugin disable --all` to leave built-in plugins that are on by default alone; if an earlier run turned one off, run `claude plugin enable cc-plugin-<name>@builtin`". So built-ins could be turned off from the user tier. "What it does not prove" (DOC:118) omits this.

**Recommendation:** Limit DOC:116 to "setting the option to false in a `--settings` file did not switch it off". Add plugin disable (settings key and CLI) to "does not prove" and to the design pass's test list.

#### 3. The replacement line uses the newer plugin id, which can fail open silently on an older release

**Severity:** Medium
**Location:** DOC:167-169 (also DOC:106, DOC:112)
**Boundary:** B5, B6
**Move:** 3 (error path)
**Confidence:** Medium
**Legibility-target:** whoever writes the corrected Q-474 paste or bakes the file

DOC:168 tells the owner to write `"cc-plugin-sec-default@builtin"`. The 2.1.354 binary's own help text for `prependPlugins` says: "Name it there as sec-default@builtin, the id every release reads, for as long as any machine in the organization may run a release from before its rename; a release that knows the new id reads either." That sentence is about `prependPlugins`; applying it to `pluginConfigs` is my inference.

DOC:112 already records that the short id works, and phase `flag-pluginopt-short` shows all four mods not loaded. On a release after 2.1.328 but before the rename, the long id would probably be ignored and every mod would load. The image has lagged before (2.1.316). A baked file that is silently inert breaks constraint H2 ("nothing ships present-but-inert").

**Recommendation:** Recommend `sec-default@builtin`, or state the rename risk. Say that any shipped managed file needs a check that a planted mod is refused on the image's actual version.

#### 4. "`allowManagedHooksOnly` should be ruled out" drops the condition under which it is safe

**Severity:** Medium
**Location:** DOC:170 (basis: DOC:109)
**Boundary:** B5, B6
**Move:** 5
**Confidence:** High that the condition was dropped; Medium that the alternative is better
**Legibility-target:** the mod-gap design pass

DOC:170: "`allowManagedHooksOnly` (F6) should be ruled out: it also switches off every hook that is not managed, this repo's guards included". The measurement is sound: s2 and s4 were read and the hook log is empty. But it tested the key with no managed hooks present.

The mod-gap doc, item 1, already says this key "is safe only with item 5's managed guard wiring", meaning the guards are wired from the same root-owned file. That combination was not probed. It may be the stronger design: F6's log shows the engine itself refusing the mods (`not loaded: only managed plugins and built-in plugins run`), which may not depend on the policy plugin in finding 2. Ruling it out removes the fallback if F3 can be switched off.

**Recommendation:** Change to "rule out on its own; with the guards wired as managed hooks it is untested and stays a candidate".

#### 5. The changelog quote omits that 2.1.328 is about embedding apps

**Severity:** Low
**Location:** DOC:113, DOC:169
**Boundary:** B6
**Move:** 1
**Confidence:** High
**Legibility-target:** owner reading Q-474

DOC:113 quotes "switch on the policy plugin's `allowManagedModsOnly` option". The full line is: "Added support for **apps that embed Claude Code** to switch on the policy plugin's `allowManagedModsOnly` option; an admin's managed settings still win" (my emphasis). So 2.1.328 dates the embedding-app route, which is probably what `--managed-settings` is. It does not date the file route. The dropped half also mildly supports the file form.

**Recommendation:** Quote the whole line and tie 2.1.328 to the embedding route.

#### 6. "No network" is asserted, not shown, for the logged-out mod probes

**Severity:** Low
**Location:** DOC:35; `RUN/tools/modgap-load.sh.txt:25-27`; `RUN/tools/modgap-managed-flag.sh.txt:27-30`
**Boundary:** B2
**Move:** 1
**Confidence:** High on the missing settings; Low that anything was sent
**Legibility-target:** the next re-run

DOC:35: "so no model, network or quota was used". `modgap-load.sh` sets neither `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` nor a fake `ANTHROPIC_BASE_URL`; every other session-starting script here sets the first. `modgap-managed-flag.sh` sets the first but no fake URL, and its debug log has "Starting background startup prefetches". No model or quota use is well supported ("Not logged in" envelopes). I found no log line showing a connection.

**Recommendation:** Add the variable to `modgap-load.sh`, and say "no model or quota; non-essential traffic was not disabled in the load probe".

## Untested bypass candidates

These need a `claude` run, which I was told not to do.
- User-tier `enabledPlugins` false, or `plugin disable`, for the policy plugin under F3.
- F3's option set to `false` in the user settings file (already in the fact-check).
- Native verdict for `cp a.txt $CLAUDE_CONFIG_DIR/…`, `$D/…` and `~user/…` under an `Edit` deny.
- Native verdict for `cp a.txt $HOME/…` against an absolute `Edit(//…)` deny.
- `allowManagedHooksOnly` with the guards wired as managed hooks.

By the binary's help text, one unseating route looks closed: with managed settings present, `prependPlugins` is "Only honored from managed settings". Not executed.

## Endorsement Claims

- **Claim:** The trusted-writes guard denies `install` and gives no answer for `ln -sf` on the shipped `Edit` deny paths, as DOC:166 says.
  **Location:** DOC:166
  **Evidence:** executed
  **Verified:** ran the guard on the user settings file (4 spellings), the local settings file, a hooks file, and both global instruction files, untainted and tainted: `install` and `cp` deny, `ln -sf` no answer.
  **Not verified:** other `ln` forms (`ln -s -f`, `ln -t`).
  **route: code-fact-check**
- **Claim:** No tracked JSON file outside `runs/` has a `Bash(install…)`, `Bash(ln…)` or `Bash(*)` allow rule.
  **Location:** DOC:166
  **Evidence:** executed
  **Verified:** grep over tracked JSON-named files outside `runs/`.
  **Not verified:** the owner's live settings file; 18 bare `"Bash"` strings matched and I did not classify them.
- **Claim:** The committed outputs hold no match for a real credential or account identifier.
  **Location:** all 54 files
  **Evidence:** executed
  **Verified:** patterns were `sk-ant-`, `gh[pousr]_`, `github_pat_`, `AKIA`, JWT `eyJ`, private-key headers, oauth/access/refresh token, `Bearer`, e-mail addresses, `accountUuid|organizationUuid|emailAddress|userID`, `/home/<name>`, `/Users/`, password/secret/api key, session URLs, IPv4, 60+ character base64 runs, UUIDs. Hits: the dummy `sk-ant-qpp-fake`, `noreply@anthropic.com`, 127.0.0.1, fixture names such as `secret.txt`, one made-up UUID, and the scratch session number in `BASE=` lines plus one cut path.
  **Not verified:** secrets of a shape outside these patterns.
  **route: code-fact-check**
- **Claim:** Session-starting probes set HOME and the config dir inside a `mktemp` dir and abort if `mktemp` or `cd` fails.
  **Location:** `RUN/tools/{modgap-*,cr-*,rerun-*}.sh.txt`; `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt`
  **Evidence:** read-static
  **Verified:** read each script; sessions use `env -i` with temp values; both fake APIs bind `("127.0.0.1", 0)`.
  **Not verified:** the re-test's own `run-probe.sh` in the older doc's appendix (I read the Edit-deny copy); the inherited config dir on one version read is already filed.
- **Claim:** The F0-F6 and P9 tables match the stored outputs.
  **Location:** DOC:86-109
  **Evidence:** read-static
  **Verified:** compared with `2e-managed-flag.txt`, the six `2c` files and `p9-matrix.md.txt`.
  **Not verified:** a fresh run.

## Primitive sweep

Primitive: text reaching a shell, or a path or config built from a variable (new code)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `modgap-managed-flag.sh.txt:54` hook command `touch %s/marker-alive` | S2 | path is a constant plus mktemp characters | cleared |
| `modgap-managed-flag.sh.txt:54` `LIVE_EXTRA` as `%s` | S1 | literals only | cleared |
| `modgap-managed-flag.sh.txt:36` path into module source | S2 | same path | cleared |
| `modgap-managed-flag.sh.txt:58-59` flags via `"$@"` | S1 | separate argv elements | cleared |
| `modgap-deny-fake.sh.txt:76` `${MANAGED//@T@/$T}` | S1, S2 | quoted array element; no `&` in the path | cleared |
| `modgap-deny-fake.sh.txt:114` `$LABEL` in output path | S1 | five constant labels | cleared |
| `modgap-deny-managed.sh.txt:11` | S1 | quoted argv | cleared |
| `diff-verdicts.sh.txt:9-10` | operator path | quoted; `python3 -I`; `diff --` | cleared |
| `verdicts.py.txt`, `matrix.py.txt` | S4 | parse and print; no exec or eval | cleared |
| P9 command strings | S3 | stub shell, P0 canary aborts otherwise | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Narrowing scope read as `${HOME}` only | Medium | B4, B6 | DOC:18, 164 | High / Medium |
| 2 | Policy-plugin disable not tested or listed | Medium | B5, B6 | DOC:116-118, 170 | Medium |
| 3 | Recommended id may fail open on older releases | Medium | B5, B6 | DOC:167-169 | Medium |
| 4 | `allowManagedHooksOnly` ruled out without its condition | Medium | B5, B6 | DOC:170 | High / Medium |
| 5 | Truncated changelog quote | Low | B6 | DOC:113, 169 | High |
| 6 | "No network" not shown for the load probes | Low | B2 | DOC:35 | High / Low |

## Overall Assessment

The branch changes no enforcement code, and I found no leak, injection or escape from the temp dirs in the code paths read. The measured tables are sound. The risk is in the doc's recommendations, which go further than the rows. Finding 1 matters most, because the narrowing loop is being built in parallel and could stop at `${HOME}`. Findings 2 to 4 should be fixed before anyone writes a managed file from this doc. No new probe is needed to land the branch. Otherwise: no findings within the code paths read; endorsement claims pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a report in the skill's format, each finding with severity, path:line, quoted evidence and Legibility-target; a list of what was checked and found good; this closing note.
- **Answered:** (a) containment: good, with finding 6 and the already filed version read; (b) leaks: none found, patterns listed; (c) conclusions: findings 1-5; the `install`/`ln` guard claim confirmed by running the guard; (d) injection in new code: none, sweep above.
- **Out of scope:** hostile authors or branches (S1); the fact-check items; the older harness beyond the scripts named above. I ran no `claude` session. I ran the repo's two hooks on strings, and searched the installed `claude` binary and changelog as text.
- **Escalate:** nothing blocks the merge once the text is fixed. Pass finding 1 to the `fix/auto-approve-narrowing` loop now, and findings 2 and 3 to whoever writes the corrected Q-474 paste.
- **Housekeeping:** I did not modify the worktree, and no process of mine is left. One script and its temp dir remain in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-probe-rerun-2-1-354/review-sec1/`. My first attempt at the hook check was refused by the write guard because the command text named policy files. I reran it as a read-only script file, the route the guard's message gives for reads.
