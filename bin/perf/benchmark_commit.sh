#!/usr/bin/env bash
# Usage: bin/perf/benchmark_commit.sh [--force] [<rev>]
#   <rev>    commit to benchmark (default: origin/main, fetched first)
#   --force  bench even if the commit is already recorded for this machine
#
# Environment:
#   NESD_PERF_SUITE    suite file (default: bin/perf/suite.json)
#   NESD_PERF_RUNS     number of launches per commit (default: runs in the suite)
#   NESD_PERF_TIMEOUT  seconds allowed per launch (default: 900)
#   NESD_PERF_MACHINE  machine name recorded with the points (default: the CPU
#                      name, e.g. "Apple M1 Pro")

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=bin/perf/perf_data.sh
source "$script_dir/perf_data.sh"
# shellcheck source=bin/perf/benchmark_lib.sh
source "$script_dir/benchmark_lib.sh"

force=0
rev=""

if [ "$(uname)" != Darwin ]; then
  echo "benchmark_commit.sh runs on macOS; use device_benchmark.sh for Android" >&2
  exit 1
fi

for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    -*)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
    *) rev="$arg" ;;
  esac
done

if [ -z "$rev" ]; then
  git fetch origin
  rev="origin/main"
fi

machine="${NESD_PERF_MACHINE:-$(sysctl -n machdep.cpu.brand_string)}"
timeout_seconds="${NESD_PERF_TIMEOUT:-900}"
runs="${NESD_PERF_RUNS:-$(suite_runs)}"
root="$(git rev-parse --show-toplevel)"
bench_dir="$HOME/Library/Application Support/dev.jpj.nesd.dev/bench"

os_version="$(sw_vers -productVersion | cut -d. -f1)"
sha="$(git rev-parse --verify "$rev^{commit}")"
short="${sha:0:8}"
commit_time="$(git show -s --format=%cI "$sha")"

perf_data_init

if [ "$force" -eq 0 ] && perf_data_has "$sha" "$machine"; then
  echo "Already benchmarked $short on $machine"
  exit 0
fi

require_suite_mode "$sha" || exit 1
warn_if_off_main "$sha"

if [ -e "$bench_dir/bench.json" ]; then
  echo "$bench_dir/bench.json already exists" >&2
  exit 1
fi

tmp="$(mktemp -d "${TMPDIR:-/tmp}/nesd-bench.XXXXXX")"
worktree=""
roms_copied=0

cleanup() {
  set +e

  rm -f "$bench_dir/bench.json"

  if [ "$roms_copied" -eq 1 ]; then
    suite_remove_roms "$bench_dir"
  fi

  if [ -n "$worktree" ]; then
    bench_worktree_remove "$worktree" >/dev/null 2>&1 || true
  fi

  rm -rf "$tmp"
  git -C "$root" worktree prune
}
trap cleanup EXIT

suite_prepare "$tmp/suite.json"

worktree="$(bench_worktree "$sha")"
flutter_version="$(flutter_version_for "$worktree")"

echo "Building $short with Flutter $flutter_version"
build_in_worktree "$worktree" macos --release --flavor dev

app=""
read -r app < <(find "$worktree/packages/nesd/build/macos/Build/Products" -maxdepth 2 -name '*.app' -path '*Release*') || true

if [ -z "$app" ]; then
  echo "No release .app found for $short" >&2
  exit 1
fi

exe_name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist")"
exe="$app/Contents/MacOS/$exe_name"

mkdir -p "$bench_dir"
roms_copied=1
suite_copy_roms "$bench_dir"

for i in $(seq 1 "$runs"); do
  log="$tmp/run-$i.log"
  status=0

  echo "Run $i of $runs"
  suite_marker_json >"$bench_dir/bench.json"
  run_with_timeout "$timeout_seconds" "$exe" >"$log" 2>&1 || status=$?

  if [ "$status" -ne 0 ] || ! grep -q 'NESD_BENCH_DONE count=' "$log"; then
    kept="${TMPDIR:-/tmp}/nesd-bench-failed-$short-run-$i.log"
    cp "$log" "$kept"

    if [ "$status" -eq 124 ]; then
      echo "Timed out after ${timeout_seconds}s benchmarking $short (see $kept)" >&2
      exit 1
    fi

    echo "No NESD_BENCH_DONE from $short (exit status $status, see $kept)" >&2
    exit 1
  fi
done

(
  cd "$root"
  fvm dart run bin/perf/record.dart \
    --results "$(perf_data_file)" \
    --commit "$sha" \
    --commit-time "$commit_time" \
    --expect "$(suite_size)" \
    --param bench=suite \
    --param "machine=$machine" \
    --param os=macos \
    --param "os_version=$os_version" \
    --param build=aot-release \
    --param flavor=dev \
    --param "flutter=$flutter_version" \
    "$tmp"/run-*.log
)

perf_data_commit "Bench $short on $machine"

(
  cd "$root"
  fvm dart run bin/perf/plot.dart && open_chart bin/perf/results/chart.html
)
