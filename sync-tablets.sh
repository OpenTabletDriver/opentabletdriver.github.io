#!/bin/bash
set -e

# Match the release shown on the download page.
version=$(jq -er '.[-1]' site/_data/otd-versions.json)
if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+){2,3}$ ]]; then
  echo "Invalid OpenTabletDriver version: $version" >&2
  exit 1
fi

repo="https://raw.githubusercontent.com/OpenTabletDriver/OpenTabletDriver"
tablets=$(mktemp)
trap 'rm -f "$tablets"' EXIT

curl --fail --silent --show-error --retry 3 --max-time 30 "$repo/v$version/TABLETS.md" > "$tablets"
if ! grep -qE '^\| *Tablet *\| *Status *\| *Notes *\|' "$tablets"; then
  echo "Missing tablet table in TABLETS.md for v$version" >&2
  exit 1
fi

mv "$tablets" site/_includes/tablets.md
