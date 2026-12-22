Commit: f5788ccc

# Tech Debt Triage: `research/mod-gap-design` and its two build units

DOC = `docs/working/research-2026-12-22-mod-gap-design.md`. SKETCH = `runs/mod-gap-design-2026-12-22/tools/cc-mod-check.sh.txt`.

I found nothing that argues against pick [1] or option b. Five of the seven items are cheapest to settle in the briefs, before any code exists. Two are fine to carry or defer. I read code and stored outputs only. I ran no probes and started no processes.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | "Refused" is inferred from a missing file, with no positive evidence at launch | Low | +1 chance to go blind per Claude Code update | Low × High | Hours | Before unit 1 is written | Fix now |
| 2 | One-off cache-buster on the install line, with an undefined recovery path | Medium | +1 release of image staleness per Claude Code release | Med × Med | Hours | Before unit 1 is written | Fix now |
| 3 | Unit 2 leaves the boundary guide wrong | Medium | +0 (inert) after unit 2 lands | | Under an hour | Unit 2 | Fix now |
| 4 | Known-wrong short-id advice stays in an earlier research doc | Low | +0 (inert) | | Minutes | Before unit 1 is briefed | Fix now |
| 5 | The new gate script is not in GATE_CODE | Low | +0 (inert) | | One regex term, but owner-reviewed | Q-487 is already waiting on that file | Fix opportunistically |
| 6 | Mod-probe harness copied again | Low | +1 harness copy per re-probe loop | | Days | Next version re-probe | Defer and monitor |
| 7 | The control rests on a vendor plugin id, and a refusal runs the probe twice | Low | +0 (inert) between updates | | No fix available for the id | None | Carry intentionally |

---

## 1. "Refused" is inferred from a missing file

**Severity:** Medium
**Location:** SKETCH:32, SKETCH:41-42
**Confidence:** High on the mechanism and the available evidence. Medium on how often the vendor's log wording changes.
**Legibility-target:** for-author

**Evidence:**
```
n=0; for m in m1 m2; do [ -e "loaded-$m" ] && n=$((n + 1)); done
```
```
  refused0) echo "cc-mod-check: claude $v refused both planted mods" ;;
```

**Nature:** testing/observability debt in a design for shipped code.
**Cost of Deferral:** `+1 chance to go blind per Claude Code update`
**Failure Cost:** `Low × High`. It needs the write call and the control to break together, but then mods bypass the deny rules while the launch prints "refused".

The fact-check already established the defect. What I add is a fix the branch's own evidence supports. Claude Code logs a positive refusal. `results/managed-file*.txt` holds 16 such lines for each of the four main probe mods:
```
plugin.register: dir (user, dir@inline), judged by cc-plugin-sec-default: hooks module left out by cc-plugin-sec-default
```

### Carrying Cost: Low
Day to day it costs nothing. The risk is all in the tail.

### Fix Cost
- **Scope:** localized (the script and its tests)
- **Effort:** hours
- **Risk:** medium. It couples the check to debug wording, so a vendor rewording causes a false exit 3 that refuses launches.
- **Incremental?** Yes

Shape of the fix:
- Pass `--debug-file`.
- Exit 0 in launch mode only if each planted mod has a "left out" line and no marker file.
- Exit 1 on a marker file or an `admitted` line.
- Exit 3 if a mod has no `plugin.register` line.
- Do not key on `judged by cc-plugin-sec-default` alone. The inert spellings also produce `judged by cc-plugin-sec-default: admitted`.

### Urgency Triggers
- Unit 1 being written. After release, the change needs another owner release.

### Recommendation

**Recommendation:** Fix now

The false-refusal cost is real, but it is loud and matches H2 (fail closed and loudly). The current failure is silent. Put this in unit 1's brief, plus a stub case where `claude` finishes and logs nothing about the mods, expecting exit 3. Today the matching case, "finishes, no mod loaded", exits 0.

---

## 2. One-off cache-buster and an undefined recovery path

**Severity:** Medium
**Location:** DOC:216, DOC:242, DOC:169, DOC:223; `devcontainer-config/Dockerfile:411`; `devcontainer-config/devcontainer.json:29`
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
- **The install line must change in the same commit**, for example by appending `&& claude --version`. Docker otherwise reuses the cached install layer.
```
DOC:242, ending inside its sentence: `both run as `node`; the install line changed.`
```
RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}
```
```
      "CLAUDE_CODE_VERSION": "latest",
```

**Nature:** build/dependency debt.
**Cost of Deferral:** `+1 release of image staleness per Claude Code release`
**Failure Cost:** `Med × Med`. DOC:223 itself rates the refuse-recreate-update loop "moderately likely over a year". It blocks sessions but is not unsafe.

There are three linked problems:
- **It works once.** `&& claude --version` refreshes the layer the first time. The next refresh needs another arbitrary edit, and nothing says so at the line.
- **The test records history.** "The install line changed" can only be a grep for that suffix. It will keep passing when the image is stale, and will fail a later harmless tidy-up.
- **The recovery relies on that image.** `rebuild_hint` returns the owner to the cached version, which then updates itself back to the bad one. DOC:169 says the message should name "auto-update off" and "set a version" but never says where either is set. `devcontainer.json` passes the version explicitly, so editing the Dockerfile's `ARG` default would have no effect.

### Carrying Cost: Medium
The cached layer has already produced a stale image (2.1.316 against a running 2.1.354) and confused the Q-474 paste.

### Fix Cost
- **Scope:** localized (Dockerfile, one test, the unit 2 message, one guide paragraph)
- **Effort:** hours
- **Risk:** low. The worst case is one extra rebuild of the layers below the install line.
- **Incremental?** Yes

### Urgency Triggers
- The first launch refusal after an update, when the owner needs exact steps.
- Any later change that needs a newer Claude Code in the image.

### Recommendation

**Recommendation:** Fix now

- **Unit 1:** use a named refresh argument, such as `ARG CLAUDE_CODE_REFRESH=2026-12-22`, referenced in the install `RUN`, with a comment saying to change it to force a reinstall. Test that the `RUN` references it.
- **Unit 2:** have the message give the exact file and key for each way out, `CLAUDE_CODE_VERSION` in `devcontainer.json` being the version one, and the re-bless that follows.
- **Not checked:** whether a hand edit to the installed config survives the next `install.sh`. The unit 2 brief should ask.

---

## 3. Unit 2 leaves the boundary guide wrong

**Severity:** Medium
**Location:** DOC:246-249; `guides/cc-isolated-usage.md:91`; `guides/cc-isolated-usage.md:1032`; `devcontainer-config/cc-isolated.sh:740`
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
6. Run the **boundary self-probe** (seven checks; see below). A full pass writes the
```
```
Every launch refuses to `exec claude` unless all seven pass:
```
Unit 2's table lists only these two paths:
```
| `devcontainer-config/cc-isolated.sh` | one check in `probe_boundary`, about 8 lines, after the firewall one |
| `test/cc-isolated-functions.bats` | pass; mod loaded; cannot tell; script missing. The last three refuse and print the way forward |
```

**Nature:** documentation drift, created by the plan.
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Medium
Unit 1's guide row covers a failed build. The failure the owner is likelier to meet is a refused launch, and no unit documents it. The guide lists every check by name, so it becomes wrong the day unit 2 lands. The pass message at `cc-isolated.sh:740` also lists each check.

### Fix Cost
- **Scope:** localized (one guide, one message line)
- **Effort:** under an hour
- **Risk:** low. Neither waiting branch (Q-487, Q-490) changes this guide.
- **Incremental?** Yes

### Urgency Triggers
- Unit 2 landing.

### Recommendation

**Recommendation:** Fix now

Add `guides/cc-isolated-usage.md` to unit 2's paths: the count, a bullet for the check, and a troubleshooting row for a refusal. Also have the brief require a new arm in `smart_devcontainer_stub` (`test/cc-isolated-functions.bats:1353`). Its default arm is `*) exit 0 ;;`, so an unrecognised mod-check call would pass unnoticed. That arm sits mid-file, so DOC:258's "its cases should go at the end" does not cover the whole edit.

---

## 4. Known-wrong short-id advice stays in the earlier doc

**Severity:** Medium
**Location:** DOC:298; `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:187-188`; `scripts/lib/dev-cycle-read.sh:1096`
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
Both describe the flag correctly. Whoever builds unit 1 should follow this doc.
```
Line 188 of the earlier doc, opening words: `Use the short id: it gave the same results here as the long one`
```
  elif [[ "$lp" == docs/working/* ]] && ! ownfile "$lp" "$2" "$3"; then FLOOR_WHY=working
```

**Nature:** documentation debt.
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
A reader who reaches the earlier doc first finds a paste-ready file body that does nothing. The build check would catch the mistake, so the cost is a wasted loop, not an unsafe image.

### Fix Cost
- **Scope:** localized (a dated correction at the two bullets, `:187-188` and `:191`)
- **Effort:** minutes
- **Risk:** low
- **Incremental?** Yes

### Urgency Triggers
- Unit 1 being briefed.

### Recommendation

**Recommendation:** Fix now

DOC asks for the correction but does not say who can make it. The self-merge floor refuses a unit's edit to another unit's working doc, so neither build unit can. DOC should assign it to the dev cycle's own record step.

---

## 5. The new gate script is not in GATE_CODE

**Severity:** Low
**Location:** DOC:253; `scripts/lib/dev-cycle-read.sh:1063`; `docs/constraints.md:4`
**Confidence:** Medium. Whether H1's "gate" covers a launch check is the owner's or the dev cycle's reading.
**Legibility-target:** for-author

**Evidence:**
```
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'
```
`docs/constraints.md:4`, final clause: `and a new gate or reviewer path is added to GATE_CODE in `scripts/lib/dev-cycle-read.sh`.`

**Nature:** structural debt (an enforcement list out of step with a constraint).
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
DOC:253 is right that the floor refuses none of the planned paths. But the script is not listed, so a later self-merge could weaken it. The owner's review of each release diff is the remaining check.

### Fix Cost
- **Scope:** localized (one regex term, its test, and the header in `build-loop.sh` that repeats the list)
- **Effort:** under an hour of work, plus an owner merge
- **Risk:** low
- **Incremental?** Yes

### Urgency Triggers
- Other authors' branches starting to run (expected 2027Q1).

### Recommendation

**Recommendation:** Fix opportunistically

Do not put it in unit 1, because it would cost that unit its self-merge. The Q-487 branch already changes `scripts/lib/dev-cycle-read.sh` and waits on the owner, so a small follow-up after it lands fits well. DOC should state its reading of H1 either way.

---

## 6. Mod-probe harness copied again

**Severity:** Low
**Location:** `runs/mod-gap-design-2026-12-22/tools/managed-file-2.sh.txt:2-3`; `docs/roadmap.md:131`
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
# Second set of phases (the environment variable, --add-dir, --plugin-url). The part
# above the line that sets E is managed-file.sh's, unchanged.
```

**Nature:** duplication in evidence files.
**Cost of Deferral:** `+1 harness copy per re-probe loop`

### Carrying Cost: Low
I diffed the shared part of the two scripts (92 lines): identical. The mod-planting code now also exists in the 2.1.348 and 2.1.354 run folders and in SKETCH. Stored evidence should be frozen, so these copies are not a fault in themselves. The cost comes when someone has to choose which one to re-run.

### Fix Cost
- **Scope:** cross-cutting (one harness under `scripts/`, with expected outputs)
- **Effort:** days
- **Risk:** low
- **Incremental?** Yes

### Urgency Triggers
- Q-492 firing (the container moves past 2.1.354 with a relevant changelog entry).
- An update that stops enforcing on a load path the launch check does not plant.

### Recommendation

**Recommendation:** Defer and monitor

Leave the stored copies alone. The roadmap Idea "Make a version re-probe a script, not a loop" is the right home. Add a line there saying it should absorb `etcredir` and the five load paths. That also covers the three measured paths the launch check skips, without slowing every launch. Re-evaluate when Q-492 fires.

---

## 7. Vendor plugin id, and a refusal that probes twice

**Severity:** Low
**Location:** DOC:126, DOC:251; `devcontainer-config/cc-isolated.sh:997-1014`
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
DOC:126, last cell: `depends on an option whose spelling has already caught us twice`
```
  if ! probe_boundary "$ws"; then
    echo "Re-asserting firewall via baked init-firewall.sh, then re-probing …"
```

**Nature:** external-dependency coupling, plus reuse of a firewall-specific retry.
**Cost of Deferral:** `+0 — inert`

### Carrying Cost: Low
Every candidate that uses Claude Code's own enforcement shares the vendor coupling, and a behavioural check is the right hedge. The retry means a mod refusal first announces a firewall repair that cannot help. A hanging `claude` costs its timeouts twice.

### Fix Cost
- **Scope:** localized for the retry; none available for the id
- **Effort:** hours
- **Risk:** medium. Splitting the retry by failure type adds branches to a 1,040-line file S8 asks not to grow.
- **Incremental?** Yes

### Urgency Triggers
- DOC:267's revisit list already covers these.

### Recommendation

**Recommendation:** Carry intentionally

Reuse of `probe_boundary` is worth more than a tidier retry. Print the mod failure text clearly enough that the firewall line does not mislead. Revisit if a launch is refused and then passes on retry, the counter-evidence DOC:167 already names.

---

### Recommended Order

1. **Before unit 1 is briefed:** item 4 (dev cycle's record step), and DOC edits for items 1, 2 and 5.
2. **In unit 1:** items 1 and 2. They touch the same script, Dockerfile and tests, and still fit one small unit.
3. **In unit 2:** item 3 and the exact recovery steps from item 2.
4. **After Q-487 lands:** item 5.
5. **When Q-492 fires:** item 6. Item 7 needs no work.

## Coverage notes
**Legibility-target:** for-orchestrator-synthesis

- The sketched Dockerfile steps go after `ARG CC_CONFIG_HASH`, in the per-project tail. Both checks therefore re-run for each project on every re-bless. At a few seconds each I would carry that, and it means the build check is not skipped by the layer cache after a re-bless.
- The run folder is 184K of a 32M `runs/`, so its size is not a concern.
- Item 1 builds on the fact-check's launch-check finding, and item 5 answers escalation 3. Merge them instead of counting them twice.

## Goal-Alignment Note

- **Success criterion:** "a tech debt triage structured per the tech-debt-triage skill, returned in the final message."
- **Answered:** seven items, each with carrying cost, deferral rate, fix cost, triggers and a recommendation, plus a ranking and an order.
- **Out of scope:** whether the control resists a hostile session (constraint S1), and the feature-flag question about `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` (escalation 2, security-reviewer).
- **Escalate:**
  - To the author: choose whether the launch check should require the positive "left out" log line. I recommend yes, accepting an occasional false refusal when the wording changes.
  - To the dev cycle: decide whether H1's GATE_CODE rule covers `scripts/cc-mod-check.sh`, and make the item 4 correction, which the build units cannot make.
