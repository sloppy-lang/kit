#!/usr/bin/env bash
# Puts the sloppy-lang commit that sloppy.pin names in .sloppy/, and builds its compiler there, as the tests use it: .sloppy/compiler/build/sloppy.
# Run it once, and again after moving the pin. SLOPPY_LANG_REPO, if set, is where to fetch from instead of the pin's repo.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd)
. "$root/sloppy.pin"
repo=${SLOPPY_LANG_REPO:-$repo}
case $repo in /* | *://* | git@*) ;; *) repo=$root/$repo ;; esac
lang=$root/.sloppy
[ -d "$lang/.git" ] || git clone --quiet --no-checkout "$repo" "$lang"
git -C "$lang" cat-file -e "$rev^{commit}" 2>/dev/null || git -C "$lang" fetch --quiet "$repo"
git -C "$lang" checkout --quiet --detach "$rev"
# PostgreSQL's parser and SQLite aren't in git: copied from the repo when it's a checkout that has them, built otherwise.
lib=$lang/compiler/sql/lib
if [ ! -f "$lib/libpg_query.a" ]; then
	if [ -f "$repo/compiler/sql/lib/libpg_query.a" ]; then
		cp -a "$repo"/compiler/sql/lib/{libpg_query.a,libpg_query_runtime.a,libsqlite3.a,.tag,.sqlite-tag} "$lib/"
	else
		(cd "$lang/compiler" && sql/deps.sh)
	fi
fi
mkdir -p "$lang/compiler/build"
if [ "$(cat "$lang/compiler/build/.pin" 2>/dev/null)" != "$rev" ] || [ ! -x "$lang/compiler/build/sloppy" ]; then
	(cd "$lang/compiler" && odin build src -out:build/sloppy -debug -define:SLOPPY_COMMIT=g"${rev:0:7}")
	echo "$rev" >"$lang/compiler/build/.pin"
fi
echo "$lang/compiler/build/sloppy"
