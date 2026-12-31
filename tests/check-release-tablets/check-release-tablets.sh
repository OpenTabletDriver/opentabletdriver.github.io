#!/bin/bash
set -e

sync_script="$PWD/sync-tablets.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

mkdir -p site/_data site/_includes
echo '["1.2.3", "1.2.3.4"]' > site/_data/otd-versions.json
echo "Old list" > site/_includes/tablets.md

# Record the request and serve a local fixture instead of contacting GitHub.
cat > curl <<'EOF'
#!/bin/bash
printf '%s\n' "$@" > request
cat TABLETS.md
exit "${CURL_STATUS:-0}"
EOF
chmod +x curl
export PATH="$work:$PATH"

cat > TABLETS.md <<'EOF'
| Tablet | Status | Notes |
| ------ | ------ | ----- |
| Test tablet | Supported | |
EOF
"$sync_script"
repo="https://raw.githubusercontent.com/OpenTabletDriver/OpenTabletDriver"
grep -Fxq "$repo/v1.2.3.4/TABLETS.md" request
cmp TABLETS.md site/_includes/tablets.md

echo "Old list" > site/_includes/tablets.md
if CURL_STATUS=22 "$sync_script"; then
  echo "Expected a failed download to stop the build"
  exit 1
fi
grep -Fxq "Old list" site/_includes/tablets.md

echo "Not a tablet list" > TABLETS.md
if "$sync_script" 2>/dev/null; then
  echo "Expected an invalid response to stop the build"
  exit 1
fi
grep -Fxq "Old list" site/_includes/tablets.md

rm request
echo '["1.2.3", "master"]' > site/_data/otd-versions.json
if "$sync_script" 2>/dev/null || [ -f request ]; then
  echo "Expected an invalid release version to be rejected before downloading"
  exit 1
fi
