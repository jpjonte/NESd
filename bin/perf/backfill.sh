#!/usr/bin/env bash
# Usage: bin/perf/backfill.sh [--force] (--tags | <rev>...)
#   --tags   benchmark every release tag on origin/main
#   --force  bench commits even if they are already recorded for this machine
#
# Runs benchmark_commit.sh --backfill for each commit, oldest first, keeps going
# when one fails, and regenerates the chart once at the end. The environment
# variables of benchmark_commit.sh apply.

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(git rev-parse --show-toplevel)"

# shellcheck source=bin/perf/benchmark_lib.sh
source "$script_dir/benchmark_lib.sh"

pass=()
revs=()

for arg in "$@"; do
  case "$arg" in
    --force) pass+=(--force) ;;
    --tags)
      git fetch -q --tags origin
      while read -r tag; do
        revs+=("$tag")
      done < <(git tag --merged origin/main --sort=creatordate | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$')
      ;;
    -*)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
    *) revs+=("$arg") ;;
  esac
done

if [ "${#revs[@]}" -eq 0 ]; then
  echo "Usage: bin/perf/backfill.sh [--force] (--tags | <rev>...)" >&2
  exit 2
fi

failed=()

for rev in "${revs[@]}"; do
  echo "=== $rev"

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
