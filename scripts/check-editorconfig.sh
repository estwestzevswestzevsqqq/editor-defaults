#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: check-editorconfig.sh [FILE]

Validate the bundled .editorconfig or the file given on the command line.
USAGE
}

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
file="${1:-$script_dir/../.editorconfig}"
failures=0

fail() {
  echo "error: $1" >&2
  failures=$((failures + 1))
}

require_line() {
  if ! grep -Fqx -- "$1" "$file"; then
    fail "missing line: $1"
  fi
}

require_section() {
  if ! grep -Fqx -- "$1" "$file"; then
    fail "missing section: $1"
  fi
}

if [ "$#" -gt 1 ]; then
  usage >&2
  exit 2
fi

if [ ! -f "$file" ]; then
  echo "file not found: $file" >&2
  exit 1
fi

if [ ! -s "$file" ]; then
  echo "file is empty: $file" >&2
  exit 1
fi

if grep -nE '[[:blank:]]+$' "$file" >/dev/null; then
  fail 'file contains trailing whitespace'
fi

last_byte="$(tail -c 1 "$file" | od -An -t u1 | tr -d ' ')"
if [ "$last_byte" != "10" ]; then
  fail 'file must end with a newline'
fi

require_line 'root = true'
require_line 'charset = utf-8'
require_line 'end_of_line = lf'
require_line 'insert_final_newline = true'
require_line 'trim_trailing_whitespace = true'
require_line 'indent_style = space'
require_line 'indent_size = 2'

for section in '[*]' '[*.{py,pyi}]' '[*.go]' '[*.rs]' '[*.{ts,tsx,js,jsx,mjs,cjs}]' '[*.{sh,bash}]' '[*.{yml,yaml}]' '[*.{json,jsonc}]' '[*.toml]' '[*.md]' '[Makefile]' '[crontab]' '[*.cron]'; do
  require_section "$section"
done

if [ "$failures" -ne 0 ]; then
  echo "$failures check(s) failed" >&2
  exit 1
fi

echo "editorconfig checks passed: $file"
