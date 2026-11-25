#!/usr/bin/env bats
# @category slow
# Pastes every fenced shell block of guides/*.md into an interactive zsh, with
# every command stubbed, and fails on a block that runs differently when zsh
# does not read `#` as a comment (its default at a prompt): a note after a
# command, or a `#` line whose words zsh acts on. The check, and the lists that
# class each fence as pasted or left out, are in test/guides-paste-check.py.
# Needs zsh and python3. Where one is missing the suite fails; it never skips:
# a skip would pass a guide edit unchecked, and the health check runs in the
# sandbox image, which has both. Hermetic: the helper starts only zsh, with a
# logging stand-in for each command a block names; the helper's header says
# what that contains, what it refuses to run and what it does not contain.

setup_file() {
  export CHECK="$BATS_TEST_DIRNAME/guides-paste-check.py"
  export GUIDES="$BATS_TEST_DIRNAME/../guides"
  export OUT="$BATS_FILE_TMPDIR/out"
  # The failure cases read one run, over a copy of the guides with one guide
  # the helper's lists name removed and two fixture guides added.
  cp -R "$GUIDES" "$BATS_FILE_TMPDIR/guides"
  rm "$BATS_FILE_TMPDIR/guides/validation-gates.md"
  printf '```sh\nomega\n' > "$BATS_FILE_TMPDIR/guides/zz-open.md"
  cat > "$BATS_FILE_TMPDIR/guides/zz-fixture.md" <<'EOF'
The opening fences are on lines 2, 5, 9, 13, 17, 20, 23, 26, 29, 32, 36, 39, 42, 45, 48 and 51.
```sh
alpha one   # a trailing note
```
```sh
# the session's container
beta two
```
```sh
# see > out.txt
gamma three
```
```sh
# check (twice)
delta four
```
```
epsilon five
```
```console
$ zeta six
```
```sh
theta [OUT]
```
```sh
iota() { kappa; }
```
```sh
while true; do :; done
```
```sh
# a safe note
lambda eleven
```
```sh
../../../mu/tool twelve
```
```sh
$NOT_SET/bin/tool thirteen
```
```sh
/opt/xi-*/bin/tool fourteen
```
EOF
  # Two blocks name the scripts real-0.sh to real-5.sh, one per form; script N
  # leaves the file ran-N behind if anything ever runs it.
  T="$BATS_FILE_TMPDIR"
  for n in 0 1 2 3 4 5; do
    printf '#!/bin/sh\necho ran >> %s/ran-%s\n' "$T" "$n" > "$T/real-$n.sh"
    chmod +x "$T/real-$n.sh"
  done
  "$T/real-0.sh" && rm "$T/ran-0"
  printf '```sh\neta seven > %s/escaped\n```\n```sh\nD=%s; $D/real-0.sh nu\n```\n' "$T" "$T" >> "$T/guides/zz-fixture.md"
  printf '```sh\n%s/real-1.sh\necho `%s/real-2.sh` $(%s/real-3.sh)\n{%s/real-4.sh}\n! %s//real-5.sh\n```\n' \
    "$T" "$T" "$T" "$T" "$T" >> "$T/guides/zz-fixture.md"
  python3 "$CHECK" "$BATS_FILE_TMPDIR/guides" --timeout 3 > "$OUT" 2>&1 || echo "exit $?" >> "$OUT"
}

# under LINE: what the run printed for the fixture block whose fence opens at LINE.
under() {
  awk -v head="guides/zz-fixture.md:$1 " 'index($0, head) { on = 1; print; next } /^[^ ]/ { on = 0 } on' "$OUT"
}

@test "every shell block in guides/ pastes the same with and without interactive_comments" {
  run python3 "$CHECK" "$GUIDES"
  echo "$output"
  [ "$status" -eq 0 ]
  # A run that pasted nothing is not a pass.
  [[ "$output" =~ guides\ paste\ check:\ [1-9][0-9]*\ blocks\ pass,\ 0\ fail, ]]
}

@test "a note after a command fails, naming the guide, the block and the extra arguments" {
  cat "$OUT"
  grep -qx 'exit 1' "$OUT"
  [[ "$(under 2)" == 'FAIL guides/zz-fixture.md:2 (alpha one   # a trailing note)'* ]]
  [[ "$(under 2)" == *'only with comments off: CMD alpha [one] [#] [a] [trailing] [note]'* ]]
  [[ "$(under 2)" == *'only with comments on:  CMD alpha [one]'* ]]
}

@test "a # line whose words zsh acts on fails: a quote, a redirect, a pattern" {
  cat "$OUT"
  [[ "$(under 5)" == FAIL*"zsh error only with comments off: zsh: unmatched '"* ]]
  [[ "$(under 5)" == *'only with comments on:  CMD beta [two]'* ]]
  [[ "$(under 9)" == FAIL*'file differs with comments off (absent, extra or other contents): cwd/out.txt'* ]]
  [[ "$(under 13)" == FAIL*'zsh error only with comments off: zsh: '* ]]
}

@test "a fence the lists do not class fails: no tag, an unknown tag, never closed; so does a stale list entry" {
  cat "$OUT"
  [[ "$(under 17)" == FAIL*'not classed (tag: none)'* ]]
  [[ "$(under 20)" == FAIL*'not classed (tag: console)'* ]]
  grep -qF 'FAIL guides/zz-open.md: the fence opened at line 1 is never closed' "$OUT"
  grep -qF 'FAIL test/guides-paste-check.py lists a block no guide has: validation-gates.md: REJECTED' "$OUT"
}

@test "a block the check cannot model fails: a zsh error with comments on, an unset variable, nothing to compare, no end" {
  cat "$OUT"
  [[ "$(under 23)" == FAIL*'the check cannot model the block: zsh: no matches found: [OUT]'* ]]
  [[ "$(under 39)" == FAIL*'the check cannot model the block: zsh: NOT_SET: parameter not set'* ]]
  [[ "$(under 26)" == FAIL*'nothing to compare'* ]]
  [[ "$(under 29)" == FAIL*'did not finish in 3 s with comments on'* ]]
}

@test "a block that could reach a real file is refused, not run: an absolute redirect, a .. path, a pattern in or a variable given an absolute path" {
  cat "$OUT"
  [[ "$(under 45)" == FAIL*'not run: it redirects to an absolute path'* ]]
  [ ! -e "$BATS_FILE_TMPDIR/escaped" ]
  [[ "$(under 36)" == FAIL*"not run: the path ../../../mu/tool leaves the check's temp dirs"* ]]
  [[ "$(under 42)" == FAIL*'not run: it holds an absolute path with a pattern'* ]]
  [[ "$(under 48)" == FAIL*'not run: it gives a variable an absolute path'* ]]
  [ ! -e "$BATS_FILE_TMPDIR/ran-0" ]
}

@test "an absolute command path is logged, not run: plain, in backticks, in \$( ), in braces, after !, with //" {
  cat "$OUT"
  [[ "$(under 51)" == PASS* ]]
  [ -x "$BATS_FILE_TMPDIR/real-5.sh" ]
  run find "$BATS_FILE_TMPDIR" -maxdepth 1 -name 'ran-*'
  [ -z "$output" ]
}

@test "a block with a safe # line passes beside the failing ones" {
  cat "$OUT"
  [[ "$(under 32)" == 'PASS guides/zz-fixture.md:32 (# a safe note)' ]]
}

@test "nothing pasted is exit 2, never a pass: no zsh on PATH, no shell block, no such directory, bad usage" {
  mkdir "$BATS_TEST_TMPDIR/empty" "$BATS_TEST_TMPDIR/none"
  run env PATH="$BATS_TEST_TMPDIR/empty" "$(command -v python3)" "$CHECK" "$GUIDES"
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *'zsh is not on PATH, so no block was pasted and nothing was checked'* ]]
  printf 'no fence here\n' > "$BATS_TEST_TMPDIR/none/a.md"
  run python3 "$CHECK" "$BATS_TEST_TMPDIR/none"
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *'no shell block under'*'nothing was checked'* ]]
  run python3 "$CHECK" "$BATS_TEST_TMPDIR/moved"
  [ "$status" -eq 2 ]
  [[ "$output" == *'cannot read'*'nothing was checked'* ]]
  run python3 "$CHECK"
  [ "$status" -eq 2 ]
  run python3 "$CHECK" "$GUIDES" --timeout 0
  [ "$status" -eq 2 ]
}
