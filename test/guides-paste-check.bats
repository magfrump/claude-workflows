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
# kills after each run and when it is interrupted (the helper's header says
# how); the fixture cases below show each of those on marker scripts and on /proc.
#
# Usage: bats test/guides-paste-check.bats

setup_file() {
  export CHECK="$BATS_TEST_DIRNAME/guides-paste-check.py"
  export GUIDES="$BATS_TEST_DIRNAME/../guides"
  export OUT="$BATS_FILE_TMPDIR/out"
  # The failure cases read one run, over a copy of the guides with one guide
  # the helper's lists name removed and four fixture guides added.
  cp -R "$GUIDES" "$BATS_FILE_TMPDIR/guides"
  rm "$BATS_FILE_TMPDIR/guides/pr-prep-quick-ref.md"
  printf '```sh\nomega\n' > "$BATS_FILE_TMPDIR/guides/zz-open.md"
  printf '```sh\ncaf\351\n```\n' > "$BATS_FILE_TMPDIR/guides/zz-latin1.md"  # one byte that is not UTF-8
  cat > "$BATS_FILE_TMPDIR/guides/zz-fixture.md" <<'EOF'
The opening fences are on lines 2, 5, 9, 13, 17, 20, 23, 26, 29, 32, 36, 39, 42, 46, 50, 53, 57, 61, 64, 67, 71, 75 and 79.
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
u=upsilon; repeat 12 u=$u$u
while true; do echo $u; done
```
```sh
( typeset -F SECONDS; while (( SECONDS < 0.4 )); do :; done; phi late ) &
```
```sh
rho eighteen > out.txt   #note
```
```sh
# a note \
psi nineteen > out.txt
```
```sh
#note
chi twenty
```
```sh
GREETING=hello   # used by the next line
omega twenty-one
```
```sh
tau twenty-two > "o#1.txt"   # a note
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

# left_in DIR: the processes whose working directory is under DIR (the helper's runs use TMPDIR).
# It needs Linux's /proc; without it the case fails here, it does not pass unchecked.
left_in() {
  [ -e /proc/self/cwd ] || { echo "no /proc"; return; }
  local p cwd
  for p in /proc/[0-9]*; do
    cwd="$(readlink "$p/cwd" 2>/dev/null)" || continue
    [[ "$cwd" != "$1"/* ]] || echo "${p#/proc/} in $cwd"
  done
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
  [[ "$(under 2)" == *'only with comments on:  CMD alpha [one]'*'to fix: a note belongs on a `#` line of its own'* ]]
}

@test "a # line whose words zsh acts on fails: a quote, a redirect, a pattern" {
  cat "$OUT"
  [[ "$(under 5)" == FAIL*'with comments off its last line is never reached'*"stderr only with comments off: zsh: unmatched '"* ]]
  [[ "$(under 5)" == *'only with comments on:  CMD beta [two]'* ]]
  [[ "$(under 9)" == FAIL*'stderr only with comments off: zsh: writing redirection not allowed'* ]]
  [[ "$(under 13)" == FAIL*'stderr only with comments off: zsh: '* ]]
}

@test "a fence the lists do not class fails: no tag, an unknown tag, never closed; so do a guide that is not UTF-8 and a stale list entry" {
  cat "$OUT"
  [[ "$(under 17)" == FAIL*'not classed (tag: none)'* ]]
  [[ "$(under 20)" == FAIL*'not classed (tag: console)'* ]]
  [[ "$(under 1 zz-open.md)" == 'FAIL guides/zz-open.md:1 (omega)'*'the fence is never closed' ]]
  [[ "$(under 0 zz-latin1.md)" == 'FAIL guides/zz-latin1.md:0 (not read)'*'not UTF-8 text' ]]
  grep -qF 'FAIL test/guides-paste-check.py lists a block no guide has: guides/pr-prep-quick-ref.md (## What this does' "$OUT"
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
  run left_in "$BATS_FILE_TMPDIR/tmp"
  echo "left running: $output"
  [ -z "$output" ]
}

@test "a helper that is told to stop mid-run leaves no zsh behind" {
  mkdir "$BATS_TEST_TMPDIR/g" "$BATS_TEST_TMPDIR/t"
  printf '```sh\nwhile true; do :; done\n```\n' > "$BATS_TEST_TMPDIR/g/a.md"
  TMPDIR="$BATS_TEST_TMPDIR/t" python3 "$CHECK" "$BATS_TEST_TMPDIR/g" --timeout 60 > /dev/null 2>&1 3>&- &
  helper=$!
  for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do  # until its zsh runs, 10 s at most
    [ -z "$(left_in "$BATS_TEST_TMPDIR/t")" ] || break
    sleep 0.5
  done
  [ -n "$(left_in "$BATS_TEST_TMPDIR/t")" ]
  kill -TERM "$helper"
  wait "$helper" || true
  run left_in "$BATS_TEST_TMPDIR/t"
  echo "left running: $output"
  [ -z "$output" ]
}

@test "a command that redirects to a file is not run and is counted; a note the log cannot show fails by a text rule" {
  cat "$OUT"
  [[ "$(under 42)" == 'PASS guides/zz-fixture.md:42 (nu fourteen > out.txt) [1 redirect(s) refused]' ]]
  [[ "$(under 39)" == FAIL*'a line that redirects or assigns'*'mu thirteen > out.txt   # a note'* ]]
  [[ "$(under 53)" == FAIL*'a line that redirects or assigns'*'--flag   # a note'* ]]
  [[ "$(under 64)" == FAIL*'a line that redirects or assigns'*'rho eighteen > out.txt   #note'* ]]
  [[ "$(under 79)" == FAIL*'a line that redirects or assigns'*'"o#1.txt"   # a note'* ]]
  [[ "$(under 75)" == FAIL*'a line that redirects or assigns'*'GREETING=hello   # used by the next line'* ]]
  [[ "$(under 67)" == FAIL*'a `#` line that ends in `\`'* ]]
}

@test "a builtin outside the helper's KEEP list is logged like any command, not run" {
  cat "$OUT"
  [[ "$(under 46)" == FAIL*'only with comments on:  CMD cd [elsewhere]'* ]]
  [[ "$(under 46)" == *'only with comments on:  CMD kill [-0] [0]'* ]]
}

@test "these pass beside the failing ones: a safe # line, a # line with no blank, a background job that logs late" {
  cat "$OUT"
  [[ "$(under 32)" == 'PASS guides/zz-fixture.md:32 (# a safe note)' ]]
  [[ "$(under 71)" == 'PASS guides/zz-fixture.md:71 (#note)' ]]
  # Without the helper's `wait` after the block, zsh would be gone before the job logs, and nothing would be compared.
  [[ "$(under 61)" == 'PASS guides/zz-fixture.md:61 ('*')' ]]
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
  [[ "$(under 7 zz-real.md)" == FAIL*'[4 redirect(s) refused]'*'the check cannot model the block'*'real-12.sh: restricted'* ]]
  [ -x "$BATS_FILE_TMPDIR/real-12.sh" ]
  run find "$BATS_FILE_TMPDIR" -maxdepth 1 \( -name 'ran-*' -o -name 'written-*' \)
  [ -z "$output" ]
}

@test "nothing pasted is exit 2, never a pass: no zsh on PATH, no shell block, no such directory, bad usage" {
  mkdir "$BATS_TEST_TMPDIR/empty" "$BATS_TEST_TMPDIR/none"
  run env PATH="$BATS_TEST_TMPDIR/empty" "$(command -v python3)" "$CHECK" "$GUIDES"
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *'zsh is not on PATH, so no block was pasted'* ]]
  printf 'no fence here\n' > "$BATS_TEST_TMPDIR/none/a.md"
  run python3 "$CHECK" "$BATS_TEST_TMPDIR/none"
  echo "$output"
  [ "$status" -eq 2 ]
  [[ "$output" == *'no shell block under'*'no block was pasted'* ]]
  run python3 "$CHECK" "$BATS_TEST_TMPDIR/moved"
  [ "$status" -eq 2 ]
  [[ "$output" == *'cannot read'*'no block was pasted'* ]]
  run python3 "$CHECK"
  [ "$status" -eq 2 ]
  run python3 "$CHECK" "$GUIDES" --timeout 0
  [ "$status" -eq 2 ]
}
