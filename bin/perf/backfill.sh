#!/usr/bin/env bash
# Usage: bin/perf/backfill.sh [--force] (--tags | --all | <rev>...)
#   --tags   benchmark every release tag on origin/main, oldest first
#   --all    benchmark every commit on origin/main's first-parent history that
#            changes what gets built. Every 64th commit first, then the ones
#            in between
#   --force  benchmark commits even if they are already recorded for this machine

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(git rev-parse --show-toplevel)"

# shellcheck source=bin/perf/benchmark_lib.sh
source "$script_dir/benchmark_lib.sh"

pass=()
revs=()

not_built=(':!website' ':!.github' ':!ci' ':!bin' ':!test' ':!packages/*/test'
  ':!integration_test' ':!*.md' ':!docs' ':!roms' ':!.claude' ':!fastlane'
  ':!packages/*/fastlane' ':!renovate.json')

changes_build() {
  local sha="$1"

  if ! git rev-parse -q --verify "$sha^1" >/dev/null; then
    return 0
  fi

  ! git diff --quiet "$sha^1" "$sha" -- . "${not_built[@]}"
}

# Prints the lines of stdin reordered by the bit-reversed index, i.e.
# 0, n/2, n/4, 3n/4, ... so every prefix is spread across the whole list.
coarse_to_fine() {
  awk '{ line[NR - 1] = $0 } END {
    bits = 0
    while (2 ^ bits < NR) bits++
    for (i = 0; i < 2 ^ bits; i++) {
      r = 0; x = i
      for (b = 0; b < bits; b++) { r = r * 2 + x % 2; x = int(x / 2) }
      if (r < NR) print line[r]
    }
  }'
}

for arg in "$@"; do
  case "$arg" in
    --force) pass+=(--force) ;;
    --tags)
      git fetch -q --tags origin
      while read -r tag; do
        revs+=("$tag")
      done < <(git tag --merged origin/main --sort=creatordate | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$')
      ;;
    --all)
      git fetch -q origin
      while read -r sha; do
        revs+=("$sha")
      done < <(
        git rev-list --first-parent --reverse origin/main | while read -r sha; do
          if changes_build "$sha"; then
            echo "$sha"
          fi
        done | coarse_to_fine
      )
      ;;
    -*)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
    *) revs+=("$arg") ;;
  esac
done

if [ "${#revs[@]}" -eq 0 ]; then
  echo "Usage: bin/perf/backfill.sh [--force] (--tags | --all | <rev>...)" >&2
  exit 2
fi

failed=()

n=0

for rev in "${revs[@]}"; do
  n=$((n + 1))
  echo "=== $rev ($n of ${#revs[@]})"

  if ! "$script_dir/benchmark_commit.sh" --backfill --no-chart ${pass[@]+"${pass[@]}"} "$rev"; then
    failed+=("$rev")
  fi
done

(
  cd "$root"
  fvm dart run bin/perf/plot.dart && open_chart bin/perf/results/chart.html
)

if [ "${#failed[@]}" -gt 0 ]; then
  echo "Failed: ${failed[*]}" >&2
  exit 1
fi
