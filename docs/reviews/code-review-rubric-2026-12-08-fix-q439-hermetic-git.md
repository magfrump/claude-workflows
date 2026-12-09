Commit: 6311d1ca
Loop closed at 6311d1ca
Fact-check runs: 3

# Code Review Rubric: fix/q439-hermetic-git

**Scope:** `git diff main...HEAD`. The diff is test-only: test/cc-isolated-functions.bats and test/hooks/hermetic-git.bash; test/hooks/hermetic-git.bats was added after the close.
**Reviewed:** 2026-12-08 · **Stages:** code-fact-check k=3 at 6310aa15; security, performance and API-consistency at 6311d1ca. Architecture review was not triggered, because the diff is test-only.
**Status: 🟢 PASSES** with 0 red. The fact-check's Incorrect claim was fixed in 6311d1ca, and API-consistency F3 and F1 were fixed in 756bd8c5, after the close.

## 🔴 Must Fix
None.

## 🟡 Must Address
| # | Finding | Source | Status |
|---|---|---|---|
| A1 | A comment and 6310aa15's message said the tests need git's `*.sample` hooks. They need only a `.git/hooks` directory: a template holding just an empty `hooks/` passes them. | fact-check r1–r3 (Incorrect) | ✅ Fixed in 6311d1ca. 6310aa15's message stands, and 6311d1ca's message corrects it. |
| A2 | The revisit trigger in override-log row 345 (2026-10-06) has fired, and no test pinned the GIT_DIR fix. | API-consistency F3 | ✅ Fixed in 756bd8c5. A hostile-caller case now runs in hermetic-git.bats; it fails against main's suite and passes at HEAD. See the override-log row. |

## 🟢 Consider
| # | Finding | Source | Status |
|---|---|---|---|
| C1 | The top comment overstated "expect git to run them". | fact-check (Mostly accurate) | Fixed in 6311d1ca |
| C2 | The helper's usage line gave a single load path, and had a stray full stop. | fact-check r1; API F1 | Fixed in 6311d1ca and 756bd8c5 |
| C3 | The helper could create `hooks/` instead of the suite unsetting `GIT_TEMPLATE_DIR`. | API F2 | Won't-Fix (see override log) |
| C4 | No test models the owner's global `core.hooksPath` outside the checkout, and system-config reading is untested. | security I1, I2 | Deferred to the roadmap |
| C5 | Setup now costs about 0.3 s per suite run, which is below run-to-run noise. | performance | No change |
| C6 | Unverified on the host: that its git package ships stock templates, and that its init.templateDir is as inferred. | fact-check r1, r2 | The host's next run settles both |

Considered overrides: row 345 (2026-10-06, `feat/build-loop-u2a1`). Its trigger fired, and A2 resolves it.
