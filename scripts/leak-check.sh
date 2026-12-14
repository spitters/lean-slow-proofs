#!/usr/bin/env bash
# Fails when a tracked file or a commit message contains a token from a token file kept outside the
# repository (one extended regular expression per line; lines starting with # are comments).
# LICENSE is exempt: it names the copyright holder.
# Usage: bash scripts/leak-check.sh TOKEN-FILE
set -u
tokens=$(realpath "${1:?usage: leak-check.sh TOKEN-FILE}") || exit 2
[ -s "$tokens" ] || { echo "leak-check: no token file $tokens" >&2; exit 2; }
cd "$(git rev-parse --show-toplevel)" || exit 2
pat=$(grep -v -e '^#' -e '^$' "$tokens" | paste -sd'|' -)
rc=0
files=$(git ls-files | grep -v -x -e scripts/leak-check.sh -e LICENSE)
if [ -n "$files" ] && grep -n -i -E -e "$pat" $files; then rc=1; fi
# Hexadecimal strings of 7 to 40 digits that contain a letter, outside the recorded Mathlib commit.
if grep -n -o -P '\b(?=[0-9a-f]*[a-f])(?=[0-9a-f]*[0-9])[0-9a-f]{7,40}\b' $files | grep -v -e fc4f59e577feb1a4956671bc04ac18aaaf8cd842; then rc=1; fi
if git rev-parse -q --verify HEAD >/dev/null && git log --format=%B | grep -n -i -E -e "$pat"; then rc=1; fi
[ $rc = 0 ] && echo "leak-check: clean"
exit $rc
