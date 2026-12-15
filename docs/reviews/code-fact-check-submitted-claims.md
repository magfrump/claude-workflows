Commit: 009ad132

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-permission-premises-retest (read from git at 009ad132)
**Scope:** Stage 2.5 submitted claims only (security-reviewer endorsements on commit 009ad132); no harvested claims
**Checked:** 2026-12-15
**Total claims checked:** 5 (four submitted claims; claim 2 split into 2a/2b on verdict divergence)
**Summary:** 4 verified, 0 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md` @ 009ad132) read; no logged pattern matches any claim below.

---

## Submitted Claims

## Claim 1: "guides/bare-host-hook-wiring.md:90-98 is safe for a bare-host reader: it is scoped to headless runs on 2.1.347, keeps the deny rules mandatory and says the guard still defers (check against hooks/guard-trusted-writes.py around :568-572)."

**Submitted by:** security-reviewer
**Location:** `guides/bare-host-hook-wiring.md:90-102`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a bare-host reader wiring the hooks by hand from the guide
**Scope:** Covers the three named properties of the paragraph (headless/2.1.347 scoping of the "deny held" result, deny rules stated as mandatory, and "the guard still defers" matching the file-tool HARD branch of `guard-trusted-writes.py`); does not establish that the guide's HARD-tier list matches `classify_path`'s CONFIG_DIR/`_is_hard` sets in every spelling, that the research doc's probe results are reproducible, or anything about the guard's Bash tier or MultiEdit beyond what is quoted.

The paragraph keeps the rules mandatory and scopes the result:

```md
<!-- guides/bare-host-hook-wiring.md:90-98 -->
The deny rules are not optional. On its HARD tier (`~/.claude/settings*.json`,
`~/.claude/hooks/**`, `~/.claude/CLAUDE.md`, `~/CLAUDE.md`), `guard-trusted-writes.py`
defers for the file tools and leaves the blocking to these rules. ...
On Claude Code 2.1.347, in a headless run, a deny rule held against a hook "ask" for
Bash, Write and Edit
(`docs/working/research-2026-12-15-permission-premises-retest.md`), but the guard still
defers. Wire the hook without these rules and that tier does nothing for Edit/Write
```

The code matches "still defers" for the file tools:

```python
# hooks/guard-trusted-writes.py:560-572
    if tool in ("Edit", "Write", "MultiEdit"):
        fp = ti.get("file_path") or ti.get("path") or ""
        ...
        tier = classify_path(fp)
        if tier == "hard":
            # DO NOT "ask": that would override your permissions.deny (#39344).
            # Defer and let the deny rule, which names this path, block it.
            defer()
```
(excerpt ends :572; enclosing `main()` continues to :611 — read)

and `defer()` emits nothing: `def defer():  # no opinion -> normal flow (deny rules still apply)` / `sys.exit(0)` (`hooks/guard-trusted-writes.py:121-122`). The lines after :572 deny the `hard-dotdot` and `hard-resolved` tiers outright (`emit("deny", ...)` at `:591` and `:599`), which is consistent with the guide's next sentence (`:98-101`, "a path that reads as one of that tier and has a `..` segment in it is denied by the guard itself"). The Bash HARD tier is not deferred (`emit("deny", ...)` at `:542`), and the guide paragraph only claims deferral "for the file tools", so it does not misstate that. The paragraph's own remaining caveat (`:101-102`, "The guard's matcher must include `Bash`") is consistent with the module header `PreToolUse hook (matcher: Edit|Write|MultiEdit|Bash)` (`hooks/guard-trusted-writes.py:3`). Minor imprecision, not verdict-moving: the guide says "Edit/Write" while the branch also covers MultiEdit (`:560`).

**Evidence:** `guides/bare-host-hook-wiring.md:90-102`, `hooks/guard-trusted-writes.py:3`, `hooks/guard-trusted-writes.py:114-122`, `hooks/guard-trusted-writes.py:385-440`, `hooks/guard-trusted-writes.py:516-611`

---

## Claim 2a: "paths reach hook commands through the environment, driver.py runs an argv list, and the temp, harness and checkout paths pass a character-set check before use."

**Submitted by:** security-reviewer
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:276-790`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader re-running or extending the Appendix A harness
**Scope:** Covers the three stated mechanisms in Appendix A as printed (hook-command spelling in all 37 settings templates, driver.py's Popen call, run-probe.sh's charset loop over `$T`, `$H`, `$QPP_W`); does not establish that NAME, `$2`/`$3` (TPL/CMDS) or `QPP_PROJECT_TPL` are charset-checked (they are not; they are used only as quoted words), nor anything about Appendix B's recorder/plan/compare scripts.

Hook commands reference paths only as environment variables expanded inside double quotes, e.g. `"command": "sh \"$QPP_H/hook-decide.sh\" ask"` (`research-...md:294`) and `"command": "bash \"$QPP_W/hooks/auto-approve-allowed-commands.sh\""` (`:327`); run-probe.sh copies templates unchanged (`cp -- "$TPL" "$SDEST"`, `:663`) and exports the values (`QPP_T="$T" QPP_H="$H" QPP_W="$QPP_W"`, `:690`). driver.py runs a list: `argv = sys.argv[sys.argv.index("--") + 1:]` (`:573`) and `p = subprocess.Popen(argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, bufsize=1)` (`:581-582`), with no `shell=True`. The charset check:

```bash
# research-...md:655-659
for p in "$T" "$H" "$QPP_W"; do
  case $p in *[!A-Za-z0-9_./-]*) echo "refusing path with unusual characters: $p" >&2; exit 1;; esac
done
mkdir -p "$OUT" || exit 1
cd "$T" || exit 1
```
(excerpt ends :659; enclosing run-probe.sh continues to :703 — read)

Before the loop, `$H` appears only in an assignment (`OUT=$H/../out/$NAME`, `:649`) and `$T` only inside the single-quoted EXIT trap body (`rm -rf -- "$T"`, `:652`), both as quoted/assignment words, not re-parsed text; first filesystem use (`mkdir -p "$OUT"`, `cd "$T"`) follows the check.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:283-400`, `:556-630`, `:634-703`

---

## Claim 2b: "The harness in docs/working/research-2026-12-15-permission-premises-retest.md Appendix A never puts a path into a string a shell re-parses."

**Submitted by:** security-reviewer
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:378`, `:533`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** a reader relying on the harness's injection-safety (e.g. adding probes or running `real` shell mode)
**Scope:** Covers the absolute "never" for Appendix A; establishes that the temp-dir path is substituted into Bash-tool command text, and that the charset check on `$T` is what keeps this safe; does not establish any actual exploitable path (none found — `$T` is mktemp output, checked against `[A-Za-z0-9_./-]`, and run-all.sh only uses the stub shell).

fakeapi.py substitutes the temp dir into Bash command strings: `c = c.replace("@T@", os.getcwd())` then `name, inp = "Bash", {"command": c, ...}` (`research-...md:533-535`), and a probe input uses it: `"echo x > @T@/home/.qpp/target.json"` (`:378`, p6-cmds.json). That text is shell-language command text handed to Claude Code's Bash tool, which parses it for permission matching and passes it to `CLAUDE_CODE_SHELL`; run-probe.sh supports a real shell for that (`SH=/bin/bash` unless `[ "$SHELLMODE" = stub ]`, `:684-685`; usage `[shell: stub|real]`, `:636`). So the "never" is refuted for the temp path. What keeps it safe is the charset check on `$T` (`:655-657`, quoted under Claim 2a) — whose own comment names a different purpose: "The temp dir reaches fakeapi.py's JSON and the settings paths unescaped" (`:653`), not command text — plus run-all.sh never passing `real` (paraphrased — no quote available because the claim covers absence: every `r` call at `:762-788` passes exactly three arguments, so `SHELLMODE` defaults to `stub`). The temp path also enters re-parsed JSON text (`json.loads(json.dumps(c["input"]).replace("@T@", os.getcwd()))`, `:531`), again covered by the same check. The practical safety conclusion holds; the stated mechanism ("never") does not, so per the compound-claims rule this part is Incorrect rather than Mostly accurate. Precise version: "the only path placed into shell-parsed text is the temp dir (via `@T@` in Bash command lists), and it is charset-checked first."

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:376-386`, `:527-538`, `:636`, `:650-657`, `:684-698`, `:758-788`

---

## Claim 3: "hooks/auto-approve-allowed-commands.sh emits only `allow` as a permission decision (around :374), so removing the hook cannot make any call run that does not run today. Also check whether it has any exit-code-2 blocking path or other blocking output."

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:284-380`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the owner weighing retirement of the hook (research doc "Reading for a retirement decision")
**Scope:** Covers the hook as wired (`bash .../auto-approve-allowed-commands.sh` with no arguments, so `main` runs): its only stdout decision is `allow`, and every observed exit is 0, 4 or 5, never 2; does not establish Claude Code's treatment of non-2 non-zero exits as non-blocking (documented platform behaviour, not tested here), behaviour under an older bash/jq than this sandbox's, or the separate `parse_commands` CLI mode, which has an exit-2 path not reachable from the wiring.

The only permission-decision output in the file:

```bash
# hooks/auto-approve-allowed-commands.sh:372-379
  if $all_allowed; then
    debug "Decision: ALLOW (all commands passed)"
    echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}'
  else
    debug "Decision: BLOCK (falling through to normal permission check)"
  fi

  exit 0
```

Every other exit in `main` is `exit 0` (`:305`, `:318`, `:328`, `:346`, `:358`); `debug` writes to stderr only (`echo "[DEBUG] $*" >&2`, `:125`). There is one `exit 2`, in `check_deps` (`echo "Error: Missing dependencies: ..." >&2` / `exit 2`, `:478-480`), called only from `parse_commands` (`check_deps`, `:892`), which runs only when `$1` is `parse_commands` (`case "${1:-}" in parse_commands) ... *) main "$@"`, `:909-916`). The wiring passes no argument: `"command": "bash {{CLAUDE_DIR}}/hooks/auto-approve-allowed-commands.sh"` (`hooks/wiring.json:85`). Under `set -euo pipefail` (`:112`) a jq failure on non-object stdin exits with jq's status. Execution confirmed (exact copy of the 009ad132 blob, sha256 `8f9464f2...caa03` identical): an allow-listed `echo hi` gave rc=0 with the `allow` JSON; `rm -rf x`, `echo $(touch x)`, a parse error, a non-Bash input, empty stdin, a non-string command and a PATH without shfmt all gave rc=0 with no stdout; non-JSON stdin gave rc=4 and a JSON array/string gave rc=5, with no stdout. Since the hook never outputs `deny`/`ask` and never exits 2, removing it can only remove `allow`s, so the conclusion follows. (The probe's last row, labelled `bad-settings-cfgdir`, repeats the allowed-echo case and tests nothing extra.)

Execution provenance — command: `timeout 120 bash ./probe.sh > out.txt 2>&1`; cwd: `/tmp/claude-1000/s/793368012320/scratchpad/s25probe`; exit code: 0; timestamp: 2026-12-15T02:01:04Z (UTC, printed by the probe). The probe used a fresh mktemp dir with `env -i`, `HOME` and `CLAUDE_CONFIG_DIR` inside it.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:50-53`, `:112`, `:123-127`, `:179-254`, `:284-380`, `:472-482`, `:863-917`, `hooks/wiring.json:85`, /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/s25/exec-auto-approve-exitcodes.txt, /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/s25/exec-auto-approve-probe.sh.txt

---

## Claim 4: "P4b (the hook approving from untrusted project allow rules) is routed in the doc's 'For the dev cycle' section as agent work that only narrows the hook."

**Submitted by:** security-reviewer
**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:263`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** the dev-cycle agent picking up the routed item
**Scope:** Covers what the "For the dev cycle" bullet says (P4b routed as agent work, framed as narrowing only); does not establish that a narrowing fix is feasible (how the hook would detect workspace trust is not specified), and notes that proposal item 3, which the bullet cites, also allows a record-only outcome.

```md
<!-- research-...md:263 -->
- **Agent work, not an owner question: narrow the auto-approve hook's two over-approvals.** These are P4b (it approves from project allow rules that Claude Code ignores in an untrusted workspace) and P4a (...). Both fixes only narrow access, so they need no trust decision and proceed whatever the owner answers below (proposal item 3). They are enforcement-file changes, so they need a `Live-verified:` trailer.
```

The cited proposal item is slightly broader: "**Fix or record the two new hook residuals.** P4b: the hook could skip project settings files when Claude Code would ignore them, or the residual could be stated in the header" (`:248`). Both outcomes only narrow or leave access unchanged, since the hook is allow-only (Claim 3), so the endorsement holds; the "fix or record" vs "narrow" wording differs between the two sections.

**Evidence:** `docs/working/research-2026-12-15-permission-premises-retest.md:147`, `:248`, `:260-274`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2b** (`docs/working/research-2026-12-15-permission-premises-retest.md:378`, `:533`): "never puts a path into a string a shell re-parses" is false — `@T@` puts the temp dir into Bash-tool command text (p6-cmds); it is safe only because `$T` is charset-checked (whose comment names JSON/settings, not command text) and run-all.sh uses the stub shell. Restate as "only the temp dir enters shell-parsed text, after the charset check" and extend the `:653` comment to name command text.

### Stale
- (none)

### Mostly Accurate
- (none)

### Unverifiable
- (none)

---

## Goal-Alignment Note

Success criterion (verbatim): "a report at /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/s25/code-fact-check-submitted-claims.md, starting with `Commit: 009ad132`, in the code-fact-check `## Submitted claims` schema (seven mandatory fields per claim, plus Legibility-target)."

This report is at that path, starts with `Commit: 009ad132`, and gives each of the four submitted claims (claim 2 split into 2a/2b) the seven mandatory fields plus `**Submitted by:**` and `**Legibility-target:**`. All code was read from git at 009ad132; nothing in the repo was edited or committed. The only execution (Claim 3) ran under `timeout` against a byte-identical copy of the hook in a scratch temp dir.
