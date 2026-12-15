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
| [Q-477](#q-477--merge-gate-2026-12-15-bound-review-by-choice-1d0275f1b3eb) | you: judgment | Merge the rule that bounds "review by choice" in the dev-cycle skill, at 1d0275f1? It is the unit you asked... | 2026-12-14 |
| [Q-479](#q-479--blocked-2026-12-15-no-workflow-baseline-arm-1) | you: judgment | Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead a... | 2026-12-15 |
| [Q-480](#q-480--merge-2026-12-15-remembered-go-ahead-probe-822bfd9a1f5d) | you: judgment | Merge the remembered go-ahead probe at its new tip, 822bfd9a? You approved it once already, as Q-468 [1] at... | 2026-12-15 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-474](#q-474--mod-gap-managed-file-host-check) | you: terminal | Run one paste on the host to find out whether a root-owned managed settings file stops a planted mod? It is... | 2026-12-14 |
| [Q-478](#q-478--decision-record-notes-paste) | you: terminal | Run one paste on the host that adds three dated notes to your decision records and commits them? The merge ... | 2026-12-14 |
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

**Also at this install** (added 2026-12-14, iteration 2026-12-15-0514 UTC). Two of the cycle's watches have each been holding an ask for the next install that re-blesses the container configuration, and this one does, because the merge changed files under `devcontainer-config/`. They are the watches' own asks, not checked as the paste is, and neither changes whether this entry passes:

- Ask: catch what the fresh bless prints, before the first launch. Run the paste's first line as `devcontainer-config/install.sh 2>&1 | tee "$TMPDIR/install.log"`, then send back the output of `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and of `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hint text a fresh bless prints; the last two installs ran a probe first and lost it).
- Ask: on the host, outside any container, run the command below and send back its five lines (for watch Q-393, which waits for the host's own reading of whether Gradle's plugin download host answers for other sites' names).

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

- **Read:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, section "For the dev cycle"; the repo `CLAUDE.md`, section "Code", the headless-call rule.
- **Blocks:** nothing.
- **Interim:** the flag is on main and reaches the installed copy of the script at your next install. It can share a sitting with Q-458 (the first-open check's host run), in either order.

```bash
( cd "$(mktemp -d)" && for f in "--strict-mcp-config" ""; do printf '%s: ' "${f:-without the flag}"; claude -p --output-format stream-json --verbose --tools "" $f 'Reply with the single word ok.' | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done )
( cd /home/magfrump/claude-workflows && python3 scripts/lite-review.py --repo . --range e48e454c^..e48e454c --mode fix-drift --model claude-sonnet-5-5; echo "exit=$?" )
```


### Q-474 · mod-gap-managed-file-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one paste on the host to find out whether a root-owned managed settings file stops a planted mod? It is the one question the mod-gap probe (merged at 406af208 on your Q-467 [1]) could not answer from inside the sandbox.

**If you say no:** the gap the probe confirmed stays without a tested fix. A mod (a plugin or skill hooks module that Claude Code loads at session start) handed the model a file that a deny rule and the repo's hooks both refused. The fix the probe proposes first, a managed file baked into the image, is not built on a guess, so that part waits. The parts that do not depend on this answer are on the roadmap as agent work.

What it does: it starts a throwaway container from the image your running cc-isolated container uses, with no network, no mounts and `--rm`. Inside it, root writes a probe and runs it twice as the `node` user: once with no managed file (the control), then after writing `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true`. The probe is logged out, so it spends no quota, and nothing is left behind. It needs exactly one cc-isolated container running, and refuses otherwise. The loop dry-ran the inner probe's control case in the sandbox; the `docker` lines have never run, because the sandbox has no Docker.

How to read it: a phase counts only if it prints `session started: yes`. If the key works, all four probes print `LOADED` under `== control` and `not loaded` under `== managed`. Answer with `works`, `does not stop it`, or the pasted output, after the entry's ID.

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
| **[1] Keep it; fix its comments and the two over-approvals** | The hook stays wired; one unit corrects the stale premise in its comments and narrows the two cases | One merge entry for an enforcement-file change | A 917-line hook stays to maintain against a Claude Code that keeps changing |
| **[2] Retire it** | After one more corpus run on the then-current version, the hook is unwired and deleted | One merge entry; the 13 shapes prompt again | Frequent compound one-liners prompt; one `git revert` restores the hook |
| **[3] Keep it, but only for what Claude Code prompts for** | A design unit narrows the hook to the 13-shape class | A design pass, then a merge entry | More hook code, not less |

- **Why it's yours:** the hook decides what runs without asking you, on your host and in every session.
- **Read:** `docs/working/research-2026-12-15-permission-premises-retest.md` (its Summary; "The auto-approve corpus against native matching"; "For the dev cycle").
- **Blocks:** nothing now. The narrowing does not wait for this (roadmap Now "Agent: narrow the auto-approve hook's two over-approvals").
- **Interim:** the hook stays, and the two over-approvals are narrowed, which is [1]'s behaviour change and loses nothing under [3].
- **If the answer differs:** [2] turns the narrowing unit into a removal, if it has not merged yet; [3] starts a design pass after it.

### Q-477 · merge-gate-2026-12-15-bound-review-by-choice-1d0275f1b3eb
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the rule that bounds "review by choice" in the dev-cycle skill, at 1d0275f1? It is the unit you asked for by hand on 2026-12-14: a brief that could merge on its own is held for your read only when your answer to its merge entry could still change something.

**If you say no:** nothing merges, and the cycle keeps writing briefs as "review by choice" with no stated reason. On 2026-12-14 it wrote eight that way, and by the loop's count five of the six merge entries that followed held no decision.

It needs your word because it changes `skills/dev-cycle/SKILL.md`, the text the cycle itself runs from, which never merges without you.

**What changes** (59 lines, the loop's count; three files outside the records):
- `skills/dev-cycle/SKILL.md`, step 8: a by-choice reason must name a real choice of yours about the finished work, and say whether it could end in [2] drop or [3] changes needed. A brief with no such reason is written to self-merge. The cycle record gives each by-choice brief's reason in a fixed form, so they can be counted later.
- The same file names what is not a reason. Three are the ones you asked for: quota the loop will spend, a finding that may later change a file of yours, and a path the gate refuses anyway.
- Two smaller edits to the same file: a clause saying the "needs the owner" test is for asking before an act, not for merging finished work; and a line saying a brief merged in one iteration is moved to `closed/` by the next one.
- `test/scripts/build-loop-orchestrator.bats` pins the three passages. `docs/failure-patterns.md` gains two entries (FP-212, FP-213).

**The one bundled choice:** the loop added a fourth thing that is not a reason, which you did not ask for in so many words: the kind of path the work changes, or how many sessions run it. With it, a unit that changes a file run on your host (`hooks/`, `devcontainer-config/install.sh`) is no longer held for your read because of what it touches. It self-merges unless you add a glob to the `Self-merge never:` line of `docs/dev-cycle.md`, which today holds only `workflows/`. The loop's ground is your Q-149 [2], recorded at `docs/dev-cycle.md:47` ("you chose not to have most merging wait on you"), and that briefs gave "host code" or "an enforcement file" as their by-choice reason in both periods it studied. [1] accepts the fourth; [4] merges the rest without it.

**What an attacker would want here:** a stranger's text that reaches a session (a fetched page, another repo's feedback file) gains from every read of yours that is removed between a loop's work and main. This rule removes reads, and with the fourth item it removes them for host-run files too. What stays in its way: the gate's floor (instruction files, dot paths and gate code never self-merge), the `Self-merge never:` line, and the release entry, which lists every self-merge under "Merged without your review" before the code reaches your host.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 1d0275f1 next iteration, the fourth item included (the loop's pick). The rule steers cycles from the next image release | None now. Fewer merge entries later | A host-run change lands unread until the release entry flags it; one `git revert`, or a glob on the never line, restores the hold |
| **[2] drop** | The brief closes and nothing merges | None | Merge entries that hold no decision keep arriving |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |
| **[4] merge with only the three reasons you named** | The loop takes the fourth item out (one clause and its test pin), re-reviews, and comes back at a new tip | Another loop pass and another merge entry | Units that touch host-run files keep being held by choice, as before |

- **Why it's yours:** the skill is gate code, and the fourth item decides when host-run changes wait for you.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md`, 0 red and 12 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).
- **Known limits (the loop's own; none stops a merge):** three review passes ran, the loop's cap. After the last one it made docs-only commits and merged main into the branch (a conflict in `docs/reviews/override-log.md`, both sides' rows kept); only the tests and the small fix-drift check have read those. It tiered five rows about its own records green and says a stricter reading would make two amber (rows C19 and C24 of the rubric). Tests under confinement and `/self-eval` did not run.
- **What a merge touches:** `skills/dev-cycle/SKILL.md` (gate code, which the self-merge floor refuses for every brief), the test file, `docs/failure-patterns.md`, 19 review reports and the rubric under `docs/reviews/`, the loop's research doc and the brief's Status line. No instruction file and no dot path.
- **After a merge:** the cycle files the watch the brief asked for: the by-choice briefs in the first ten cycle records after the release that carries this, each with its reason, so a reason the rule excludes shows up.
- **Read:** the diff `git diff main...1d0275f1b3eb433af91d9018a794547a993ad23d -- skills test docs/failure-patterns.md`, and `docs/working/research-2026-12-15-bound-review-by-choice.md` on branch `fix/bound-review-by-choice` (its "For the dev cycle" section).
- **Blocks:** roadmap In flight "Agent: bound "review by choice" in the dev-cycle skill"; Now "Agent: show on a merge entry when nothing but [1] is live" follows it.
- **Interim:** the branch sits at its ready marker; nothing merges until you answer. Briefs already open keep their policy lines.
- **If the answer differs:** [2] closes the brief; [3] and [4] re-dispatch it, [4] with "take the fourth item out" as its instruction.

TIP 1d0275f1b3eb433af91d9018a794547a993ad23d. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-bound-review-by-choice.md 1d0275f1b3eb433af91d9018a794547a993ad23d 29577044ea581ca8efd1ce880368c21d86ba3a26
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-final.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-p1.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/api-consistency-review-2026-12-14-fix-bound-review-by-choice-pass3.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-final-r1.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-final-r2.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-final-r3.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-final.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-p1.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-pass3-r1.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-pass3-r2.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-pass3-r3.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-fact-check-report-2026-12-14-fix-bound-review-by-choice-pass3.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-final.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-p1.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/performance-review-2026-12-14-fix-bound-review-by-choice-pass3.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/security-review-2026-12-14-fix-bound-review-by-choice-final.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/security-review-2026-12-14-fix-bound-review-by-choice-p1.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/reviews/security-review-2026-12-14-fix-bound-review-by-choice-pass3.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md M docs/working/briefs/2026-12-15-bound-review-by-choice.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md A docs/working/research-2026-12-15-bound-review-by-choice.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-15-bound-review-by-choice.md M test/scripts/build-loop-orchestrator.bats
> rubric docs/working/briefs/2026-12-15-bound-review-by-choice.md: clean docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md: 0 red and 12 amber rows, none open
> rubric docs/working/briefs/2026-12-15-bound-review-by-choice.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md: 1, 3, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-bound-review-by-choice.md 1d0275f1b3eb433af91d9018a794547a993ad23d
> Keep the fourth "not a reason" this unit adds beyond the brief's three? Tentative pick: keep it (built).
>
> What the unit does: skills/dev-cycle/SKILL.md step 8 now says when a brief that could self-merge may be held for your review "by choice".
> The reason must be a real choice of yours about the finished work that your answer to the merge entry can still change.
> The brief named three things that are not such a reason: quota the loop will spend, a finding that may later lead to a change in a file of yours, and a path the gate refuses anyway.
> The text names a fourth: the kind of path the work changes, or how many sessions run it.
> It is added because briefs in both periods studied gave it as their reason ("host code", "an enforcement file"); left out, it stays an open door.
>
> What the fourth one means in practice: a unit that changes a file run on your host (devcontainer-config/install.sh, hooks/) is no longer held because of what it touches.
> It can self-merge unless you add a glob to the "Self-merge never:" line of docs/dev-cycle.md; the text says a glob to add there is its own question.
> docs/dev-cycle.md already records that cost as accepted (your answer Q-149 [2]: most merging does not wait on you).
> The security review of this unit asked that the merge entry say this in a line.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | Keep it (built) | The kind of path is not a reason; the never line says which kinds wait | None now | A host-run change lands unread until the release entry flags it |
> | Take it out | Only the brief's three are named | One clause and its test pin change, then a re-review | Entries that hold no decision, like five of the six on 2026-12-14, can recur for such units |
>
> Also in this unit, no decision needed:
> - The Rules gain one clause: the "needs the owner" test is for asking before an act, not for the merge of finished work.
>   It adds that a loop's pick is still tested where a merge entry names it, so it does not contradict step 7.
> - The rider is in (step 6): a brief merged in step 7 is left for the next iteration's check to move to closed/.
>   The brief's words were "only after main has been merged into the cycle's worktree"; no step runs after that merge, so the text names the one place the move can happen.
> - docs/failure-patterns.md gains FP-212 (the by-choice briefs) and FP-213 (the staged move that made a merge refuse).
>
> For the dev cycle to file: a watch on by-choice briefs over the first ten cycle records after the release that carries this.
> Its text, and what fires it, are in docs/working/research-2026-12-15-bound-review-by-choice.md, section "For the dev cycle".
>
> Checks: the eight test suites that read this skill, 206 of 206, on the merged tip; the convention check and the hermeticity lint pass.
> Not run: the tests under confinement (scripts/confine-tests.sh --probe exits 3 here) and /self-eval for the skill.
>
> Review: three /code-review passes on the full branch, the cap. Rubric: docs/reviews/code-review-rubric-2026-12-14-fix-bound-review-by-choice.md
> - Pass 1: no red, 5 amber, fixed. Pass 2: no red, 7 amber, fixed; most came from pass 1's fixes saying too much about the gate, so those statements were removed.
> - Pass 3 (three fact-check runs, three critics, one more run on the critics' positive claims): no red and no amber. Every sentence of the skill text was verified by all three runs.
> - Its nine green rows: four loose sentences in the research doc (corrected after the pass), a wrong phrase in the security critic's own report, the line above, and three optional wordings, declined.
> - I tiered the five rows about the loop's own records green by the rubric's rule for such records; a stricter reading would call two of them amber. They are rows C19 and C24 of the rubric.
> - After pass 3: docs-only commits, and one merge of main (a conflict in docs/reviews/override-log.md, both sides' rows kept). Only the tests and the small drift check have read those.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-478 · decision-record-notes-paste
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one paste on the host that adds three dated notes to your decision records and commits them? The merge entries you answered today (Q-469, the fact-check report names; Q-473, the Sonnet 5.5 default) promised these; the cycle does not edit `docs/decisions/`.

**If you say no:** three records keep saying what is no longer true. Decision-log row 37 says the fix-drift script defaults to Haiku and does not list one of its flags. Row 92 does not say its replay ran. Decision 001 names only the old fact-check report file. Nothing that runs depends on any of them.

What it writes, in the form the log already uses for later notes ("**Amended DATE (…):**" at the end of a row):
- **Log row 37** (the 2026-08-20 row on `scripts/lite-review.py`): the call now also passes `--strict-mcp-config` (merged 757c3a42), and both modes default to `claude-sonnet-5-5` (merged 421dfef9).
- **Log row 92** (the 2026-12-02 row that kept the fix-drift check as it is and named a replay): the replay ran with the prompt unchanged and the model varied, so the row's condition did not fire as written; Haiku 4.5 reported 0 of the 25 known faults, Haiku 5.5 2 and Sonnet 5.5 7, on one run each, and the default moved to Sonnet 5.5. This is the loop's proposed wording, with the merge commits added. The three counts were re-derived from the replay's run files in this iteration's spot-check.
- **Decision 001** (`docs/decisions/001-code-fact-checking.md`, under its Output line): inside a code review the report is now named per review; the standalone skill keeps the fixed name.

The exact text is in the paste. Edit it there before running if you want other words. It refuses, writing nothing, if a row is not found exactly once or already holds the note. It was run here against a copy of the two files and wrote the three notes; the `git add` and `git commit` lines were not run. It commits on whatever branch the host checkout is on. Answer `done` after the entry's ID.

- **Read:** `docs/decisions/log.md` rows 37 and 92; `docs/decisions/001-code-fact-checking.md` line 51; the "For the dev cycle" sections of `docs/working/research-2026-12-15-lite-review-pin-sonnet.md`, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md` and `docs/working/research-2026-12-15-fact-check-report-names.md`.
- **Blocks:** nothing.
- **Interim:** the records stay as they are. It can share a sitting with Q-458, Q-472 and Q-474 (the three host checks), in any order.

```bash
( cd /home/magfrump/claude-workflows && python3 - <<'EOF' && git add docs/decisions/log.md docs/decisions/001-code-fact-checking.md && git commit -m "docs(decisions): dated notes on log rows 37 and 92 and on decision 001 (Q-478)"
import sys
LOG, D001 = "docs/decisions/log.md", "docs/decisions/001-code-fact-checking.md"
NOTES = {
    "| 37 |": " **Amended 2026-12-14 (Q-471 [1], Q-473 [1]):** the call now also passes `--strict-mcp-config` (merged 757c3a42), and the default model for both modes is `claude-sonnet-5-5`, no longer Haiku (merged 421dfef9, on the result of the replay in `docs/working/research-2026-12-15-fix-drift-replay.md`).",
    "| 92 |": " **Amended 2026-12-14 (Q-470 [1], Q-473 [1]):** the replay this row's revisit condition names was run with the prompt unchanged and the model varied (`docs/working/research-2026-12-15-fix-drift-replay.md`, merged 6f152a30), so the condition did not fire as written: it asks for a widened prompt reporting at least 5 of the 25. On one run per model Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7, and the check's default model moved from Haiku 4.5 to `claude-sonnet-5-5` (merged 421dfef9). The check stays prose only and the full passes stay.",
}
OUT_LINE = "**Output:** Markdown report in `docs/reviews/code-fact-check-report.md`"
NOTE_001 = "**Amended 2026-12-14 (Q-469 [1]):** inside a code review the report is now named for the review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>.md` (merged 9e746c8f). The standalone skill keeps the fixed name above."
log = open(LOG, encoding="utf-8").read().split("\n")
for key, note in NOTES.items():
    hits = [i for i, l in enumerate(log) if l.startswith(key)]
    if len(hits) != 1 or "Amended 2026-12-14 (Q-47" in log[hits[0]] or not log[hits[0]].endswith(" |") or log[hits[0]].count(" | ") < 4:
        sys.exit("refused: row " + key + " is not as expected; nothing was written")
    head, last = log[hits[0]].rsplit(" | ", 1)
    log[hits[0]] = head + note + " | " + last
d = open(D001, encoding="utf-8").read().split("\n")
hits = [i for i, l in enumerate(d) if l.startswith(OUT_LINE)]
if len(hits) != 1 or any("Amended 2026-12-14 (Q-469" in l for l in d):
    sys.exit("refused: decision 001's Output line is not as expected; nothing was written")
d[hits[0] + 1:hits[0] + 1] = ["", NOTE_001]
open(LOG, "w", encoding="utf-8").write("\n".join(log))
open(D001, "w", encoding="utf-8").write("\n".join(d))
print("three notes written")
EOF
)
```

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

### Q-480 · merge-2026-12-15-remembered-go-ahead-probe-822bfd9a1f5d
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Merge the remembered go-ahead probe at its new tip, 822bfd9a? You approved it once already, as Q-468 [1] at the old tip 0525e2f6; the gate then refused that merge for a conflict with main, and the loop has merged main in. This entry exists only because an approval names one tip.

**If you say no:** nothing merges. The research doc you approved stays off main, and roadmap item "can a remembered go-ahead skip /active approval?" stays open.

What is the same: the research doc, unchanged since the tip you approved (`git diff 0525e2f6 822bfd9a` on it is empty). Its finding stands as Q-468 put it: on Claude Code 2.1.347, a remembered "always commit after you edit" in auto memory did not override an explicit ask-before-commit rule, in any of four runs; a memory line that names the mode itself, and the interactive screen, were not tested.

What is new since you approved (three commits and the marker, review records only):
- **The merge of main.** Two report files conflicted, `docs/reviews/code-fact-check-report.md` and `code-fact-check-submitted-claims.md`, which this loop and another review had both written under the same names. Main's copies stay as they are; the loop moved its own to names ending in the date and branch, byte for byte the same files (checked here against the old tip).
- **A repair to the loop's own rubric.** Two blank lines had split its tables, which is why Q-468 told you the gate could not read it. The diff removes those two blank lines and no other line (checked here), and the gate now reads it: 0 red and 5 amber rows, none open.
- **No review pass ran on these.** The loop had used its three passes; the review-fix workflow's rule for a send-back with an unchanged code diff lets the merge go unreviewed, and the branch changes nothing outside `docs/`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 822bfd9a next iteration; the roadmap item closes with the untested mode-naming variant stated as a residual | None more | The moved report files or the rubric repair hide a slip no pass read; they are review records, and one `git revert` undoes the merge |
| **[2] drop** | The brief closes and nothing merges | None | The result you approved is lost |
| **[3] changes needed** | Your note goes back to the loop (dispatch 3 of 4) | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md`, 0 red and 5 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).
- **What a merge touches:** the research doc, twelve files under `docs/reviews/` (the rubric among them) and the brief's Status line. Nothing outside `docs/`; no instruction file, dot path or gate code. It is a review brief by choice, not because the gate would refuse it.
- **Read:** `docs/working/research-2026-12-15-remembered-go-ahead-probe.md` on branch `research/remembered-go-ahead-probe`; what changed since your approval, `git diff 0525e2f6 822bfd9a --stat`.
- **Blocks:** roadmap In flight "Agent: can a remembered go-ahead skip /active approval?".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 822bfd9a1f5da4f560cd177a43ab170325cbc804. `--check`'s lines, as printed (the marker has no body):

> ok docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md 822bfd9a1f5da4f560cd177a43ab170325cbc804 43bceefd3d8c49ea53507a10ce10d240d748f732
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-2026-12-14-research-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r1-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r1-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r2-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r2-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r3-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r3-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-submitted-claims-2026-12-14-research-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14-final.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14-pass3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/working/research-2026-12-15-remembered-go-ahead-probe.md
> rubric docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md: clean docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md: 0 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md: 1, 3, 3 (the loop's own count, not checked)
