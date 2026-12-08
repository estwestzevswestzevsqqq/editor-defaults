#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

repo="$tmp/repo"
"$root/scripts/install-editorconfig.sh" "$repo" >/dev/null
test -f "$repo/.editorconfig"
cmp -s "$root/.editorconfig" "$repo/.editorconfig"
"$root/scripts/check-editorconfig.sh" "$repo/.editorconfig" >/dev/null

"$root/scripts/install-editorconfig.sh" "$repo" >/dev/null

echo '# local change' >> "$repo/.editorconfig"
if "$root/scripts/install-editorconfig.sh" "$repo" >/dev/null 2>&1; then
  echo 'expected overwrite refusal' >&2
  exit 1
fi

"$root/scripts/install-editorconfig.sh" --force "$repo" >/dev/null
cmp -s "$root/.editorconfig" "$repo/.editorconfig"
backup_file="$(find "$repo" -maxdepth 1 -name '.editorconfig.bak.*' -type f -print -quit)"
if [ -z "$backup_file" ]; then
  echo 'expected a backup file' >&2
  exit 1
fi
if ! grep -Fqx '# local change' "$backup_file"; then
  echo 'backup does not contain the overwritten edit' >&2
  exit 1
fi

sed '/^root = true$/d' "$root/.editorconfig" > "$tmp/broken.editorconfig"
if "$root/scripts/check-editorconfig.sh" "$tmp/broken.editorconfig" >/dev/null 2>&1; then
  echo 'validator accepted a file without root = true' >&2
  exit 1
fi

echo 'tests passed'
