#!/usr/bin/env bash
# Downloads the open data sets, at the exact versions the shipped database was built from.
# Usage: tool/sources.sh [folder]      then: python3 tool/build_db.py --src [folder]
set -euo pipefail
dir="${1:-$(dirname "$0")/../.sources}"
mkdir -p "$dir"
get() {  # name, url, commit
  [ -d "$dir/$1/.git" ] || git clone -q "$2" "$dir/$1"
  git -C "$dir/$1" checkout -q "$3"
}
get OBDex https://github.com/foerbsnavi/OBDex 9ba1ffa095f3140d9e21b985b322ddea3134bb60
get dtc-database https://github.com/Wal33D/dtc-database a39716faaa75d0089bf5e9acb505ed2898277997
echo "OK: $dir"
