#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: install-editorconfig.sh [--force] TARGET_DIR

Copy the bundled .editorconfig into TARGET_DIR. Existing files are kept
unless --force is supplied; forced installs create a timestamped backup.
USAGE
}

force=0
target=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --force)
      force=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      echo "unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [ -n "$target" ]; then
        echo 'only one target directory is supported' >&2
        exit 2
      fi
      target="$1"
      shift
      ;;
  esac
done

if [ "$#" -gt 0 ]; then
  echo "unexpected arguments: $*" >&2
  exit 2
fi

if [ -z "$target" ]; then
  usage >&2
  exit 2
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_file="$script_dir/../.editorconfig"
destination="$target/.editorconfig"

if [ ! -f "$source_file" ]; then
  echo "bundled editorconfig missing: $source_file" >&2
  exit 1
fi

mkdir -p "$target"

if [ -f "$destination" ] && cmp -s "$source_file" "$destination"; then
  echo "already installed: $destination"
  exit 0
fi

if [ -e "$destination" ] && [ "$force" -ne 1 ]; then
  echo "refusing to overwrite $destination (use --force)" >&2
  exit 1
fi

if [ -e "$destination" ]; then
  backup="$destination.bak.$(date +%Y%m%d%H%M%S)"
  cp "$destination" "$backup"
  echo "backup written: $backup"
fi

cp "$source_file" "$destination"
echo "installed: $destination"
