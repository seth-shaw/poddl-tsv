#!/usr/bin/env bash
set -euo pipefail

# Usage.

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /data/podcasts.tsv" >&2
  echo "TSV columns: directory<TAB>title<TAB>rss_feed_url" >&2
  exit 1
fi

# Check setup.

tsv_file="$1"

if [[ ! -f "$tsv_file" ]]; then
  echo "Error: TSV file not found: $tsv_file" >&2
  exit 1
fi

command -v poddl >/dev/null 2>&1 || {
  echo "Error: poddl not found in PATH" >&2
  exit 127
}

command -v wget >/dev/null 2>&1 || {
  echo "Error: wget not found in PATH" >&2
  exit 127
}

ts_dir="$(cd "$(dirname "$tsv_file")" && pwd)"

# Loop each podcast row.

while IFS=$'\t' read -r dir title rss || [[ -n "${dir:-}${title:-}${rss:-}" ]]; do
  dir="${dir%$'\r'}"
  title="${title%$'\r'}"
  rss="${rss%$'\r'}"

  # Check podcast record.

  [[ -z "${dir// }" ]] && continue
  [[ "${dir:0:1}" == "#" ]] && continue

  if [[ -z "${dir:-}" || -z "${rss:-}" ]]; then
    echo "Skipping malformed line: ${dir} | ${title} | ${rss}" >&2
    continue
  fi

  case "$dir" in
    /*) target_dir="$dir" ;;
    *) target_dir="$ts_dir/$dir" ;;
  esac

  mkdir -p -- "$target_dir"

  # Grab RSS feed.

  stamp="$(date '+%Y-%m-%d_%H-%M-%S')"
  feed_copy="$target_dir/rss-${stamp}.xml"

  echo "[$title] saving feed snapshot to: $feed_copy"
  wget -q -O "$feed_copy" "$rss"

  # Grab podcasts.

  echo "[$title] downloading episodes into: $target_dir"
  poddl "$rss" -o "$target_dir" -r -h

done < "$tsv_file"
