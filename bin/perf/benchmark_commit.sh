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
#
# Runs on macOS and Linux. On Linux without a display, the app runs under Xvfb.

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=bin/perf/perf_data.sh
source "$script_dir/perf_data.sh"
# shellcheck source=bin/perf/benchmark_lib.sh
source "$script_dir/benchmark_lib.sh"

force=0
rev=""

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

linux_cpu_name() {
  local name

  name="$(sed -n 's/^model name[[:space:]]*:[[:space:]]*//p' /proc/cpuinfo | head -n 1)"

  if [ -z "$name" ] && command -v lscpu >/dev/null; then
    name="$(lscpu | sed -n 's/^Model name:[[:space:]]*//p' | head -n 1)"
  fi

  if { [ -z "$name" ] || [ "$name" = - ]; } && [ -r /sys/firmware/devicetree/base/model ]; then
    name="$(tr -d '\0' </sys/firmware/devicetree/base/model)"
  fi

  if [ -z "$name" ] || [ "$name" = - ]; then
    name="$(uname -m)"
  fi

  printf '%s\n' "$name"
}

linux_os_version() {
  (
    # shellcheck source=/dev/null
    . /etc/os-release
    printf '%s-%s\n' "$ID" "${VERSION_ID:-rolling}"
  )
}

case "$(uname)" in
  Darwin)
    os=macos
    os_version="$(sw_vers -productVersion | cut -d. -f1)"
    default_machine="$(sysctl -n machdep.cpu.brand_string)"
    bench_dir="$HOME/Library/Application Support/dev.jpj.nesd.dev/bench"
    ;;
  Linux)
    os=linux
    os_version="$(linux_os_version)"
    default_machine="$(linux_cpu_name)"
    bench_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dev.jpj.nesd.dev/bench"
    ;;
  *)
    echo "benchmark_commit.sh runs on macOS and Linux; use device_benchmark.sh for Android" >&2
    exit 1
    ;;
esac

machine="${NESD_PERF_MACHINE:-$default_machine}"
timeout_seconds="${NESD_PERF_TIMEOUT:-900}"
runs="${NESD_PERF_RUNS:-$(suite_runs)}"
root="$(git rev-parse --show-toplevel)"
display_params=()
xvfb_pid=""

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

  if [ -n "$xvfb_pid" ]; then
    kill "$xvfb_pid" 2>/dev/null
  fi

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

start_xvfb() {
  if ! command -v Xvfb >/dev/null; then
    echo "No display and no Xvfb: set DISPLAY or install Xvfb" >&2
    return 1
  fi

  Xvfb -displayfd 3 -screen 0 1280x800x24 -nolisten tcp 3>"$tmp/display" >/dev/null 2>&1 &
  xvfb_pid=$!

  for _ in $(seq 1 50); do
    if [ -s "$tmp/display" ]; then
      DISPLAY=":$(cat "$tmp/display")"
      export DISPLAY
      unset WAYLAND_DISPLAY
      display_params=(--param display=xvfb)
      return 0
    fi

    sleep 0.1
  done

  echo "Xvfb did not start" >&2
  return 1
}

find_executable() {
  local build="$worktree/packages/nesd/build" app exe_name

  if [ "$os" = linux ]; then
    find "$build/linux" -path '*/release/bundle/nesd' -type f | head -n 1
    return
  fi

  app="$(find "$build/macos/Build/Products" -maxdepth 2 -name '*.app' -path '*Release*' | head -n 1)"

  if [ -n "$app" ]; then
    exe_name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist")"
    printf '%s\n' "$app/Contents/MacOS/$exe_name"
  fi
}

echo "Building $short with Flutter $flutter_version"
build_in_worktree "$worktree" "$os" --release --flavor dev

exe="$(find_executable)"

if [ -z "$exe" ]; then
  echo "No release build found for $short" >&2
  exit 1
fi

if [ "$os" = linux ] && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
  start_xvfb
fi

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
    --param "os=$os" \
    --param "os_version=$os_version" \
    --param build=aot-release \
    --param flavor=dev \
    --param "flutter=$flutter_version" \
    ${display_params[@]+"${display_params[@]}"} \
    "$tmp"/run-*.log
)

perf_data_commit "Bench $short on $machine"

(
  cd "$root"
  fvm dart run bin/perf/plot.dart && open_chart bin/perf/results/chart.html
)
