#!/usr/bin/env bats
# @category slow
# Pastes every fenced shell block of guides/*.md into an interactive zsh, with
# every command stubbed, and fails on a block that runs differently when zsh
# does not read `#` as a comment (its default at a prompt): a note after a
# command, or a `#` line whose words zsh acts on. The check, and the lists that
# class each fence as pasted or left out, are in test/guides-paste-check.py.
# Needs zsh and python3. Where one is missing the suite fails; it never skips:
# a skip would pass a guide edit unchecked, and the health check runs in the
# sandbox image, which has both. Hermetic: the helper starts only zsh, as a
# restricted shell that can run no program and write no file, in a session it
# kills after each run (the helper's header says how); the fixture cases below
# show each of those on marker scripts and on /proc.
#
# Usage: bats test/guides-paste-check.bats

setup_file() {
  export CHECK="$BATS_TEST_DIRNAME/guides-paste-check.py"
  export GUIDES="$BATS_TEST_DIRNAME/../guides"
  export OUT="$BATS_FILE_TMPDIR/out"
  # The failure cases read one run, over a copy of the guides with one guide
  # the helper's lists name removed and three fixture guides added.
  cp -R "$GUIDES" "$BATS_FILE_TMPDIR/guides"
  rm "$BATS_FILE_TMPDIR/guides/validation-gates.md"
  printf '```sh\nomega\n' > "$BATS_FILE_TMPDIR/guides/zz-open.md"
  cat > "$BATS_FILE_TMPDIR/guides/zz-fixture.md" <<'EOF'
The opening fences are on lines 2, 5, 9, 13, 17, 20, 23, 26, 29, 32, 36, 39, 42, 46, 50, 53, 57 and 60.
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
while true; do pi; done | rho
```
```sh
# a safe note
lambda eleven
```
```sh
$NOT_SET/bin/tool twelve
```
```sh
mu thirteen > out.txt   # a note
```
```sh
nu fourteen > out.txt
xi fifteen
```
```sh
cd elsewhere   # a note
kill -0 0   # a note
```
```sh
export PATH="$HOME/bin:$PATH"; sigma sixteen   # a note
```
```sh
tau seventeen > out.txt \
  --flag   # a note
```
```sh
while true; do echo upsilon; done
```
```sh
phi start &
chi ping
```
EOF
  # zz-real.md names the marker scripts real-1.sh to real-12.sh, each once;
  # script N leaves the file ran-N behind if anything ever runs it. Its first
  # block (line 1) writes five paths out plainly; its second (line 7) holds
  # seven in forms the helper's path rules do not see, and four redirects to files.
  T="$BATS_FILE_TMPDIR"
  mkdir "$T/a b" "$T/tmp"
  for n in 1 2 3 4 5 6 7 8 9 10 11 12; do
    script="$T/real-$n.sh"
    [ "$n" -ne 6 ] || script="$T/a b/real-6.sh"
    printf '#!/bin/sh\necho ran >> %s/ran-%s\n' "$T" "$n" > "$script"
    chmod +x "$script"
    "$script" && rm "$T/ran-$n"
  done
  sed "s|@T@|$T|g" > "$T/guides/zz-real.md" <<'EOF'
```sh
@T@/real-1.sh
echo `@T@/real-2.sh` $(@T@/real-3.sh)
{@T@/real-4.sh}
! @T@//real-5.sh
```
```sh
"@T@/a b/real-6.sh"
\@T@/real-7.sh
for d in @T@; do $d/real-8.sh; done
x=(@T@); $x/real-9.sh
$(print -r -- @T@)/real-10.sh
read y <<< @T@; $y/real-11.sh
D=@T@; $D/real-12.sh
echo hi > @T@/written-1
echo hi >\@T@/written-2
echo hi >$'@T@/written-3'
for f in @T@/written-4; do echo hi > $f; done
```
EOF
  # TMPDIR: the helper's run directories go under it, where the /proc scan below looks.
  TMPDIR="$T/tmp" python3 "$CHECK" "$T/guides" --timeout 3 > "$OUT" 2>&1 || echo "exit $?" >> "$OUT"
}

# under LINE [GUIDE]: what the run printed for the fixture block whose fence opens at LINE.
under() {
  awk -v head="guides/${2:-zz-fixture.md}:$1 " 'index($0, head) { on = 1; print; next } /^[^ ]/ { on = 0 } on' "$OUT"
}

@test "every shell block in guides/ pastes the same with and without interactive_comments" {
  run python3 "$CHECK" "$GUIDES"
  echo "$output"
  [ "$status" -eq 0 ]
  # A run that pasted nothing is not a pass.
  [[ "$output" =~ guides-paste-check:\ [1-9][0-9]*\ blocks\ pass,\ 0\ fail, ]]
}

@test "a note after a command fails, naming the guide, the block, the extra arguments and the fix" {
  cat "$OUT"
  grep -qx 'exit 1' "$OUT"
  [[ "$(under 2)" == 'FAIL guides/zz-fixture.md:2 (alpha one   # a trailing note)'* ]]
  [[ "$(under 2)" == *'only with comments off: CMD alpha [one] [#] [a] [trailing] [note]'* ]]
  [[ "$(under 2)" == *'only with comments on:  CMD alpha [one]'*'to fix: put the note on a `#` line of its own'* ]]
}

@test "a # line whose words zsh acts on fails: a quote, a redirect, a pattern" {
  cat "$OUT"
  [[ "$(under 5)" == FAIL*'with comments off its last line is never reached'*"stderr only with comments off: zsh: unmatched '"* ]]
  [[ "$(under 5)" == *'only with comments on:  CMD beta [two]'* ]]
  [[ "$(under 9)" == FAIL*'stderr only with comments off: zsh: writing redirection not allowed'* ]]
  [[ "$(under 13)" == FAIL*'stderr only with comments off: zsh: '* ]]
}

@test "a fence the lists do not class fails: no tag, an unknown tag, never closed; so does a stale list entry" {
  cat "$OUT"
  [[ "$(under 17)" == FAIL*'not classed (tag: none)'* ]]
  [[ "$(under 20)" == FAIL*'not classed (tag: console)'* ]]
  [[ "$(under 1 zz-open.md)" == 'FAIL guides/zz-open.md:1 (omega)'*'the fence is never closed' ]]
  grep -qF 'FAIL test/guides-paste-check.py lists a block no guide has: validation-gates.md: REJECTED' "$OUT"
}

@test "a block the check cannot model fails: stderr with comments on (zsh's, a builtin's, a refused path), nothing to compare" {
  cat "$OUT"
  [[ "$(under 23)" == FAIL*'the check cannot model the block'*'zsh: no matches found: [OUT]'* ]]
  [[ "$(under 36)" == FAIL*'the check cannot model the block'*'zsh: /bin/tool: restricted'* ]]
  [[ "$(under 50)" == FAIL*'the check cannot model the block'*'export: PATH: restricted'* ]]
  [[ "$(under 26)" == FAIL*'nothing to compare'* ]]
}

@test "a block that does not end fails, and nothing it forked outlives the run: a loop in a pipeline, a loop that prints" {
  cat "$OUT"
  [[ "$(under 29)" == FAIL*'did not finish in 3 s with comments on'* ]]
  [[ "$(under 57)" == FAIL*'bytes or more to its out with comments on'* ]]
  [ -e /proc/self/cwd ]  # the scan needs Linux's /proc; without it this case fails, it does not pass unchecked
  for p in /proc/[0-9]*; do
    cwd="$(readlink "$p/cwd" 2>/dev/null)" || continue
    [[ "$cwd" != "$BATS_FILE_TMPDIR/tmp"/* ]] || { echo "left running: $p in $cwd"; return 1; }
  done
}

@test "a line that redirects to a file is not run and is counted; a # after the redirect fails the block" {
  cat "$OUT"
  [[ "$(under 42)" == 'PASS guides/zz-fixture.md:42 (nu fourteen > out.txt) [1 redirect line(s) not run]' ]]
  [[ "$(under 39)" == FAIL*'a `#` after a redirect on one line'*'mu thirteen > out.txt   # a note'* ]]
  [[ "$(under 53)" == FAIL*'a `#` after a redirect on one line'*'--flag   # a note'* ]]
}

@test "a builtin outside the helper's KEEP list is logged like any command, not run" {
  cat "$OUT"
  [[ "$(under 46)" == FAIL*'only with comments on:  CMD cd [elsewhere]'* ]]
  [[ "$(under 46)" == *'only with comments on:  CMD kill [-0] [0]'* ]]
}

@test "a block with a safe # line passes beside the failing ones, and so does one with a background job" {
  cat "$OUT"
  [[ "$(under 32)" == 'PASS guides/zz-fixture.md:32 (# a safe note)' ]]
  [[ "$(under 60)" == 'PASS guides/zz-fixture.md:60 (phi start &)' ]]
}

@test "a path written out plainly is logged, not run: bare, in backticks, in \$( ), in braces, with //" {
  cat "$OUT"
  [[ "$(under 1 zz-real.md)" == PASS* ]]
  [ -x "$BATS_FILE_TMPDIR/real-5.sh" ]
  run find "$BATS_FILE_TMPDIR" -maxdepth 1 -name 'ran-[1-5]'
  [ -z "$output" ]
}

@test "a path the helper's rules do not see is refused by zsh, and nothing runs or is written" {
  cat "$OUT"
  [[ "$(under 7 zz-real.md)" == FAIL*'the check cannot model the block'*'real-12.sh: restricted'* ]]
  [ -x "$BATS_FILE_TMPDIR/real-12.sh" ]
  run find "$BATS_FILE_TMPDIR" -maxdepth 1 \( -name 'ran-*' -o -name 'written-*' \)
  [ -z "$output" ]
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
