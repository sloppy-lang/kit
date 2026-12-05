#!/usr/bin/env bash
# Runs the kit's test blocks and its behaviours driven as a person would in tests/, under ASan, UBSan and leak checks, with no display.
# Then holds the highlighter to the compiler's real lexer, on every `.slop` file in the pinned sloppy-lang, and cuts those files up at random.
set -u
guard_seconds=600
. "$(dirname "$0")/.sloppy/compiler/tests/guard.sh"
here=$(cd "$(dirname "$0")" && pwd)
repo=$here/.sloppy
compiler=$repo/compiler
sloppy=${SLOPPY:-$compiler/build/sloppy}
work=$compiler/build/kit-test-$$
mkdir -p "$work/run"
trap 'rm -rf "$work"' EXIT
ulimit -c 0

unset WAYLAND_DISPLAY DISPLAY TERMINAL HYPRLAND_INSTANCE_SIGNATURE
export SLOPPY_CHECK_LEAKS=1 GOOEY_HEADLESS=1 GOOEY_AWAIT_SECONDS=1
no_session="XDG_RUNTIME_DIR=$work/run DBUS_SESSION_BUS_ADDRESS=unix:path=$work/run/none XDG_CONFIG_HOME=$work/run/config"

lexer=$here/tests/highlight
cd "$here" || exit 1
"$sloppy" build --sanitize -o "$work/compare" "$lexer/compare.slop" || exit 1
"$sloppy" build --sanitize -o "$work/fuzz" "$lexer/fuzz.slop" || exit 1
(cd "$compiler" && odin build "$lexer/dump_tokens" -out:"$work/dump_tokens" -debug) || exit 1

# Every keyword the lexer knows, as well as the files, so a new keyword in the compiler fails here until the highlighter's table has it too.
(cd "$repo" && find . -name '*.slop' -not -path './.claude/*' -not -path '*/build/*' | sort) > "$work/files"
"$work/dump_tokens" --keywords > "$work/keywords.slop" || exit 1
echo "$work/keywords.slop" >> "$work/files"

# About two minutes of a core, shared out over two, which each hold up to a gigabyte under ASan, so it runs alongside the rest. Checked at the end.
split -n r/2 -d "$work/files" "$work/files."
cut_up_files=()
for part in "$work"/files.0*; do
    (cd "$repo" && exec "$work/fuzz" "$part" 12648430) > "$part.fuzzed" 2>&1 &
    cut_up_files+=($!)
done

for package in theme behave buffer highlight tests/behave_test.slop tests/theme_test.slop tests/pieces_test.slop tests/kit_ui_test.slop; do
    (cd "$here" && env $no_session "$sloppy" test --sanitize "$package") > "$work/unit" 2>&1 && pass "$package: $(tail -1 "$work/unit")" || { fail "$package:"; tail -20 "$work/unit"; }
done

(cd "$repo" && xargs "$work/dump_tokens" < "$work/files") > "$work/dump" || exit 1
# So the comparison is known to be able to fail, each control alongside the comparison itself.
sed 's/^N \([0-9]*\) \([0-9]*\)$/O \1 \2/' "$work/dump" > "$work/dump.wrong_class"
awk '$1 == "I" && !done { print $1, $2, $3 + 1; done = 1; next } { print }' "$work/dump" > "$work/dump.wrong_edge"
printf 'no/such/file.slop\tbecause\n' > "$work/stale.tsv"
cd "$repo" || exit 1
"$work/compare" "$work/dump.wrong_class" "$lexer/known_differences.tsv" > /dev/null 2>&1 &
wrong_class=$!
"$work/compare" "$work/dump.wrong_edge" "$lexer/known_differences.tsv" > /dev/null 2>&1 &
wrong_edge=$!
"$work/compare" "$work/dump" "$work/stale.tsv" > /dev/null 2>&1 &
stale=$!
"$work/compare" "$work/dump" "$lexer/known_differences.tsv" > "$work/compared" 2>&1 && pass "same as the compiler's lexer: $(tail -1 "$work/compared")" || fail "compared with the compiler's lexer:"
grep -v ' not text$' "$work/compared" | head -40
if wait "$wrong_class"; then fail "negative control: a wrong class passed"; else pass "negative control: a wrong class fails"; fi
if wait "$wrong_edge"; then fail "negative control: a wrong boundary passed"; else pass "negative control: a wrong boundary fails"; fi
if wait "$stale"; then fail "negative control: a stale known difference passed"; else pass "negative control: a stale known difference fails"; fi

cut_up=0
for pid in "${cut_up_files[@]}"; do wait "$pid" || cut_up=1; done
if [ "$cut_up" = 0 ]; then
    pass "cut-up files: $(tail -qn1 "$work"/files.0*.fuzzed | awk '{ texts += $1; tokens += $3; edits += $5 } END { print texts " texts, " tokens " tokens, " edits " edits" }')"
else
    fail "cut-up files:"
    tail -n 20 "$work"/files.0*.fuzzed
fi
finish_tests
