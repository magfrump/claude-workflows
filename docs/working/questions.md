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
