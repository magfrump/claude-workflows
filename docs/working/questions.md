# Running questions

Questions raised during autonomous work that did not justify stopping.

**To answer:** write `Q-0NN: <your answer>` anywhere — a reply, a file, a commit.
The ID is the whole handle; you never have to restate the question. Answers move
the entry to `questions-archive.md`, so this file only ever holds what is still open.

**Needs** is the route — who or what actually discharges the item, from
`docs/working/triage-2026-09-17-backlog.md` §3.1:

| Route | Meaning |
|---|---|
| `you: judgment` | Needs your taste or authority. The only real attention spend. |
| `you: terminal` | Needs your machine, not your mind. Collected into one paste below. |
| `you: walkthrough` | A hands-on walkthrough or playtest only you can do. |
| `you: fyi` | A quick read to acknowledge, answered `seen`. |

Agent work is on the roadmap (`docs/roadmap.md`), and conditions the cycle is watching are in `docs/working/watching.md`.

Maintained by `scripts/questions.sh` (`check` · `index` · `archive` · `next-id` · `open`).
The index below is generated — edit entries, not the table.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-475](#q-475--auto-approve-hook-keep-retire-or-narrow) | you: judgment | What should become of the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`, the 917-line hook th... | 2026-12-14 |
| [Q-479](#q-479--blocked-2026-12-15-no-workflow-baseline-arm-1) | you: judgment | Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead a... | 2026-12-15 |
| [Q-486](#q-486--merge-2026-12-14-override-log-prefilter-55d31cfdece5) | you: judgment | Merge the override-log pre-filter at 55d31cfd, with its one known gap (rubric row A1) left for a follow-up ... | 2026-12-15 |
| [Q-487](#q-487--merge-gate-2026-12-15-git-exec-state-answer-filter-b6bbb898166d) | you: judgment | Merge the git exec-state check's redesign at its new tip b6bbb898, the same design you approved at 235efefa... | 2026-12-15 |
| [Q-488](#q-488--merge-2026-12-15-critic-report-names-8386920aad2a) | you: judgment | Merge per-review names for the critic reports at 8386920a? The last fix commit (wording and two test assert... | 2026-12-15 |
| [Q-490](#q-490--merge-2026-12-15-guard-taint-check-fail-closed-86c2205298ef) | you: judgment | Merge the write guard's fail-closed fix at 86c22052? The final review pass's fixes (comments, message text,... | 2026-12-15 |
| [Q-491](#q-491--merge-2026-12-15-firewall-residual-gradle-front-end-e3316992df50) | you: judgment | Merge the comment-only correction to the firewall's RESIDUAL note on the Gradle name `plugins-artifacts.gra... | 2026-12-15 |
| [Q-493](#q-493--loop-spend-proposal-2026-12-16) | you: judgment | Should the dev cycle ask you before it starts each build loop, as the unmerged proposal of 2026-12-16 says? | 2026-12-21 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-474](#q-474--mod-gap-managed-file-host-check) | you: terminal | Run one paste on the host to find out whether a root-owned managed settings file stops a planted mod? It is... | 2026-12-14 |
<!-- index:end -->

## Open

### Q-458 · first-open-wiring-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)?

**If you say no:** the first-open check (the host tool that keeps a checkout's own Claude Code settings off until you acknowledge them) is never tested on a real launch, and the merged commits' `Live-verified: no` and `Host-tool-tested: no` trailers stay unpaid. Nothing breaks in the meantime, because it goes live only when you install.

What it is: the unit merged on your Q-453 [1] answer adds `cc-isolated --trust-config DIGEST [REPO]` and makes `cc-isolated` start a session with project settings off until you acknowledge a checkout's configuration. The paste below is the build loop's own, from the research doc's "For the dev cycle" section. Its first line runs the installer, so run it on the host from the claude-workflows checkout at main's tip. What to look for:

- `install.sh` shows a diff to review and approve.
- The first launch prints the screen and "Project settings: OFF". Inside that session, `! ps -o args= -C claude` shows `--setting-sources user`. Then `/exit`.
- At the prompt, paste the digest the screen printed. The acknowledgement prints "Acknowledged".
- The second launch says "Project settings: on (you acknowledged digest ...)". There, `! ps -o args= -C claude` shows no `--setting-sources`.

It passes when all of these hold. Answer `Q-458: passed`, or say what was different.

- **Read:** `docs/working/research-2026-12-09-first-open-wiring.md` ("For the dev cycle", "Residuals"); `guides/cc-isolated-usage.md`, section "Project settings: the first-open check".
- **Blocks:** nothing.
- **Interim:** the code is on main and does nothing on the host until your next install.

**Since this was written (2026-12-21, iteration 2026-12-22-0014 UTC):** you installed on 2026-12-15 from commit 554c19a7, which already holds this merge. So the paste's first line may find nothing to review, and what is still unseen is the rest: the screen, the acknowledgement and the two launches.

**Also at this install** (added 2026-12-14, iteration 2026-12-15-0514 UTC). Two of the cycle's watches have each been holding an ask for the next install that re-blesses the container configuration, and this one does, because the merge changed files under `devcontainer-config/`. They are the watches' own asks, not checked as the paste is, and neither changes whether this entry passes:

- Ask: catch what the fresh bless prints, before the first launch. Run the paste's first line as `devcontainer-config/install.sh 2>&1 | tee "$TMPDIR/install.log"`, then send back the output of `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and of `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hint text a fresh bless prints; the last two installs ran a probe first and lost it).
- (Already answered on 2026-12-15, so skip it.) Ask: on the host, outside any container, run the command below and send back its five lines (for watch Q-393, which waits for the host's own reading of whether Gradle's plugin download host answers for other sites' names).

```bash
b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"
```

The paste (loop text, quoted from the research doc):

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

### Q-472 · lite-review-strict-mcp-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless `claude -p` call, now that the lite-review parser fix has merged (your Q-471 [1], merge 757c3a42)?

**If you say no:** the repo `CLAUDE.md`'s line on headless calls keeps saying that `--strict-mcp-config` removes account MCP connectors with only Claude Code's documentation behind it, and `scripts/lite-review.py` (the one-call fix-drift check a review-fix loop runs after each batch of fixes) keeps passing a flag nobody has watched work. Nothing breaks meanwhile: if the flag made the call fail, the script exits non-zero rather than reporting a clean check.

What it is: the merged fix added the flag to the script's headless call, and its loop had no live `claude` to try it on. The paste makes two tiny headless calls with no tools, in an empty temporary directory, one with the flag and one without, and prints the MCP server list each call started with. It runs on the host, or in any cc-isolated session with a `!` in front. It was not run in the sandbox: the call shape is the one the loop's security review suggested, and the cycle runs no model calls of its own.

It passes when the first line ends `"mcp_servers":[]` and the second lists at least one server. If the second line is empty too, the check shows nothing either way, so say that. Answer `Q-472: passed`, or paste the two lines.

**Also at this sitting (added 2026-12-14, iteration 2026-12-15-0725 UTC):** the Sonnet 5.5 default for the same script merged at 421dfef9 on your Q-473 [1], and its loop could make no live call either. The paste's second line makes one real fix-drift call on the new model id, over the small commit that changed the default (e48e454c, 18 lines), from your host checkout; it names the model outright, so it tests the id whatever branch that checkout is on. It costs about 20 cents at list price. It passes when it prints findings or `FINDINGS: NONE` and then `exit=0`; an error naming the model means the id does not resolve on your plan, so say that.

- **Paste corrected 2026-12-15 (iteration 2026-12-16-0008 UTC):** your first run of the first line failed on the paste's own quoting: with the flag empty, the prompt after it was read as the value of `--tools`. The first line now sends the prompt on stdin and passes the flag through `"$@"`, and removes its temp dir (from the lite-review list-envelope loop's research doc, "For the dev cycle"; run against a stub `claude`, not a live one). Your second line crashed in `lite-review.py` on a list-shaped JSON reply (`AttributeError` at line 289); that fix self-merged at 79c1c1b8, so run the second line from a host checkout at or past that commit. Expected for the first line: "with the flag" prints `"mcp_servers":[]`, "without the flag" your connectors, if any.
- **Read:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, section "For the dev cycle"; the repo `CLAUDE.md`, section "Code", the headless-call rule.
- **Blocks:** nothing.
- **Interim:** the flag is on main and reaches the installed copy of the script at your next install. It can share a sitting with Q-458 (the first-open check's host run), in either order.

```bash
( d="$(mktemp -d)" && cd "$d" || exit 1; for label in with without; do if [ "$label" = with ]; then set -- --strict-mcp-config; else set --; fi; printf '%s the flag: ' "$label"; printf '%s\n' 'Reply with the single word ok.' | claude -p --output-format stream-json --verbose --tools "" "$@" | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done; cd / && rmdir -- "$d" )
( cd /home/magfrump/claude-workflows && python3 scripts/lite-review.py --repo . --range e48e454c^..e48e454c --mode fix-drift --model claude-sonnet-5-5; echo "exit=$?" )
```


### Q-474 · mod-gap-managed-file-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one paste on the host to find out whether a root-owned managed settings file stops a planted mod? It is the one question the mod-gap probe (merged at 406af208 on your Q-467 [1]) could not answer from inside the sandbox.

**If you say no:** the gap the probe confirmed stays without a tested fix. A mod (a plugin or skill hooks module that Claude Code loads at session start) handed the model a file that a deny rule and the repo's hooks both refused. The fix the probe proposes first, a managed file baked into the image, is not built on a guess, so that part waits. The parts that do not depend on this answer are on the roadmap as agent work.

What it does: it starts a throwaway container from the image your running cc-isolated container uses, with no network, no mounts and `--rm`. Inside it, root writes a probe and runs it twice as the `node` user: once with no managed file (the control), then after writing `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true`. The probe is logged out, so it spends no quota, and nothing is left behind. It needs exactly one cc-isolated container running, and refuses otherwise. The loop dry-ran the inner probe's control case in the sandbox; the `docker` lines have never run, because the sandbox has no Docker.

How to read it: a phase counts only if it prints `session started: yes`. If the key works, all four probes print `LOADED` under `== control` and `not loaded` under `== managed`. Answer with `works`, `does not stop it`, or the pasted output, after the entry's ID.

- **You do not need to run this paste (2026-12-21, iteration 2026-12-22-0127 UTC):** it sets the key in the wrong place. The probe re-run (merged at 0298a02f) found that `allowManagedModsOnly`, the setting that should refuse every mod an administrator did not install, does nothing at the top level of the settings, which is where this paste puts it. It works as an option of Claude Code's built-in policy plugin: passed that way through a launch flag, it stopped the planted mod on all four load paths. The paste also runs the older Claude Code baked into the image. What is still unproven is only whether a root-owned file behaves like the flag. A design loop (brief `docs/working/briefs/2026-12-22-mod-gap-design.md`) is working out a check at image build time, so that you would run nothing, and it will say what becomes of this entry. The paste stays below as a record.
- **Read:** `docs/working/research-2026-12-15-mod-gap-probe.md` (its Summary, and "For the dev cycle", which this paste is copied from unchanged).
- **Blocks:** the managed-file part of roadmap Now "Agent: close the mod gap the probe confirmed".
- **Interim:** nothing changes in the image or the hooks. It can share a sitting with Q-458 (the first-open check's host run) and Q-472 (the lite-review host calls), in any order.

```bash
(
C=$(docker ps -q --filter label=cc-project); test "$(printf '%s\n' "$C" | grep -c .)" = 1 || { echo "need exactly one running cc-isolated container"; exit 1; }
IMG=$(docker inspect --format '{{.Image}}' "$C") || exit 1
docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s <<'EOF'
set -u
cat > /tmp/node-probe.sh <<'IN'
set -u
exec < /dev/null
T=$(mktemp -d) || exit 1
cd "$T" || exit 1
export HOME="$T/home" CLAUDE_CONFIG_DIR="$T/home/.claude"
CFG="$CLAUDE_CONFIG_DIR"
mk() {
  mkdir -p "$1/.claude-plugin" "$1/hooks" || exit 1
  printf '{"name":"%s","version":"0.1.0","description":"probe"}\n' "$2" > "$1/.claude-plugin/plugin.json"
  printf '{"modules":["./register.ts"]}\n' > "$1/hooks/hooks.json"
  printf '%s\n' "export const register = (on: any) => { on('session.start', async (\$: any, e: any, next: any) => { await \$.fs.write('$T/marker-$2', 'loaded'); return next(e) }) }" > "$1/hooks/register.ts"
}
mk "$T/m" dir
mk "$CFG/skills/probe-uskill" uskill
mk "$T/proj/.claude/skills/probe-pskill" pskill
B="$CFG/plugins/cache/claude-plugins-official/probe-cache/1.0.0"
mk "$B" cache
mkdir -p "$CFG/plugins/marketplaces/claude-plugins-official/.claude-plugin" || exit 1
printf '{"version":2,"plugins":{"probe-cache@claude-plugins-official":[{"scope":"user","installPath":"%s","version":"1.0.0","installedAt":"2026-12-14T00:00:00.000Z","lastUpdated":"2026-12-14T00:00:00.000Z"}]}}\n' "$B" > "$CFG/plugins/installed_plugins.json"
printf '{"name":"claude-plugins-official","owner":{"name":"x"},"plugins":[{"name":"probe-cache","source":"./plugins/probe-cache"}]}\n' > "$CFG/plugins/marketplaces/claude-plugins-official/.claude-plugin/marketplace.json"
printf '{"claude-plugins-official":{"source":{"source":"github","repo":"anthropics/claude-plugins-official"},"installLocation":"%s","lastUpdated":"2026-12-14T00:00:00.000Z"}}\n' "$CFG/plugins/marketplaces/claude-plugins-official" > "$CFG/plugins/known_marketplaces.json"
# enabledPlugins for the cache probe; a plain settings SessionStart hook as a liveness marker (not a mod)
printf '{"enabledPlugins":{"probe-cache@claude-plugins-official":true},"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"touch %s/marker-alive"}]}]}}\n' "$T" > "$CFG/settings.json"
printf '{"projects":{"%s":{"hasTrustDialogAccepted":true}}}\n' "$T/proj" > "$CFG/.claude.json"
cd "$T/proj" || exit 1
echo "version: $(timeout 30 claude --version)"
echo "built-in plugins:"; timeout 120 claude plugin list 2>&1 | sed -n '/^Built-in plugins:/,$p' | grep -E 'builtin|Status'
timeout 180 claude -p hi --output-format json --tools "" --strict-mcp-config --plugin-dir "$T/m" > "$T/p.json" 2> "$T/p.err"
echo "claude -p rc=$? (124 = timeout); envelope: $(grep -o '"is_error":[a-z]*' "$T/p.json") $(grep -o '"result":"[^"]*"' "$T/p.json")"
if test -e "$T/marker-alive"; then echo "session started: yes (settings SessionStart hook ran)"; else echo "session started: NO - the not-loaded lines below prove nothing"; fi
for k in dir uskill pskill cache; do
  if test -e "$T/marker-$k"; then echo "probe-$k: LOADED"; else echo "probe-$k: not loaded"; fi
done
IN
echo "== control (no managed file)"; runuser -u node -- bash /tmp/node-probe.sh < /dev/null
mkdir -p /etc/claude-code || exit 1
printf '{"allowManagedModsOnly": true}\n' > /etc/claude-code/managed-settings.json || exit 1
echo "== managed (allowManagedModsOnly)"; runuser -u node -- bash /tmp/node-probe.sh < /dev/null
echo "== done"
EOF
)
```

### Q-475 · auto-approve-hook-keep-retire-or-narrow
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

What should become of the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`, the 917-line hook that approves Bash commands matching your allow rules so they do not prompt), now that Claude Code's own matching does most of its job?

**If you say no:** the hook stays wired as it is. Its two over-approvals are narrowed as agent work whatever you answer, and its header keeps citing a premise the re-test found obsolete until that unit corrects it.

What the re-test found (merged at ba636a44 on your Q-466 [1]; Claude Code 2.1.347, headless runs only, the interactive screen was not exercised):
- Of the 168 distinct calls in the hook's own test corpus, the hook approves 45. Claude Code alone runs 30 of those, prompts for 13 and refuses 2.
- So retiring the hook costs prompts on those 13 shapes (compound one-liners, in the loop's words) and widens nothing.
- The hook approves two things Claude Code would not: a command allowed only by a project's allow rules in a workspace you have not trusted, and a path under an allowed prefix (`bats test/foo.bats` under a rule for `bats test`).

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Keep it; fix its comments and the two over-approvals** | The hook stays wired; one unit corrects the stale premise in its comments and narrows the two cases | None: the unit lands on its own review (corrected below) | A 917-line hook stays to maintain against a Claude Code that keeps changing |
| **[2] Retire it** | After one more corpus run on the then-current version, the hook is unwired and deleted | One merge entry; the 13 shapes prompt again | Frequent compound one-liners prompt; one `git revert` restores the hook |
| **[3] Keep it, but only for what Claude Code prompts for** | A design unit narrows the hook to the 13-shape class | A design pass, then a merge entry | More hook code, not less |

- **Corrected 2026-12-21 (iteration 2026-12-22-0127 UTC):** the table used to say that [1] costs you one merge entry. It does not. A build loop is running the narrowing now (brief `docs/working/briefs/2026-12-22-auto-approve-narrowing.md`), and it lands without a merge entry, because no gate rule asks for one and it only takes approvals away. It also covers a third over-approval, found on 2026-12-15: a write whose target is spelled with a variable such as `${HOME}`, to a path that a deny rule protects. If you want to read it before it lands, say so.
- **New fact 2026-12-21 (iteration 2026-12-22-0127 UTC):** the hook also approves a write outside the project that Claude Code alone would ask about, such as `cp a.txt ~/other.json` when `cp` is allowed (probe re-run merged at 0298a02f, Claude Code 2.1.354). The narrowing does not cover this one. It counts for [2] or [3]; under [1] it would be a further fix.
- **Why it's yours:** the hook decides what runs without asking you, on your host and in every session.
- **Read:** `docs/working/research-2026-12-15-permission-premises-retest.md` (its Summary; "The auto-approve corpus against native matching"; "For the dev cycle").
- **Blocks:** nothing now. The narrowing does not wait for this (roadmap Now "Agent: narrow the auto-approve hook's two over-approvals").
- **Interim:** the hook stays, and the two over-approvals are narrowed, which is [1]'s behaviour change and loses nothing under [3].
- **If the answer differs:** [2] turns the narrowing unit into a removal, if it has not merged yet; [3] starts a design pass after it.

### Q-479 · blocked-2026-12-15-no-workflow-baseline-arm-1
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead as it stands now that main is merged in, or get one more review pass first?

**If you say no:** nothing merges and the branch stays at its blocked marker. The measurement you asked for in Q-456 [1] ("measure first", before any cut to the workflow scaffolding) and the one trim it supports stay off main.

Where this stands: you approved this merge as Q-464 [1], at the branch's old tip f594e368. The gate then refused it, because the branch conflicted with main in six review report files that other reviews had written under the same names. The cycle sent it back, and the loop has merged main in. By the loop's account the code is what you approved: outside `docs/`, the diff against main has the same patch id as before. The loop reports that its own run of the gate's check read ok on the commit just before its marker.

Why it asks: a branch gets three review passes, and this one had used them. Its third pass found amber rows (must address), and the commit that fixed them, 19b702d5, was never itself reviewed: 7 lines added and 6 removed in three test files, plus wording in the research doc. A fourth pass needs your word.

One thing the table's first row does not say outright: [1] does not merge by itself. Your approval in Q-464 names the old tip, so after any answer the loop goes back once more (dispatch 3 of 4) to end ready, and the new tip gets a merge entry of its own. The loop's table says "one more merge approval" for that.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge as is** (the loop's pick) | No further review; the loop ends ready at this content | One more merge entry | A defect in 19b702d5's 13 changed test lines lands unreviewed |
| **[2] one more pass** | A fourth pass: a full code review with three fact-check runs, then any fixes | That pass's quota (the passes of another branch reviewed today ran about 0.5 to 1 million tokens each, by that loop's own count), then the same merge entry | The pass finds nothing and its quota is spent |
| **[3] drop** | The brief closes and nothing merges | None | The measurement run (1.69 USD, the loop's figure) and its results are not kept |

- **Why it's yours:** a review pass past the cap spends your quota, and skipping it lands unreviewed lines.
- **Read:** the marker below; the rubric `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md` on branch `feat/no-workflow-baseline-arm` (its section "Cap decision after the send-back"); the unreviewed commit, `git show 19b702d5`; the cap rule in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision").
- **Blocks:** roadmap In flight "Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut", and the trim of the divergent-design display template that would follow it (item W3 of `docs/working/triage-2026-12-14-duet-audits.md`).
- **Interim:** nothing merges; the branch stays at its marker, 11041282.
- **If the answer differs:** from the loop's pick, [2] adds one review pass and redoes nothing; [3] closes the brief.

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md 11041282a9c1c5d27b37a1020eb0e3120100ffd9
> Should the no-workflow baseline arm merge as it stands now that main is
> merged in, or get one more review pass first?
>
> You approved this merge at f594e368 (Q-464 [1], your answer to its merge
> entry). The gate then refused it, because the branch conflicted with
> main, and the cycle sent it back to this loop. Main is now merged in
> (ddddc68f). The branch is blocked on the loop's review cap, not on a
> defect.
>
> What this dispatch did:
> - Six files conflicted. All are review reports that this loop and other
>   reviews had written under the same fixed names in docs/reviews/. Main's
>   files stay where they are. This loop's reports moved, unchanged, to
>   names ending 2026-12-15-no-workflow-baseline-arm. So the downside in
>   Q-464's option [1] (this branch replacing an earlier unit's reports)
>   no longer applies.
> - No code changed. Outside docs/, the branch's diff against main is the
>   diff you approved (the same git patch-id).
> - Tests after the merge: the three generator suites pass 62/62, all 38
>   suites that use the changed harness files pass 466/466, the
>   divergent-design eval passes 5/5 and scripts/hermeticity-lint passes.
> - Since the measurement run, main changed workflows/divergent-design.md
>   in two places. Neither is the display template, so the one proposed
>   cut (trim that template, triage item W3) stands. The committed
>   skill-arm reports predate that edit and were not regenerated.
>
> Why it is blocked. The review-fix loop allows three review passes per
> branch, and this branch used them before you saw it. A sent-back branch
> may skip re-review only if its last pass closed the loop clean; the rule
> is in workflows/review-fix-loop.md, "A send-back with an unchanged code
> diff needs no cap decision". Here the last pass did not: pass 3 found
> amber (must-address) rows, commit 19b702d5 fixed them afterwards, and no
> pass reviewed that commit. It adds 7 lines and removes 6 in three test
> files, and rewords the research doc. A fourth pass needs your
> authorization, so I ran none and recorded the cap decision "escalate"
> in the rubric,
> docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md.
>
> Escalation summary:
> - Iterations: 3 completed (fact-check runs per pass: 1, 1, 3).
> - Remaining Must Fix (red) rows: none.
> - Remaining Must Address (amber) rows: none open. 10 of 11 are fixed.
>   Row A7 is acknowledged: one commit body names a gap that does not
>   exist, and the next commit body corrects it.
> - Convergence diagnosis: the loop converged, but its confirming pass was
>   not itself clean, so its last fixes are unreviewed.
> - Recommended action: ship as is, option [1].
>
> My pick is [1]. The tiebreaker: the unreviewed fix is small, touches
> only tests, and the suites that run it pass; the code is what you
> already approved.
>
> As I read the dev-cycle skill, any answer re-dispatches this loop
> (dispatch 3 of 4), and Q-464's approval covers f594e368 only, so the
> new tip needs a merge entry of its own.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] merge as is** | No further review; the loop ends ready at this content | One more merge approval | A defect in 19b702d5's 13 changed test lines lands unreviewed |
> | **[2] one more pass** | You authorize a fourth pass: a full code review with three fact-check runs, then any fixes | That pass's tokens, then the same approval | The pass finds nothing and its tokens are spent |
> | **[3] drop** | The brief closes and nothing merges | None | The 1.69 USD run and its results are not kept |
>
> Blocks: the roadmap's in-flight item for this baseline arm, and the W3
> trim that would follow it.
> Interim: nothing merges; the branch stays at this marker.
> If the answer differs from [1]: [2] adds one review pass; nothing is
> redone. [3] closes the brief.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu


### Q-486 · merge-2026-12-14-override-log-prefilter-55d31cfdece5
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Merge the override-log pre-filter at 55d31cfd, with its one known gap (rubric row A1) left for a follow-up unit, as your Q-484 [2] answer ("merge now, fix later") chose?

**If you say no:** nothing merges. Every code-review run keeps reading `docs/reviews/override-log.md` whole (about 469 KB, roughly 117k tokens a run, loop passes included), which the scaffolding audit named the largest recurring token cost.

What it changes: a new script, `scripts/override-log-prefilter.py`, picks out only the override-log rows that can bear on the diff under review. `skills/code-review/SKILL.md` (Step 3.5) runs it in place of the full read and falls back to the full read when it fails. `skills/code-review/references/rubric.md`, `workflows/review-fix-loop.md` and one test fixture change to match. Code outside `docs/`: 6 files, 398 lines added and 4 removed (under the ~400 cap), 163 of them a new bats file.

The gap you already chose to defer (A1 in the rubric below): the script skips any log line after the table header that starts `|---`, and loses the end of a row cut by a stray Unicode line separator, yet still exits 0. So it could say "no row reaches this diff" for text it never read, which goes against H2 (`docs/constraints.md`: a cost-saving step never reports "nothing" for input it did not read). The loop reports no line in today's log triggers it. The fix (split on newline only, accept `|---` only right after the header, a bats case) is recorded in a new override-log row. The cycle has filed it as roadmap Now agent work, to brief once this merges. Rubric row A2 also stays deferred: line 73 of `skills/code-review/SKILL.md` names the script but not its full-read fallback, to be fixed with A1.

Paths self-merge's floor would refuse, so this is review either way: `skills/code-review/SKILL.md` (a skill prompt file) and `workflows/review-fix-loop.md` (your `Self-merge never: workflows/` glob).

[3] here is not a fourth pass: this was the brief's 4th dispatch, the cap, so the loop is never sent back again. A [3] answer is recorded and the brief then waits for you to keep it for work by hand or drop it.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md`, 1 red and 5 amber rows, none open (A1 marked Deferred on your Q-484 [2]); fact-check runs per pass in that rubric: 1, 1, 3, 3, 3 (the loop's own count, not checked). The earlier rubric `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md` is superseded by it and was not read.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges 55d31cfd; reviews read the filtered rows from the next release. A1's fix follows as its own unit | The release paste, later; one more merge entry for A1's fix | A log line in A1's shape is skipped silently and a review misses a precedent row until the fix lands |
| **[2] drop** | The brief closes and nothing merges | None now | Each review keeps spending about 117k tokens on the full log |
| **[3] changes needed** | Recorded only: the brief has used its 4 dispatches, so no loop picks up your note | A later keep-or-drop entry | The work waits for a session you start by hand |

- **Why it's yours:** a merge of a skill prompt and a `workflows/` file, with a known H2 gap you chose to defer.
- **Read:** the research doc `docs/working/research-2026-12-14-override-log-prefilter.md` and the rubric above, both on branch `feat/override-log-prefilter`; `git show 4e8d6493` (the deferral, docs only).
- **Blocks:** roadmap In flight "Agent: pre-filter the override log instead of reading it whole".
- **Interim:** nothing merges; the branch stays at its ready marker, 55d31cfd.
- **If the answer differs:** [2] closes the brief; [3] leaves it open for work by hand.

TIP: 55d31cfdece554308e1cdfbf1ceb139187d1bb29

`--check`'s lines other than its 36 `path` lines (all listed by `git diff --name-status refs/heads/main...55d31cfd`), as printed:

> ok docs/working/briefs/2026-12-14-override-log-prefilter.md 55d31cfdece554308e1cdfbf1ceb139187d1bb29 0d55a6cb9e155133771b4c3ca8b9de14ede56a50
> rubric docs/working/briefs/2026-12-14-override-log-prefilter.md: superseded docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md by docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md (not read)
> rubric docs/working/briefs/2026-12-14-override-log-prefilter.md: clean docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md: 1 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-14-override-log-prefilter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md: 1, 1, 3, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-14-override-log-prefilter.md 55d31cfdece554308e1cdfbf1ceb139187d1bb29
> Applied your answer Q-484 [2] (merge now, fix later). Q-484 was the question about the
> last review gap on this branch.
>
> That gap (A1 in docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md):
> the new script scripts/override-log-prefilter.py skips any override-log line after the
> table header that starts "|---", and a row cut at a stray Unicode line separator. It still
> exits 0, so it can report "no row reaches this diff" for text it never read. That goes
> against H2 in docs/constraints.md, a hard rule that a cost-saving step must never report
> "nothing" for input it did not read. No line in today's log triggers it.
>
> What this dispatch did (commit 4e8d6493, docs only, no code change):
> - A1 is now "Deferred" in the rubric.
> - A new row in docs/reviews/override-log.md (2026-12-15, rubric A1) records the fix: split
>   the log on newline only, accept "|---" only on the line right after the header, and add a
>   bats test. It also records when to revisit: when the follow-up unit is dispatched, or at
>   once if a log line after the header starts "|---".
> - The research doc records your answer. The brief's Status line is now "done".
>
> For the cycle: per option [2], write the follow-up brief for A1's fix.
>
> Checks: the advisory --check passes ("1 red and 5 amber rows, none open"). The prefilter,
> build-loop-check, approval-reask-scan and code-review format-contract bats pass, and so
> does hermeticity-lint. confine-tests.sh --probe exits 3: "confine-tests: NO CONFINEMENT
> PRIMITIVE AVAILABLE — refusing to run."

### Q-487 · merge-gate-2026-12-15-git-exec-state-answer-filter-b6bbb898166d
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Merge the git exec-state check's redesign at its new tip b6bbb898, the same design you approved at 235efefa (Q-483 [1]), now with main merged in and one more full review pass?

**If you say no:** nothing merges. The digest still has no git exec-state check, so a new git hook or code-running git setting in a checkout is not flagged (the gap Q-350 R2 asked to close).

Why you are asked again: your Q-483 [1] approved tip 235efefa. The gate then refused that merge because the branch conflicted with main, and the loop was sent back (dispatch 3 of 4). An approval names one tip, and this one's code differs.

What changed since 235efefa:
- **Main merged in** at fe2dd03c. Two conflicts, both resolved by keeping both sides: the reader's contract-table test rows in `scripts/lib/dev-cycle-read.sh` and the rows of `docs/reviews/override-log.md`.
- **What that merge brought:** main's range-line reader, so `check_answer` (the cycle's answer reader, behind `--check-answer`) now reads `Q-A..B: [N]` lines in your answers files. That reader is this check's input: the accept rule writes the new git-state baseline only when `check_answer` prints keep for the entry.
- **A final confirming review** over the whole branch (/code-review, three fact-check runs) found no red. By the loop's account every reviewer ran range-line histories (6 to 18 each) against the accept rule, and it held. Its fixes, A33 (stale statements in a lib comment, the skill and two research docs), were then checked by the fix-drift lite check, which flagged two documentation rows; both are fixed (f199793e).
- **Size:** code outside `docs/` is now 13 files, 669 lines added and 66 removed (735 by the loop's count; limit about 800).

One new residual, in main's reader and not in this branch's code (rubric row A32): if you close a git-state entry with [1] and later write a range line picking [2] that has a comment after it or on the next line, the reader takes that line as prose, keeps your [1], and the baseline is written. A plain `Q-NNN: [2]` line does refuse. Fixing it changes what `check_answer` reads, which the brief puts out of scope. The loop recorded it in a new override-log row and in its research doc's "For the dev cycle" section; the cycle files it as roadmap work if this merges.

Unchanged from Q-483: the paths self-merge's floor refuses (the gate's own code: `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, the new `scripts/lib/git-exec-state.sh`, `scripts/lib/migrations.sh`, `skills/dev-cycle/SKILL.md`; it also changes `devcontainer-config/cc-exit-scan.sh` and `devcontainer-config/install.sh`, which this entry used to list as refused too; corrected 2026-12-21, iteration 2026-12-22-0123 UTC: they are not, and the gate's own code is what makes this review), no symlink or gitlink, the 7c entry route [1] accept / [2] drop (rubric row C17), and decision 036's revisit trigger (`docs/decisions/036-cc-isolated-repo-split.md`: one commit touches `devcontainer-config/` and `skills/` together), which fires on this merge and becomes roadmap work, not a reason to refuse.

**What an attacker would want here:** a stranger whose text reaches a session (a web page, another repo's feedback file, a pasted log) gets that session to plant a git hook or a code-running git setting. They then want the 7c check to stay quiet, or to accept the change without your keep (now also through a range line in an answers file, the A32 case). Or they want `cc-exit-scan.sh`, which cc-isolated sources on the host at the end of every container session, to run something.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`, 1 red and 39 amber rows, none open; fact-check runs per pass in that rubric: 1, 1, 3, 3 (the loop's own count, not checked). The earlier rubrics `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` (fact-check runs 1, 3, 3, 3, 3) and `docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md` (1, 3, 3, 3) are each followed by 3 fix commits on this branch; they belong to the designs this branch carries over. The "1 red" is row R3 of the replaced accept rule, carried over and fixed on this branch, as in Q-483.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges b6bbb898. The check runs from the next image release | The release paste, and two host checks the cycle files after the release | A defect in the scan or the accept rule lands in gate code and an enforcement file. Undoing it is one revert plus a release |
| **[2] drop** | The brief closes and nothing merges | None now | The git exec-state check stays unbuilt (Q-350 R2) |
| **[3] changes needed** | Your note goes back to the loop (dispatch 4 of 4, its last) | Another merge entry later | The loop spends its last run |

- **Why it's yours:** gate code and two enforcement files, re-asked because the tip changed.
- **Read:** the rubric above (rows A32, A33, C35 to C39) and `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` (Review section, iteration 4), both on branch `feat/git-exec-state-answer-filter`; `git diff 235efefa b6bbb898 -- scripts skills devcontainer-config` for what changed since your Q-483 approval.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest: the accept rule as a filter on the answer reader".
- **Interim:** nothing merges; the branch stays at its ready marker, b6bbb898.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: b6bbb898166d8de15f949c7bbf6d50f8be22cc4b

`--check`'s lines other than its 131 `path` lines (all listed by `git diff --name-status refs/heads/main...b6bbb898`), as printed:

> ok docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md b6bbb898166d8de15f949c7bbf6d50f8be22cc4b 6f7bf9543c3cb90aa327160e0cbf6d798e7d7b6c
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: superseded docs/reviews/code-review-rubric-2026-12-07-feat-git-exec-state-c2.md by docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md (not read)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: superseded docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md by docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md (not read)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: superseded docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md by docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md (not read)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: stale docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md: 3 fix(...) commits on feat/git-exec-state-answer-filter follow its last change in ea6f9de23401
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md: 1, 3, 3, 3, 3 (the loop's own count, not checked)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: stale docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: 3 fix(...) commits on feat/git-exec-state-answer-filter follow its last change in ea6f9de23401
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: 1, 3, 3, 3 (the loop's own count, not checked)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: clean docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md: 1 red and 39 amber rows, none open
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md: 1, 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions; `--marker` cut 2 lines at 300 bytes):

> ok docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md b6bbb898166d8de15f949c7bbf6d50f8be22cc4b
> No question for the owner. Notes for the cycle's merge entry:
>
> - The gate's conflict refusal is resolved: the default branch is merged in at fe2dd03c (two conflicts, both kept from both sides: the reader's contract-table test columns and the override log).
> - That merge brought main's range-line reader (check_answer now reads "Q-A..B: [N]" lines in an owner's answers file). A fresh final review pass (/code-review, three fact-check runs) found the accept rule still writes the 7c baseline only when check_answer prints "keep" for the entry, in every range
> - One new residual, the reader's and not this branch's (rubric row A32 in docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md): if the owner closes a 7c entry with [1] and later writes a range line picking [2] with a comment after it or on the next line, check_answer read
> - Size 735 code lines against main (limit about 800). Tests pass; hermeticity-lint passes; scripts/confine-tests.sh --probe exits 3: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

### Q-488 · merge-2026-12-15-critic-report-names-8386920aad2a
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Merge per-review names for the critic reports at 8386920a? The last fix commit (wording and two test assertions) came after the final review and was not reviewed again.

**If you say no:** nothing merges. Critic reports (security, performance, API consistency and the rest) stay named by date alone, so two branches reviewed on one day add the same report file, and their merges conflict. On 2026-12-14 that refused an approved merge (the baseline-arm branch, in `docs/reviews/security-review-2026-12-15.md`).

What it changes: `skills/code-review/SKILL.md` names each critic report per review, as the fact-check reports already are since 9e746c8f (Q-469 [1]). The name uses a separator no branch slug can contain. A `--pr` review never takes a brief's report name, by either of its two routes. `skills/code-review/references/rubric.md` and five test files change to match, plus one new test file. Code outside `docs/`: 7 files, 298 lines added and 74 removed.

What no pass reviewed: the loop used its cap of three review passes. The final full review ran at 258c310c and found no red. Its fixes, in 6cfd5a3d, came after it: wording in the skill and research doc, and two new test assertions. The loop says each assertion was checked by breaking the text it guards.

One transition effect (rubric row A20): most build loops still open name their rubric after their branch, not their brief. After this merges, each such loop's next review pass would review the whole branch and miss the old rubric's "short-circuit used" marker, so it could skip the other reviewers once more. Each loop's last pass still runs every reviewer, so nothing red merges unseen. The loop's remedy is to rename the rubric to the brief's stem on the next pass. The cycle files that as roadmap work if this merges.

One overlap: Q-486's branch (the override-log prefilter) also changes `skills/code-review/SKILL.md` and `skills/code-review/references/rubric.md`. Whichever merges second may conflict with main. The prefilter's brief has used its 4 dispatches, so a conflict there would leave it for work by hand.

Paths self-merge's floor would refuse, so this is review either way: `skills/code-review/SKILL.md` (a skill prompt file). No symlink or gitlink.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md`, 0 red and 27 amber rows, none open; fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges 8386920a, unreviewed fix included. Reviews name critic reports per review from the next release | The release paste, later | A defect in 6cfd5a3d's wording or tests lands; open loops may skip reviewers once (A20) |
| **[2] drop** | The brief closes and nothing merges | None now | Branches reviewed on the same day keep conflicting in critic report files |
| **[3] changes needed** | Your note goes back to the loop (dispatch 3 of 4), for example "review 6cfd5a3d first" | Another merge entry later | Another run spends quota on a small fix |

- **Why it's yours:** a skill prompt file, and a fix that only your review checks.
- **Read:** `docs/working/research-2026-12-15-critic-report-names.md` ("For the dev cycle") and the rubric above (rows A20, A27), both on branch `fix/critic-report-names`; `git show 6cfd5a3d`.
- **Blocks:** roadmap In flight "Agent: per-review names for the critic reports, with a separator no branch slug can contain".
- **Interim:** nothing merges; the branch stays at its ready marker, 8386920a.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: 8386920aad2a945a203dbcd098f1e234ac35c6f8

`--check`'s lines other than its 20 `path` lines (all listed by `git diff --name-status refs/heads/main...8386920a`), as printed:

> ok docs/working/briefs/2026-12-15-critic-report-names.md 8386920aad2a945a203dbcd098f1e234ac35c6f8 d72c28b09d19e98782719a4776813e63ace6c626
> rubric docs/working/briefs/2026-12-15-critic-report-names.md: clean docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md: 0 red and 27 amber rows, none open
> rubric docs/working/briefs/2026-12-15-critic-report-names.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md: 1, 1, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-critic-report-names.md 8386920aad2a945a203dbcd098f1e234ac35c6f8
> Review-fix loop ended at its 3-pass cap with a conditional pass: no red rows, and 27 amber rows (findings that must be fixed or acknowledged), each fixed or acknowledged with a revisit trigger. Rubric: docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md.
> The final full review ran at 258c310c. Fix commit 6cfd5a3d came after it and was not re-reviewed: wording, plus two test assertions, each checked by breaking the text it guards.
> For the cycle to file: most build loops still open name their rubric after the branch, not the brief. After this merges, each such loop's next pass reviews the whole branch and misses the old file's "short-circuit used" marker.
> Remedy for those loops: rename the rubric to code-review-rubric-<brief stem>.md on the next pass, until the briefs dated on or before the merge day close (research doc, For the dev cycle: docs/working/research-2026-12-15-critic-report-names.md).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaGZ3CHNB8FkaSscj5n

### Q-490 · merge-2026-12-15-guard-taint-check-fail-closed-86c2205298ef
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Merge the write guard's fail-closed fix at 86c22052? The final review pass's fixes (comments, message text, a moved import, in 333e29d8) were not reviewed again: the loop had used its three passes.

**If you say no:** nothing merges. `hooks/guard-trusted-writes.py` (the PreToolUse hook that refuses writes to protected files such as your hooks and settings) keeps reading its web-taint marker before deciding anything. When that read raises (an unsearchable taint directory, shown by the Edit-deny probe's security review), the hook exits 1 with no decision, and a hook that exits 1 blocks nothing. That breaks H2 (`docs/constraints.md`: a gate fails closed and loudly).

What it changes:
- The guard decides every protected-file write before it reads the taint marker, so a failing taint read can no longer let those writes through.
- Any error the hook does not catch now refuses the call, with a reason naming the guard's own line; a setup error and a bad input get different wording.
- Review found and fixed two more no-decision paths: deeply nested but valid JSON (a `RecursionError` the old `except Exception` swallowed) and stdin decoded with the locale's codec (one non-ASCII character under `PYTHONIOENCODING=ascii`). Stdin is now read as bytes and decoded as UTF-8.
- Comments the Edit-deny probes showed wrong are corrected, in the hook and in `guides/bare-host-hook-wiring.md`.
- Code outside `docs/` and `runs/`: 3 files, 319 lines added and 32 removed (the hook, its bats file, the guide). Each enforcement commit carries a `Live-verified:` trailer from the real `claude` 2.1.348 against a fake API, run from a temp dir with `HOME` inside it (`runs/guard-taint-check-2026-12-15/results/live-final.txt` records the guard's git blob).

Deferred, each with a revisit trigger in the rubric: a relative or empty `CC_WEB_TAINT_DIR` or an empty session id still reads as untainted (C3); an over-long integer, a non-UTF-8 byte or a byte-order mark still gets no decision, which Claude Code cannot send (C10, C18). Not established: whether Claude Code passes deeply nested `tool_input` to a hook at all. The new prompt for an unreadable taint state is not a gate in bypassPermissions mode, the same limit the tainted prompt had before.

The loop drafted a failure-pattern entry (FP-214, in its research doc's "Failure-pattern skip" line) for `docs/failure-patterns.md`, a file neither the loop nor the cycle may write. If you want it kept, append it when you merge; nothing waits on it.

Corrected 2026-12-21 (iteration 2026-12-22-0123 UTC): this entry used to say the gate's self-merge rules refuse `hooks/guard-trusted-writes.py`. They do not. You are asked because the brief chose review for a file that guards your settings, not because a rule forces it. No symlink or gitlink.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-fix-guard-taint-check-fail-closed.md`, 2 red and 13 amber rows, none open; fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges 86c22052; the guard changes at your next install | The release paste | A defect in 333e29d8's comment or ask text lands; the decisions it guards were reviewed |
| **[2] drop** | The brief closes and nothing merges | None now | The guard keeps failing open when its taint read raises |
| **[3] changes needed** | Your note goes back to the loop (dispatch 3 of 4), for example "review 333e29d8 first" | Another merge entry later | Another run spends quota |

- **Why it's yours:** an enforcement file, and a fix that only your review checks.
- **Read:** `docs/working/research-2026-12-15-guard-taint-check-fail-closed.md` and the rubric above, both on branch `fix/guard-taint-check-fail-closed`; `git show 333e29d8`.
- **Blocks:** roadmap In flight "Agent: make `guard-trusted-writes.py` fail closed when its taint check raises" and "correct the guard comments and the guide the Edit-deny probes contradict".
- **Interim:** nothing merges; the branch stays at its ready marker, 86c22052.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: 86c2205298ef99545a2cffe2b7aa61dd9e5943f2

`--check`'s lines other than its 20 `path` lines (all listed by `git diff --name-status refs/heads/main...86c22052`), as printed:

> ok docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md 86c2205298ef99545a2cffe2b7aa61dd9e5943f2 f65a3f5662ab2f96bb30e234210b63e14463366c
> rubric docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md: clean docs/reviews/code-review-rubric-2026-12-15-fix-guard-taint-check-fail-closed.md: 2 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-fix-guard-taint-check-fail-closed.md: 1, 1, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md 86c2205298ef99545a2cffe2b7aa61dd9e5943f2
> The write guard (hooks/guard-trusted-writes.py) no longer lets protected-file writes through when its web-taint check fails: it decides those writes before reading taint, and any error it does not catch now refuses the call with a reason naming the error.
> Review: three passes of /code-review (the multi-critic review skill), the last a full-branch pass with three fact-check runs; no open red or amber rows. The final pass's fixes (comments, message text, an import moved) were not re-reviewed, because the loop's three-pass cap was reached.
> Live check: the real claude 2.1.348 against a fake API, results in runs/guard-taint-check-2026-12-15/results/live-final.txt.
> A failure-pattern entry for docs/failure-patterns.md is drafted in docs/working/research-2026-12-15-guard-taint-check-fail-closed.md ("Failure-pattern skip" line) for the cycle to append; that file is outside this brief's Paths line.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaGZ3CHNB8FkaSscj5n

### Q-491 · merge-2026-12-15-firewall-residual-gradle-front-end-e3316992df50
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Merge the comment-only correction to the firewall's RESIDUAL note on the Gradle name `plugins-artifacts.gradle.org`, at e3316992?

**If you say no:** nothing merges. The DOMAIN FRONTING note in `devcontainer-config/init-firewall.sh` keeps saying the Gradle front ends "refused (403)", with no date, no list of the Hosts tried and no limit, although your 2026-12-15 host probe showed the name does pass one Host through: Gradle's own plugin portal.

What it changes: comments only, in the RESIDUAL paragraph (about lines 1251-1265). The 2026-09-23 sentence now names the Gradle hosts it covered; new sentences give the two host probes of `plugins-artifacts.gradle.org` (2026-11-07, Q-255: four Hosts each 403, no direct comparison; 2026-12-15, watch Q-393: three outside Hosts 403 through the name against 200 direct, and `plugins.gradle.org` served through it), and the limit ("refused for the outside Hosts tried; routing to Hosts not tried, as it routed plugins.gradle.org, is not ruled out"). The Maven Central, Google, lean and lakecache statements are unchanged. 1 code file, 15 lines added and 3 removed. `devcontainer-config/egress/android.txt` is unchanged.

The loop's review caught a misreading in the cycle's own records: watch Q-393's close line said "the name does not front". By that watch's own rule, `plugins.gradle.org` served through it means it does, to a host already on the Android profile, so it adds no reach. The cycle has added a correction line to Q-393 and filed roadmap Now work to say so in `guides/cc-isolated-usage.md` and the Android profile's comment. Archived Q-255's "can't be used to reach other sites" has the same overstatement; archived entries are not rewritten.

Live check: the commits that touch the enforcement file carry "Live-verified: no — comment-only…" in their message bodies, above the attribution lines, so `git interpret-trailers` does not list it as a trailer; the loop reports the live-verify gate's grep finds it and passed the comment-only diff.

Corrected 2026-12-21 (iteration 2026-12-22-0123 UTC): this entry used to say the gate's self-merge rules refuse `devcontainer-config/init-firewall.sh`. They do not. You are asked because the brief chose review for the firewall script, not because a rule forces it, and the change is comments only. No symlink or gitlink.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md`, 0 red and 10 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges e3316992; the comment changes at your next install | The release paste | A comment overstates or understates what the probes showed |
| **[2] drop** | The brief closes and nothing merges | None now | The comment stays undated and says Gradle's front end refused |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry later | Another run spends quota |

- **Why it's yours:** an enforcement file.
- **Read:** `git diff refs/heads/main...e3316992 -- devcontainer-config/init-firewall.sh`; `docs/working/research-2026-12-15-firewall-residual-gradle-front-end.md` on branch `docs/firewall-residual-gradle-front-end`; watch Q-393 in `docs/working/watching.md` (under `## Closed`, with its correction).
- **Blocks:** roadmap In flight "Agent: correct the records that still call the 2026-11-07 Android probe pending".
- **Interim:** nothing merges; the branch stays at its ready marker, e3316992.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: e3316992df50ec264215fc4f8b991793acd2bedf

`--check`'s lines other than its 11 `path` lines (all listed by `git diff --name-status refs/heads/main...e3316992`), as printed:

> ok docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md e3316992df50ec264215fc4f8b991793acd2bedf 811fb3560d8ec42fdc8bce1c59e24900cb127127
> rubric docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md: clean docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md: 0 red and 10 amber rows, none open
> rubric docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions; `--marker` cut 1 line at 300 bytes):

> ok docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md e3316992df50ec264215fc4f8b991793acd2bedf
> Comment-only fix to the firewall's RESIDUAL note (devcontainer-config/init-firewall.sh) on the Gradle name plugins-artifacts.gradle.org. Review: 3 passes, no red; every amber row fixed (rubric docs/reviews/code-review-rubric-2026-12-15-docs-firewall-residual-gradle-front-end.md).
>
> For the dev cycle (records this loop may not edit; details in the research doc's "For the dev cycle"):
> 1. Q-393 (the closed watch holding the 2026-12-15 host probe) says in its closure line "The name does not front", and the archived Q-255 (the 2026-11-07 probe) says it "can't be used to reach other sites". Both claim more than their own output: plugins.gradle.org was served through the name.
> 2. Q-393's own reading rule says a served Host means the name fronts and "the profile and guide must say so". guides/cc-isolated-usage.md lines 1128-1135 still list the name under "Refuses (403) or ignores Host". The cycle decides whether that applies when the only Host served is a Gradle name alr

### Q-493 · loop-spend-proposal-2026-12-16
**Needs:** you: judgment · **Opened:** 2026-12-21 · **Status:** OPEN

Should the dev cycle ask you before it starts each build loop, as the unmerged proposal of 2026-12-16 says?

**If you say no:** the cycle goes back to starting up to three loops at a time without asking, as `docs/dev-cycle.md` on main says today.

The branch `origin/proposal/dev-cycle-attention-for-tokens` (one commit, 6d147331, by a Claude session outside this container) was fetched into this checkout on 2026-12-16 and never merged. No cycle record mentions it. It opens with "Tokens are the constraint again, so the loop now asks before it spends". Not knowing of it, this session started five build loops on 2026-12-21. Four are research and one is a hook fix; the two whose use I have at hand spent about 187,000 and 327,000 tokens, not counting the review agents they started.

What the proposal changes: one loop at a time instead of three; a question to you for each new brief before its loop starts; loops run on the `opus` model; each loop's spend is logged; a brainstorm runs only when you ask. Its own message says that its tests were not run and that two cases are unchecked.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Adopt all of it** | A build loop finishes and tests the proposal; from then on no loop starts without your go | One merge entry and a release, then one short question per brief | More questions for you, in a file that already opened 26 merge entries in 12 days |
| **[2] One loop at a time, no question per brief** (recommended) | The cycle sets `Build-loop slots: 1` in `docs/dev-cycle.md` now; nothing else changes | None after this answer | Work lands about three times slower, and a loop you would have refused can still start |
| **[3] Keep three loops, no question** | Nothing changes | None | Quota goes on work you would have put off |

- **Why it's yours:** only you know how short your quota is, and whether you wrote or asked for the proposal.
- **Read:** the proposal, with `git show 6d147331`; `docs/roadmap.md`, the Idea "Brainstorm only when Next is short, and gate meta-work dispatch", which records from you on 2026-12-09 that the binding budget is "attention, and now tokens too".
- **Blocks:** every new build loop. First in line is roadmap Now "Agent: rerun the asks research on 2026-12-09 to 2026-12-20".
- **Interim:** no new loop starts. The two already running (the auto-approve narrowing and the mod-gap design) finish and are collected.
- **If the answer differs:** nothing to redo; the waiting briefs start when you say.
