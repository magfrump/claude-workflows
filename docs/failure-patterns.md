# Failure Pattern Library

> Append-only one-line log of root-caused bugs. Append from pr-prep when a fix
> commit ships; grep from research phase to surface relevant prior patterns.
> Read the schema below before writing a new entry or grep'ing for an existing one.

Last verified: 2026-09-17
Relevant paths: workflows/pr-prep.md (write-side: append FP-NNN on fix commits) · workflows/research-plan-implement.md (read-side: grep audit token in research phase)

## When to read this file

- **RPI research phase** greps this file by symptom keyword (e.g., `null`, `timezone`, `n+1`, `race`, `stale`) to surface prior bugs with the same observable signature. A match is a strong prior on the cause — the recorded fix shape is often the first thing to test.
- **Codebase onboarding** can skim this for institutional debugging memory: recurring failure modes, hot spots, and the fix shapes the project keeps reaching for.

## Schema

Each entry is a single markdown list item with this exact form:

    - **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<diagnosis-doc-or-commit>

Fields are whitespace-delimited. Use hyphens (not spaces) inside field values so that each `key:value` pair is a single grep-friendly token.

| Field | Example | Notes |
|---|---|---|
| `FP-NNN` | `FP-007` | Sequential, zero-padded to 3 digits. Look at the last entry to pick the next number. Stable forever — cite by ID. |
| `YYYY-MM-DD` | `2026-05-13` | Date the pattern was recorded. |
| `symptom:<keywords>` | `symptom:null-from-parseDate-tz-offset` | Hyphenated tokens drawn from the error message and observable behavior. Pick terms a future `grep` would actually try (root tokens like `null`, `timezone`, `n+1`, `race`, `stale`, plus a discriminator). |
| `cause:<category>` | `cause:incomplete-regex` | Reusable root-cause category. See "Cause vocabulary" — prefer reusing an existing category. |
| `fix:<category>` | `fix:extend-regex` | Reusable fix-shape category. See "Fix vocabulary". |
| `ref:<path-or-sha>` | `ref:docs/working/diagnosis-date-parsing.md` | Diagnosis log path or fix commit SHA — where the full reasoning lives. |

## Cause vocabulary (starter set)

Reuse an existing category when it fits. If none fit, add yours to this list in the same commit so the next diagnosis can reuse it.

- `incomplete-regex` — a pattern omits a valid input case (timezone offset, escape chars, unicode, multiline)
- `n+1-query` — one query per parent row instead of a single eager/batched fetch
- `cache-staleness` — cached value not invalidated when the source mutated
- `race-condition` — concurrent access to shared state without serialization
- `null-deref` — value was unexpectedly null/undefined at use site
- `off-by-one` — boundary condition (loop bound, slice index, range comparison)
- `stale-fixture` — test fixture or seed data drifted from current schema
- `wrong-default` — default value applied where an explicit value was expected
- `lost-error` — exception swallowed, return value not checked, error path unobserved
- `config-drift` — environment/feature-flag/config differs between expected and actual contexts

### Backfilled 2026-09-17 — the vocabulary this corpus actually uses

164 entries harvested from the 105 `fix(...)` commits on `main` since this file was
created (2026-05-18). Commits naming several distinct root causes got one entry each.

The categories below are **the** categories — reuse one rather than coining a new
token, because a `cause:` that appears once is a label, not an index. Specificity
belongs in `symptom:`, which is where the grep-able detail lives.

**Cause categories**, by how often this repo has produced them:

| count | `cause:` | what it means |
|---|---|---|
| 25 | `fail-open` | an error path, empty input or missing value was treated as success |
| 17 | `guard-misses-subject` | the check was real but keyed on something the subject did not carry |
| 16 | `vacuous-assertion` | the assertion could not fail — it passed without examining anything |
| 13 | `environment-divergence` | the code assumed a default the target environment does not have |
| 13 | `boundary-too-wide` | a security or isolation boundary admitted more than intended |
| 10 | `ordering` | a step ran before the state it depends on, or after the exit that skips it |
| 9 | `path-resolution` | a path resolved against the wrong base, or to something absent |
| 9 | `unverified-claim` | a number, enumeration or artifact was asserted without being checked |
| 8 | `overbroad-guard` | the check was correct but rejected legitimate input as well |
| 6 | `wrong-denominator` | the measurement selected its own denominator, or scored a degenerate case high |
| 5 | `stale-state` | state survived an operation meant to clear it, or was silently re-initialised |
| 4 | `artifact-lifecycle` | an artifact was destroyed, overwritten or orphaned by its own lifecycle |
| 4 | `exit-code-overloaded` | one exit status meant several different things to its caller |
| 4 | `parser-quote-unaware` | a hand-written scanner walked structure without tracking quotes |
| 4 | `resource-cap-wrong` | a limit bounded the wrong quantity, or was missing entirely |
| 4 | `instruction-drift` | duplicated instructions diverged, or one was read as permission for less |
| 4 | `delimiter-handling` | a delimiter collided, was discarded downstream, or carried two meanings |
| 3 | `encoding` | bytes were treated as characters, or a literal was read in the wrong base |
| 2 | `untrusted-interpolation` | untrusted text reached a shell or command string |
| 1 | `reflection-escape` | a denylist was bypassed by reaching the blocked object indirectly |
| 1 | `null-deref` | a value was unexpectedly null/undefined at its use site |
| 1 | `cache-staleness` | a skip-if-present cache served a previous run’s value |
| 1 | `identity-by-value` | two things were compared by content where provenance was meant |

**Fix shapes:**

| count | `fix:` | what it means |
|---|---|---|
| 25 | `fail-closed` | make the error, empty or unknown case stop the run |
| 18 | `rekey-the-guard` | key the check on the property that actually discriminates |
| 18 | `arm-the-assertion` | anchor, scope or re-idiom the check so weakening the subject fails it |
| 15 | `structural-parse` | parse the structure properly instead of pattern-matching it |
| 14 | `install-the-dependency` | supply the thing the code assumed was already there |
| 12 | `narrow-the-guard` | keep the check, shrink what it rejects |
| 10 | `degrade-gracefully` | fall through to a safe weaker state instead of aborting or escalating |
| 9 | `invalidate-state` | clear or exclude the state that outlived its meaning |
| 8 | `reorder` | move the step to where its precondition holds |
| 8 | `fix-the-path` | anchor or derive the path instead of assuming a base |
| 8 | `fix-the-denominator` | count the set you meant to count |
| 7 | `remove-the-path` | delete the capability rather than guarding it |
| 4 | `verify-the-artifact` | check the artifact against a hash or an enumeration before use |
| 3 | `adjust-the-cap` | bound the quantity that actually grows |
| 3 | `align-the-contract` | make the duplicated statements agree, or collapse them to one |
| 2 | `make-it-loud` | keep the behaviour, print what it did |

**What the distribution says.** Three categories — `fail-open`, `guard-misses-subject`
and `vacuous-assertion` — are 58 of 164 entries, more than a third, and they are the
same failure wearing three hats: *a check that reports success without having
established it*. That is worth knowing before writing the next guard. The single most
repeated concrete shape is a bare `! grep` or an unanchored pattern in a bats test
(`FP-060`, `FP-156`, `FP-168`), which this repo has now fixed at least three times in
three different files.

## Fix vocabulary (starter set)

- `extend-regex` — add missing branches/groups to the pattern
- `remove-eager-load` / `eager-load` — change query planner shape
- `invalidate-cache` — wire cache invalidation to the source mutation
- `serialize-access` — gate concurrent access (mutex, queue, single-writer)
- `null-guard` — handle the missing-value case at the use site
- `upstream-init` — fix where the null came from, not where it crashed
- `fix-boundary` — adjust loop/index/range condition
- `rebuild-fixture` — regenerate fixture to match current schema
- `propagate-error` — stop swallowing the error; surface it to the caller
- `align-config` — sync configuration across environments
- `hold-a-reference` — keep a strong reference to an object that only weak or circular ones reach

## How to grep

```bash
# By symptom keyword (anywhere in the symptom field):
grep -i 'symptom:[^ ]*null' docs/failure-patterns.md

# By cause category:
grep 'cause:n+1-query' docs/failure-patterns.md

# By fix shape:
grep 'fix:invalidate-cache' docs/failure-patterns.md

# By pattern ID:
grep -E '^- \*\*FP-007\*\*' docs/failure-patterns.md
```

When citing a matched pattern in a research doc, commit message, or hypothesis, use the form `FP-NNN`. When tagging a hypothesis as derived from a prior pattern, use the source-tag form `[from prior bug FP-NNN]`.

## Patterns

<!-- Append one line per root-caused bug. Newest at the bottom. Do not edit
     past entries except to fix typos in symptom keywords (which would hurt
     future grep recall). -->

- **FP-008** 2026-05-19 symptom:dangling-reference-test-failure-after-removal cause:artifact-lifecycle fix:remove-the-path ref:0386fa0
- **FP-009** 2026-06-23 symptom:sigpipe-exit-141-no-output-jq-sort-head cause:fail-open fix:structural-parse ref:a5a7058
- **FP-010** 2026-06-23 symptom:double-scan-grep-fallback-on-clean-no-match cause:exit-code-overloaded fix:rekey-the-guard ref:8ea4dab
- **FP-011** 2026-06-24 symptom:orphaned-worktree-after-partial-add cause:ordering fix:reorder ref:f177601
- **FP-012** 2026-06-24 symptom:stale-merge-head-poisons-next-merge cause:stale-state fix:degrade-gracefully ref:f177601
- **FP-013** 2026-06-24 symptom:exit-trap-reprocesses-disposed-worktree cause:stale-state fix:invalidate-state ref:f177601
- **FP-014** 2026-06-24 symptom:stale-git-worktrees-entry-breaks-next-add cause:fail-open fix:invalidate-state ref:f177601
- **FP-015** 2026-06-24 symptom:merge-abort-failure-swallowed-wedged-tree cause:fail-open fix:fail-closed ref:e72321b
- **FP-016** 2026-07-09 symptom:test-makes-live-llm-call-network-permission-prompt cause:environment-divergence fix:install-the-dependency ref:4d39475
- **FP-017** 2026-07-13 symptom:nxdomain-allowlist-domain-bricks-firewall-init cause:fail-open fix:degrade-gracefully ref:f3d9c20
- **FP-018** 2026-07-13 symptom:duplicate-ipset-add-aborts-after-flush-before-drop cause:fail-open fix:degrade-gracefully ref:3d0c51a
- **FP-019** 2026-07-13 symptom:poststart-skipped-on-running-container-firewall-unenforced cause:ordering fix:degrade-gracefully ref:3d0c51a
- **FP-020** 2026-07-13 symptom:relative-build-path-resolves-against-workspace-not-config cause:path-resolution fix:fix-the-path ref:e87e0b5
- **FP-021** 2026-07-13 symptom:agent-writable-file-baked-into-image cause:unverified-claim fix:arm-the-assertion ref:e87e0b5
- **FP-022** 2026-07-14 symptom:setlocale-warning-in-output-breaks-exact-assertions cause:environment-divergence fix:install-the-dependency ref:7dfd8d7
- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor cause:vacuous-assertion fix:arm-the-assertion ref:7dfd8d7
- **FP-024** 2026-07-14 symptom:lint-gate-green-having-scanned-zero-files cause:vacuous-assertion fix:arm-the-assertion ref:93f9ca3
- **FP-025** 2026-07-14 symptom:shell-param-expansion-hash-read-as-comment-blanks-line cause:parser-quote-unaware fix:structural-parse ref:695a31c
- **FP-026** 2026-07-14 symptom:brace-in-string-closes-function-body-early cause:parser-quote-unaware fix:structural-parse ref:695a31c
- **FP-027** 2026-07-14 symptom:paren-in-string-closes-command-substitution-early cause:parser-quote-unaware fix:structural-parse ref:7467997
- **FP-028** 2026-07-14 symptom:release-tarball-extracted-without-checksum cause:unverified-claim fix:verify-the-artifact ref:becf2ac
- **FP-029** 2026-07-14 symptom:dead-markdown-link-to-unmerged-branch-file cause:path-resolution fix:fix-the-path ref:9a749bd
- **FP-030** 2026-07-14 symptom:help-output-splices-shebang-and-internal-comments cause:overbroad-guard fix:narrow-the-guard ref:1460d29
- **FP-031** 2026-07-14 symptom:sdk-download-unverified-on-a-false-premise cause:unverified-claim fix:verify-the-artifact ref:a249cfe
- **FP-032** 2026-07-21 symptom:shell-injection-via-single-quote-in-interpolated-expr cause:untrusted-interpolation fix:structural-parse ref:8ef9d52
- **FP-033** 2026-07-21 symptom:substring-denylist-misses-pathlib-pickle-getattr cause:guard-misses-subject fix:structural-parse ref:8ef9d52
- **FP-034** 2026-07-21 symptom:fixed-tmp-path-symlink-toctou cause:path-resolution fix:fix-the-path ref:8ef9d52
- **FP-035** 2026-07-21 symptom:attribute-form-eval-slips-bare-name-block cause:guard-misses-subject fix:rekey-the-guard ref:62beca1
- **FP-036** 2026-07-21 symptom:open-with-variable-mode-treated-as-unknown-and-allowed cause:fail-open fix:fail-closed ref:62beca1
- **FP-037** 2026-07-21 symptom:nested-power-dos-passes-per-op-exponent-cap cause:guard-misses-subject fix:rekey-the-guard ref:62beca1
- **FP-038** 2026-07-21 symptom:legit-json-load-df-rename-rejected-by-name-only-match cause:guard-misses-subject fix:narrow-the-guard ref:62beca1
- **FP-039** 2026-07-21 symptom:missing-helper-swallowed-tempts-hallucinated-fallback cause:fail-open fix:fail-closed ref:62beca1
- **FP-040** 2026-07-21 symptom:ulimit-v-2gb-breaks-blas-virtual-arenas cause:resource-cap-wrong fix:adjust-the-cap ref:62beca1
- **FP-041** 2026-07-21 symptom:operator-attrgetter-reflection-rce cause:reflection-escape fix:remove-the-path ref:b7e4595
- **FP-042** 2026-07-21 symptom:allow-pickle-is-true-check-slips-integer-one cause:guard-misses-subject fix:fail-closed ref:b7e4595
- **FP-043** 2026-07-21 symptom:pathlib-rename-replace-hardlink-write-escape cause:boundary-too-wide fix:remove-the-path ref:b7e4595
- **FP-044** 2026-07-21 symptom:fallback-tier-ran-with-network-intact cause:boundary-too-wide fix:install-the-dependency ref:b7e4595
- **FP-045** 2026-07-21 symptom:setup-gate-checked-only-one-of-three-helpers cause:guard-misses-subject fix:install-the-dependency ref:b7e4595
- **FP-046** 2026-07-21 symptom:shell-state-not-persistent-across-bash-calls cause:environment-divergence fix:install-the-dependency ref:503ebc9
- **FP-047** 2026-07-21 symptom:poisoned-helper-persists-to-later-unsandboxed-run cause:artifact-lifecycle fix:invalidate-state ref:503ebc9
- **FP-048** 2026-07-21 symptom:positional-np-load-allow-pickle-rce cause:guard-misses-subject fix:rekey-the-guard ref:503ebc9
- **FP-049** 2026-07-21 symptom:tmpfs-mount-order-shadows-bind-hiding-script cause:ordering fix:reorder ref:0c02887
- **FP-050** 2026-07-21 symptom:unshare-tier-shares-host-mount-namespace-host-writes cause:boundary-too-wide fix:install-the-dependency ref:0c02887
- **FP-051** 2026-07-21 symptom:url-literal-check-rejects-urls-used-as-data cause:overbroad-guard fix:narrow-the-guard ref:0c02887
- **FP-052** 2026-07-21 symptom:confine-blocks-all-writes-crashing-matplotlib-font-cache cause:overbroad-guard fix:narrow-the-guard ref:0c02887
- **FP-053** 2026-07-21 symptom:inf-nan-accepted-as-verified-answer cause:resource-cap-wrong fix:adjust-the-cap ref:74d626e
- **FP-054** 2026-07-21 symptom:recursionerror-bare-traceback-on-long-flat-sum cause:resource-cap-wrong fix:adjust-the-cap ref:74d626e
- **FP-055** 2026-07-21 symptom:blanket-dunder-block-rejects-np-version-and-len cause:overbroad-guard fix:narrow-the-guard ref:74d626e
- **FP-056** 2026-07-21 symptom:sys-in-allowlist-reopens-rce-via-sys-modules-reflection cause:boundary-too-wide fix:remove-the-path ref:31e2d3a
- **FP-057** 2026-07-21 symptom:fallback-tier-blocks-writes-but-not-reads-disclosure cause:boundary-too-wide fix:fail-closed ref:08563f1
- **FP-058** 2026-07-21 symptom:bwrap-runtime-failure-drops-the-computation-silently cause:fail-open fix:degrade-gracefully ref:08563f1
- **FP-059** 2026-07-21 symptom:ast-evaluator-rejects-thousands-separators cause:resource-cap-wrong fix:structural-parse ref:08563f1
- **FP-060** 2026-07-21 symptom:bare-word-grep-system-satisfied-by-filesystem cause:vacuous-assertion fix:arm-the-assertion ref:08563f1
- **FP-061** 2026-07-22 symptom:hardcoded-home-paths-break-after-sandbox-move cause:path-resolution fix:fix-the-path ref:0a4e42d
- **FP-062** 2026-07-22 symptom:relative-env-override-resolves-worktree-base-against-wrong-dir cause:path-resolution fix:fix-the-path ref:45bea51
- **FP-063** 2026-07-22 symptom:preset-non-writable-tmpdir-aborts-first-mktemp cause:environment-divergence fix:rekey-the-guard ref:45bea51
- **FP-064** 2026-07-29 symptom:rubric-overwritten-each-run-destroys-prior-findings cause:artifact-lifecycle fix:invalidate-state ref:5aed5d6
- **FP-065** 2026-07-29 symptom:hardcoded-artifact-path-makes-suite-skip-not-fail cause:fail-open fix:arm-the-assertion ref:5aed5d6
- **FP-066** 2026-07-29 symptom:repo-skills-never-registered-in-any-container-session cause:environment-divergence fix:install-the-dependency ref:2112dcb
- **FP-067** 2026-07-29 symptom:builtin-name-collision-disguises-missing-skill cause:environment-divergence fix:verify-the-artifact ref:2112dcb
- **FP-068** 2026-07-30 symptom:gate-artifacts-generated-then-deleted-with-worktree cause:artifact-lifecycle fix:reorder ref:6b7b2eb
- **FP-069** 2026-07-30 symptom:unnonced-sentinel-spoofable-last-match-wins cause:boundary-too-wide fix:rekey-the-guard ref:6b7b2eb
- **FP-070** 2026-07-30 symptom:gate-failed-open-missing-sentinel-recorded-skip cause:fail-open fix:fail-closed ref:6b7b2eb
- **FP-071** 2026-07-30 symptom:ledger-write-has-no-owner-at-the-moment-it-is-possible cause:ordering fix:reorder ref:00d3401
- **FP-072** 2026-07-30 symptom:hook-wired-everywhere-scanned-nothing-missing-scanner-path cause:path-resolution fix:fix-the-path ref:03668e4
- **FP-073** 2026-07-30 symptom:guard-defers-to-deny-rules-that-were-never-wired cause:instruction-drift fix:install-the-dependency ref:03668e4
- **FP-074** 2026-07-30 symptom:null-content-parsed-as-clean-findings-none cause:null-deref fix:rekey-the-guard ref:d9b3464
- **FP-075** 2026-07-30 symptom:headless-session-denied-write-every-persist-instruction-inert cause:environment-divergence fix:install-the-dependency ref:96166d5
- **FP-076** 2026-07-30 symptom:headless-read-confined-to-cwd-critic-briefs-blocked cause:environment-divergence fix:install-the-dependency ref:96166d5
- **FP-077** 2026-07-30 symptom:jaccard-exceeds-one-from-many-to-one-matching cause:wrong-denominator fix:fix-the-denominator ref:7bfd5a6
- **FP-078** 2026-07-30 symptom:empty-vs-empty-scores-perfect-agreement-hiding-abstention cause:wrong-denominator fix:fix-the-denominator ref:7bfd5a6
- **FP-079** 2026-07-30 symptom:unguarded-grep-pipeline-aborts-harvest-after-merges cause:fail-open fix:fail-closed ref:365585e
- **FP-080** 2026-07-30 symptom:heredoc-delimiter-collision-executes-following-lines cause:delimiter-handling fix:structural-parse ref:b840f3b
- **FP-081** 2026-07-30 symptom:connectionless-udp-egress-unblocked-by-socket-patch cause:guard-misses-subject fix:rekey-the-guard ref:b840f3b
- **FP-082** 2026-07-30 symptom:literal-adjacency-grep-broken-by-inserted-argument cause:vacuous-assertion fix:arm-the-assertion ref:9c80aae
- **FP-083** 2026-07-30 symptom:stale-replicate-matched-by-bare-glob cause:vacuous-assertion fix:arm-the-assertion ref:7fdf28a
- **FP-084** 2026-07-30 symptom:soundness-trigger-fires-on-convention-contradictions cause:overbroad-guard fix:rekey-the-guard ref:b42b7b6
- **FP-085** 2026-07-31 symptom:k3-uniformity-clause-read-as-license-for-lean-briefs cause:instruction-drift fix:align-the-contract ref:8f49ed6
- **FP-086** 2026-07-31 symptom:binary-file-crashes-stage-1-unicodedecodeerror cause:encoding fix:structural-parse ref:8de9917
- **FP-087** 2026-07-31 symptom:cost-guard-failed-open-on-unpriced-model cause:guard-misses-subject fix:fail-closed ref:8de9917
- **FP-088** 2026-07-31 symptom:unanimity-overstated-across-families-and-replicates cause:unverified-claim fix:fix-the-denominator ref:bcccdc2
- **FP-089** 2026-07-31 symptom:count-claims-drift-across-four-citing-documents cause:unverified-claim fix:arm-the-assertion ref:0d205f3
- **FP-090** 2026-08-06 symptom:repo-without-main-crashes-each-arm-with-git-traceback cause:guard-misses-subject fix:fail-closed ref:162d74f
- **FP-091** 2026-08-06 symptom:stale-pricing-note-inverts-cheap-arm-premise cause:unverified-claim fix:fail-closed ref:440df8a
- **FP-092** 2026-08-06 symptom:public-endpoint-accepts-any-auth-header-invalid-key-passes-guard cause:guard-misses-subject fix:fail-closed ref:48a1fd1
- **FP-093** 2026-08-07 symptom:three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift fix:align-the-contract ref:49de1ec
- **FP-094** 2026-08-14 symptom:auth-guard-fails-on-acp-mode-with-zero-stored-credentials cause:guard-misses-subject fix:degrade-gracefully ref:81b7cb0
- **FP-095** 2026-08-14 symptom:review-tool-exits-nonzero-on-findings-read-as-failure cause:exit-code-overloaded fix:rekey-the-guard ref:5c28be0
- **FP-096** 2026-08-14 symptom:bad-credential-exits-zero-banking-empty-results-as-complete cause:fail-open fix:fail-closed ref:df46486
- **FP-097** 2026-08-14 symptom:bare-headless-mode-ignores-oauth-token cause:environment-divergence fix:install-the-dependency ref:765fa6b
- **FP-098** 2026-08-14 symptom:named-volume-root-owned-container-uid-1000-eacces cause:environment-divergence fix:install-the-dependency ref:8695284
- **FP-099** 2026-08-14 symptom:free-tier-consumed-makes-billed-cost-zero-and-untrackable cause:wrong-denominator fix:fix-the-denominator ref:2900ce1
- **FP-100** 2026-08-18 symptom:preflight-tests-log-in-but-not-logged-in cause:guard-misses-subject fix:rekey-the-guard ref:ed68ced
- **FP-101** 2026-08-18 symptom:nul-delimiter-thrown-away-by-tr-cut-path-traversal cause:delimiter-handling fix:structural-parse ref:a04ef57
- **FP-102** 2026-08-18 symptom:resume-predicate-banks-errored-cell-or-repays-successful-one cause:guard-misses-subject fix:rekey-the-guard ref:a04ef57
- **FP-103** 2026-08-18 symptom:containment-failure-echoed-then-cell-banked-as-complete cause:fail-open fix:fail-closed ref:a04ef57
- **FP-104** 2026-08-18 symptom:unanchored-endpoint-glob-accepts-lookalike-host cause:vacuous-assertion fix:arm-the-assertion ref:a04ef57
- **FP-105** 2026-08-18 symptom:unquoted-interpolation-reaches-a-chmod-0755-file cause:untrusted-interpolation fix:structural-parse ref:a04ef57
- **FP-106** 2026-08-18 symptom:verify-passes-trivially-for-slug-absent-from-manifest cause:vacuous-assertion fix:arm-the-assertion ref:a04ef57
- **FP-107** 2026-08-18 symptom:grep-c-prints-zero-and-exits-one-yielding-doubled-token cause:exit-code-overloaded fix:fail-closed ref:59733d8
- **FP-108** 2026-08-18 symptom:provenance-record-sums-results-not-the-attempt-ledger cause:wrong-denominator fix:fix-the-denominator ref:59733d8
- **FP-109** 2026-08-18 symptom:git-checkout-restores-from-index-so-commits-survive-reset cause:stale-state fix:invalidate-state ref:cf6e7c9
- **FP-110** 2026-08-18 symptom:failed-cells-remove-themselves-from-the-denominator cause:wrong-denominator fix:fix-the-denominator ref:cf6e7c9
- **FP-111** 2026-08-18 symptom:provenance-write-after-loop-skipped-by-in-loop-exit cause:ordering fix:reorder ref:cf6e7c9
- **FP-112** 2026-08-18 symptom:completion-predicate-rejects-genuine-review-of-auth-code cause:vacuous-assertion fix:rekey-the-guard ref:cf6e7c9
- **FP-113** 2026-08-18 symptom:every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard fix:degrade-gracefully ref:e159618
- **FP-114** 2026-08-18 symptom:attrition-denominator-is-the-set-that-produced-output cause:wrong-denominator fix:fix-the-denominator ref:e159618
- **FP-115** 2026-08-18 symptom:git-clean-qfdx-silently-skips-nested-repositories cause:environment-divergence fix:install-the-dependency ref:e159618
- **FP-116** 2026-08-19 symptom:host-git-runs-against-a-container-written-directory cause:boundary-too-wide fix:remove-the-path ref:1d8ea67
- **FP-117** 2026-08-19 symptom:three-state-exit-collapsed-unchecked-published-as-detected cause:exit-code-overloaded fix:fail-closed ref:1d8ea67
- **FP-118** 2026-08-19 symptom:exit-5-dead-code-pipeline-status-kills-shell-under-errexit cause:fail-open fix:fail-closed ref:4624c5d
- **FP-119** 2026-08-19 symptom:dropping-internal-flag-left-the-whole-suite-green cause:vacuous-assertion fix:arm-the-assertion ref:4624c5d
- **FP-120** 2026-08-19 symptom:empty-observation-judged-ok-dead-proxy-passes-preflight cause:fail-open fix:fail-closed ref:f91c4c3
- **FP-121** 2026-08-19 symptom:internal-false-passes-the-internal-glob cause:vacuous-assertion fix:arm-the-assertion ref:f91c4c3
- **FP-122** 2026-08-19 symptom:curl-w-prints-status-on-failure-too-yielding-000000 cause:delimiter-handling fix:fail-closed ref:28e5954
- **FP-123** 2026-08-20 symptom:dependabot-race-makes-refs-pull-1-head-the-wrong-diff cause:path-resolution fix:fix-the-path ref:9da4f61
- **FP-124** 2026-08-20 symptom:background-wait-ceiling-truncates-cell-while-result-says-success cause:environment-divergence fix:install-the-dependency ref:9ae6694
- **FP-125** 2026-08-20 symptom:skip-if-present-judge-state-reports-previous-review-score cause:cache-staleness fix:invalidate-state ref:a72e82c
- **FP-126** 2026-08-21 symptom:tests-silently-counting-zero-findings-still-passing cause:instruction-drift fix:align-the-contract ref:848c5d8
- **FP-127** 2026-08-21 symptom:lint-gate-fails-on-vendored-and-archived-third-party-code cause:overbroad-guard fix:narrow-the-guard ref:848c5d8
- **FP-128** 2026-08-29 symptom:blanket-dport-22-accept-is-an-unconditional-tunnel cause:boundary-too-wide fix:remove-the-path ref:c44c33a
- **FP-129** 2026-08-29 symptom:fail-open-else-unreachable-grep-exit-1-under-pipefail cause:fail-open fix:fail-closed ref:6edaa21
- **FP-130** 2026-08-29 symptom:fail-open-branch-re-grants-the-channel-it-removes cause:fail-open fix:narrow-the-guard ref:6edaa21
- **FP-131** 2026-08-29 symptom:ipv4-regex-validates-shape-not-range-999-999-999-999-passes cause:guard-misses-subject fix:rekey-the-guard ref:6edaa21
- **FP-132** 2026-08-29 symptom:fallback-inert-in-every-reachable-case cause:fail-open fix:fail-closed ref:5ec95c5
- **FP-133** 2026-08-29 symptom:bootstrap-window-empty-chains-and-accept-policy-unbounded cause:ordering fix:reorder ref:5ec95c5
- **FP-134** 2026-08-29 symptom:exit-trap-status-guard-no-ops-when-shell-is-signalled cause:ordering fix:rekey-the-guard ref:5ec95c5
- **FP-135** 2026-08-29 symptom:trap-made-transient-failure-permanently-unrecoverable cause:fail-open fix:degrade-gracefully ref:5ec95c5
- **FP-136** 2026-08-29 symptom:hand-written-artifact-overwrites-schema-conforming-one cause:fail-open fix:invalidate-state ref:891a864
- **FP-137** 2026-08-29 symptom:branch-reported-green-suites-run-did-not-include-the-gate cause:vacuous-assertion fix:arm-the-assertion ref:891a864
- **FP-138** 2026-08-29 symptom:rename-makes-filename-contradict-contents cause:unverified-claim fix:invalidate-state ref:4dd5c85
- **FP-139** 2026-09-03 symptom:base-egress-carried-telemetry-hosts-nobody-opted-into cause:boundary-too-wide fix:narrow-the-guard ref:b04090c
- **FP-140** 2026-09-03 symptom:egress-allowlist-not-port-scoped-bridge-24-too-wide cause:boundary-too-wide fix:narrow-the-guard ref:f1443c5
- **FP-141** 2026-09-03 symptom:daemons-inherit-firewall-lock-fd-blocking-every-later-run cause:ordering fix:reorder ref:2839e59
- **FP-142** 2026-09-03 symptom:share-dir-chowned-to-node-agent-can-replace-egress-profile cause:boundary-too-wide fix:narrow-the-guard ref:6eaa9a0
- **FP-143** 2026-09-03 symptom:single-label-entry-becomes-a-tld-forwarding-zone cause:boundary-too-wide fix:rekey-the-guard ref:6eaa9a0
- **FP-144** 2026-09-03 symptom:iptables-c-assertion-string-form-does-not-split-under-ifs cause:parser-quote-unaware fix:structural-parse ref:563448a
- **FP-145** 2026-09-03 symptom:enforcement-walk-dies-on-empty-projects-dir-fresh-install cause:fail-open fix:degrade-gracefully ref:294a6c2
- **FP-146** 2026-09-03 symptom:symlink-hashed-by-target-only-rewritten-content-invisible cause:unverified-claim fix:verify-the-artifact ref:98734ba
- **FP-147** 2026-09-03 symptom:exit-status-read-through-process-substitution-is-lost cause:fail-open fix:fail-closed ref:98734ba
- **FP-148** 2026-09-03 symptom:timed-out-lock-waiter-forces-drop-over-holders-boundary cause:boundary-too-wide fix:degrade-gracefully ref:294a6c2
- **FP-149** 2026-09-09 symptom:o-lo-never-matches-dnat-steered-packet-no-dns-no-https cause:ordering fix:narrow-the-guard ref:f906b50
- **FP-150** 2026-09-09 symptom:probe-ran-with-the-table-it-was-restructuring-flushed cause:ordering fix:reorder ref:f906b50
- **FP-151** 2026-09-12 symptom:path-keyed-guard-silently-disarmed-by-a-file-move cause:guard-misses-subject fix:rekey-the-guard ref:a9f49bf
- **FP-152** 2026-09-12 symptom:sed-range-runs-past-file-into-concatenated-siblings-heading cause:vacuous-assertion fix:arm-the-assertion ref:a9f49bf
- **FP-153** 2026-09-12 symptom:counts-written-from-recollection-not-command-output cause:unverified-claim fix:fix-the-denominator ref:a9f49bf
- **FP-154** 2026-09-12 symptom:missing-entry-point-file-continues-and-still-prints-a-pass cause:fail-open fix:fail-closed ref:3255f9b
- **FP-155** 2026-09-12 symptom:four-document-link-cycle-between-stub-and-spec cause:path-resolution fix:fix-the-path ref:3255f9b
- **FP-156** 2026-09-12 symptom:bare-substring-assertion-stays-green-across-the-move-it-covers cause:vacuous-assertion fix:arm-the-assertion ref:3255f9b
- **FP-157** 2026-09-12 symptom:pinned-value-bypasses-the-fail-closed-cost-guard cause:guard-misses-subject fix:fail-closed ref:cb5351d
- **FP-158** 2026-09-12 symptom:missing-payload-source-warns-and-continues-silent-and-total cause:fail-open fix:fail-closed ref:cb8bcb2
- **FP-159** 2026-09-12 symptom:read-at-eof-under-errexit-kills-script-before-abort-message cause:fail-open fix:fail-closed ref:8980861
- **FP-160** 2026-09-12 symptom:enumeration-named-a-non-consumer-and-omitted-a-real-one cause:vacuous-assertion fix:arm-the-assertion ref:b99e23f
- **FP-161** 2026-09-12 symptom:wiring-merge-by-deep-equality-leaves-stale-group-beside-new cause:identity-by-value fix:rekey-the-guard ref:95f5a86
- **FP-162** 2026-09-12 symptom:marker-dir-0700-root-probe-can-never-observe-a-pass cause:overbroad-guard fix:narrow-the-guard ref:6c35e39
- **FP-163** 2026-09-12 symptom:all-tests-relocate-the-subject-so-real-default-is-untested cause:vacuous-assertion fix:arm-the-assertion ref:6c35e39
- **FP-164** 2026-09-15 symptom:profile-grant-overwritten-silently-dropping-a-profile cause:stale-state fix:make-it-loud ref:c1e5abd
- **FP-165** 2026-09-15 symptom:printed-rebuild-command-loses-localenv-vars-bakes-empty-profile cause:environment-divergence fix:make-it-loud ref:c1e5abd
- **FP-166** 2026-09-17 symptom:archive-sweep-removes-cross-run-memory-that-reinits-empty cause:stale-state fix:invalidate-state ref:84350f0
- **FP-167** 2026-09-17 symptom:tracked-symlink-to-absolute-host-path-is-dangling cause:path-resolution fix:remove-the-path ref:d317721
- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion cause:vacuous-assertion fix:arm-the-assertion ref:da4811b
- **FP-169** 2026-09-17 symptom:prose-appended-to-a-parsed-date-field-makes-it-unparseable cause:delimiter-handling fix:structural-parse ref:9896a5e
- **FP-170** 2026-09-17 symptom:truncation-splits-multibyte-char-grep-reports-file-as-binary cause:encoding fix:structural-parse ref:e96912d
- **FP-171** 2026-09-17 symptom:zero-padded-id-read-as-octal-hands-out-a-used-id cause:encoding fix:structural-parse ref:e96912d
- **FP-172** 2026-09-24 symptom:failed-generation-leaves-empty-report-and-absence-only-checks-pass-every-negative-control cause:vacuous-assertion fix:fail-closed-on-empty-input ref:a2972bf
- **FP-173** 2026-10-14 symptom:output-file-env-var-inherited-by-nested-runner-overwrites-caller-count cause:boundary-too-wide fix:remove-the-path ref:70aa3a78
- **FP-174** 2026-10-14 symptom:find-over-shared-ancestor-dir-exits-nonzero-when-another-process-deletes-an-entry-mid-listing-gate-flakes-under-parallel-load cause:overbroad-guard fix:narrow-the-guard ref:d2dc88c9
- **FP-175** 2026-10-29 symptom:false-missing-field-flake-under-load-echo-pipe-grep-q-sigpipe-141-under-pipefail cause:exit-code-overloaded fix:remove-the-path ref:docs/working/research-2026-10-29-skill-frontmatter-flake.md
- **FP-176** 2026-10-30 symptom:brainstorm-seed-trigger-counts-the-brainstorms-own-seed-shaped-ideas-and-now-trigger-refires-on-unchanged-now cause:wrong-denominator fix:fix-the-denominator ref:015bd762
- **FP-177** 2026-11-10 symptom:identity-check-reads-git-config-only-and-reports-none-for-an-identity-held-in-the-environment-so-every-run-works-around-the-stop cause:environment-divergence fix:rekey-the-guard ref:docs/working/research-2026-11-10-dev-cycle-skill-held-fixes.md
- **FP-178** 2026-11-10 symptom:release-paste-pins-a-commit-the-cycles-own-land-moves-main-past-so-it-refuses-every-run-from-mains-tip-and-the-release-runs-without-it cause:overbroad-guard fix:narrow-the-guard ref:docs/working/research-2026-11-10-dev-cycle-skill-held-fixes.md
- **FP-179** 2026-11-10 symptom:one-line-host-paste-broken-into-lines-prints-its-refusal-then-runs-the-installer-three-shapes-in-a-row cause:fail-open fix:fail-closed ref:docs/working/research-2026-11-10-dev-cycle-skill-held-fixes.md
- **FP-180** 2026-11-10 symptom:test-that-types-into-an-interactive-bash-overwrote-the-callers-history-file-fixture-redirected-home-but-histfile-was-exported cause:environment-divergence fix:invalidate-state ref:docs/working/research-2026-11-10-dev-cycle-skill-held-fixes.md
- **FP-181** 2026-11-13 symptom:exec-dollar-at-in-an-sh-c-body-where-sh-is-bash-reads-a-dash-leading-first-word-as-an-exec-option-so-dash-a-name-cmd-runs-a-different-program-and-reports-success cause:environment-divergence fix:align-config ref:b0ebed19+docs/reviews/security-review-final-2026-11-10-confine-tests-bats.md(finding-2)
- **FP-182** 2026-11-13 symptom:cleanup-exits-2-silently-on-a-run-dir-with-no-record-file-optional-read-under-pipefail-and-set-e-ends-the-script cause:exit-code-overloaded fix:degrade-gracefully ref:docs/working/research-2026-11-13-cc-verify-clean-and-relative-repo.md
- **FP-183** 2026-11-13 symptom:while-read-loop-drops-an-unterminated-last-line-so-a-source-check-never-sees-it cause:guard-misses-subject fix:arm-the-assertion ref:docs/working/research-2026-11-13-cc-verify-clean-and-relative-repo.md
- **FP-184** 2026-11-18 symptom:no-questions-file-branch-read-as-nothing-open-though-watching-md-held-an-open-watch-so-a-held-roadmap-item-printed-unheld cause:fail-open fix:fail-closed ref:docs/working/research-2026-11-18-section5-followups.md
- **FP-185** 2026-11-19 symptom:web-taint-guard-asks-on-every-edit-in-a-worktree-under-dot-claude-because-a-blanket-path-segment-rule-caught-whole-checkouts cause:overbroad-guard fix:narrow-the-guard ref:docs/working/research-2026-11-19-guard-worktree-taint.md
- **FP-186** 2026-11-20 symptom:negative-eval-fixture-red-on-fresh-skill-runs-read-as-skill-drift-but-the-planted-clean-fixture-had-real-defects-the-model-correctly-found cause:unverified-claim fix:verify-the-artifact ref:docs/working/research-2026-11-20-skill-verdict-drift.md
- **FP-187** 2026-11-20 symptom:eval-fixture-expected-runway-in-days-fails-on-later-runs-model-counts-from-its-environment-date-not-the-write-up-date cause:environment-divergence fix:rebuild-fixture ref:docs/working/research-2026-11-20-report-findings-f8-f12.md
- **FP-188** 2026-11-20 symptom:hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding-so-utf-16-cut-subjects-and-a-stale-rubric-line-vanished-silently cause:environment-divergence fix:align-config ref:docs/working/research-2026-11-20-out-of-loop-landings.md
- **FP-189** 2026-11-20 symptom:ingest-overwrote-an-empty-stored-feedback-copy-under-another-project-because-an-empty-list-is-a-prefix-of-any-list-and-reseeded-a-renamed-project-keyed-on-its-name cause:vacuous-assertion fix:arm-the-assertion ref:docs/working/research-2026-11-20-ingest-project-rename.md
- **FP-190** 2026-11-24 symptom:helper-called-inside-command-substitution-swallowed-its-awk-failure-errexit-not-inherited-so-a-comment-claiming-the-read-stops-was-false-and-the-value-went-silently-empty cause:fail-open fix:arm-the-assertion ref:docs/working/research-2026-11-24-board-html.md
- **FP-191** 2026-11-25 symptom:bare-cd-or-mkdir-failing-under-errexit-ends-the-subshell-with-status-1-the-same-status-its-refusal-printer-exits-with-so-the-caller-reports-not-written-with-no-reason-and-no-paste-line cause:exit-code-overloaded fix:rekey-the-guard ref:docs/working/research-2026-11-25-board-answer-paste-on-early-stop.md
- **FP-192** 2026-11-25 symptom:one-line-paste-broken-before-a-path-argument-ran-the-named-file-as-a-command-an-argument-count-check-alone-did-not-see-the-break cause:fail-open fix:fail-closed ref:docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md
- **FP-193** 2026-11-25 symptom:existence-test-followed-a-symlinked-parent-directory-so-a-move-aside-paste-was-handed-a-file-outside-the-checkout-and-ls-d-missed-files-where-a-directory-was-needed cause:path-resolution fix:fix-the-path ref:docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md
- **FP-194** 2026-11-25 symptom:withheld-rule-covered-text-copied-from-a-watch-into-an-entry-but-not-the-owners-reply-copied-back-so-an-index-start-marker-in-it-made-questions-index-drop-the-rest-of-the-watch-file cause:guard-misses-subject fix:rekey-the-guard ref:docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md
- **FP-195** 2026-11-25 symptom:listing-call-took-whatever-sat-at-a-path-the-merge-adds-for-the-owners-file-so-a-tracked-directory-the-merge-replaces-with-a-file-which-the-gate-refuses-as-untracked-went-into-the-move-aside-paste-and-inferring-tracked-from-the-deleted-paths-missed-names-outside-the-path-rule cause:guard-misses-subject fix:rekey-the-guard ref:docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md
- **FP-196** 2026-11-26 symptom:prose-told-an-agent-to-name-each-refused-path-as-the-gate-printed-it-in-a-host-paste-and-the-gate-prints-a-lone-question-mark-for-any-path-outside-its-safe-characters-which-the-owners-shell-globs cause:untrusted-interpolation fix:fail-closed ref:docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md
- **FP-197** 2026-11-26 symptom:answers-file-parser-passed-over-any-line-whose-last-column-was-slug-shaped-so-a-typed-answer-with-no-colon-was-dropped-with-nothing-printed-and-exit-0-and-a-first-fix-that-only-narrowed-the-shape-still-passed-slug-shaped-typos cause:fail-open fix:rekey-the-guard ref:docs/working/research-2026-11-26-board-review-fix-loop.md
- **FP-198** 2026-11-26 symptom:a-header-line-the-parser-refused-left-the-project-above-it-in-force-so-the-answers-below-were-written-to-the-wrong-repo-and-the-first-fix-covered-only-lines-starting-with-the-header-marker-not-a-header-that-lost-it cause:stale-state fix:invalidate-state ref:docs/working/research-2026-11-26-board-review-fix-loop.md
- **FP-199** 2026-11-26 symptom:a-path-a-repo-sets-held-a-line-break-and-printed-as-a-second-listing-line-that-the-tool-reading-the-saved-listing-back-took-for-an-entry-and-wrote-as-the-owners-answer-and-a-helper-that-kept-only-its-first-output-line-hid-the-break-from-the-writers-guard cause:delimiter-handling fix:fail-closed ref:docs/working/research-2026-11-26-board-review-fix-loop.md
- **FP-200** 2026-11-26 symptom:page-writing-subcommand-replaced-whatever-file-sat-at-its-output-path-so-one-wrong-subcommand-word-turned-the-owners-answers-file-into-a-page-and-the-first-guard-for-it-opened-a-fifo-and-hung-and-refused-the-previous-versions-own-page cause:guard-misses-subject fix:verify-the-artifact ref:docs/working/research-2026-11-26-board-review-fix-loop.md
- **FP-201** 2026-11-26 symptom:per-repo-read-returned-3-after-recording-its-reason-and-a-bare-command-failing-with-3-under-errexit-was-taken-for-it-so-the-stop-went-unnamed-and-the-own-status-that-replaced-it-was-trusted-without-a-record-until-a-missing-end-record-counted cause:exit-code-overloaded fix:rekey-the-guard ref:docs/working/research-2026-11-26-board-review-fix-loop.md
- **FP-202** 2026-11-26 symptom:fence-aware-writer-added-beside-readers-that-read-every-line-as-text-so-migrate-split-an-entry-at-a-fenced-heading-line-and-the-new-heading-drop-deleted-the-line-left-behind cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md
- **FP-203** 2026-11-26 symptom:hook-built-its-deny-reason-from-the-raw-json-value-so-a-non-string-path-raised-typeerror-and-the-hook-exited-1-which-blocks-nothing cause:fail-open fix:fail-closed ref:docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md
- **FP-204** 2026-11-26 symptom:refusal-printed-a-next-command-with-toplevel-relative-paths-and-no-cd-while-the-refusing-command-runs-from-any-subdirectory-so-the-pasted-command-failed-there cause:path-resolution fix:fix-the-path ref:docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md
- **FP-205** 2026-11-26 symptom:new-refusal-asked-a-reader-that-stops-at-the-first-line-it-refuses-so-nothing-after-that-line-was-checked-and-the-split-it-guards-went-through-behind-a-pass cause:guard-misses-subject fix:rekey-the-guard ref:docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md
- **FP-206** 2026-11-26 symptom:refusal-rebuilt-on-its-own-fence-and-comment-state-machine-beside-the-shared-fence-reader-read-four-shapes-differently-so-the-half-move-it-guards-went-through-a-third-time cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md
- **FP-207** 2026-12-02 symptom:one-entrys-answer-check-skip-such-as-two-answers-files-that-disagree-ended-the-boards-listing-of-the-whole-project-hiding-every-other-open-question-there-behind-one-alarm-line cause:overbroad-guard fix:narrow-the-guard ref:docs/working/research-2026-12-02-check-answer-callers.md
- **FP-208** 2026-12-02 symptom:board-answer-classified-the-answers-file-from-suffix-with-its-own-glob-beside-the-libs-answer_word-so-a-skip-whose-text-held-the-entrys-own-id-then-from-through-a-refused-file-name-was-reported-as-an-answers-file-answer-from-the-wrong-file cause:delimiter-handling fix:align-the-contract ref:docs/working/research-2026-12-02-check-answer-callers.md
- **FP-209** 2026-12-09 symptom:tab-separated-read-collapsed-an-empty-slug-field-so-the-summary-shifted-into-it-and-the-missing-slug-refusal-fired-only-when-the-summary-was-empty-too cause:delimiter-handling fix:structural-parse ref:15b761a0
- **FP-210** 2026-12-09 symptom:config-file-name-matched-case-sensitively-so-a-variant-such-as-.MCP.json-read-as-no-configuration-and-settings-went-on-while-a-case-insensitive-filesystem-loads-it cause:guard-misses-subject fix:fail-closed ref:docs/working/research-2026-12-09-first-open-host-tool.md
- **FP-211** 2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice-and-printed-FINDINGS-NONE-over-replies-that-held-findings cause:fail-open fix:make-it-loud ref:docs/working/research-2026-12-15-lite-review-unparsed-rows.md
- **FP-212** 2026-12-14 symptom:dev-cycle-marked-eight-briefs-review-by-choice-for-quota-their-loops-would-spend-a-later-change-to-the-owners-files-or-what-the-change-reaches-and-of-the-six-merge-entries-that-followed-five-held-no-decision-and-two-reached-the-owner-for-no-other-cause cause:overbroad-guard fix:narrow-the-guard ref:docs/working/research-2026-12-15-bound-review-by-choice.md
- **FP-213** 2026-12-14 symptom:git-mv-of-a-brief-merged-in-step-7-was-staged-before-main-was-merged-into-the-cycle-worktree-so-that-merge-refused-while-the-staged-copy-still-read-status-open cause:ordering fix:reorder ref:docs/working/research-2026-12-15-bound-review-by-choice.md
- **FP-214** 2026-12-15 symptom:guard-hook-stat-of-the-taint-marker-raised-permissionerror-before-any-tier-was-decided-so-it-exited-1-and-a-hard-tier-write-ran-under-bypasspermissions cause:fail-open fix:fail-closed ref:docs/working/research-2026-12-15-guard-taint-check-fail-closed.md
- **FP-215** 2026-12-22 symptom:python-splitlines-cut-a-log-row-at-an-in-row-U+2028-form-feed-or-lone-carriage-return-and-a-skip-meant-for-the-table-separator-line-matched-anywhere-so-the-rest-went-unread-with-exit-0 cause:delimiter-handling fix:fail-closed ref:docs/working/research-2026-12-22-override-log-silent-skips.md
- **FP-216** 2026-12-22 symptom:an-answers-file-range-line-with-another-option-and-text-under-or-after-it-left-the-recorded-answer-standing-so-an-approved-merge-could-land-after-the-owner-took-it-back cause:fail-open fix:make-it-loud ref:docs/working/research-2026-12-22-refused-range-line-conflict.md
- **FP-217** 2026-12-23 symptom:asyncio-task-was-destroyed-but-it-is-pending-and-a-half-closed-client-got-end-of-file-instead-of-its-answer cause:artifact-lifecycle fix:hold-a-reference ref:415d50f6
- **FP-218** 2026-12-23 symptom:proxy-client-left-waiting-in-silence-after-its-upstream-reset cause:lost-error fix:propagate-error ref:415d50f6
- **FP-219** 2026-12-23 symptom:background-subagents-hang-for-up-to-87-minutes-on-a-hook-ask-nobody-sees-because-the-guard-asked-every-caller-as-if-a-person-watched-its-prompt cause:environment-divergence fix:rekey-the-guard ref:docs/working/research-2026-12-23-loops-stuck-on-approval.md
- **FP-220** 2026-12-23 symptom:killed-test-recorded-as-failed-under-load-bats-exit-trap-races-the-output-reader-on-a-group-term cause:race-condition fix:remove-the-path ref:docs/working/research-2026-12-22-killed-resume-test-race.md
- **FP-221** 2026-12-23 symptom:test-with-a-10-s-timeout-fails-with-status-124-only-on-a-loaded-machine-wall-clock-limit-used-to-tell-a-fast-algorithm-from-a-slow-one cause:resource-cap-wrong fix:adjust-the-cap ref:docs/working/research-2026-12-22-scrub-test-load-flake.md
- **FP-222** 2026-12-23 symptom:test-hands-a-script-a-time-taken-from-now-and-the-wall-clock-steps-back-2-s-before-the-script-reads-it-so-the-time-is-refused-as-in-the-future cause:environment-divergence fix:fix-boundary ref:docs/working/research-2026-12-23-health-suite-cost-and-clock.md
- **FP-223** 2026-12-23 symptom:git-add-A-misses-an-edit-that-keeps-the-files-size-and-whole-second-mtime-after-a-clock-step-back-so-the-commit-is-empty-and-the-test-sees-the-old-content cause:cache-staleness fix:invalidate-cache ref:docs/working/research-2026-12-23-clock-step-tests.md
- **FP-224** 2026-12-23 symptom:installer-tests-refused-only-in-parallel-runs-over-a-process-another-test-hid-from-every-reader-of-the-uid cause:race-condition fix:remove-the-path ref:docs/working/research-2026-12-23-installer-test-hidden-process.md
- **FP-225** 2026-12-23 symptom:write-guard-gave-no-opinion-on-a-redirect-with-no-space-before-a-bare-instruction-file-name-because-its-pattern-listed-fewer-preceding-characters-than-the-shell-allows cause:incomplete-regex fix:extend-regex ref:docs/working/research-2026-12-23-guard-redirect-no-space.md
- **FP-226** 2026-12-23 symptom:build-loops-briefed-their-reviewers-with-the-reviewed-worktrees-own-skill-files cause:boundary-too-wide fix:fix-the-path ref:docs/working/research-2026-12-23-review-briefs-installed-skills.md
- **FP-227** 2026-12-29 symptom:next-id-ran-a-command-hidden-in-a-malformed-heading-because-bash-arithmetic-expands-a-subscript-in-the-text-it-is-given cause:untrusted-interpolation fix:structural-parse ref:docs/working/research-2026-12-29-questions-script-two-fixes.md
- **FP-228** 2026-12-29 symptom:a-finished-build-merged-and-its-next-run-started-after-the-owner-took-the-go-back-because-the-answer-was-read-after-the-merge-and-before-the-first-run-only cause:ordering fix:reorder ref:docs/working/research-2026-12-29-later-no-stops-build.md
