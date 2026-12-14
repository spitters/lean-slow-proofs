#!/usr/bin/env bash
# Usage: bash run.sh A|B   (A: Heavy interpreted, B: Heavy built with precompileModules)
set -u
cd "$(dirname "$0")"
V=${1:?A or B}
rm -rf .lake
if [ "$V" = B ]; then
  sed -i 's/^# precompileModules/precompileModules/' lakefile.toml
else
  sed -i 's/^precompileModules/# precompileModules/' lakefile.toml
fi
t() { /usr/bin/time -f "  %e s wall, %M KB max RSS" "$@"; }
echo "== $V: lake build Heavy"; t lake build Heavy 2>&1 | tail -1
for m in User.Imported User.Local User.Guard; do
  echo "== $V: lake build $m"; t lake build $m 2>&1 | tail -1
done
